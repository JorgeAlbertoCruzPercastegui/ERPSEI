using ERPSEI.Data;
using ERPSEI.Data.Entities.RelojChecador;
using Microsoft.EntityFrameworkCore;
using System.Data;
using System.Globalization;

namespace ERPSEI.Services.RelojChecador;

// Registros append-only en RC_Auditoria: no modifica las entidades
// ni la lógica de las checadas físicas.
public sealed class RelojActividadHOService(ApplicationDbContext db)
{
    public const string Politica = "HO_POLITICA_JORNADA";
    public const string Inicio = "HO_PAUSA_INICIO";
    public const string Fin = "HO_PAUSA_FIN";
    public const string Aviso = "HO_INACTIVIDAD_AVISO";
    public const string Confirmacion = "HO_INACTIVIDAD_CONFIRMACION";
    public const string SalidaAnticipada = "HO_SALIDA_ANTICIPADA";
    public sealed record Config(int Objetivo, int Inactividad, bool Detectar, bool ValidarObjetivo);
    public sealed record Estado(double SegundosEfectivos, double SegundosComida,
        double SegundosPausa, double SegundosTotales, bool Pausada, bool Comida,
        bool Pendiente, int Tolerancia, bool Detectar, bool ValidarObjetivo);

    public async Task<Config> ConfiguracionAsync(CancellationToken ct)
    {
        var valor = await db.RC_Auditoria.AsNoTracking()
            .Where(a => a.Accion == Politica)
            .OrderByDescending(a => a.Id).Select(a => a.CodigoDetalle).FirstOrDefaultAsync(ct);
        var p = valor?.Split('|');
        if (p?.Length == 4 && int.TryParse(p[0], out int objetivo) &&
            int.TryParse(p[1], out int inactividad) && objetivo is >= 1 and <= 1440 &&
            inactividad is >= 5 and <= 120)
            return new(objetivo, inactividad, p[2] == "1", p[3] == "1");
        return new(480, 20, true, true);
    }

    public void Agregar(string actor, string accion, string resultado, string? detalle,
        long? jornadaId, DateTime ahora)
    {
        db.RC_Auditoria.Add(new RC_Auditoria
        {
            ActorUserId = actor,
            AfectadoUserId = actor,
            Accion = accion,
            Resultado = resultado,
            CodigoDetalle = detalle,
            JornadaId = jornadaId,
            FechaUtc = ahora
        });
    }

    private static DateTime InicioDeclarado(RC_Auditoria a)
    {
        return long.TryParse(a.CodigoDetalle, NumberStyles.None,
            CultureInfo.InvariantCulture, out var ticks) &&
            ticks >= DateTime.MinValue.Ticks && ticks <= DateTime.MaxValue.Ticks
            ? new DateTime(ticks, DateTimeKind.Utc) : a.FechaUtc;
    }

    private Task<List<RC_Auditoria>> EventosAsync(long id, CancellationToken ct) =>
        db.RC_Auditoria.AsNoTracking().Where(a => a.JornadaId == id &&
            (a.Accion == Inicio || a.Accion == Fin || a.Accion == Aviso ||
             a.Accion == Confirmacion)).OrderBy(a => a.Id).ToListAsync(ct);

    public async Task<Estado> CalcularAsync(RC_Jornada j, DateTime ahora,
        IReadOnlyCollection<RC_Checada> marcas, CancellationToken ct)
    {
        if (j.Modalidad != "Remoto") throw new InvalidOperationException("Solo Home Office.");
        var config = await ConfiguracionAsync(ct);
        var eventos = await EventosAsync(j.Id, ct);
        var fin = j.FinUtc ?? ahora;
        if (fin < j.InicioUtc) fin = j.InicioUtc;
        var comidaInicio = marcas.FirstOrDefault(m => m.TipoMovimiento == "SalidaComer")?.FechaHoraUtc;
        var comidaFin = marcas.FirstOrDefault(m => m.TipoMovimiento == "RegresoComer")?.FechaHoraUtc;
        var intervalos = new List<(DateTime Inicio, DateTime Fin)>();
        double comida = 0;
        if (comidaInicio.HasValue)
        {
            var ci = comidaInicio.Value < j.InicioUtc ? j.InicioUtc : comidaInicio.Value;
            var cf = comidaFin ?? fin;
            if (cf > fin) cf = fin;
            if (cf > ci) { intervalos.Add((ci, cf)); comida = (cf - ci).TotalSeconds; }
        }
        DateTime? pausa = null;
        bool pendiente = false;
        foreach (var a in eventos)
        {
            if (a.Accion == Aviso) pendiente = true;
            if (a.Accion == Confirmacion) pendiente = false;
            if (a.Accion == Inicio && pausa == null) pausa = InicioDeclarado(a);
            if (a.Accion == Fin && pausa.HasValue)
            {
                intervalos.Add((pausa.Value, InicioDeclarado(a))); pausa = null;
            }
        }
        if (pausa.HasValue) intervalos.Add((pausa.Value, fin));
        // Unión de intervalos: jamás descontar comida y pausa dos veces.
        double descuento = 0;
        DateTime? cursor = null;
        foreach (var i in intervalos.OrderBy(i => i.Inicio))
        {
            var a = i.Inicio < j.InicioUtc ? j.InicioUtc : i.Inicio;
            var b = i.Fin > fin ? fin : i.Fin;
            if (cursor.HasValue && a < cursor.Value) a = cursor.Value;
            if (b <= a) continue;
            descuento += (b - a).TotalSeconds;
            cursor = b;
        }
        var total = Math.Max(0, (fin - j.InicioUtc).TotalSeconds);
        var efectiva = Math.Max(0, total - descuento);
        if (j.Estado == "Cerrada" && j.MinutosEfectivos.HasValue)
            efectiva = j.MinutosEfectivos.Value * 60d;
        return new(efectiva, comida, Math.Max(0, descuento - comida), total,
            j.Estado == "Abierta" && pausa.HasValue,
            j.Estado == "Abierta" && comidaInicio.HasValue && !comidaFin.HasValue,
            pendiente, config.Inactividad, config.Detectar, config.ValidarObjetivo);
    }

