using System.Data;
using ERPSEI.Data;
using Microsoft.EntityFrameworkCore;
using ERPSEI.Data.Entities.Reportes;

namespace ERPSEI.Services.RelojChecador;

public sealed class RelojAsistenciaDashboardService
{
    private readonly ApplicationDbContext _db;
    private readonly RelojEvaluacionAsistenciaUnificadaService _evaluador;
    private readonly RelojAsistenciaContextoTHService _contextoTH;

    private static readonly TimeZoneInfo ZonaMexico =
        TimeZoneInfo.FindSystemTimeZoneById(
            "America/Mexico_City");

    public RelojAsistenciaDashboardService(
        ApplicationDbContext db,
        RelojEvaluacionAsistenciaUnificadaService evaluador,
        RelojAsistenciaContextoTHService contextoTH)
    {
        _db = db;
        _evaluador = evaluador;
        _contextoTH = contextoTH;
    }

    private static string ClasificarAsistencia(
    DateTime fecha,
    bool permiteEvaluacion,
    bool diaNoLaborable,
    bool tieneMovimientos,
    bool coincide,
    bool preliminar,
    RelojAsistenciaContextoTHService.Resultado contexto,
    RelojReglasEvaluacionTH.Resultado? evaluacion)
    {
        var hoy = TimeZoneInfo.ConvertTimeFromUtc(
            DateTime.UtcNow,
            ZonaMexico).Date;

        if (fecha.Date > hoy)
            return "FechaFutura";

        if (!coincide)
            return "PendienteRevision";

        if (!contexto.EmpleadoEncontrado)
            return "PendienteRevision";

        if (contexto.DiaJustificado)
            return tieneMovimientos
                ? "PendienteRevision"
                : "AusenciaJustificada";

        if (contexto.EsDiaFestivo || diaNoLaborable)
            return tieneMovimientos
                ? "ActividadDiaNoLaborable"
                : "Descanso";

        if (!permiteEvaluacion)
            return "SinConfiguracion";

        if (contexto.TienePermisosPendientes ||
            contexto.RequiereRevisionTH ||
            contexto.Autorizaciones.Any(a => a.Estado != "Aprobada"))
            return "PendienteRevision";

        if (evaluacion?.EstadoJornada is
            "ViernesCortoCandidato" or "ViernesCortoEnCurso")
            return "ViernesCortoPorValidar";

        if (fecha.Date == hoy &&
            evaluacion?.IntegridadChecadas != "Completa")
            return "EnCurso";

        if (!tieneMovimientos)
            return "SinChecadas";

        if (evaluacion == null)
            return "PendienteRevision";

        if (evaluacion.IntegridadChecadas ==
                "RequiereConciliacion" ||
            evaluacion.IntegridadChecadas ==
                "SecuenciaInconsistente")
        {
            return "PendienteRevision";
        }

        if (evaluacion.IntegridadChecadas ==
                "SinMovimientos")
            return "PendienteRevision";

        if (evaluacion.IntegridadChecadas != "Completa")
            return "ChecadasIncompletas";

        if (evaluacion.CumplimientoHorario ==
                "DesviacionesPotenciales")
            return "DesviacionesPotenciales";

        if (evaluacion.CumplimientoHorario ==
                "SinDesviacionesDetectadas")
        {
            return preliminar
                ? "CompletaPreliminar"
                : "CompletaSinDesviaciones";
        }

        return "PendienteRevision";
    }

    public sealed class Filtros
    {
        public DateTime FechaInicio { get; set; }
        public DateTime FechaFin { get; set; }
        public int? EmpleadoId { get; set; }
        public string? Buscar { get; set; }
        public string? Empleado { get; set; }
        public string? Departamento { get; set; }
        public int Pagina { get; set; } = 1;
        public int Tamano { get; set; } = 10;
    }

