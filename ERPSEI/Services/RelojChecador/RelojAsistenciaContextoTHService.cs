using ERPSEI.Data;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Services.RelojChecador;

public sealed class RelojAsistenciaContextoTHService
{
    private readonly ApplicationDbContext _db;

    public RelojAsistenciaContextoTHService(
        ApplicationDbContext db)
    {
        _db = db;
    }

    public sealed class AusenciaContexto
    {
        public int Id { get; init; }
        public string Categoria { get; init; } = "";
        public string Tipo { get; init; } = "";
        public string TipoCaptura { get; init; } = "";

        public DateTime? FechaInicio { get; init; }
        public DateTime? FechaFin { get; init; }

        public TimeSpan? HoraInicio { get; init; }
        public TimeSpan? HoraTermino { get; init; }

        public string EstadoJefeDirecto { get; init; } = "";
        public string EstadoTH { get; init; } = "";

        public bool AprobadaJefe { get; init; }
        public bool AprobadaTH { get; init; }
        public bool RequiereRevision { get; init; }

        public int? TipoAusenciaId { get; init; }

        public bool EsHomeOffice =>
            TipoAusenciaId == 14;

        public bool EsAusenciaDiaCompleto =>
            TipoAusenciaId is 4 or 7 or 9 or 10 or 12 or 13 or 16
            && string.Equals(
                TipoCaptura,
                "Dias",
                StringComparison.OrdinalIgnoreCase);

        public bool AprobadaDefinitivamente =>
            AprobadaJefe && AprobadaTH;
    }

    public sealed class AutorizacionContexto
    {
        public long Id { get; init; }
        public string Modalidad { get; init; } = "";
        public string Estado { get; init; } = "";
        public DateTime FechaInicio { get; init; }
        public DateTime FechaFin { get; init; }
        public int? AusenciaId { get; init; }
    }

    public sealed class Resultado
    {
        public int EmpleadoId { get; init; }
        public DateTime FechaLocal { get; init; }

        public bool EmpleadoEncontrado { get; set; }
        public bool HomeOfficeAutorizado { get; set; }
        public bool TieneSolicitudesAusencia { get; set; }
        public bool RequiereRevisionTH { get; set; }

        public string Mensaje { get; set; } = "";

        public List<AusenciaContexto> Ausencias { get; set; }
            = new();

        public List<AutorizacionContexto> Autorizaciones { get; set; }
            = new();

        public List<string> Observaciones { get; set; }
            = new();

        public bool EsDiaFestivo { get; set; }

        public bool VacacionesAutorizadas { get; set; }

        public bool AusenciaDiaCompletoAutorizada { get; set; }

        public bool TienePermisosPendientes { get; set; }

        public bool TieneCambioComida { get; set; }

        public bool DiaJustificado =>
            VacacionesAutorizadas ||
            AusenciaDiaCompletoAutorizada;
    }