    public async Task<(bool Ok, string Mensaje)> ActuarAsync(string userId, long jornadaId,
        string accion, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        // El mismo aislamiento que el registro de checadas coordina cierres y pausas.
        var j = await db.RC_Jornadas.SingleOrDefaultAsync(x => x.Id == jornadaId &&
            x.UserId == userId && x.Modalidad == "Remoto" && x.Estado == "Abierta", ct);
        if (j == null) return (false, "No hay jornada abierta de Home Office.");
        var ahora = DateTime.UtcNow;
        var zona = TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City");
        if (TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(j.InicioUtc, DateTimeKind.Utc), zona).Date
            != TimeZoneInfo.ConvertTimeFromUtc(ahora, zona).Date)
            return (false, "Solicita regularización a TH de la jornada anterior.");
        var fechaLocal = TimeZoneInfo.ConvertTimeFromUtc(ahora, zona).Date;
        var siguienteDia = fechaLocal.AddDays(1);
        var autorizado = await db.RC_AutorizacionesModalidades.AsNoTracking().AnyAsync(x =>
            x.UserId == userId && x.Modalidad == "Remoto" && x.Estado == "Aprobada" &&
            x.FechaInicio < siguienteDia && x.FechaFin >= fechaLocal &&
            (!x.AusenciaId.HasValue || db.Ausencias.Any(a =>
                a.Id == x.AusenciaId.Value && a.TipoAusenciaId == 14 &&
                a.Categoria == "SolicitudPermiso" && a.EstadoJefeDirecto == "Aprobado" &&
                a.EstadoTH != "Rechazado" && a.FechaInicio.HasValue && a.FechaFin.HasValue &&
                a.FechaInicio.Value < siguienteDia && a.FechaFin.Value >= fechaLocal &&
                db.Empleados.Any(e => e.Id == a.EmpleadoId && e.UserId == userId && e.Deshabilitado == 0))), ct);
        if (!autorizado) return (false, "Sin autorización vigente de Home Office.");
        var marcas = await db.RC_Checadas.AsNoTracking().Where(x => x.JornadaId == j.Id &&
            x.EstadoValidacion == "Validada").ToListAsync(ct);
        var estado = await CalcularAsync(j, ahora, marcas, ct);
        var eventos = await EventosAsync(j.Id, ct);
        switch (accion)
        {
            case "pausar":
                if (estado.Comida || estado.Pausada) return (false, "Ya existe un descanso activo.");
                Agregar(userId, Inicio, "PERSONAL", ahora.Ticks.ToString(CultureInfo.InvariantCulture), j.Id, ahora);
                if (estado.Pendiente) Agregar(userId, Confirmacion, "PAUSA_DESDE_AHORA", null, j.Id, ahora);
                break;
            case "reanudar":
                if (!estado.Pausada) return (false, "No existe una pausa personal activa.");
                Agregar(userId, Fin, "REANUDADA", null, j.Id, ahora);
                break;
            case "avisar":
                if (!estado.Detectar || estado.Pausada || estado.Comida || estado.Pendiente)
                    return (true, "Sin cambio.");
                var desde = ahora.AddMinutes(-estado.Tolerancia);
                if (desde < j.InicioUtc) desde = j.InicioUtc;
                var ultimaMarca = marcas.OrderByDescending(m => m.FechaHoraUtc).FirstOrDefault();
                if (ultimaMarca != null && desde < ultimaMarca.FechaHoraUtc) desde = ultimaMarca.FechaHoraUtc;
                var ultimoEvento = eventos.LastOrDefault();
                if (ultimoEvento != null && desde < ultimoEvento.FechaUtc) desde = ultimoEvento.FechaUtc;
                Agregar(userId, Aviso, "PENDIENTE", desde.Ticks.ToString(CultureInfo.InvariantCulture), j.Id, ahora);
                break;
            case "trabajo":
                if (!estado.Pendiente) return (true, "Sin aviso pendiente.");
                Agregar(userId, Confirmacion, "TRABAJO_DECLARADO", null, j.Id, ahora);
                break;
            case "confirmarPausa":
                if (!estado.Pendiente || estado.Comida || estado.Pausada)
                    return (false, "No hay un aviso pendiente aplicable.");
                var aviso = eventos.Last(a => a.Accion == Aviso);
                // Solo descontar el tramo observado hasta el aviso, no el
                // periodo posterior sin observación (p.ej. sesión cerrada).
                var inicioPausa = InicioDeclarado(aviso);
                Agregar(userId, Inicio, "INACTIVIDAD_CONFIRMADA",
                    inicioPausa.Ticks.ToString(CultureInfo.InvariantCulture), j.Id, ahora);
                // Si el usuario confirma que sigue en pausa lo declara con otro botón.
                // El fin efectivo del tramo confirmado es la hora del aviso.
                // Guardar la hora efectiva en el detalle; FechaUtc registra la decisión real.
                Agregar(userId, Fin, "TRAMO_CONFIRMADO", aviso.FechaUtc.Ticks.ToString(CultureInfo.InvariantCulture), j.Id, ahora);
                Agregar(userId, Confirmacion, "PAUSA_CONFIRMADA", null, j.Id, ahora);
                break;
            default: return (false, "Acción no reconocida.");
        }
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return (true, "Actividad registrada.");
    }
}