    public sealed class JornadaResumen
    {
        public int? EmpleadoId { get; init; }
        public string? CodigoBioTime { get; init; }
        public string MarcasOriginales { get; init; } = "";
        public bool HorasPropuestas { get; init; }
        public string Colaborador { get; init; } = "";
        public DateTime Fecha { get; init; }

        public string Horario { get; init; } = "";
        public string Estado { get; init; } = "";

        public string? Entrada { get; init; }
        public string? SalidaComer { get; init; }
        public string? RegresoComer { get; init; }
        public string? Salida { get; init; }

        public bool? EntradaPuntual { get; init; }
        public bool? RegresoComidaPuntual { get; init; }
        public bool? SalidaEnHorario { get; init; }

        public int? MinutosEfectivos { get; init; }

        public int MovimientosIntranet { get; init; }
        public int MovimientosBioTime { get; init; }
        public int Confirmados { get; init; }
        public int Pendientes { get; init; }

        public bool HomeOfficeAutorizado { get; init; }
        public bool TieneAusencias { get; init; }
        public bool RequiereRevision { get; init; }

        public string Observaciones { get; init; } = "";

        public string IntegridadChecadas { get; init; } = "NoEvaluable";
        public string CumplimientoHorario { get; init; } = "NoEvaluable";

        public int? MinutosRetardoPotencial { get; init; }
        public int? MinutosSalidaAnticipadaPotencial { get; init; }

        public string ClasificacionAsistencia { get; init; } =
    "PendienteRevision";

        public bool EsDiaFestivo { get; init; }

        public bool VacacionesAutorizadas { get; init; }

        public bool AusenciaAutorizada { get; init; }

    }

    public sealed class IndicadorAsistenciaDia
    {
        public DateTime Fecha { get; init; }

        public int ConChecadas { get; init; }

        public int SinChecadas { get; init; }
        public int Completas { get; init; }
        public int Desviaciones { get; init; }
        public int Incompletas { get; init; }
        public int Justificadas { get; init; }
        public int Descansos { get; init; }
        public int Revision { get; init; }
        public int EnCurso { get; init; }
        public int HomeOffice { get; init; }
    }

    public sealed class ResumenDashboard
    {
        public RelojCatalogoIntegral.Indicadores? Catalogo { get; init; }
        public int TotalJornadas { get; init; }
        public int Pagina { get; init; }
        public int Tamano { get; init; }
        public int TotalPaginas { get; init; }

        public int JornadasPagina { get; init; }
        public int JornadasCompletasPagina { get; init; }
        public int JornadasRevisionPagina { get; init; }
        public int MovimientosPendientesPagina { get; init; }

        public List<IndicadorAsistenciaDia> ActividadPorDia
        {
            get;
            init;
        } = new();

        public List<JornadaResumen> Registros { get; init; }
            = new();
    }

    private sealed record DiaEmpleado(
        int EmpleadoId,
        DateTime Fecha,
        string? CodigoBioTime = null);

    private sealed record MarcaBioVista(string Codigo, string Nombre, DateTime Hora, long Id, int? EmpleadoId);

