using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using ERPSEI.Data;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Services.RelojChecador;

// Catálogo de lectura. No crea usuarios, checadas ni vinculaciones.
public sealed class RelojCatalogoIntegral
{
    public sealed record Bio(string Codigo, string Nombre, string Area);
    public sealed record Empleado(int Id, string Nombre, string Area, bool Activo, bool Calcula);
    public sealed class Vinculo
    {
        public string EmpCode { get; set; } = "";
        public int EmpleadoId { get; set; }
        public DateTime FechaInicio { get; set; }
        public DateTime? FechaFin { get; set; }
    }
    public sealed record Persona(string Clave, int? EmpleadoId, string Nombre, string Area, string[] Codigos, bool Activo, bool Calcula);
    public sealed record Indicadores(int BioTime, int IntranetActivos, int Homologados, int SinHomologar, int Identidades, int BioTimeSinHistorial);
    public List<Bio> Biometricos { get; private init; } = new();
    public Dictionary<int, Empleado> Empleados { get; private init; } = new();
    private List<Vinculo> Vinculos { get; init; } = new();
    public HashSet<string> ConHistorial { get; private init; } = new(StringComparer.OrdinalIgnoreCase);

    public static async Task<RelojCatalogoIntegral> CargarAsync(ApplicationDbContext db, DateTime inicio, DateTime fin, CancellationToken ct)
    {
        var b = await db.BioTimeEmpleados.AsNoTracking().Select(x => new { x.EmpCode, x.Nombre, x.Apellidos, x.Departamento }).ToListAsync(ct);
        var e = await db.Empleados.AsNoTracking().Select(x => new { x.Id, x.NombreCompleto, Area = x.Area == null ? "" : x.Area.Nombre, x.Deshabilitado, x.CalcularAsistencia }).ToListAsync(ct);
        var v = await db.Database.SqlQuery<Vinculo>($"SELECT EmpCode, EmpleadoId, CAST(FechaInicio AS datetime2) AS FechaInicio, CAST(FechaFin AS datetime2) AS FechaFin FROM dbo.RC_EmpleadosBioTime WHERE Estado=N'Validada' AND FechaInicio<={fin.Date} AND (FechaFin IS NULL OR FechaFin>={inicio.Date})").ToListAsync(ct);
        var historial = await db.BioTimeChecadas.AsNoTracking().Select(x => x.EmpCode).Distinct().ToListAsync(ct);
        return new RelojCatalogoIntegral
        {
            Biometricos = b.Select(x => new Bio(x.EmpCode, (x.Nombre + " " + x.Apellidos).Trim(), x.Departamento ?? "")).ToList(),
            Empleados = e.ToDictionary(x => x.Id, x => new Empleado(x.Id, x.NombreCompleto ?? "", x.Area ?? "", x.Deshabilitado == 0, x.CalcularAsistencia == true)),
            Vinculos = v,
            ConHistorial = historial.ToHashSet(StringComparer.OrdinalIgnoreCase)
        };
    }

    // Mismo criterio de identidad que la consulta de marcas: vínculo único, vigente en ese día.
    public int? Resolver(string codigo, DateTime fecha)
    {
        var ids = Vinculos.Where(v => string.Equals(v.EmpCode, codigo, StringComparison.OrdinalIgnoreCase) && v.FechaInicio.Date <= fecha.Date && (!v.FechaFin.HasValue || v.FechaFin.Value.Date >= fecha.Date)).Select(v => v.EmpleadoId).Distinct().Take(2).ToArray();
        return ids.Length == 1 && Empleados.ContainsKey(ids[0]) ? ids[0] : null;
    }

    // Exclusiones expresamente autorizadas, solo para reportes de asistencia.
    // IDs estables de INTRANET; no modificar el catálogo ni los accesos.
    private static readonly HashSet<int> ExclusionesReporte = new()
    {
        268, 213, 4, 1, 2, 3, 294, 233, 293, 297, 295, 296, 127, 125, 128
    };
    // Códigos BioTime independientes de los IDs INTRANET.
    private static readonly HashSet<string> ExclusionesBioTime = new(StringComparer.OrdinalIgnoreCase)
    {
        "1", "2"
    };
    public bool EsTecnico(int id) => ExclusionesReporte.Contains(id);
    public bool IncluirDigital(int id) => Empleados.TryGetValue(id, out var e) && e.Activo && !EsTecnico(id);
    public bool IncluirBioTime(string codigo, DateTime fecha, int? empleadoId = null)
    {
        if (ExclusionesBioTime.Contains(codigo)) return false;
        if (empleadoId.HasValue && EsTecnico(empleadoId.Value)) return false;
        var id = Resolver(codigo, fecha);
        return !id.HasValue || !EsTecnico(id.Value);
    }

