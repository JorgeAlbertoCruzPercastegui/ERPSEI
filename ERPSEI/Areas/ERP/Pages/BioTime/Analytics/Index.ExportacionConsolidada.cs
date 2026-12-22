using Microsoft.Extensions.DependencyInjection;
using ClosedXML.Excel;
using ERPSEI.Services.RelojChecador;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Globalization;

namespace ERPSEI.Areas.ERP.Pages.BioTime.Analytics;

public sealed partial class IndexModel
{
    public async Task<IActionResult> OnGetExportarAsistenciaConsolidadaAsync(
        DateTime? fechaInicio,
        DateTime? fechaFin,
        string? empleado,
        string? departamento,
        bool? excluirBajas,
        string? buscar,
        [FromServices] RelojEvaluacionAsistenciaUnificadaService evaluador,
        [FromServices] RelojClasificacionMovimientosService clasificador,
        CancellationToken ct)
    {
        if (!PuedeConsultarChecadasUnificadas())
            return Forbid();

        Response.Headers["Cache-Control"] = "no-store";

        if (!FiltrosUnificadosValidos(
                fechaInicio, fechaFin, empleado, departamento, null))
            return BadRequest("Selecciona un periodo y filtros válidos.");

        var desde = fechaInicio!.Value.Date;
        var hasta = fechaFin!.Value.Date;

        if ((buscar?.Length ?? 0) > 100)
            return BadRequest("La búsqueda permite máximo 100 caracteres.");
        List<FilaReporteAsistencia> filas;
        try
        {
            filas = await ConstruirReporteAsistenciaAsync(desde, hasta, empleado, departamento,
                buscar?.Trim(), evaluador, clasificador, ct);
        }
        catch (ArgumentException ex) { return BadRequest(ex.Message); }

        using var libro = new XLWorkbook();
        var hoja = libro.AddWorksheet("Asistencia diaria");

        string[] columnas =
        {
            "Colaborador",
            "ID / código",
            "Área",
            "Fecha",
            "Entrada",
            "Salida a comer",
            "Regreso de comer",
            "Salida",
            "Horas registradas",
            "Puntualidad",
            "Origen",
            "Estado / observaciones",
            "Oficina / ubicación"
        };

        Encabezado(hoja, columnas);

        int fila = 2;

        foreach (var r in filas)
        {
            Texto(hoja.Cell(fila, 1), r.Colaborador);
            Texto(hoja.Cell(fila, 2), r.Identidad);
            Texto(hoja.Cell(fila, 3), r.Area);
            hoja.Cell(fila, 4).Value = r.Fecha;
            var horas = new[] { r.Entrada, r.SalidaComer, r.RegresoComer, r.Salida };
            for (int i = 0; i < horas.Length; i++)
                if (horas[i].HasValue) hoja.Cell(fila, i + 5).Value = horas[i]!.Value.TotalDays;
            if (r.HorasDias.HasValue) hoja.Cell(fila, 9).Value = r.HorasDias.Value;
            Texto(hoja.Cell(fila, 10), r.Puntualidad);
            Color(hoja.Cell(fila, 10), r.Puntualidad);
            Texto(hoja.Cell(fila, 11), r.Origen);
            Texto(hoja.Cell(fila, 12), r.Observaciones);
            Texto(hoja.Cell(fila, 13), r.Oficina);
            fila++;
        }

        if (fila > 2)
        {
            hoja.Range(2, 4, fila - 1, 4)
                .Style.DateFormat.Format = "dd/mm/yyyy";

            foreach (int c in new[] { 5, 6, 7, 8 })
            {
                hoja.Range(2, c, fila - 1, c)
                    .Style.NumberFormat.Format = "hh:mm:ss";
            }

            hoja.Range(2, 9, fila - 1, 9)
                .Style.NumberFormat.Format = "[h]:mm";

            hoja.Range(1, 1, fila - 1, 13).SetAutoFilter();
        }

        hoja.Columns(1, 11).AdjustToContents(10, 42);
        hoja.Column(12).Width = 78;
        hoja.Column(13).Width = 35;
        hoja.Column(13).Style.Alignment.WrapText = true;
        hoja.Column(1).Width = 38;
        hoja.Column(2).Width = 22;
        hoja.Column(10).Width = 24;

        foreach (int c in new[] { 5, 6, 7, 8 })
            hoja.Column(c).Width = 15;

        hoja.Column(9).Width = 19;

        if (fila > 2)
            hoja.Rows(2, fila - 1).AdjustToContents();

        using var ms = new MemoryStream();
        libro.SaveAs(ms);

        return File(
            ms.ToArray(),
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            $"INTRANET_Asistencia_{desde:yyyyMMdd}_{hasta:yyyyMMdd}.xlsx");

        // =========================================================
        // FUNCIONES AUXILIARES
        // =========================================================

        static void Encabezado(
            IXLWorksheet h,
            string[] cols)
        {
            for (int i = 0; i < cols.Length; i++)
                h.Cell(1, i + 1).Value = cols[i];

            var r = h.Range(1, 1, 1, cols.Length);

            r.Style.Font.Bold = true;
            r.Style.Font.FontColor = XLColor.White;
            r.Style.Fill.BackgroundColor =
                XLColor.FromHtml("#21166B");

            h.SheetView.FreezeRows(1);
        }

        static void Texto(
            IXLCell c,
            string? v)
        {
            var t = v ?? "";

            if (t.Length > 32000)
                t = t[..32000];

            if (t.TrimStart() is { Length: > 0 } x &&
                "=+-@".Contains(x[0]))
            {
                t = "'" + t;
            }

            c.SetValue(t);
            c.Style.NumberFormat.Format = "@";
        }

        static void Color(
            IXLCell c,
            string estado)
        {
            var colores =
                estado.StartsWith("A tiempo", StringComparison.Ordinal)
                    ? ("#E6F5EC", "#167347")
                    : (estado == "Retardo" || estado.Contains("potencial"))
                        ? ("#FCE8E8", "#B42318")
                        : estado is "Por revisar"
                            ? ("#FFF3D6", "#986500")
                            : estado == "Sin checadas"
                                ? ("#E8F0FA", "#29527A")
                                : ("#F0F0F3", "#62626D");

            c.Style.Fill.BackgroundColor =
                XLColor.FromHtml(colores.Item1);

            c.Style.Font.FontColor =
                XLColor.FromHtml(colores.Item2);
        }
    }
    private sealed record FilaReporteAsistencia(
        string Colaborador, string Identidad, string Area, DateTime Fecha,
        TimeSpan? Entrada, TimeSpan? SalidaComer, TimeSpan? RegresoComer, TimeSpan? Salida,
        double? HorasDias, string Puntualidad, string Origen, string Observaciones, string Oficina);