    public async Task<Resultado> ObtenerAsync(
        int empleadoId,
        DateTime fechaLocal,
        CancellationToken ct = default)
    {
        if (empleadoId <= 0)
            throw new ArgumentOutOfRangeException(
                nameof(empleadoId));

        var fecha = fechaLocal.Date;

        var resultado = new Resultado
        {
            EmpleadoId = empleadoId,
            FechaLocal = fecha
        };

        var empleado = await _db.Empleados
            .AsNoTracking()
            .Where(e => e.Id == empleadoId)
            .Select(e => new
            {
                e.Id,
                e.UserId,
                e.Deshabilitado
            })
            .FirstOrDefaultAsync(ct);

        if (empleado == null)
        {
            resultado.Mensaje =
                "El empleado no existe en la INTRANET.";

            resultado.RequiereRevisionTH = true;
            return resultado;
        }

        resultado.EmpleadoEncontrado = true;

        // =================================================
        // CALENDARIO DE TALENTO HUMANO
        // =================================================

        var siguienteDia = fecha.AddDays(1);

        resultado.EsDiaFestivo = await _db.Database
            .SqlQuery<int>($"""
        SELECT CAST(CASE WHEN EXISTS
        (
            SELECT 1
            FROM dbo.DiasFestivos
            WHERE Fecha >= {fecha}
              AND Fecha < {siguienteDia}
        )
        THEN 1 ELSE 0 END AS int) AS [Value]
        """)
            .SingleAsync(ct) == 1;

        resultado.VacacionesAutorizadas = await _db.Database
            .SqlQuery<int>($"""
        SELECT CAST(CASE WHEN EXISTS
        (
            SELECT 1
            FROM dbo.SolicitudesVacaciones
            WHERE EmpleadoId = {empleadoId}
              AND FechaInicio < {siguienteDia}
              AND FechaFin >= {fecha}
              AND Estado = 1
              AND EstadoJefeDirecto = N'Aprobado'
              AND EstadoTH = N'Aprobado'
        )
        THEN 1 ELSE 0 END AS int) AS [Value]
        """)
            .SingleAsync(ct) == 1;

        var vacacionesPendientes = await _db.Database
            .SqlQuery<int>($"""
                SELECT CAST(CASE WHEN EXISTS
                (
                    SELECT 1 FROM dbo.SolicitudesVacaciones
                    WHERE EmpleadoId = {empleadoId}
                      AND FechaInicio < {siguienteDia}
                      AND FechaFin >= {fecha}
                      AND Estado = 0
                      AND EstadoJefeDirecto <> N'Rechazado'
                      AND EstadoTH <> N'Rechazado'
                ) THEN 1 ELSE 0 END AS int) AS [Value]
                """).SingleAsync(ct) == 1;

        if (vacacionesPendientes)
        {
            resultado.RequiereRevisionTH = true;
            resultado.Observaciones.Add("Vacaciones pendientes de autorización.");
        }

        if (resultado.EsDiaFestivo)
        {
            resultado.Observaciones.Add(
                "Día festivo registrado en el calendario de TH.");
        }

        if (resultado.VacacionesAutorizadas)
        {
            resultado.Observaciones.Add(
                "Vacaciones autorizadas por jefe directo y TH.");
        }

        if (empleado.Deshabilitado != 0)
        {
            resultado.Observaciones.Add(
                "El colaborador está deshabilitado. " +
                "Se requiere verificar la vigencia de su " +
                "relación laboral para la fecha consultada.");

            resultado.RequiereRevisionTH = true;
        }

        // =================================================
        // 1. SOLICITUDES DE AUSENCIA
        // =================================================

        var ausencias = await _db.Ausencias
            .AsNoTracking()
            .Where(a =>
                a.EmpleadoId == empleadoId &&
                a.FechaInicio.HasValue &&
                a.FechaFin.HasValue &&
                a.FechaInicio.Value < fecha.AddDays(1) &&
                a.FechaFin.Value >= fecha)
            .OrderBy(a => a.FechaInicio)
            .Select(a => new
            {
                a.Id,
                a.Categoria,
                a.TipoCaptura,
                a.TipoAusenciaId,
                NombreTipo = a.TipoAusencia == null
                    ? null
                    : a.TipoAusencia.Nombre,
                a.FechaInicio,
                a.FechaFin,
                a.HoraInicio,
                a.HoraTermino,
                a.EstadoJefeDirecto,
                a.EstadoTH
            })
            .ToListAsync(ct);

        foreach (var a in ausencias)
        {
            bool aprobadaJefe = string.Equals(
                a.EstadoJefeDirecto,
                "Aprobado",
                StringComparison.OrdinalIgnoreCase);

            bool aprobadaTH = string.Equals(
                a.EstadoTH,
                "Aprobado",
                StringComparison.OrdinalIgnoreCase);

            resultado.Ausencias.Add(
                new AusenciaContexto
                {
                    Id = a.Id,
                    Categoria = a.Categoria,
                    Tipo = a.NombreTipo ??
                        (a.TipoAusenciaId.HasValue
                            ? $"Tipo {a.TipoAusenciaId}"
                            : "Sin tipo"),
                    TipoCaptura = a.TipoCaptura,
                    FechaInicio = a.FechaInicio,
                    FechaFin = a.FechaFin,
                    HoraInicio = a.HoraInicio,
                    HoraTermino = a.HoraTermino,
                    TipoAusenciaId = a.TipoAusenciaId,
                    EstadoJefeDirecto = a.EstadoJefeDirecto,
                    EstadoTH = a.EstadoTH,
                    AprobadaJefe = aprobadaJefe,
                    AprobadaTH = aprobadaTH,

                    // El proceso definitivo depende de
                    // las reglas aprobadas por TH.
                    RequiereRevision =
                    !(a.TipoAusenciaId == 14 &&
                      aprobadaJefe &&
                      !string.Equals(
                          a.EstadoTH,
                          "Rechazado",
                          StringComparison.OrdinalIgnoreCase))
                });
        }

        resultado.TieneSolicitudesAusencia =
            resultado.Ausencias.Count > 0;

        resultado.AusenciaDiaCompletoAutorizada =
    resultado.Ausencias.Any(a =>
        a.EsAusenciaDiaCompleto &&
        a.AprobadaDefinitivamente);

        resultado.TienePermisosPendientes =
            vacacionesPendientes || resultado.Ausencias.Any(a =>
                !a.EsHomeOffice &&
                !a.AprobadaDefinitivamente &&
                !string.Equals(
                    a.EstadoJefeDirecto,
                    "Rechazado",
                    StringComparison.OrdinalIgnoreCase) &&
                !string.Equals(
                    a.EstadoTH,
                    "Rechazado",
                    StringComparison.OrdinalIgnoreCase));

        resultado.TieneCambioComida =
            resultado.Ausencias.Any(a =>
                a.TipoAusenciaId == 8 &&
                !string.Equals(
                    a.EstadoJefeDirecto,
                    "Rechazado",
                    StringComparison.OrdinalIgnoreCase) &&
                !string.Equals(
                    a.EstadoTH,
                    "Rechazado",
                    StringComparison.OrdinalIgnoreCase));

        if (resultado.AusenciaDiaCompletoAutorizada)
        {
            resultado.Observaciones.Add(
                "Permiso por día completo autorizado.");
        }

        // =================================================
        // 2. AUTORIZACIONES HOME OFFICE
        // =================================================

        if (!string.IsNullOrWhiteSpace(empleado.UserId))
        {
            var autorizaciones = await _db
                .RC_AutorizacionesModalidades
                .AsNoTracking()
                .Where(a =>
                    a.UserId == empleado.UserId &&
                    a.FechaInicio < fecha.AddDays(1) &&
                    a.FechaFin >= fecha)
                .OrderByDescending(a => a.FechaInicio)
                .Select(a => new AutorizacionContexto
                {
                    Id = a.Id,
                    Modalidad = a.Modalidad,
                    Estado = a.Estado,
                    FechaInicio = a.FechaInicio,
                    FechaFin = a.FechaFin,
                    AusenciaId = a.AusenciaId
                })
                .ToListAsync(ct);

            resultado.Autorizaciones = autorizaciones;

            resultado.HomeOfficeAutorizado =
                autorizaciones.Any(a =>
                    a.Modalidad == "Remoto" &&
                    a.Estado == "Aprobada");
        }

        // =================================================
        // 3. OBSERVACIONES PARA TH
        // =================================================

        if (resultado.HomeOfficeAutorizado)
        {
            resultado.Observaciones.Add(
                "Existe autorización Home Office vigente. " +
                "La modalidad remota no elimina por sí sola " +
                "los requisitos de registro de asistencia.");
        }

        if (resultado.Ausencias.Any(a =>
            !a.EsHomeOffice || !resultado.HomeOfficeAutorizado))
        {
            resultado.Observaciones.Add(
                "Existen permisos o incidencias que deben " +
                "considerarse al evaluar el horario.");

            resultado.RequiereRevisionTH = true;
        }

        if (resultado.Autorizaciones.Any(a =>
            a.Estado != "Aprobada"))
        {
            resultado.Observaciones.Add(
                "Existen autorizaciones de modalidad " +
                "no aprobadas o revocadas dentro del periodo.");
        }

        resultado.Mensaje =
            resultado.RequiereRevisionTH
                ? "Se encontraron condiciones que requieren revisión de TH."
                : resultado.HomeOfficeAutorizado
                    ? "Se encontró una autorización de modalidad remota."
                    : "No se encontraron excepciones de TH pendientes de interpretación.";

        return resultado;
    }
}