    public List<Persona> Personas(DateTime fecha)
    {
        var resultado = new Dictionary<string, Persona>(StringComparer.OrdinalIgnoreCase);
        foreach (var e in Empleados.Values.Where(x => IncluirDigital(x.Id)))
            resultado["RC:" + e.Id] = new Persona("RC:" + e.Id, e.Id, e.Nombre, e.Area, Array.Empty<string>(), e.Activo, e.Calcula);
        foreach (var b in Biometricos.Where(b => IncluirBioTime(b.Codigo, fecha)))
        {
            var id = Resolver(b.Codigo, fecha);
            if (id.HasValue)
            {
                var e = Empleados[id.Value]; var clave = "RC:" + e.Id;
                var codigos = resultado.TryGetValue(clave, out var previo) ? previo.Codigos.Append(b.Codigo).Distinct(StringComparer.OrdinalIgnoreCase).ToArray() : new[] { b.Codigo };
                resultado[clave] = new Persona(clave, e.Id, e.Nombre, string.IsNullOrWhiteSpace(e.Area) ? b.Area : e.Area, codigos, IncluirDigital(e.Id), e.Calcula && IncluirDigital(e.Id));
            }
            else resultado["BT:" + b.Codigo] = new Persona("BT:" + b.Codigo, null, string.IsNullOrWhiteSpace(b.Nombre) ? b.Codigo : b.Nombre, b.Area, new[] { b.Codigo }, false, false);
        }
        return resultado.Values.ToList();
    }

    public Indicadores Resumen(DateTime fecha) => new(Biometricos.Count, Empleados.Values.Count(e => e.Activo), Biometricos.Count(b => Resolver(b.Codigo, fecha).HasValue), Biometricos.Count(b => !Resolver(b.Codigo, fecha).HasValue), Personas(fecha).Count, Biometricos.Count(b => !ConHistorial.Contains(b.Codigo)));

    public static bool CoincideFiltro(Persona p, string? empleado, string? departamento) =>
        (string.IsNullOrWhiteSpace(empleado) || string.Equals(p.Clave, empleado, StringComparison.OrdinalIgnoreCase) || p.Codigos.Contains(empleado, StringComparer.OrdinalIgnoreCase)) &&
        (string.IsNullOrWhiteSpace(departamento) || string.Equals(p.Area, departamento, StringComparison.OrdinalIgnoreCase));

    public static string NotaSinMarcas(DateTime dia, bool vinculado, bool activo, bool calcula, RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado? ev)
    {
        var hoy = TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City")).Date;
        var notas = new List<string> { "Sin checadas de ambas fuentes para la identidad en esta fecha." };
        if (!vinculado) notas.Add("Identidad BioTime sin vinculación vigente; no se determina ausencia laboral.");
        else if (!activo) notas.Add("Empleado actualmente deshabilitado; no se presume su situación histórica.");
        else if (!calcula || ev?.PermiteEvaluacionLaboral != true) notas.Add("Sin cálculo aplicable o día no laborable según configuración actual.");
        else notas.Add(dia.Date == hoy ? "Jornada del día en curso; no implica falta." : "Revisar asistencia, calendario y justificaciones; no constituye falta confirmada.");
        if (ev?.ContextoTH is { } c)
        {
            if (c.HomeOfficeAutorizado) notas.Add("Home Office autorizado.");
            if (c.TieneSolicitudesAusencia) notas.Add("Solicitud de ausencia registrada; verificar estado y alcance.");
            notas.AddRange(c.Observaciones);
        }
        if (ev != null) { if (ev.Movimientos.Count > 0) notas.Add("La lectura normalizada no coincide con la fuente original; revisar antes de evaluar."); notas.AddRange(ev.Observaciones); if (!string.IsNullOrWhiteSpace(ev.Mensaje)) notas.Add(ev.Mensaje); }
        notas.Add("Catálogo y horario actuales; la pertenencia histórica debe confirmarse si hubo cambios.");
        return string.Join(" | ", notas.Where(x => !string.IsNullOrWhiteSpace(x)).Distinct());
    }
}