    private async Task<List<FilaReporteAsistencia>> ConstruirReporteAsistenciaAsync(
        DateTime desde, DateTime hasta, string? empleado, string? departamento, string? buscar,
        RelojEvaluacionAsistenciaUnificadaService evaluador,
        RelojClasificacionMovimientosService clasificador, CancellationToken ct)
    {
        var marcas = await ConsultaChecadasUnificadas(
            desde, hasta, empleado, departamento, null).ToListAsync(ct);

        var catalogo = await RelojCatalogoIntegral.CargarAsync(
            _db, desde, hasta, ct);

        // El cierre administrativo se identifica por la auditoría, jamás
        // por una checada artificial. Consultar una sola vez por reporte.
        var zonaCierre = TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City");
        var desdeUtc = TimeZoneInfo.ConvertTimeToUtc(
            DateTime.SpecifyKind(desde.Date, DateTimeKind.Unspecified), zonaCierre);
        var hastaUtc = TimeZoneInfo.ConvertTimeToUtc(
            DateTime.SpecifyKind(hasta.Date.AddDays(1), DateTimeKind.Unspecified), zonaCierre);
        var cierres = await _db.RC_Jornadas.AsNoTracking()
            .Where(j => j.Modalidad == "Remoto" &&
                j.InicioUtc >= desdeUtc && j.InicioUtc < hastaUtc &&
                _db.RC_Auditoria.Any(a => a.JornadaId == j.Id &&
                    a.Accion == "HO_CIERRE_AUTOMATICO"))
            .Select(j => new {
                j.EmpleadoId,
                j.InicioUtc,
                j.Estado,
                SinSalida = _db.RC_Auditoria.Any(a => a.JornadaId == j.Id &&
                    a.Accion == "HO_CIERRE_AUTOMATICO" &&
                    a.CodigoDetalle == RelojCierreAutomaticoService.Motivo)
            })
            .ToListAsync(ct);
        var cierresPorDia = cierres.ToLookup(j => (j.EmpleadoId,
            TimeZoneInfo.ConvertTimeFromUtc(
                DateTime.SpecifyKind(j.InicioUtc, DateTimeKind.Utc), zonaCierre).Date));

        bool IncluirMarca(ChecadaUnificadaFila m) =>
            m.Fuente == "BIOTIME"
                ? catalogo.IncluirBioTime(
                    m.Codigo, m.FechaHora.Date, m.EmpleadoId)
                : m.EmpleadoId is int id && catalogo.IncluirDigital(id);

        marcas = marcas.Where(IncluirMarca).ToList();

        // Solo generar jornadas cuando existan movimientos reales.
        // No incorporar automaticamente empleados del catalogo.
        var grupos = marcas
            .GroupBy(x => (
                Clave: x.ClavePersona.ToUpperInvariant(),
                Fecha: x.FechaHora.Date))
            .ToDictionary(g => g.Key, g => g.ToList());

        var claves = grupos.Keys
            .OrderBy(
                k => grupos[k][0].Nombre,
                StringComparer.Create(
                    CultureInfo.GetCultureInfo("es-MX"), true))
            .ThenBy(k => k.Clave)
            .ThenBy(k => k.Fecha)
            .ToList();

        if (claves.Count > 1048575)
            throw new ArgumentException(
                "El reporte excede el límite de filas de una hoja de Excel (1,048,575 jornadas más encabezado).");

        var filas = new List<FilaReporteAsistencia>();

        foreach (var k in claves)
        {
            ct.ThrowIfCancellationRequested();

            var dia = k.Fecha;
            var registros = grupos[k];

            var idCatalogo = registros.FirstOrDefault()?.EmpleadoId;

            bool bajaActual =
                idCatalogo is int idBaja &&
                catalogo.Empleados.TryGetValue(
                    idBaja, out var empBaja) &&
                !empBaja.Activo;

            bool tecnico =
                idCatalogo is int idTecnico &&
                catalogo.EsTecnico(idTecnico);

            bool excluirDigital = tecnico || bajaActual;

            // Mantener el comportamiento original para filtros
            // especificos de empleado o departamento.
            if (!string.IsNullOrWhiteSpace(empleado) ||
                !string.IsNullOrWhiteSpace(departamento))
            {
                var clave = registros[0].ClavePersona;

                registros = await ConsultaChecadasUnificadas(
                        dia, dia, null, null, null)
                    .Where(x => x.ClavePersona == clave)
                    .ToListAsync(ct);
            }

            registros = registros.Where(IncluirMarca).ToList();

            // Conservar marcas biométricas históricas de empleados
            // deshabilitados sin atribuirles evaluación laboral.
            if (excluirDigital)
            {
                if (registros.All(x => x.Fuente != "BIOTIME"))
                    continue;

                registros = registros
                    .Where(x => x.Fuente == "BIOTIME")
                    .ToList();
            }

            // Nunca generar una jornada vacia.
            if (registros.Count == 0)
                continue;

            // Orden cronologico para la representacion.
            registros = registros
                .OrderBy(x => x.FechaHora)
                .ThenBy(x => x.Fuente)
                .ThenBy(x => x.Id)
                .ToList();

            var primero = registros[0];

            var contexto =
                primero.EmpleadoId is int idContextoMarca &&
                !bajaActual &&
                !tecnico
                    ? await evaluador.EvaluarDiaAsync(
                        idContextoMarca, dia, ct)
                    : null;

            var vistas = await PrepararMarcasAsync(
                registros, evaluador, clasificador, ct, contexto);

            // =====================================================
            // RESPALDO VISUAL PARA TRES MOVIMIENTOS BIOTIME
            // =====================================================
            // Ejemplo:
            // 07:56:06 Entrada
            // 14:02:33 Salida a comer (propuesta)
            // 14:58:32 Regreso de comer (propuesta)
            //
            // No modifica las marcas originales, la BD, la
            // clasificación confirmada ni las incidencias.
            // =====================================================

            var marcasOrdenadas = vistas
                .OrderBy(x => x.Marca.FechaHora)
                .ThenBy(x => x.Marca.Id)
                .ToList();

            bool secuenciaTresMarcas =
                marcasOrdenadas.Count == 3 &&
                marcasOrdenadas.All(
                    x => x.Marca.Fuente == "BIOTIME") &&
                marcasOrdenadas[0].Tipo == "Entrada" &&
                marcasOrdenadas[1].Tipo == "SinClasificar" &&
                marcasOrdenadas[2].Tipo == "SinClasificar";

            bool contextoCompatible =
                contexto == null ||
                (
                    contexto.Estado != "ConflictoMovimientos" &&
                    contexto.ResolucionesAplicadas == 0 &&
                    contexto.MovimientosExcluidosPorResolucion == 0 &&
                    !contexto.Movimientos.Any(x => x.Confirmado)
                );

            if (secuenciaTresMarcas && contextoCompatible)
            {
                var horaEntrada =
                    marcasOrdenadas[0].Marca.FechaHora;

                var horaSalidaComer =
                    marcasOrdenadas[1].Marca.FechaHora;

                var horaRegresoComer =
                    marcasOrdenadas[2].Marca.FechaHora;

                var duracionComida =
                    horaRegresoComer - horaSalidaComer;

                bool horarioComidaPlausible =
                    horaEntrada < horaSalidaComer &&
                    horaSalidaComer < horaRegresoComer &&
                    horaSalidaComer.TimeOfDay >=
                        TimeSpan.FromHours(11) &&
                    horaSalidaComer.TimeOfDay <=
                        TimeSpan.FromHours(16) &&
                    duracionComida >=
                        TimeSpan.FromMinutes(20) &&
                    duracionComida <=
                        TimeSpan.FromMinutes(150);

                if (horarioComidaPlausible)
                {
                    vistas = marcasOrdenadas
                        .Select((marca, indice) => indice switch
                        {
                            1 => marca with
                            {
                                Tipo = "SalidaComer",
                                Cumplimiento = "Por revisar",
                                Propuesta = true,
                                Motivo =
                                    "Salida a comer propuesta por secuencia biométrica."
                            },

                            2 => marca with
                            {
                                Tipo = "RegresoComer",
                                Cumplimiento = "Por revisar",
                                Propuesta = true,
                                Motivo =
                                    "Regreso de comer propuesto por secuencia biométrica."
                            },

                            _ => marca
                        })
                        .ToList();
                }
            }

            // =====================================================
            // DATOS GENERALES DE LA JORNADA
            // =====================================================

            var identidad = Identidad(excluirDigital ? null : primero.EmpleadoId,
                registros.Where(x => x.Fuente == "BIOTIME").Select(x => x.Codigo));
            if (!string.IsNullOrWhiteSpace(buscar) &&
                !(primero.Nombre ?? "").Contains(buscar, StringComparison.OrdinalIgnoreCase) &&
                !identidad.Contains(buscar, StringComparison.OrdinalIgnoreCase))
                continue;

            // =====================================================
            // COLUMNAS DE CHECADAS
            // =====================================================

            var seleccion = TiposReporte
                .Select(tipo => vistas.SingleOrDefault(
                    m => m.Tipo == tipo))
                .ToArray();

            // =====================================================
            // PUNTUALIDAD
            // =====================================================

            string puntualidad =
                seleccion[0]?.Cumplimiento ??
                (
                    vistas.All(x => x.Cumplimiento == "Sin evaluar")
                        ? "Sin evaluar"
                        : "Por revisar"
                );

            puntualidad =
                puntualidad.Replace(" (propuesto)", "");

            if (bajaActual ||
                tecnico ||
                !primero.EmpleadoId.HasValue ||
                vistas.All(x => x.Cumplimiento == "Sin evaluar"))
            {
                puntualidad = "Sin evaluar";
            }
            else if (
                puntualidad != "A tiempo" &&
                puntualidad != "Retardo potencial")
            {
                puntualidad = "Por revisar";
            }

            bool referencia = false;
            bool calculoVisual = vistas.Any(x => x.Propuesta);

            bool completa =
                seleccion.All(x => x != null) &&
                Enumerable.Range(1, 3).All(
                    i => seleccion[i]!.Marca.FechaHora >
                         seleccion[i - 1]!.Marca.FechaHora);

            if (contexto != null &&
                contexto.ContextoTH == null &&
                primero.EmpleadoId is int idTH)
            {
                contexto.ContextoTH = await HttpContext
                    .RequestServices
                    .GetRequiredService<RelojAsistenciaContextoTHService>()
                    .ObtenerAsync(idTH, dia, ct);
            }

            bool contextoSeguro =
                primero.EmpleadoId == null ||
                (
                    contexto?.ContextoTH is { } th &&
                    !th.TieneSolicitudesAusencia &&
                    !th.RequiereRevisionTH &&
                    !th.HomeOfficeAutorizado &&
                    th.Autorizaciones.All(a =>
                        string.Equals(
                            a.Estado,
                            "Aprobada",
                            StringComparison.OrdinalIgnoreCase)) &&
                    contexto.Estado != "ConflictoMovimientos" &&
                    contexto.ResolucionesAplicadas == 0 &&
                    contexto.MovimientosExcluidosPorResolucion == 0
                );

            bool fuenteCompatible =
                contexto?.PermiteEvaluacionLaboral != true ||
                contexto.Movimientos
                    .Select(m => (
                        m.Fuente,
                        Hora: m.FechaHoraMexico))
                    .OrderBy(m => m.Fuente)
                    .ThenBy(m => m.Hora)
                    .SequenceEqual(
                        registros
                            .Select(m => (
                                m.Fuente,
                                Hora: m.FechaHora))
                            .OrderBy(m => m.Fuente)
                            .ThenBy(m => m.Hora));

            bool corto =
                dia.DayOfWeek == DayOfWeek.Friday &&
                seleccion[0] is { } entradaCorta &&
                entradaCorta.Marca.FechaHora.TimeOfDay >=
                    TimeSpan.FromHours(6) &&
                entradaCorta.Marca.FechaHora.TimeOfDay <
                    new TimeSpan(8, 16, 0) &&
                seleccion[1] == null &&
                seleccion[2] == null &&
                (
                    seleccion[3] == null ||
                    (
                        seleccion[3]!.Marca.FechaHora.TimeOfDay >=
                            new TimeSpan(14, 45, 0) &&
                        seleccion[3]!.Marca.FechaHora.TimeOfDay <
                            new TimeSpan(16, 30, 0)
                    )
                ) &&
                (
                    contexto == null ||
                    !contexto.PermiteEvaluacionLaboral ||
                    contexto.HorarioId is (1 or 4)
                ) &&
                vistas.All(m =>
                    m.Marca.FechaHora.TimeOfDay <
                        TimeSpan.FromHours(12) ||
                    (
                        seleccion[3] != null &&
                        Math.Abs(
                            (m.Marca.FechaHora -
                             seleccion[3]!.Marca.FechaHora)
                            .TotalMinutes) <= 5
                    ));

            bool cortoCompleto =
                corto &&
                seleccion[3] != null &&
                seleccion[3]!.Marca.FechaHora >
                    seleccion[0]!.Marca.FechaHora;

            TimeSpan? limiteUsado = null;

            if ((puntualidad is "Por revisar" or "Sin evaluar") &&
                !bajaActual &&
                !tecnico &&
                contextoSeguro &&
                fuenteCompatible &&
                seleccion[0] is { } entradaReporte &&
                contexto?.Estado != "NoLaborable")
            {
                if (contexto?.PermiteEvaluacionLaboral == true &&
                    contexto.LimiteRetardo.HasValue)
                {
                    limiteUsado = corto
                        ? new TimeSpan(8, 16, 0)
                        : contexto.LimiteRetardo;
                }
                else if (
                    contexto?.PermiteEvaluacionLaboral != true &&
                    dia.DayOfWeek is not
                        (DayOfWeek.Saturday or DayOfWeek.Sunday))
                {
                    limiteUsado = corto
                        ? new TimeSpan(8, 16, 0)
                        : new TimeSpan(9, 16, 0);

                    referencia = true;
                }

                if (limiteUsado.HasValue)
                {
                    puntualidad =
                        entradaReporte.Marca.FechaHora.TimeOfDay <
                        limiteUsado.Value
                            ? "A tiempo"
                            : "Retardo potencial";
                }
            }

            if (puntualidad == "Sin evaluar" &&
                !bajaActual &&
                !tecnico)
            {
                puntualidad = "Por revisar";
            }

            if (contexto?.Estado == "NoLaborable")
                puntualidad = "Por revisar";

            if (!contextoSeguro &&
                calculoVisual &&
                !bajaActual &&
                !tecnico)
            {
                puntualidad = "Por revisar";
            }



            // Una entrada sin salida definitiva exige revisión,
            // aunque haya sido puntual o tenga retardo potencial.
            // Conservar la evaluación previa para las observaciones.
            bool entradaSinSalida =
                seleccion[0] != null && seleccion[3] == null;

            var puntualidadOriginal = puntualidad;

            if (entradaSinSalida)
                puntualidad = "Por revisar";

            // =====================================================
            // HORAS REGISTRADAS
            // =====================================================
            // Duración bruta entre entrada y salida definitiva.
            // No descontar comida ni exigir sus dos movimientos.
            // Aplica a cualquier origen, horario o estado de revisión.
            // =====================================================

            bool horasCalculadas = false;
            bool salidaAnteriorEntrada = false;
            double? horasDias = null;

            if (seleccion[0] is { } entradaHoras &&
                seleccion[3] is { } salidaHoras)
            {
                var tiempo = salidaHoras.Marca.FechaHora -
                             entradaHoras.Marca.FechaHora;

                if (tiempo >= TimeSpan.Zero)
                {
                    horasDias = tiempo.TotalDays;
                    horasCalculadas = true;
                }
                else
                {
                    // Evitar duraciones negativas sin inventar otra fecha.
                    salidaAnteriorEntrada = true;
                    puntualidad = "Por revisar";
                }
            }

            // =====================================================
            // ORIGEN
            // =====================================================

            var origen =
                registros.Select(x => x.Fuente).Distinct().Count() > 1
                    ? "Mixto"
                    : registros[0].Fuente == "BIOTIME"
                        ? "Biométrico"
                        : "Reloj Checador";

            // =====================================================
            // OBSERVACIONES Y TRAZABILIDAD
            // =====================================================

            var notas = new List<string>();

            if (!excluirDigital && primero.EmpleadoId is int idCierre &&
                registros.Any(x => x.Fuente == "INTRANET"))
            {
                foreach (var cierre in cierresPorDia[(idCierre, dia)])
                {
                    if (cierre.Estado == "EnRevision")
                    {
                        puntualidad = "Por revisar";
                        notas.Add(cierre.SinSalida
                            ? "Cierre automático administrativo por omisión de salida digital. Pendiente de regularización por TH; no se generó una checada de salida."
                            : "Cierre automático administrativo por inconsistencia de jornada. Pendiente de regularización por TH.");
                    }
                    else
                    {
                        notas.Add("Antecedente de cierre automático administrativo; consultar auditoría.");
                    }
                }
            }

            if (horasCalculadas)
            {
                notas.Add(
                    "Horas registradas: tiempo entre entrada y salida, " +
                    "sin descontar comida; no equivale a horas efectivas.");
            }

            if (salidaAnteriorEntrada)
            {
                notas.Add(
                    "La salida es anterior a la entrada; " +
                    "no se puede calcular una duración válida.");
            }

            if (entradaSinSalida)
            {
                notas.Add(
                    "Jornada incompleta: existe registro de entrada, " +
                    "pero falta la checada de salida definitiva.");

                if (puntualidadOriginal == "Retardo potencial" &&
                    !limiteUsado.HasValue)
                {
                    notas.Add("Entrada posterior a la tolerancia.");
                }
            }

            if (bajaActual)
                notas.Add(
                    "Empleado INTRANET deshabilitado; historial BioTime.");

            if (tecnico)
                notas.Add(
                    "Cuenta técnica; historial BioTime.");

            if (!primero.EmpleadoId.HasValue)
                notas.Add("Identidad sin vínculo.");

            if (referencia)
            {
                notas.Add(
                    "Puntualidad informativa: horario General de referencia " +
                    (corto
                        ? "08:00 (viernes corto candidato)."
                        : "09:00.") +
                    " No genera incidencias.");
            }
            else if (limiteUsado.HasValue)
            {
                notas.Add(
                    "Puntualidad preliminar según horario individual.");
            }

            if (contexto?.Estado == "NoLaborable")
                notas.Add(
                    "Marcas en día no laborable; verificar autorización.");

            if (!contextoSeguro)
                notas.Add(
                    "Revisar permisos, contexto TH o conciliación.");

            if (!fuenteCompatible)
                notas.Add(
                    "Diferencia entre marcas originales y normalizadas; revisar.");

            if (calculoVisual)
                notas.Add("Movimientos estimados por secuencia.");

            if (horasCalculadas &&
                (calculoVisual ||
                 corto ||
                 !completa ||
                 contexto?.Estado == "ConflictoMovimientos" ||
                 !fuenteCompatible ||
                 !contextoSeguro))
            {
                notas.Add(
                    "Horas registradas estimadas; no acreditadas laboralmente.");
            }

            if (corto)
            {
                notas.Add(
                    "Viernes corto candidato; confirmar autorización, guardia y TIME." +
                    (cortoCompleto ? "" : " Salida pendiente."));
            }
            else if (!completa)
            {
                var faltantes = TiposReporte
                    .Where((t, i) => seleccion[i] == null)
                    .Select(t => t switch
                    {
                        "Entrada" => "entrada",
                        "SalidaComer" => "comida",
                        "RegresoComer" => "regreso",
                        _ => "salida"
                    });

                notas.Add(
                    "Sin identificar: " +
                    string.Join(", ", faltantes) + ".");
            }

            if (puntualidadOriginal == "Retardo potencial" &&
                limiteUsado.HasValue &&
                seleccion[0] != null)
            {
                notas.Add(
                    "Entrada posterior a tolerancia (límite " +
                    limiteUsado.Value.ToString(@"hh\:mm") + ").");
            }

            var extras = vistas
                .Where(x => x.Tipo == "SinClasificar")
                .Select(x => x.Marca.FechaHora.ToString("HH:mm:ss"))
                .ToList();

            if (extras.Count > 0)
            {
                notas.Add(
                    "Marcas adicionales (" +
                    extras.Count +
                    "): " +
                    string.Join(", ", extras) + ".");
            }

            notas.Add(
                "Marcas originales (" +
                registros.Count +
                "): " +
                string.Join(
                    "; ",
                    registros
                        .OrderBy(x => x.FechaHora)
                        .ThenBy(x => x.Fuente)
                        .ThenBy(x => x.Id)
                        .Select(x =>
                            $"{x.FechaHora:HH:mm:ss} {x.Fuente} ID:{x.Id} ({x.Estado})")));

            var textoNotas = string.Join(
                " | ", notas.Distinct());

            if (textoNotas.Length > 31000)
            {
                throw new ArgumentException(
                    "Una jornada contiene demasiado detalle para una celda de Excel. Consulta sus marcas originales en el módulo.");
            }



            var ubicaciones = registros
                .Select(x => x.Oficina)
                .Where(x => !string.IsNullOrWhiteSpace(x))
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderBy(x => x)
                .ToList();

            filas.Add(new FilaReporteAsistencia(
                primero.Nombre ?? "", identidad, primero.Departamento ?? "", dia,
                seleccion[0]?.Marca.FechaHora.TimeOfDay,
                seleccion[1]?.Marca.FechaHora.TimeOfDay,
                seleccion[2]?.Marca.FechaHora.TimeOfDay,
                seleccion[3]?.Marca.FechaHora.TimeOfDay,
                horasDias, puntualidad == "Retardo potencial" ? "Retardo" : puntualidad, origen, textoNotas,
                ubicaciones.Count > 0 ? string.Join(" | ", ubicaciones) : "Oficina no identificada"));
        }
        return filas;

        static string Identidad(
            int? id,
            IEnumerable<string> codigos)
        {
            var bt = string.Join(
                ", ",
                codigos
                    .Where(x => !string.IsNullOrWhiteSpace(x))
                    .Distinct(StringComparer.OrdinalIgnoreCase)
                    .Select(x => "BT:" + x));

            return string.Join(
                " / ",
                new[]
                {
                    id.HasValue
                        ? "RC:" +
                          id.Value.ToString(CultureInfo.InvariantCulture)
                        : "",
                    bt
                }.Where(x => x.Length > 0));
        }

    }
}
