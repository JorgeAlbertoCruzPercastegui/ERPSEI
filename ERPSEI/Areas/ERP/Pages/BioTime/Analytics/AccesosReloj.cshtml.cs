using ERPSEI.Data;
using ERPSEI.Data.Entities.RelojChecador;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using System.Data;
using System.Security.Claims;

namespace ERPSEI.Areas.ERP.Pages.BioTime.Analytics;

[Authorize(Roles = "Administrador,Administrador TH")]
public sealed class AccesosRelojModel(ApplicationDbContext db) : PageModel
{
    private const int TamanoPagina = 40;
    [TempData] public string? Mensaje { get; set; }
    [TempData] public bool Correcto { get; set; }
    public string Buscar { get; private set; } = "";
    public int Pagina { get; private set; } = 1;
    public int TotalPaginas { get; private set; } = 1;
    public int Total { get; private set; }
    public List<Fila> Filas { get; private set; } = new();
    public sealed record Fila(int EmpleadoId, string UserId, string Nombre, string? Correo,
        string Puesto, bool Elegible, bool Activo);

    private string? Actor => User.FindFirstValue(ClaimTypes.NameIdentifier);

    // Verificar membresía actual en BD también al recibir el POST.
    private Task<bool> EsAdministradorAsync(string actor, CancellationToken ct) =>
        (from u in db.Users
         join ur in db.UserRoles on u.Id equals ur.UserId
         join r in db.Roles on ur.RoleId equals r.Id
         where u.Id == actor && !u.IsBanned &&
             (r.NormalizedName == "ADMINISTRADOR" || r.NormalizedName == "ADMINISTRADOR TH")
         select u.Id).AnyAsync(ct);

    private static string NormalizarBusqueda(string? buscar)
    {
        var b = buscar?.Trim() ?? "";
        return b.Length <= 150 ? b : b[..150];
    }

    public async Task<IActionResult> OnGetAsync(string? buscar, int pagina = 1, CancellationToken ct = default)
    {
        var actor = Actor;
        if (string.IsNullOrWhiteSpace(actor)) return Unauthorized();
        if (!await EsAdministradorAsync(actor, ct)) return Forbid();

        Buscar = NormalizarBusqueda(buscar);
        var permisos = db.Set<RC_PermisoAccesoDigital>().AsNoTracking();
        var consulta =
            from e in db.Empleados.AsNoTracking()
            join u in db.Users.AsNoTracking() on e.UserId equals u.Id
            where u.EmpleadoId == e.Id &&
                ((e.Deshabilitado == 0 && !u.IsBanned) ||
                 permisos.Any(p => p.UserId == u.Id && p.Activo))
            select new
            {
                EmpleadoId = e.Id,
                UserId = u.Id,
                Nombre = e.NombreCompleto,
                Correo = u.Email,
                Puesto = e.Puesto != null ? e.Puesto.Nombre : "Sin puesto",
                Elegible = e.Deshabilitado == 0 && !u.IsBanned,
                Activo = permisos.Any(p => p.UserId == u.Id && p.Activo)
            };

        if (Buscar.Length > 0)
            consulta = consulta.Where(x => x.Nombre.Contains(Buscar) ||
                (x.Correo != null && x.Correo.Contains(Buscar)) || x.Puesto.Contains(Buscar));

        Total = await consulta.CountAsync(ct);
        TotalPaginas = Math.Max(1, (int)Math.Ceiling(Total / (double)TamanoPagina));
        Pagina = Math.Clamp(pagina, 1, TotalPaginas);
        Filas = await consulta.OrderByDescending(x => x.Activo).ThenBy(x => x.Nombre)
            .ThenBy(x => x.EmpleadoId).Skip((Pagina - 1) * TamanoPagina).Take(TamanoPagina)
            .Select(x => new Fila(x.EmpleadoId, x.UserId, x.Nombre, x.Correo, x.Puesto, x.Elegible, x.Activo))
            .ToListAsync(ct);
        return Page();
    }

    public async Task<IActionResult> OnPostCambiarAsync(
        string userId, string decision, string? buscar, int pagina = 1, CancellationToken ct = default)
    {
        var actor = Actor;
        if (string.IsNullOrWhiteSpace(actor)) return Unauthorized();
        if (!ModelState.IsValid || string.IsNullOrWhiteSpace(userId) || userId.Length > 450 ||
            (decision != "activar" && decision != "desactivar")) return BadRequest();

        var activar = decision == "activar";
        var destino = new { buscar = NormalizarBusqueda(buscar), pagina = Math.Max(1, pagina) };

        try
        {
            await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
            if (!await EsAdministradorAsync(actor, ct)) return Forbid();

            var permisos = db.Set<RC_PermisoAccesoDigital>();
            var permiso = await permisos.SingleOrDefaultAsync(p => p.UserId == userId, ct);
            var elegible = await db.Users.AnyAsync(u => u.Id == userId && !u.IsBanned &&
                u.EmpleadoId != null && db.Empleados.Any(e => e.Id == u.EmpleadoId &&
                    e.UserId == userId && e.Deshabilitado == 0), ct);

            if (activar && !elegible)
            {
                Mensaje = "No se puede habilitar: la cuenta no está activa y vinculada a un colaborador activo.";
                Correcto = false;
                return RedirectToPage(destino);
            }
            if ((permiso?.Activo ?? false) == activar)
            {
                Mensaje = activar ? "El acceso ya estaba habilitado." : "El acceso ya estaba deshabilitado.";
                Correcto = true;
                return RedirectToPage(destino);
            }

            // Evitar dejar una jornada digital abierta sin posibilidad de checar salida.
            // El administrador puede regularizar primero la jornada por el flujo de TH.
            if (!activar && elegible && await db.RC_Jornadas.AnyAsync(j =>
                j.UserId == userId && j.Estado == "Abierta" && j.Modalidad == "Remoto", ct))
            {
                Mensaje = "El colaborador tiene una jornada digital abierta. Ciérrala o regularízala antes de revocar el acceso permanente.";
                Correcto = false;
                return RedirectToPage(destino);
            }

            var ahora = DateTime.UtcNow;
            var anterior = permiso?.Activo ?? false;
            if (permiso == null)
            {
                permiso = new RC_PermisoAccesoDigital
                {
                    UserId = userId,
                    Activo = true,
                    CreadoUtc = ahora,
                    CreadoPorUserId = actor
                };
                permisos.Add(permiso);
            }
            else
            {
                permiso.Activo = activar;
                permiso.ActualizadoUtc = ahora;
                permiso.ActualizadoPorUserId = actor;
            }

            db.RC_Auditoria.Add(new RC_Auditoria
            {
                ActorUserId = actor,
                AfectadoUserId = userId,
                Accion = "HO_ACCESO_PERMANENTE",
                Resultado = activar ? "HABILITADO" : "DESHABILITADO",
                CodigoDetalle = $"ANTES:{(anterior ? 1 : 0)};DESPUES:{(activar ? 1 : 0)}",
                FechaUtc = ahora
            });
            await db.SaveChangesAsync(ct);
            await tx.CommitAsync(ct);
            Mensaje = activar ? "Acceso permanente habilitado." :
                "Acceso permanente deshabilitado. Las autorizaciones HO vigentes no se modificaron.";
            Correcto = true;
        }
        catch (DbUpdateException)
        {
            Mensaje = "No se pudo guardar el cambio. Actualiza la página y vuelve a intentar.";
            Correcto = false;
        }
        return RedirectToPage(destino);
    }
}