    public async Task<ResumenDashboard> ConsultarAsync(
        Filtros filtros,
        CancellationToken ct = default)
    {
        ValidarFiltros(filtros);

        DateTime inicio = filtros.FechaInicio.Date;
        DateTime fin = filtros.FechaFin.Date;

        // 1. Leer días con movimientos digitales.
        var dias = new HashSet<DiaEmpleado>();

        var inicioUtc = TimeZoneInfo.ConvertTimeToUtc(
            DateTime.SpecifyKind(
                inicio,
                DateTimeKind.Unspecified),
            ZonaMexico);

        var finUtc = TimeZoneInfo.ConvertTimeToUtc(
            DateTime.SpecifyKind(
                fin.AddDays(1),
                DateTimeKind.Unspecified),
            ZonaMexico);

        var movimientosDigitales = await _db.RC_Checadas
            .AsNoTracking()
            .Where(c =>
                c.FechaHoraUtc >= inicioUtc &&
                c.FechaHoraUtc < finUtc &&
                (!filtros.EmpleadoId.HasValue ||
                 c.Jornada.EmpleadoId ==
                    filtros.EmpleadoId.Value))
            .Select(c => new
            {
                c.Jornada.EmpleadoId,
                c.FechaHoraUtc
            })
            .ToListAsync(ct);

        foreach (var movimiento in movimientosDigitales)
        {
            var utc = DateTime.SpecifyKind(
                movimiento.FechaHoraUtc,
                DateTimeKind.Utc);

            var local = TimeZoneInfo.ConvertTimeFromUtc(
                utc,
                ZonaMexico);

            dias.Add(new DiaEmpleado(
                movimiento.EmpleadoId,
                local.Date));
        }

        // 2. Leer días con checadas de BioTime
        // vinculadas y vigentes.
        var marcasBio = await LeerMarcasBioAsync(inicio, fin, filtros.EmpleadoId, ct);
        var catalogo = await RelojCatalogoIntegral.CargarAsync(_db, inicio, fin, ct);
        marcasBio = marcasBio.Where(m => catalogo.IncluirBioTime(m.Codigo, m.Hora.Date, m.EmpleadoId)).ToList();
        var gruposBio = marcasBio.GroupBy(m => m.EmpleadoId.HasValue ? new DiaEmpleado(m.EmpleadoId.Value, m.Hora.Date) : new DiaEmpleado(0, m.Hora.Date, m.Codigo.ToUpperInvariant()))
            .ToDictionary(g => g.Key, g => g.OrderBy(m => m.Hora).ThenBy(m => m.Id).ToList());
        foreach (var clave in gruposBio.Keys) dias.Add(clave);
        var gruposDigitales = movimientosDigitales.GroupBy(m => new DiaEmpleado(m.EmpleadoId, TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(m.FechaHoraUtc, DateTimeKind.Utc), ZonaMexico).Date))
            .ToDictionary(g => g.Key, g => g.Select(m => TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(m.FechaHoraUtc, DateTimeKind.Utc), ZonaMexico)).OrderBy(h => h).ToList());

        // Reporte ordinario: excluir movimientos digitales de bajas/cuentas técnicas.
        // Mantener cualquier marca BioTime y su catálogo.
        foreach (var clave in gruposDigitales.Keys.Where(k => !catalogo.IncluirDigital(k.EmpleadoId)).ToList())
        {
            gruposDigitales.Remove(clave);
            if (!gruposBio.ContainsKey(clave)) dias.Remove(clave);
        }
        var personasDia = new Dictionary<DiaEmpleado, RelojCatalogoIntegral.Persona>();
        for (var fecha = inicio; fecha <= fin; fecha = fecha.AddDays(1))
            foreach (var p in catalogo.Personas(fecha))
            {
                if (filtros.EmpleadoId.HasValue && p.EmpleadoId != filtros.EmpleadoId) continue;
                var clave = p.EmpleadoId.HasValue ? new DiaEmpleado(p.EmpleadoId.Value, fecha) : new DiaEmpleado(0, fecha, p.Codigos[0].ToUpperInvariant());
                dias.Add(clave); personasDia[clave] = p;
            }

        if (dias.Count == 0)
        {
            return new ResumenDashboard
            {
                Catalogo = catalogo.Resumen(fin),
                Pagina = filtros.Pagina,
                Tamano = filtros.Tamano,
                TotalPaginas = 0
            };
        }

        // 3. Resolver colaboradores desde INTRANET.
        var ids = dias
            .Select(x => x.EmpleadoId)
            .Distinct()
            .ToArray();

        var empleados = await _db.Empleados
            .AsNoTracking()
            .Where(e => ids.Contains(e.Id))
            .Select(e => new
            {
                e.Id,
                e.NombreCompleto
            })
            .ToDictionaryAsync(x => x.Id, ct);

        var buscar = filtros.Buscar?.Trim() ?? "";

        string NombreDia(DiaEmpleado d) => d.CodigoBioTime != null ? (gruposBio.TryGetValue(d, out var ms) && ms.Count > 0 ? ms[0].Nombre : personasDia[d].Nombre) : empleados[d.EmpleadoId].NombreCompleto;
        var candidatos = dias
            .Where(x => x.CodigoBioTime != null || empleados.ContainsKey(x.EmpleadoId))
            .Where(x => (string.IsNullOrWhiteSpace(filtros.Empleado) && string.IsNullOrWhiteSpace(filtros.Departamento)) || (personasDia.TryGetValue(x, out var personaFiltro) && RelojCatalogoIntegral.CoincideFiltro(personaFiltro, filtros.Empleado, filtros.Departamento)))
            .Where(x => string.IsNullOrWhiteSpace(buscar) || NombreDia(x).Contains(buscar, StringComparison.OrdinalIgnoreCase) || (x.CodigoBioTime ?? x.EmpleadoId.ToString()).Contains(buscar, StringComparison.OrdinalIgnoreCase) || (personasDia.TryGetValue(x, out var personaBuscar) && personaBuscar.Codigos.Any(c => c.Contains(buscar, StringComparison.OrdinalIgnoreCase))))
            .OrderBy(NombreDia, StringComparer.Create(System.Globalization.CultureInfo.GetCultureInfo("es-MX"), true))
            .ThenBy(x => x.EmpleadoId).ThenBy(x => x.CodigoBioTime).ThenBy(x => x.Fecha).ToList();

        var total = candidatos.Count;

        var registros = new List<JornadaResumen>();

        // Los servicios comparten DbContext.
        // Consultar secuencialmente.
        foreach (var dia in candidatos)
        {
            ct.ThrowIfCancellationRequested();

            if (dia.CodigoBioTime != null || !catalogo.IncluirDigital(dia.EmpleadoId))
            {
                var originales = gruposBio.TryGetValue(dia, out var bioOriginal) ? bioOriginal : new List<MarcaBioVista>();
                var p = RelojPropuestaOperativa.ProponerSinHorario(originales.Select(m => ("BIOTIME:" + m.Id, m.Hora)));
                if (p.Count == 0) p = RelojPropuestaOperativa.ProponerRespaldoVisual(originales.Select(m => ("BIOTIME:" + m.Id, m.Hora)), true);
                string? Hora(string tipo) => originales.FirstOrDefault(m => p.TryGetValue("BIOTIME:" + m.Id, out var t) && t == tipo)?.Hora.ToString("HH:mm:ss");
                registros.Add(new JornadaResumen
                {
                    EmpleadoId = null,
                    CodigoBioTime = dia.CodigoBioTime ?? (personasDia.TryGetValue(dia, out var personaBio) ? string.Join(", ", personaBio.Codigos) : originales.FirstOrDefault()?.Codigo),
                    Colaborador = NombreDia(dia),
                    Fecha = dia.Fecha,
                    Horario = dia.CodigoBioTime != null ? "Sin vinculación" : "Sin evaluación laboral",
                    Estado = originales.Count == 0 ? "SinMovimientos" : "SinVinculacion",
                    Entrada = Hora("Entrada"),
                    SalidaComer = Hora("SalidaComer"),
                    RegresoComer = Hora("RegresoComer"),
                    Salida = Hora("Salida"),
                    MovimientosBioTime = originales.Count,
                    Pendientes = originales.Count,
                    RequiereRevision = true,
                    HorasPropuestas = p.Count > 0,
                    MarcasOriginales = string.Join(", ", originales.Select(m => m.Hora.ToString("HH:mm:ss"))),
                    Observaciones = originales.Count == 0 ? RelojCatalogoIntegral.NotaSinMarcas(dia.Fecha, false, false, false, null) : "Identidad sin vínculo válido, ambigua o fuera del universo laboral activo. Horas propuestas, si existen; sin evaluación laboral."
                });
                continue;
            }

            gruposBio.TryGetValue(dia, out var bioDia);
            gruposDigitales.TryGetValue(dia, out var digitalDia);
            var horasOriginales = (bioDia ?? new List<MarcaBioVista>()).Select(m => (Hora: m.Hora, Fuente: "BIOTIME"))
                .Concat((digitalDia ?? new List<DateTime>()).Select(h => (Hora: h, Fuente: "INTRANET"))).OrderBy(m => m.Hora).ThenBy(m => m.Fuente).ToList();
            var evaluacion = await _evaluador.EvaluarDiaAsync(
                dia.EmpleadoId,
                dia.Fecha,
                ct);

            var contexto = evaluacion.ContextoTH
                ?? await _contextoTH.ObtenerAsync(
                    dia.EmpleadoId,
                    dia.Fecha,
                    ct);


            bool revision =
                evaluacion.RequiereRevision ||
                evaluacion.EvaluacionTH?.RequiereRevisionTH == true ||
                contexto.RequiereRevisionTH ||
                evaluacion.MovimientosPendientes > 0;



            var observaciones = evaluacion.Observaciones
                .Concat(
                    evaluacion.EvaluacionTH?.Observaciones
                    ?? Enumerable.Empty<string>())
                .Concat(contexto.Observaciones)
                .Where(x => !string.IsNullOrWhiteSpace(x))
                .Distinct()
                .ToList();


            if (observaciones.Count == 0 &&
                !string.IsNullOrWhiteSpace(evaluacion.Mensaje))
            {
                observaciones.Add(evaluacion.Mensaje);
            }


            // =====================================================
            // INDICADORES OFICIALES DEL EVALUADOR PRELIMINAR TH
            // =====================================================
            // No duplicamos las reglas de puntualidad,
            // salida ni cálculo de horas.

            bool coincide = evaluacion.Movimientos.Select(m => (Hora: m.FechaHoraMexico, Fuente: m.Fuente)).OrderBy(m => m.Hora).ThenBy(m => m.Fuente).SequenceEqual(horasOriginales);
            if (!coincide) { revision = true; observaciones.Add("Las marcas originales no coinciden con las normalizadas; no se evalúa esta jornada."); }
            if (horasOriginales.Count == 0 && personasDia.TryGetValue(dia, out var personaSinMarcas))
            {
                evaluacion.ContextoTH = contexto;
                observaciones.Add(RelojCatalogoIntegral.NotaSinMarcas(dia.Fecha, true, personaSinMarcas.Activo, personaSinMarcas.Calcula, evaluacion));
            }
            var propuestas = !coincide ? new Dictionary<string, string>() : evaluacion.PermiteEvaluacionLaboral ? RelojPropuestaOperativa.Proponer(evaluacion) : RelojPropuestaOperativa.ProponerSoloVista(evaluacion);
            bool preliminar = propuestas.Count > 0;
            var evaluacionTH = !coincide || !evaluacion.PermiteEvaluacionLaboral ? null : preliminar ? RelojPropuestaOperativa.EvaluarVista(evaluacion, propuestas) : evaluacion.EvaluacionTH;
            var respaldo = new Dictionary<string, string>();
            if (bioDia != null && (digitalDia == null || digitalDia.Count == 0) && propuestas.Count == 0 &&
                evaluacion.ResolucionesAplicadas == 0 && evaluacion.MovimientosExcluidosPorResolucion == 0 &&
                !evaluacion.Movimientos.Any(m => m.Confirmado) && evaluacion.Estado != "ConflictoMovimientos")
            {
                respaldo = RelojPropuestaOperativa.ProponerRespaldoVisual(bioDia.Select(m => ("BIOTIME:" + m.Id, m.Hora)), !evaluacion.PermiteEvaluacionLaboral || evaluacion.HorarioId is (1 or 4));
                if (respaldo.Count > 0) { preliminar = true; revision = true; evaluacionTH = null; observaciones.Add("Clasificación visual por secuencia; confirmar tipos. No implica evaluación laboral."); }
            }
            DateTime? HoraVista(string tipo, DateTime? confirmada) => respaldo.Count > 0
                ? bioDia?.FirstOrDefault(m => respaldo.TryGetValue("BIOTIME:" + m.Id, out var t) && t == tipo)?.Hora
                : !coincide ? null : confirmada ?? evaluacion.Movimientos.SingleOrDefault(m => propuestas.TryGetValue(m.IdMovimiento, out var t) && t == tipo)?.FechaHoraMexico;
            if (preliminar) observaciones.Add("Horas propuestas automáticamente; no son confirmaciones de TH.");
            if (coincide && preliminar && RelojPropuestaOperativa.EsCandidatoViernesCorto(evaluacion))
            {
                revision = true;
                observaciones.Add("Posible viernes corto: validar autorización, guardia y TIME; comida no aplica si se autoriza.");
            }

            int? minutos = !preliminar && evaluacionTH?
                .TiempoEfectivoRegistrado is TimeSpan efectivo
                    ? (int)Math.Floor(efectivo.TotalMinutes)
                    : null;

            bool? puntual = evaluacionTH?.Puntualidad switch
            {
                "Puntual" => true,
                "RetardoPotencial" => false,
                _ => null
            };

            bool? salidaEnHorario =
                evaluacionTH?.EstadoSalida switch
                {
                    "SalidaEnHorario" => true,
                    "SalidaAnticipadaPotencial" => false,
                    _ => null
                };

            // No existe una tolerancia aprobada de
            // regreso de comida en el horario consultado.
            // No utilizamos una hora fija para todos.
            bool? comidaPuntual = evaluacionTH?.EstadoRegresoComida switch
            {
                "Puntual" => true,
                "RetardoPotencial" => false,
                _ => null
            };


            registros.Add(new JornadaResumen
            {
                EmpleadoId = dia.EmpleadoId,
                CodigoBioTime = personasDia.TryGetValue(dia, out var pDia) ? string.Join(", ", pDia.Codigos) : null,
                Colaborador =
                    empleados[dia.EmpleadoId].NombreCompleto,
                Fecha = dia.Fecha,

                Horario = evaluacion.HorarioDescripcion ??
                          "Sin horario",

                Estado = !coincide ? "PorRevisar" : !evaluacion.PermiteEvaluacionLaboral ? evaluacion.Estado : preliminar ? "PropuestaPreliminar" : evaluacion.Estado,
                HorasPropuestas = preliminar,
                MarcasOriginales = string.Join(", ", horasOriginales.Select(m => m.Hora.ToString("HH:mm:ss") + " (" + m.Fuente + ")")),

                Entrada = FormatearHora(
                    HoraVista("Entrada", evaluacion.EntradaReal)),

                SalidaComer = FormatearHora(
                    HoraVista("SalidaComer", evaluacion.SalidaComidaReal)),

                RegresoComer = FormatearHora(
                    HoraVista("RegresoComer", evaluacion.RegresoComidaReal)),

                Salida = FormatearHora(
                    HoraVista("Salida", evaluacion.SalidaReal)),

                EntradaPuntual = puntual,
                RegresoComidaPuntual = comidaPuntual,
                SalidaEnHorario = salidaEnHorario,

                MinutosEfectivos = minutos,

                MovimientosIntranet = digitalDia?.Count ?? 0,

                MovimientosBioTime = bioDia?.Count ?? 0,

                Confirmados = !coincide ? 0 : evaluacion.MovimientosConfirmados,

                Pendientes = !coincide ? horasOriginales.Count : evaluacion.MovimientosPendientes,

                ClasificacionAsistencia = evaluacion.Estado == "ConflictoMovimientos"
                    ? "PendienteRevision" : ClasificarAsistencia(
                    dia.Fecha,
                    evaluacion.PermiteEvaluacionLaboral,
                    evaluacion.Estado == "NoLaborable",
                    horasOriginales.Count > 0,
                    coincide,
                    preliminar,
                    contexto,
                    evaluacionTH),

                EsDiaFestivo = contexto.EsDiaFestivo,
                VacacionesAutorizadas = contexto.VacacionesAutorizadas,
                AusenciaAutorizada = contexto.AusenciaDiaCompletoAutorizada,

                HomeOfficeAutorizado =
                    contexto.HomeOfficeAutorizado,

                TieneAusencias =
                    contexto.TieneSolicitudesAusencia,

                RequiereRevision = revision,

                Observaciones = string.Join(
                    " | ",
                    observaciones),

                IntegridadChecadas =
                    evaluacionTH?.IntegridadChecadas ?? "NoEvaluable",

                CumplimientoHorario =
                    evaluacionTH?.CumplimientoHorario ?? "NoEvaluable",

                MinutosRetardoPotencial =
                    evaluacionTH?.MinutosRetardoPotencial,

                MinutosSalidaAnticipadaPotencial =
                    evaluacionTH?.MinutosSalidaAnticipadaPotencial,

            });
        }

        // Evaluar el universo filtrado antes de paginar.
        // Los conteos son por colaborador-día, nunca por número de marcas.
        var actividadPorDia = registros.GroupBy(r => r.Fecha.Date)
            .OrderBy(g => g.Key)
            .Select(g => new IndicadorAsistenciaDia
            {
                Fecha = g.Key,
                ConChecadas = g.Count(r => r.MovimientosBioTime + r.MovimientosIntranet > 0),
                SinChecadas = g.Count(r => r.ClasificacionAsistencia == "SinChecadas"),
                Completas = g.Count(r => r.ClasificacionAsistencia is "CompletaPreliminar" or "CompletaSinDesviaciones"),
                Desviaciones = g.Count(r => r.ClasificacionAsistencia == "DesviacionesPotenciales"),
                Incompletas = g.Count(r => r.ClasificacionAsistencia == "ChecadasIncompletas"),
                Justificadas = g.Count(r => r.ClasificacionAsistencia == "AusenciaJustificada"),
                Descansos = g.Count(r => r.ClasificacionAsistencia is "Descanso" or "ActividadDiaNoLaborable"),
                EnCurso = g.Count(r => r.ClasificacionAsistencia is "EnCurso" or "FechaFutura"),
                Revision = g.Count(r => r.ClasificacionAsistencia is "PendienteRevision" or "SinConfiguracion" or "ViernesCortoPorValidar"),
                HomeOffice = g.Count(r => r.HomeOfficeAutorizado)
            }).ToList();

        var registrosPagina = registros
            .Skip((filtros.Pagina - 1) * filtros.Tamano)
            .Take(filtros.Tamano).ToList();

        return new ResumenDashboard
        {
            Catalogo = catalogo.Resumen(fin),
            TotalJornadas = total,
            Pagina = filtros.Pagina,
            Tamano = filtros.Tamano,
            ActividadPorDia = actividadPorDia,

            TotalPaginas = (int)Math.Ceiling(
                total / (double)filtros.Tamano),

            JornadasPagina = registrosPagina.Count,

            JornadasCompletasPagina =
                registrosPagina.Count(x =>
                    x.ClasificacionAsistencia is "CompletaPreliminar" or "CompletaSinDesviaciones"),

            JornadasRevisionPagina =
                registrosPagina.Count(x => x.RequiereRevision),

            MovimientosPendientesPagina =
                registrosPagina.Sum(x => x.Pendientes),

            Registros = registrosPagina
        };
    }


    private async Task<List<MarcaBioVista>> LeerMarcasBioAsync(DateTime inicio, DateTime fin, int? empleadoId, CancellationToken ct)
    {
        const string sql = """
            SELECT c.EmpCode, COALESCE(NULLIF(LTRIM(RTRIM(CONCAT(b.Nombre,N' ',b.Apellidos))),N''),c.EmpCode), c.FechaHora, c.Id, CAST(e.Id AS int)
            FROM dbo.BioTimeChecadas c
            OUTER APPLY (SELECT TOP(1) b.Nombre,b.Apellidos FROM dbo.BioTimeEmpleados b WHERE b.EmpCode=c.EmpCode ORDER BY b.Nombre,b.Apellidos) b
            OUTER APPLY (SELECT COUNT(DISTINCT v.EmpleadoId) AS Total, MIN(v.EmpleadoId) AS EmpleadoId FROM dbo.RC_EmpleadosBioTime v WHERE v.EmpCode=c.EmpCode AND v.Estado='Validada' AND v.FechaInicio<=CONVERT(date,c.FechaHora) AND (v.FechaFin IS NULL OR v.FechaFin>=CONVERT(date,c.FechaHora))) v
            LEFT JOIN dbo.Empleados e ON v.Total=1 AND e.Id=v.EmpleadoId
            WHERE c.FechaHora>=@Inicio AND c.FechaHora<@Fin AND (@EmpleadoId IS NULL OR e.Id=@EmpleadoId)
            """;
        var lista = new List<MarcaBioVista>();
        var conexion = _db.Database.GetDbConnection();
        bool cerrar = conexion.State != ConnectionState.Open;
        try
        {
            if (cerrar) await conexion.OpenAsync(ct);
            await using var cmd = conexion.CreateCommand(); cmd.CommandText = sql; cmd.CommandTimeout = 60;
            Parametro(cmd, "@Inicio", DbType.DateTime2, inicio.Date); Parametro(cmd, "@Fin", DbType.DateTime2, fin.Date.AddDays(1)); Parametro(cmd, "@EmpleadoId", DbType.Int32, (object?)empleadoId ?? DBNull.Value);
            await using var lector = await cmd.ExecuteReaderAsync(ct);
            while (await lector.ReadAsync(ct)) lista.Add(new MarcaBioVista(lector.GetString(0), lector.GetString(1), lector.GetDateTime(2), Convert.ToInt64(lector.GetValue(3)), lector.IsDBNull(4) ? null : lector.GetInt32(4)));
        }
        finally { if (cerrar && conexion.State != ConnectionState.Closed) await conexion.CloseAsync(); }
        return lista;
    }

    private static void Parametro(
        System.Data.Common.DbCommand cmd,
        string nombre,
        DbType tipo,
        object valor)
    {
        var p = cmd.CreateParameter();
        p.ParameterName = nombre;
        p.DbType = tipo;
        p.Value = valor;
        cmd.Parameters.Add(p);
    }

    private static string? FormatearHora(DateTime? valor)
    {
        return valor?.ToString("HH:mm:ss");
    }

    private static void ValidarFiltros(Filtros f)
    {
        if (f.FechaFin.Date < f.FechaInicio.Date ||
            (f.FechaFin.Date - f.FechaInicio.Date).TotalDays > 6)
        {
            throw new ArgumentException(
                "El periodo debe ser de 1 a 7 días.");
        }

        if (f.Pagina < 1 ||
            f.Pagina > 100000 ||
            f.Tamano != 10)
        {
            throw new ArgumentException(
                "Los parámetros de paginación no son válidos.");
        }

        if (f.EmpleadoId.HasValue &&
            f.EmpleadoId.Value <= 0)
        {
            throw new ArgumentException(
                "El ID de empleado no es válido.");
        }

        if ((f.Empleado?.Length ?? 0) > 200 || (f.Departamento?.Length ?? 0) > 500)
            throw new ArgumentException("Filtro de colaborador o departamento inválido.");

        if ((f.Buscar?.Length ?? 0) > 100)
        {
            throw new ArgumentException(
                "La búsqueda permite máximo 100 caracteres.");
        }

        var hoyMexico = TimeZoneInfo.ConvertTimeFromUtc(
            DateTime.UtcNow,
            ZonaMexico).Date;

        if (f.FechaFin.Date > hoyMexico)
        {
            throw new ArgumentException(
                "No se permiten fechas futuras.");
        }
    }
}
