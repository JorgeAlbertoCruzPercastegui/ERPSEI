using ERPSEI.Services.RelojChecador;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient;
using System.Data;

namespace ERPSEI.Areas.ERP.Pages.BioTime.Analytics;

public sealed partial class IndexModel
{
    // Proyección de lectura EF Core 8. No requiere DbSet ni migración.
    public sealed class ChecadaUnificadaFila
    {
        public long Id { get; set; }
        public string Fuente { get; set; } = "";
        public string Codigo { get; set; } = "";
        public string ClavePersona { get; set; } = "";
        public int? EmpleadoId { get; set; }
        public string Nombre { get; set; } = "";
        public string Departamento { get; set; } = "";
        public DateTime FechaHora { get; set; }
        public string Estado { get; set; } = "";
        public string Dispositivo { get; set; } = "";
        public string Validacion { get; set; } = "";
        public string Oficina { get; set; } = "";
    }

    private bool PuedeConsultarChecadasUnificadas() =>
        User.Identity?.IsAuthenticated == true &&
        (User.IsInRole("Master") || User.IsInRole("Administrador") || User.IsInRole("Administrador TH"));

    // La fuente digital ya está en UTC. La biométrica se almacena en hora local.
    // Una vinculación ambigua no se considera válida para unificar identidades.
    // Todos los registros originales se conservan, incluso si no hay vinculación.
    private IQueryable<ChecadaUnificadaFila> ConsultaChecadasUnificadas(
        DateTime desde, DateTime hasta, string? empleado, string? departamento, string? origen)
    {
        var zona = TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City");
        var inicioUtc = TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(desde.Date, DateTimeKind.Unspecified), zona);
        var finLocal = hasta.Date.AddDays(1);
        var finUtc = TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(finLocal, DateTimeKind.Unspecified), zona);

        // Se obtiene el nombre físico de las entidades mapeadas para no depender
        // de convenciones de nomenclatura en las tablas digitales.
        string Tabla(Type tipo)
        {
            var entidad = _db.Model.FindEntityType(tipo) ?? throw new InvalidOperationException("Entidad no mapeada: " + tipo.Name);
            string Q(string s) => "[" + s.Replace("]", "]]") + "]";
            return Q(entidad.GetSchema() ?? _db.Model.GetDefaultSchema() ?? "dbo") + "." + Q(entidad.GetTableName() ?? throw new InvalidOperationException("Tabla no configurada"));
        }
        var checadas = Tabla(typeof(ERPSEI.Data.Entities.RelojChecador.RC_Checada));
        var jornadas = Tabla(typeof(ERPSEI.Data.Entities.RelojChecador.RC_Jornada));
        var empleados = Tabla(typeof(ERPSEI.Data.Entities.Empleados.Empleado));
        var areas = Tabla(typeof(ERPSEI.Data.Entities.Empleados.Area));
        var bioChecadas = Tabla(typeof(ERPSEI.Data.Entities.BioTime.BioTimeChecada));
        var bioEmpleados = Tabla(typeof(ERPSEI.Data.Entities.BioTime.BioTimeEmpleado));

        // Identificadores de tabla proceden exclusivamente del modelo EF, nunca del usuario.
        // Los valores de filtro son parámetros SQL o expresiones LINQ parametrizadas.
        var sql = $"""
            SELECT c.Id,
                CAST(N'BIOTIME' AS nvarchar(16)) AS Fuente,
                CAST(c.EmpCode AS nvarchar(450)) AS Codigo,
                CAST(CASE WHEN vinc.EmpleadoId IS NOT NULL AND e.Id IS NOT NULL
                    THEN CONCAT(N'RC:', vinc.EmpleadoId) ELSE CONCAT(N'BT:', c.EmpCode) END AS nvarchar(500)) AS ClavePersona,
                CAST(e.Id AS int) AS EmpleadoId,
                CAST(CASE WHEN e.Id IS NOT NULL THEN COALESCE(NULLIF(LTRIM(RTRIM(CONCAT(e.Nombre,N' ',e.ApellidoPaterno,N' ',e.ApellidoMaterno))),N''),CONCAT(N'Empleado ',e.Id))
                    ELSE COALESCE(NULLIF(LTRIM(RTRIM(CONCAT(b.Nombre,N' ',b.Apellidos))),N''),c.EmpCode) END AS nvarchar(500)) AS Nombre,
                CAST(COALESCE(a.Nombre,b.Departamento,N'') AS nvarchar(500)) AS Departamento,
                CAST(c.FechaHora AS datetime2) AS FechaHora,
                CAST(COALESCE(c.PunchState,N'') AS nvarchar(100)) AS Estado,
                CAST(COALESCE(c.TerminalSn,N'') AS nvarchar(250)) AS Dispositivo,

            CAST(COALESCE(
                NULLIF(o.Nombre,N''),
                NULLIF(c.TerminalAlias,N''),
                N'Oficina no identificada'
            ) AS nvarchar(500)) AS Oficina,
                CAST(CASE WHEN vinc.EmpleadoId IS NOT NULL AND e.Id IS NOT NULL THEN N'Identidad vinculada' ELSE N'Identidad sin vinculación válida' END AS nvarchar(100)) AS Validacion
            FROM {bioChecadas} c
            OUTER APPLY (SELECT TOP(1) b.Nombre,b.Apellidos,b.Departamento FROM {bioEmpleados} b WHERE b.EmpCode=c.EmpCode ORDER BY b.Nombre,b.Apellidos,b.Departamento) b
            OUTER APPLY (
                SELECT CASE WHEN COUNT(DISTINCT v.EmpleadoId)=1 THEN MIN(v.EmpleadoId) END AS EmpleadoId
                FROM dbo.RC_EmpleadosBioTime v
                WHERE v.EmpCode=c.EmpCode AND v.Estado=N'Validada'
                  AND v.FechaInicio<=CONVERT(date,c.FechaHora)
                  AND (v.FechaFin IS NULL OR v.FechaFin>=CONVERT(date,c.FechaHora))
            ) vinc
            LEFT JOIN {empleados} e ON e.Id=vinc.EmpleadoId
            LEFT JOIN {areas} a ON a.Id=e.AreaId
            LEFT JOIN dbo.Oficinas o ON o.Id=c.OficinaId
            WHERE c.FechaHora>=@Desde AND c.FechaHora<@FinLocal
            UNION ALL
            SELECT c.Id,
                CAST(N'INTRANET' AS nvarchar(16)),
                CAST(CONCAT(N'RC:',j.EmpleadoId) AS nvarchar(450)),
                CAST(CONCAT(N'RC:',j.EmpleadoId) AS nvarchar(500)),
                CAST(j.EmpleadoId AS int),
                CAST(COALESCE(NULLIF(LTRIM(RTRIM(CONCAT(e.Nombre,N' ',e.ApellidoPaterno,N' ',e.ApellidoMaterno))),N''),CONCAT(N'Empleado ',j.EmpleadoId)) AS nvarchar(500)),
                CAST(COALESCE(a.Nombre,N'') AS nvarchar(500)),
                CAST((c.FechaHoraUtc AT TIME ZONE 'UTC') AT TIME ZONE 'Central Standard Time (Mexico)' AS datetime2),
                CAST(COALESCE(c.TipoMovimiento,N'') AS nvarchar(100)),
                CAST(CONCAT(COALESCE(NULLIF(c.Origen,N''),N'INTRANET'),N' · ',COALESCE(j.Modalidad,N'')) AS nvarchar(250)),
                            CAST(CASE
                WHEN j.Modalidad = N'Remoto'
                    THEN N'Home Office'
                ELSE COALESCE(
                    NULLIF(o.Nombre,N''),
                    N'Oficina no identificada'
                )
            END AS nvarchar(500)),
                CAST(COALESCE(c.EstadoValidacion,N'') AS nvarchar(100))
            FROM {checadas} c
            INNER JOIN {jornadas} j ON j.Id=c.JornadaId
            LEFT JOIN {empleados} e ON e.Id=j.EmpleadoId
            LEFT JOIN {areas} a ON a.Id=e.AreaId
            LEFT JOIN dbo.Oficinas o ON o.Id=c.OficinaId
            WHERE c.FechaHoraUtc>=@InicioUtc AND c.FechaHoraUtc<@FinUtc
            """;
        var q = _db.Database.SqlQueryRaw<ChecadaUnificadaFila>(sql,
            new SqlParameter("@Desde", SqlDbType.DateTime2) { Value = desde.Date },
            new SqlParameter("@FinLocal", SqlDbType.DateTime2) { Value = finLocal },
            new SqlParameter("@InicioUtc", SqlDbType.DateTime2) { Value = inicioUtc },
            new SqlParameter("@FinUtc", SqlDbType.DateTime2) { Value = finUtc });
        if (!string.IsNullOrWhiteSpace(empleado))
        {
            if (empleado.StartsWith("RC:", StringComparison.Ordinal))
                q = q.Where(x => x.ClavePersona == empleado);
            else
                q = q.Where(x => x.Fuente == "BIOTIME" && x.Codigo == empleado);
        }
        if (!string.IsNullOrWhiteSpace(departamento)) q = q.Where(x => x.Departamento == departamento);
        if (!string.IsNullOrWhiteSpace(origen)) q = q.Where(x => x.Fuente == origen);
        return q;
    }

    private static bool FiltrosUnificadosValidos(DateTime? inicio, DateTime? fin, string? empleado, string? departamento, string? origen) =>
        PeriodoValido(inicio, fin) && (empleado?.Length ?? 0) <= 450 && (departamento?.Length ?? 0) <= 500 &&
        (string.IsNullOrEmpty(origen) || origen == "BIOTIME" || origen == "INTRANET");

    public async Task<IActionResult> OnGetCatalogosUnificadosAsync(CancellationToken ct)
    {
        if (!PuedeConsultarChecadasUnificadas()) return Forbid();
        Response.Headers["Cache-Control"] = "no-store";
        var bio = await _db.BioTimeEmpleados.AsNoTracking().Select(e => new
        {
            codigo = e.EmpCode,
            nombre = ((e.Nombre ?? "") + " " + (e.Apellidos ?? "")).Trim(),
            departamento = e.Departamento ?? "",
            etiqueta = "BioTime: " + e.EmpCode
        }).ToListAsync(ct);
        var digitales = await _db.Empleados.AsNoTracking().Select(e => new
        {
            e.Id,
            e.Nombre,
            e.ApellidoPaterno,
            e.ApellidoMaterno,
            departamento = e.Area == null ? "" : e.Area.Nombre
        }).ToListAsync(ct);
        var registros = bio.Concat(digitales.Select(e => new
        {
            codigo = "RC:" + e.Id,
            nombre = string.Join(" ", new[] { e.Nombre, e.ApellidoPaterno, e.ApellidoMaterno }.Where(x => !string.IsNullOrWhiteSpace(x))),
            departamento = e.departamento ?? "",
            etiqueta = "INTRANET: " + e.Id
        })).OrderBy(e => e.nombre).ThenBy(e => e.codigo).ToList();
        var listaAreas = registros.Select(x => x.departamento).Where(x => !string.IsNullOrWhiteSpace(x)).Distinct(StringComparer.OrdinalIgnoreCase).OrderBy(x => x).ToList();
        return new JsonResult(new { success = true, empleados = registros, areas = listaAreas });
    }

    public async Task<IActionResult> OnGetChecadasUnificadasAsync(DateTime? fechaInicio, DateTime? fechaFin,
        string? empleado, string? departamento, string? origen, string? buscar, [FromServices] RelojEvaluacionAsistenciaUnificadaService evaluador, [FromServices] RelojClasificacionMovimientosService clasificador, int pagina = 1, int tamano = 10, CancellationToken ct = default)
    {
        if (!PuedeConsultarChecadasUnificadas()) return Forbid();
        Response.Headers["Cache-Control"] = "no-store";
        if (!FiltrosUnificadosValidos(fechaInicio, fechaFin, empleado, departamento, origen) ||
            pagina < 1 || pagina > 100000 || !new[] { 10, 15, 20, 25, 50 }.Contains(tamano) || (buscar?.Length ?? 0) > 100)
            return BadRequest(new { success = false, message = "Periodo, filtros o paginación inválidos." });
        var q = ConsultaChecadasUnificadas(fechaInicio!.Value.Date, fechaFin!.Value.Date, empleado, departamento, origen);
        buscar = buscar?.Trim();
        if (!string.IsNullOrEmpty(buscar))
        {
            q = q.Where(x =>
                x.Nombre.Contains(buscar) ||
                x.Codigo.Contains(buscar) ||
                x.Departamento.Contains(buscar) ||
                x.Dispositivo.Contains(buscar) ||
                x.Oficina.Contains(buscar));
        }
        var total = await q.CountAsync(ct);
        var paginas = Math.Max(1, (int)Math.Ceiling(total / (double)tamano));
        pagina = Math.Min(pagina, paginas);
        var registros = await q.OrderBy(x => x.Nombre).ThenBy(x => x.ClavePersona).ThenBy(x => x.FechaHora).ThenBy(x => x.Fuente).ThenBy(x => x.Id)
            .Skip((pagina - 1) * tamano).Take(tamano)
            .ToListAsync(ct);
        var vistas = new Dictionary<(string Fuente, long Id), MarcaVista>();
        foreach (var grupo in registros.GroupBy(x => new { x.ClavePersona, Fecha = x.FechaHora.Date }))
        {
            var dia = grupo.Key.Fecha; var clave = grupo.Key.ClavePersona;
            var completas = await ConsultaChecadasUnificadas(dia, dia, null, null, null).Where(x => x.ClavePersona == clave).Take(501).ToListAsync(ct);
            if (completas.Count > 500) continue;
            foreach (var m in await PrepararMarcasAsync(completas, evaluador, clasificador, ct)) vistas[(m.Marca.Fuente, m.Marca.Id)] = m;
        }
        var salida = registros.Select(x => {
            vistas.TryGetValue((x.Fuente, x.Id), out var m);
            return new
            {
                x.Id,
                x.Fuente,
                x.Codigo,
                x.EmpleadoId,
                x.Nombre,
                x.Departamento,
                x.FechaHora,
                x.Estado,
                x.Dispositivo,
                x.Oficina,
                x.Validacion,
                tipo = m?.Tipo ?? "SinClasificar",
                cumplimiento = m?.Cumplimiento ?? "Por revisar",
                propuesta = m?.Propuesta ?? false
            };
        }).ToList();
        return new JsonResult(new { success = true, total, pagina, paginas, tamano, registros = salida });
    }

    public async Task<IActionResult> OnGetDashboardUnificadoAsync(DateTime? fechaInicio, DateTime? fechaFin,
        string? empleado, string? departamento, string? origen, CancellationToken ct)
    {
        if (!PuedeConsultarChecadasUnificadas()) return Forbid();
        Response.Headers["Cache-Control"] = "no-store";
        if (!FiltrosUnificadosValidos(fechaInicio, fechaFin, empleado, departamento, origen))
            return BadRequest(new { success = false, message = "Periodo o filtros inválidos." });
        var q = ConsultaChecadasUnificadas(fechaInicio!.Value.Date, fechaFin!.Value.Date, empleado, departamento, origen);
        var porDia = await q.GroupBy(x => x.FechaHora.Date).Select(g => new
        {
            fecha = g.Key,
            total = g.Count(),
            biometrico = g.Count(x => x.Fuente == "BIOTIME"),
            digital = g.Count(x => x.Fuente == "INTRANET")
        }).OrderBy(x => x.fecha).ToListAsync(ct);
        var personas = await q.Select(x => x.ClavePersona).Distinct().CountAsync(ct);
        var ultima = await _db.BioTimeSincronizaciones.AsNoTracking().OrderByDescending(x => x.InicioUtc)
            .Select(x => new { x.Estado, x.InicioUtc, x.FinUtc, x.ChecadasInsertadas }).FirstOrDefaultAsync(ct);
        return new JsonResult(new
        {
            success = true,
            total = porDia.Sum(x => x.total),
            personas,
            totalBiometrico = porDia.Sum(x => x.biometrico),
            totalDigital = porDia.Sum(x => x.digital),
            porDia,
            ultima
        });
    }
}
