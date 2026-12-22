using ERPSEI.Data;
using ERPSEI.Data.Entities.RelojChecador;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace ERPSEI.Services.RelojChecador;

public sealed class RelojCierreAutomaticoService(ApplicationDbContext db)
{
    public const string Motivo = "CIERRE_AUTO_SIN_SALIDA";
    public const string Inconsistente = "CIERRE_AUTO_INCONSISTENTE";
    private static readonly TimeZoneInfo Zona = TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City");

    public static DateTime InicioDiaUtc(DateTime ahoraUtc) =>
        TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(
            TimeZoneInfo.ConvertTimeFromUtc(ahoraUtc, Zona).Date, DateTimeKind.Unspecified), Zona);

    public async Task<int> CerrarLoteAsync(CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        var n = await CerrarEnTransaccionAsync(DateTime.UtcNow, null, ct);
        await tx.CommitAsync(ct);
        return n;
    }

    // RegistrarAsync comparte esta operación con su transacción serializable.
    public async Task<int> CerrarEnTransaccionAsync(DateTime ahoraUtc, string? userId, CancellationToken ct)
    {
        if (db.Database.CurrentTransaction == null)
            throw new InvalidOperationException("El cierre exige una transacción.");
        var limite = InicioDiaUtc(ahoraUtc);
        var jornadas = await db.RC_Jornadas.Where(j => j.Estado == "Abierta" &&
            j.Modalidad == "Remoto" && j.InicioUtc < limite &&
            (userId == null || j.UserId == userId))
            .OrderBy(j => j.Id).Take(100).ToListAsync(ct);

        foreach (var j in jornadas)
        {
            // No se crea ninguna checada. Si existe una salida contradictoria,
            // se preservan los valores previos y se marca otra incidencia.
            var tieneSalida = await db.RC_Checadas.AnyAsync(c => c.JornadaId == j.Id &&
                c.TipoMovimiento == "Salida" && c.EstadoValidacion == "Validada", ct);
            var inconsistente = tieneSalida || j.FinUtc.HasValue;
            var codigo = inconsistente ? Inconsistente : Motivo;
            j.Estado = "EnRevision";
            j.RequiereRevision = true;
            if (!inconsistente) { j.FinUtc = null; j.MinutosEfectivos = null; }
            // Conservar motivos anteriores. La auditoría siempre conserva el código íntegro.
            var anterior = j.MotivoRevision ?? "";
            if (!anterior.Split(';').Contains(codigo))
            {
                var nuevo = string.IsNullOrWhiteSpace(anterior) ? codigo : anterior + ";" + codigo;
                if (nuevo.Length <= 500) j.MotivoRevision = nuevo;
            }
            j.ActualizadoUtc = ahoraUtc;
            db.RC_Auditoria.Add(new RC_Auditoria
            {
                ActorUserId = null,
                AfectadoUserId = j.UserId,
                JornadaId = j.Id,
                Accion = "HO_CIERRE_AUTOMATICO",
                Resultado = "EN_REVISION",
                CodigoDetalle = codigo,
                FechaUtc = ahoraUtc
            });
            var pendientes = await db.Set<RC_SolicitudSalidaAnticipada>().Where(s =>
                s.JornadaId == j.Id && (s.Estado == "Pendiente" || s.Estado == "Aprobada")).ToListAsync(ct);
            foreach (var s in pendientes)
            {
                var anteriorSolicitud = s.Estado;
                s.Estado = "Cancelada";
                // No sobrescribir los datos originales de aprobación.
                db.RC_Auditoria.Add(new RC_Auditoria
                {
                    ActorUserId = null,
                    AfectadoUserId = j.UserId,
                    JornadaId = j.Id,
                    Accion = "HO_SALIDA_AUTO_CANCELAR",
                    Resultado = "CANCELADA",
                    CodigoDetalle = $"SOLICITUD:{s.Id};ANTES:{anteriorSolicitud};{codigo}",
                    FechaUtc = ahoraUtc
                });
            }
        }
        if (jornadas.Count > 0) await db.SaveChangesAsync(ct);
        return jornadas.Count;
    }
}
