using ERPSEI.Data;
using ERPSEI.Data.Entities.RelojChecador;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace ERPSEI.Services.RelojChecador;

public sealed class RelojAccesoService
{
    private readonly ApplicationDbContext _db;

    public sealed record AccesoReloj(
        bool Permitido,
        bool PorPermisoPermanente,
        RC_AutorizacionModalidad? AutorizacionHO);

    public RelojAccesoService(ApplicationDbContext db)
    {
        _db = db;
    }

    public async Task<bool> TieneAccesoAsync(
        ClaimsPrincipal usuario,
        CancellationToken ct = default)
    {
        if (usuario.Identity?.IsAuthenticated != true)
            return false;

        return await TieneAccesoAsync(
            usuario.FindFirstValue(ClaimTypes.NameIdentifier), ct);
    }

    public async Task<bool> TieneAccesoAsync(
        string? userId,
        CancellationToken ct = default)
    {
        var acceso = await ObtenerAccesoAsync(userId, DateTime.UtcNow, ct);
        return acceso.Permitido;
    }

    public async Task<AccesoReloj> ObtenerAccesoAsync(
        string? userId,
        DateTime ahoraUtc,
        CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(userId))
            return new(false, false, null);

        // La excepción nunca omite la comprobación de cuenta activa,
        // vínculo bidireccional con el empleado vigente en BD.
        var empleado = await _db.Empleados.AsNoTracking()
            .Where(e => e.UserId == userId && e.Deshabilitado == 0 &&
                _db.Users.Any(u => u.Id == userId && !u.IsBanned &&
                    u.EmpleadoId == e.Id))
            .Select(e => new { e.Id })
            .SingleOrDefaultAsync(ct);

        if (empleado == null)
            return new(false, false, null);

        var zona = TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City");
        var fechaHoy = TimeZoneInfo.ConvertTimeFromUtc(
            DateTime.SpecifyKind(ahoraUtc, DateTimeKind.Utc), zona).Date;
        var fechaManana = fechaHoy.AddDays(1);

        var permiso = await _db.RC_AutorizacionesModalidades.AsNoTracking()
            .Where(x =>
                x.UserId == userId &&
                x.Estado == "Aprobada" &&
                x.Modalidad == "Remoto" &&
                x.FechaInicio < fechaManana &&
                x.FechaFin >= fechaHoy &&
                (!x.AusenciaId.HasValue ||
                 _db.Ausencias.Any(a =>
                    a.Id == x.AusenciaId.Value &&
                    a.TipoAusenciaId == 14 &&
                    a.Categoria == "SolicitudPermiso" &&
                    a.EstadoJefeDirecto == "Aprobado" &&
                    a.EstadoTH != "Rechazado" &&
                    a.FechaInicio.HasValue &&
                    a.FechaFin.HasValue &&
                    a.FechaInicio.Value < fechaManana &&
                    a.FechaFin.Value >= fechaHoy &&
                    a.EmpleadoId == empleado.Id)))
            .OrderByDescending(x => x.FechaInicio)
            .ThenByDescending(x => x.Id)
            .FirstOrDefaultAsync(ct);

        // La concesión permanente es independiente de la solicitud laboral HO.
        // Si ambos existen, se conserva el permiso HO como origen preferente.
        if (permiso != null)
            return new(true, false, permiso);

        var permanente = await _db.Set<RC_PermisoAccesoDigital>().AsNoTracking()
            .AnyAsync(x => x.UserId == userId && x.Activo, ct);
        return new(permanente, permanente, null);
    }
}
