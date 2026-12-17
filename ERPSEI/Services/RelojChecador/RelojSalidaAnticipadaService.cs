using ERPSEI.Data;
using ERPSEI.Data.Entities.Intranet;
using ERPSEI.Data.Entities.RelojChecador;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace ERPSEI.Services.RelojChecador;

public sealed class RelojSalidaAnticipadaService(ApplicationDbContext db)
{
    public const string Ruta = "/ERP/RelojChecador/SalidasAnticipadas";
    private DbSet<RC_SolicitudSalidaAnticipada> Solicitudes => db.Set<RC_SolicitudSalidaAnticipada>();
    private static TimeZoneInfo Zona => TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City");
    public static DateTime HoraLocal(DateTime utc) => TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(utc, DateTimeKind.Utc), Zona);
    private static bool MismoDia(DateTime a, DateTime b) => HoraLocal(a).Date == HoraLocal(b).Date;

    public sealed record Alcance(bool Valido, bool Admin, int? EmpleadoId);
    public sealed record Fila(long Id, long JornadaId, string UserId, string Colaborador, string Estado,
        string Motivo, DateTime CreadoUtc, DateTime HoraPrevistaUtc, int MinutosEfectivosSolicitud,
        DateTime? SalidaRealUtc, int? MinutosEfectivosSalida, string? ComentarioResolucion, bool PuedeResolver);

    // Roles actuales en BD: no se confía en datos ni permisos enviados por el cliente.
    private IQueryable<string> Administradores() =>
        from ur in db.UserRoles
        join r in db.Roles on ur.RoleId equals r.Id
        join u in db.Users on ur.UserId equals u.Id
        where (r.NormalizedName == "ADMINISTRADOR" || r.NormalizedName == "ADMINISTRADOR TH") && !u.IsBanned
        select u.Id;

    public async Task<Alcance> AlcanceAsync(string userId, CancellationToken ct)
    {
        var u = await db.Users.AsNoTracking().Where(x => x.Id == userId && !x.IsBanned)
            .Select(x => new { x.Id, x.EmpleadoId }).SingleOrDefaultAsync(ct);
        if (u == null) return new(false, false, null);
        var admin = await Administradores().AnyAsync(x => x == userId, ct);
        int? emp = null;
        if (u.EmpleadoId.HasValue && await db.Empleados.AnyAsync(e =>
            e.Id == u.EmpleadoId && e.UserId == userId && e.Deshabilitado == 0, ct)) emp = u.EmpleadoId;
        return new(admin || emp.HasValue, admin, emp);
    }

    private IQueryable<RC_SolicitudSalidaAnticipada> Visibles(string actor, Alcance a)
    {
        if (a.Admin) return Solicitudes;
        return Solicitudes.Where(s => s.UserId == actor || (a.EmpleadoId.HasValue &&
            db.RC_Jornadas.Any(j => j.Id == s.JornadaId &&
                db.Empleados.Any(e => e.Id == j.EmpleadoId && e.JefeId == a.EmpleadoId))));
    }

    public async Task<List<Fila>> ListarAsync(string actor, CancellationToken ct)
    {
        var a = await AlcanceAsync(actor, ct);
        if (!a.Valido) return new();
        var ahora = DateTime.UtcNow;
        var inicioLocal = HoraLocal(ahora).Date;
        var inicioUtc = TimeZoneInfo.ConvertTimeToUtc(inicioLocal, Zona);
        var finUtc = TimeZoneInfo.ConvertTimeToUtc(inicioLocal.AddDays(1), Zona);
        return await Visibles(actor, a).AsNoTracking()
            .OrderByDescending(s => s.Estado == "Pendiente" || s.Estado == "EmergenciaPendiente")
            .ThenByDescending(s => s.Id).Take(200)
            .Select(s => new Fila(s.Id, s.JornadaId, s.UserId,
                db.Empleados.Where(e => e.UserId == s.UserId).Select(e => e.NombreCompleto).FirstOrDefault() ?? s.UserId,
                s.Estado, s.Motivo, s.CreadoUtc, s.HoraPrevistaUtc, s.MinutosEfectivosSolicitud,
                s.SalidaRealUtc, s.MinutosEfectivosSalida, s.ComentarioResolucion,
                s.UserId != actor && (s.Estado == "EmergenciaPendiente" ||
                    (s.Estado == "Pendiente" && db.RC_Jornadas.Any(j => j.Id == s.JornadaId &&
                        j.Estado == "Abierta" && j.Modalidad == "Remoto" && j.InicioUtc >= inicioUtc && j.InicioUtc < finUtc)))))
            .ToListAsync(ct);
    }

    public Task<RC_SolicitudSalidaAnticipada?> ActivaAsync(long jornadaId, string userId, CancellationToken ct) =>
        Solicitudes.Where(x => x.JornadaId == jornadaId && x.UserId == userId &&
            (x.Estado == "Pendiente" || x.Estado == "Aprobada")).SingleOrDefaultAsync(ct);

    private async Task<List<string>> DestinatariosAsync(RC_Jornada j, CancellationToken ct)
    {
        var admins = await Administradores().Distinct().ToListAsync(ct);
        var jefe = await (from e in db.Empleados
                          join superior in db.Empleados on e.JefeId equals (int?)superior.Id
                          join u in db.Users on superior.UserId equals u.Id
                          where e.Id == j.EmpleadoId && superior.Deshabilitado == 0 &&
                              !u.IsBanned && u.EmpleadoId == superior.Id
                          select u.Id).FirstOrDefaultAsync(ct);
        if (jefe != null) admins.Add(jefe);
        return admins.Where(x => x != j.UserId).Distinct().ToList();
    }

    private void Notificar(string actor, IEnumerable<string> ids, string titulo, string descripcion, string url)
    {
        var destinatarios = ids.Distinct().ToList();
        if (destinatarios.Count == 0) return;
        var ahora = HoraLocal(DateTime.UtcNow);
        db.NotificacionesIntranet.Add(new NotificacionIntranet
        {
            Titulo = titulo,
            Descripcion = descripcion,
            Tipo = "RelojChecador",
            Modulo = "Reloj Checador",
            Url = url,
            Icono = "bi bi-clock-history",
            Activa = true,
            FechaPublicacion = ahora,
            UserIdCreador = actor,
            UsuariosNotificados = destinatarios.Select(id => new NotificacionIntranetUsuario
            { UserId = id, Leida = false, FechaCreacion = ahora }).ToList()
        });
    }

    private void Auditar(string actor, RC_SolicitudSalidaAnticipada s, string accion, string estado, DateTime ahora)
    {
        db.RC_Auditoria.Add(new RC_Auditoria
        {
            ActorUserId = actor,
            AfectadoUserId = s.UserId,
            JornadaId = s.JornadaId,
            Accion = accion,
            Resultado = estado,
            CodigoDetalle = "SOLICITUD:" + s.Id,
            FechaUtc = ahora
        });
    }

    public async Task<(bool Ok, string Mensaje)> SolicitarAsync(string actor, DateTime previstaLocal, string? motivo, CancellationToken ct)
    {
        motivo = motivo?.Trim();
        if (string.IsNullOrWhiteSpace(motivo) || motivo.Length > 180) return (false, "Indica un motivo de 1 a 180 caracteres.");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        if (!await new RelojAccesoService(db).TieneAccesoAsync(actor, ct)) return (false, "No tienes autorización vigente de Home Office.");
        var ahora = DateTime.UtcNow;
        if (previstaLocal.Date != HoraLocal(ahora).Date) return (false, "La hora solicitada debe pertenecer al día de hoy (hora de México).");
        var prevista = TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(previstaLocal, DateTimeKind.Unspecified), Zona);
        if (prevista < ahora || !MismoDia(prevista, ahora)) return (false, "Elige una hora futura de hoy (hora de México).");
        var j = await db.RC_Jornadas.SingleOrDefaultAsync(x => x.UserId == actor && x.Estado == "Abierta" && x.Modalidad == "Remoto", ct);
        if (j == null || !MismoDia(j.InicioUtc, ahora)) return (false, "No hay una jornada HO abierta de hoy.");
        if (await ActivaAsync(j.Id, actor, ct) != null) return (false, "Ya existe una solicitud pendiente o aprobada de esta jornada.");
        var marcas = await db.RC_Checadas.AsNoTracking().Where(x => x.JornadaId == j.Id && x.EstadoValidacion == "Validada").ToListAsync(ct);
        var estado = await new RelojActividadHOService(db).CalcularAsync(j, ahora, marcas, ct);
        if (estado.SegundosEfectivos >= j.MinutosObjetivo * 60d) return (false, "Ya alcanzaste el objetivo; registra la salida ordinaria.");
        var ids = await DestinatariosAsync(j, ct);
        var s = new RC_SolicitudSalidaAnticipada
        {
            JornadaId = j.Id,
            UserId = actor,
            Estado = "Pendiente",
            Motivo = motivo,
            CreadoUtc = ahora,
            HoraPrevistaUtc = prevista,
            MinutosEfectivosSolicitud = (int)Math.Floor(estado.SegundosEfectivos / 60d)
        };
        Solicitudes.Add(s);
        await db.SaveChangesAsync(ct);
        Auditar(actor, s, "HO_SALIDA_SOLICITAR", s.Estado, ahora);
        Notificar(actor, ids, "Solicitud de salida anticipada HO", "Hay una solicitud de Home Office pendiente de resolución.", Ruta);
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return (true, ids.Count > 0 ? "Solicitud registrada y notificación enviada." : "Solicitud registrada. No se encontraron destinatarios activos; contacta a TH.");
    }

    public async Task<(bool Ok, string Mensaje)> ResolverAsync(string actor, long id, bool aprobar, string? comentario, CancellationToken ct)
    {
        comentario = comentario?.Trim();
        if (comentario?.Length > 500 || (!aprobar && string.IsNullOrWhiteSpace(comentario))) return (false, "Indica un comentario de hasta 500 caracteres (obligatorio al rechazar).");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        var a = await AlcanceAsync(actor, ct);
        if (!a.Valido) return (false, "Acceso denegado.");
        var s = await Visibles(actor, a).SingleOrDefaultAsync(x => x.Id == id && x.UserId != actor, ct);
        if (s == null) return (false, "Solicitud no disponible para resolución.");
        var j = await db.RC_Jornadas.SingleOrDefaultAsync(x => x.Id == s.JornadaId && x.UserId == s.UserId && x.Modalidad == "Remoto", ct);
        var ahora = DateTime.UtcNow;
        if (j == null) return (false, "No se encontró la jornada.");
        if (s.Estado == "Pendiente")
        {
            if (j.Estado != "Abierta" || !MismoDia(j.InicioUtc, ahora)) return (false, "La jornada ya no está disponible para autorización.");
            s.Estado = aprobar ? "Aprobada" : "Rechazada";
        }
        else if (s.Estado == "EmergenciaPendiente")
        {
            if (!s.SalidaRealUtc.HasValue || j.Estado != "Cerrada") return (false, "No existe una salida de emergencia cerrada.");
            s.Estado = aprobar ? "EmergenciaJustificada" : "EmergenciaNoJustificada";
            // Conservar RequiereRevision y MotivoRevision: una resolución no borra otras incidencias.
        }
        else return (false, "La solicitud ya fue resuelta.");
        s.ResueltoPorUserId = actor;
        s.ResueltoUtc = ahora;
        s.ComentarioResolucion = comentario;
        Auditar(actor, s, "HO_SALIDA_RESOLVER", s.Estado, ahora);
        Notificar(actor, new[] { s.UserId }, "Resolución de salida anticipada HO",
            "Tu solicitud tiene una resolución. Consulta su detalle en INTRANET.", Ruta);
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return (true, "Resolución registrada.");
    }

    // Llamar SOLO dentro de la transacción de registro de checada existente.
    // Cerrar una jornada invalida toda autorización pendiente, sin reutilizarla otro día.
    public async Task RegistrarCierreAsync(RC_Jornada j, RC_SolicitudSalidaAnticipada? activa,
        string? tipoAnticipada, string? motivoEmergencia, int minutos, DateTime ahora, CancellationToken ct)
    {
        if (j.Modalidad != "Remoto") throw new InvalidOperationException("Solo Home Office.");
        if (activa != null)
        {
            activa.Estado = tipoAnticipada == "Autorizada" ? "Ejecutada" : "Cancelada";
            if (tipoAnticipada == "Autorizada")
            {
                activa.SalidaRealUtc = ahora;
                activa.MinutosEfectivosSalida = minutos;
            }
            Auditar(j.UserId, activa, "HO_SALIDA_CIERRE", activa.Estado, ahora);
            if (tipoAnticipada != "Autorizada")
                Notificar(j.UserId, await DestinatariosAsync(j, ct), "Solicitud HO cerrada", "La jornada concluyó; la solicitud ya no puede resolverse.", Ruta);
        }
        if (tipoAnticipada == "Emergencia")
        {
            var s = new RC_SolicitudSalidaAnticipada
            {
                JornadaId = j.Id,
                UserId = j.UserId,
                Estado = "EmergenciaPendiente",
                Motivo = motivoEmergencia!,
                CreadoUtc = ahora,
                HoraPrevistaUtc = ahora,
                SalidaRealUtc = ahora,
                MinutosEfectivosSolicitud = minutos,
                MinutosEfectivosSalida = minutos
            };
            Solicitudes.Add(s);
            // Guardar para asignar Id antes de la auditoría; la transacción exterior conserva atomicidad.
            await db.SaveChangesAsync(ct);
            Auditar(j.UserId, s, "HO_SALIDA_EMERGENCIA", s.Estado, ahora);
            Notificar(j.UserId, await DestinatariosAsync(j, ct), "Salida de emergencia HO por revisar", "Se registró una salida real sin autorización previa.", Ruta);
        }
    }
}
