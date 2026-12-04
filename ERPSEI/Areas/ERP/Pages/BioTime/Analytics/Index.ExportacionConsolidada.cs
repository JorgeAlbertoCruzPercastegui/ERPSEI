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
        DateTime? fechaInicio, DateTime? fechaFin, string? empleado, string? departamento, bool? excluirBajas,
        [FromServices] RelojEvaluacionAsistenciaUnificadaService evaluador,
        [FromServices] RelojClasificacionMovimientosService clasificador, CancellationToken ct)
    {
        if (!PuedeConsultarChecadasUnificadas()) return Forbid();
        Response.Headers["Cache-Control"] = "no-store";
        if (!FiltrosUnificadosValidos(fechaInicio, fechaFin, empleado, departamento, null)) return BadRequest("Selecciona un periodo y filtros válidos.");
        var desde = fechaInicio!.Value.Date; var hasta = fechaFin!.Value.Date;
        var marcas = await ConsultaChecadasUnificadas(desde, hasta, empleado, departamento, null).ToListAsync(ct);
        var catalogo = await RelojCatalogoIntegral.CargarAsync(_db, desde, hasta, ct);
        bool IncluirMarca(ChecadaUnificadaFila m) => m.Fuente == "BIOTIME" ? catalogo.IncluirBioTime(m.Codigo, m.FechaHora.Date, m.EmpleadoId) : m.EmpleadoId is int id && catalogo.IncluirDigital(id);
        marcas = marcas.Where(IncluirMarca).ToList();
        var grupos = marcas.GroupBy(x => (Clave: x.ClavePersona.ToUpperInvariant(), Fecha: x.FechaHora.Date)).ToDictionary(g => g.Key, g => g.ToList());
        var personas = new Dictionary<(string Clave, DateTime Fecha), RelojCatalogoIntegral.Persona>();
        for (var dia = desde; dia <= hasta; dia = dia.AddDays(1))
        {
            ct.ThrowIfCancellationRequested();
            // En fines de semana solo se exportan jornadas con marcas reales.
            // Los grupos de checadas se incorporan por separado, incluso sin vínculo.
            bool finDeSemana = dia.DayOfWeek is DayOfWeek.Saturday or DayOfWeek.Sunday;
            foreach (var p in catalogo.Personas(dia).Where(p => RelojCatalogoIntegral.CoincideFiltro(p, empleado, departamento)))
            {
                var claveDia = (Clave: p.Clave.ToUpperInvariant(), Fecha: dia);
                if (finDeSemana && !grupos.ContainsKey(claveDia)) continue;
                personas[claveDia] = p;
            }
            if (personas.Count > 1048575) return BadRequest("El reporte excede el límite de filas de una hoja de Excel (1,048,575 jornadas más encabezado).");
        }
        var claves = grupos.Keys.Concat(personas.Keys).Distinct().OrderBy(k => grupos.TryGetValue(k, out var ms) ? ms[0].Nombre : personas[k].Nombre, StringComparer.Create(CultureInfo.GetCultureInfo("es-MX"), true)).ThenBy(k => k.Clave).ThenBy(k => k.Fecha).ToList();
        if (claves.Count > 1048575) return BadRequest("El reporte excede el límite de filas de una hoja de Excel (1,048,575 jornadas más encabezado).");
        using var libro = new XLWorkbook();
        var hoja = libro.AddWorksheet("Asistencia diaria");
        string[] columnas = { "Colaborador", "ID / código", "Área", "Fecha", "Entrada", "Salida a comer", "Regreso de comer", "Salida", "Horas registradas", "Puntualidad", "Origen", "Estado jornada", "Observaciones" };
        Encabezado(hoja, columnas);
        int fila = 2;
        foreach (var k in claves)
        {
            ct.ThrowIfCancellationRequested(); var dia = k.Fecha;
            var registros = grupos.TryGetValue(k, out var grupo) ? grupo : new List<ChecadaUnificadaFila>();
            personas.TryGetValue(k, out var persona);
            // El estado actual no demuestra la fecha histórica de baja.
            var idCatalogo = registros.FirstOrDefault()?.EmpleadoId ?? persona?.EmpleadoId;
            bool bajaActual = idCatalogo is int idBaja && catalogo.Empleados.TryGetValue(idBaja, out var empBaja) && !empBaja.Activo;
            bool tecnico = idCatalogo is int idTecnico && catalogo.EsTecnico(idTecnico);
            bool excluirDigital = tecnico || bajaActual;
            // Por defecto conservar TODAS las marcas; no generar filas vacías de bajas conocidas.
            if (!string.IsNullOrWhiteSpace(empleado) || !string.IsNullOrWhiteSpace(departamento))
            {
                var clave = registros.FirstOrDefault()?.ClavePersona ?? persona!.Clave;
                registros = await ConsultaChecadasUnificadas(dia, dia, null, null, null).Where(x => x.ClavePersona == clave).ToListAsync(ct);
            }
            registros = registros.Where(IncluirMarca).ToList();
            // Excluir bajas de INTRANET por defecto, pero conservar sus marcas BioTime
            // bajo identidad biométrica separada (sin evaluar). La consulta original no se modifica.
            if (excluirDigital)
            {
                if (registros.All(x => x.Fuente != "BIOTIME") && (persona == null || persona.Codigos.Length == 0)) continue;
                registros = registros.Where(x => x.Fuente == "BIOTIME").ToList();
            }
            if ((bajaActual || tecnico) && registros.Count == 0 && (persona == null || persona.Codigos.Length == 0)) continue;
            // Protección adicional después de aplicar los filtros y exclusiones.
            if (registros.Count == 0 && dia.DayOfWeek is (DayOfWeek.Saturday or DayOfWeek.Sunday)) continue;
            if (registros.Count == 0)
            {
                if (persona == null) continue;
                RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado? ev = persona.EmpleadoId is int id && persona.Activo ? await evaluador.EvaluarDiaAsync(id, dia, ct) : null;
                if (ev != null && ev.ContextoTH == null && persona.EmpleadoId is int idContexto)
                    ev.ContextoTH = await HttpContext.RequestServices.GetRequiredService<RelojAsistenciaContextoTHService>().ObtenerAsync(idContexto, dia, ct);
                string puntual = ev?.Estado == "NoLaborable" ? "No aplica" : "Sin checadas";
                Texto(hoja.Cell(fila, 1), persona.Nombre); Texto(hoja.Cell(fila, 2), Identidad(excluirDigital ? null : persona.EmpleadoId, persona.Codigos)); Texto(hoja.Cell(fila, 3), persona.Area); hoja.Cell(fila, 4).Value = dia;
                Texto(hoja.Cell(fila, 10), puntual); Color(hoja.Cell(fila, 10), puntual); Texto(hoja.Cell(fila, 11), "Sin marcas");
                Texto(hoja.Cell(fila, 12), ev?.Estado == "NoLaborable" ? "No laborable (según horario)" : "Sin checadas");
                Texto(hoja.Cell(fila, 13), RelojCatalogoIntegral.NotaSinMarcas(dia, persona.EmpleadoId.HasValue, persona.Activo, persona.Calcula, ev).Replace("Sin checadas de ambas fuentes para la identidad en esta fecha. | ", "").Replace(" | Catálogo y horario actuales; la pertenencia histórica debe confirmarse si hubo cambios.", "")); fila++; continue;
            }
            var primero = registros[0];
            var contexto = primero.EmpleadoId is int idContextoMarca && !bajaActual && !tecnico
                ? await evaluador.EvaluarDiaAsync(idContextoMarca, dia, ct) : null;
            var vistas = await PrepararMarcasAsync(registros, evaluador, clasificador, ct, contexto);
            Texto(hoja.Cell(fila, 1), primero.Nombre); Texto(hoja.Cell(fila, 2), Identidad(excluirDigital ? null : primero.EmpleadoId, registros.Where(x => x.Fuente == "BIOTIME").Select(x => x.Codigo).Concat(persona?.Codigos ?? Array.Empty<string>()))); Texto(hoja.Cell(fila, 3), primero.Departamento); hoja.Cell(fila, 4).Value = dia;
            var seleccion = TiposReporte.Select(tipo => vistas.SingleOrDefault(m => m.Tipo == tipo)).ToArray();
            int[] indices = { 5, 6, 7, 8 };
            for (int i = 0; i < 4; i++) if (seleccion[i] is { } m)
            {
                hoja.Cell(fila, indices[i]).Value = m.Marca.FechaHora.TimeOfDay.TotalDays;
                // Las horas son hechos registrados; el color se reserva para el estado de puntualidad.
            }
            string puntualidad = seleccion[0]?.Cumplimiento ?? (vistas.All(x => x.Cumplimiento == "Sin evaluar") ? "Sin evaluar" : "Por revisar");
            puntualidad = puntualidad.Replace(" (propuesto)", "");
            if (bajaActual || tecnico || !primero.EmpleadoId.HasValue || vistas.All(x => x.Cumplimiento == "Sin evaluar")) puntualidad = "Sin evaluar";
            else if (puntualidad != "A tiempo" && puntualidad != "Retardo potencial") puntualidad = "Por revisar";
            // Evaluación de entrada independiente de la integridad de comida/salida.
            // Solo para este reporte: no se modifican incidencias ni resoluciones.
            bool referencia = false;
            bool calculoVisual = vistas.Any(x => x.Propuesta);
            bool completa = seleccion.All(x => x != null) && Enumerable.Range(1, 3).All(i => seleccion[i]!.Marca.FechaHora > seleccion[i - 1]!.Marca.FechaHora);
            if (contexto != null && contexto.ContextoTH == null && primero.EmpleadoId is int idTH)
                contexto.ContextoTH = await HttpContext.RequestServices.GetRequiredService<RelojAsistenciaContextoTHService>().ObtenerAsync(idTH, dia, ct);
            bool contextoSeguro = primero.EmpleadoId == null || (contexto?.ContextoTH is { } th &&
                !th.TieneSolicitudesAusencia && !th.RequiereRevisionTH && !th.HomeOfficeAutorizado &&
                th.Autorizaciones.All(a => string.Equals(a.Estado, "Aprobada", StringComparison.OrdinalIgnoreCase)) &&
                contexto.Estado != "ConflictoMovimientos" && contexto.ResolucionesAplicadas == 0 && contexto.MovimientosExcluidosPorResolucion == 0);
            bool fuenteCompatible = contexto?.PermiteEvaluacionLaboral != true ||
                contexto.Movimientos.Select(m => (m.Fuente, Hora: m.FechaHoraMexico)).OrderBy(m => m.Fuente).ThenBy(m => m.Hora)
                    .SequenceEqual(registros.Select(m => (m.Fuente, Hora: m.FechaHora)).OrderBy(m => m.Fuente).ThenBy(m => m.Hora));
            bool corto = dia.DayOfWeek == DayOfWeek.Friday && seleccion[0] is { } entradaCorta &&
                entradaCorta.Marca.FechaHora.TimeOfDay >= TimeSpan.FromHours(6) && entradaCorta.Marca.FechaHora.TimeOfDay < new TimeSpan(8, 16, 0) &&
                seleccion[1] == null && seleccion[2] == null && (seleccion[3] == null || seleccion[3]!.Marca.FechaHora.TimeOfDay >= new TimeSpan(14, 45, 0) && seleccion[3]!.Marca.FechaHora.TimeOfDay < new TimeSpan(16, 30, 0)) &&
                (contexto == null || !contexto.PermiteEvaluacionLaboral || contexto.HorarioId is (1 or 4)) &&
                vistas.All(m => m.Marca.FechaHora.TimeOfDay < TimeSpan.FromHours(12) || seleccion[3] != null && Math.Abs((m.Marca.FechaHora - seleccion[3]!.Marca.FechaHora).TotalMinutes) <= 5);
            bool cortoCompleto = corto && seleccion[3] != null && seleccion[3]!.Marca.FechaHora > seleccion[0]!.Marca.FechaHora;
            TimeSpan? limiteUsado = null;
            if ((puntualidad is "Por revisar" or "Sin evaluar") && !bajaActual && !tecnico && contextoSeguro && fuenteCompatible &&
                seleccion[0] is { } entradaReporte && contexto?.Estado != "NoLaborable")
            {
                if (contexto?.PermiteEvaluacionLaboral == true && contexto.LimiteRetardo.HasValue)
                    limiteUsado = corto ? new TimeSpan(8, 16, 0) : contexto.LimiteRetardo;
                else if (contexto?.PermiteEvaluacionLaboral != true && dia.DayOfWeek is not (DayOfWeek.Saturday or DayOfWeek.Sunday))
                { limiteUsado = corto ? new TimeSpan(8, 16, 0) : new TimeSpan(9, 16, 0); referencia = true; }
                if (limiteUsado.HasValue) puntualidad = entradaReporte.Marca.FechaHora.TimeOfDay < limiteUsado.Value ? "A tiempo" : "Retardo potencial";
            }
            if (puntualidad == "Sin evaluar" && !bajaActual && !tecnico) puntualidad = "Por revisar";
            if (contexto?.Estado == "NoLaborable") puntualidad = "Por revisar";
            if (!contextoSeguro && calculoVisual && !bajaActual && !tecnico) puntualidad = "Por revisar";
            Texto(hoja.Cell(fila, 10), puntualidad); Color(hoja.Cell(fila, 10), puntualidad);
            bool horasCalculadas = false;
            if (completa && contexto?.Estado != "ConflictoMovimientos")
            {
                var tiempo = (seleccion[3]!.Marca.FechaHora - seleccion[0]!.Marca.FechaHora) - (seleccion[2]!.Marca.FechaHora - seleccion[1]!.Marca.FechaHora);
                if (tiempo > TimeSpan.Zero) { hoja.Cell(fila, 9).Value = tiempo.TotalDays; horasCalculadas = true; }
            }
            else if (cortoCompleto && contexto?.Estado != "ConflictoMovimientos")
            { hoja.Cell(fila, 9).Value = (seleccion[3]!.Marca.FechaHora - seleccion[0]!.Marca.FechaHora).TotalDays; horasCalculadas = true; }
            Texto(hoja.Cell(fila, 11), registros.Select(x => x.Fuente).Distinct().Count() > 1 ? "Mixto" : registros[0].Fuente == "BIOTIME" ? "Biométrico" : "Reloj Checador");
            var notas = new List<string>();
            if (bajaActual) notas.Add("Empleado INTRANET deshabilitado; historial BioTime.");
            if (tecnico) notas.Add("Cuenta técnica; historial BioTime.");
            if (!primero.EmpleadoId.HasValue) notas.Add("Identidad sin vínculo.");
            if (referencia) notas.Add("Puntualidad informativa: horario General de referencia " + (corto ? "08:00 (viernes corto candidato)." : "09:00.") + " No genera incidencias.");
            else if (limiteUsado.HasValue) notas.Add("Puntualidad preliminar según horario individual.");
            if (contexto?.Estado == "NoLaborable") notas.Add("Marcas en día no laborable; verificar autorización.");
            if (!contextoSeguro) notas.Add("Revisar permisos, contexto TH o conciliación.");
            if (!fuenteCompatible) notas.Add("Diferencia entre marcas originales y normalizadas; revisar.");
            if (calculoVisual) notas.Add("Movimientos estimados por secuencia.");
            if (horasCalculadas && (calculoVisual || corto || !fuenteCompatible || !contextoSeguro)) notas.Add("Horas registradas estimadas; no acreditadas laboralmente.");
            if (corto) notas.Add("Viernes corto candidato; confirmar autorización, guardia y TIME." + (cortoCompleto ? "" : " Salida pendiente."));
            else if (!completa)
            {
                var faltantes = TiposReporte.Where((t, i) => seleccion[i] == null).Select(t => t switch { "Entrada" => "entrada", "SalidaComer" => "comida", "RegresoComer" => "regreso", _ => "salida" });
                notas.Add("Sin identificar: " + string.Join(", ", faltantes) + ".");
            }
            if (puntualidad == "Retardo potencial" && limiteUsado.HasValue && seleccion[0] != null)
                notas.Add("Entrada posterior a tolerancia (límite " + limiteUsado.Value.ToString(@"hh\:mm") + ").");
            var extras = vistas.Where(x => x.Tipo == "SinClasificar").Select(x => x.Marca.FechaHora.ToString("HH:mm:ss")).ToList();
            if (extras.Count > 0) notas.Add("Marcas adicionales (" + extras.Count + "): " + string.Join(", ", extras) + ".");
            // La trazabilidad se conserva en la misma hoja, sin duplicar listas de horas.
            notas.Add("Marcas originales (" + registros.Count + "): " + string.Join("; ", registros.OrderBy(x => x.FechaHora).ThenBy(x => x.Fuente).ThenBy(x => x.Id).Select(x => $"{x.FechaHora:HH:mm:ss} {x.Fuente} ID:{x.Id} ({x.Estado})")));
            var textoNotas = string.Join(" | ", notas.Distinct());
            if (textoNotas.Length > 31000) return BadRequest("Una jornada contiene demasiado detalle para una celda de Excel. Consulta sus marcas originales en el módulo.");
            Texto(hoja.Cell(fila, 13), textoNotas);
            fila++;
        }
        // Mantener una única columna de estado y observaciones, sin perder las marcas originales.
        for (int f = 2; f < fila; f++)
        {
            var estadoFila = hoja.Cell(f, 12).GetString();
            var notaFila = hoja.Cell(f, 13).GetString();
            Texto(hoja.Cell(f, 13), string.Join(" | ", new[] { notaFila, estadoFila is "Sin vinculación" or "Sin evaluar" or "Por revisar" ? "" : estadoFila }.Where(x => !string.IsNullOrWhiteSpace(x)).Distinct()));
        }
        hoja.Column(12).Delete();
        hoja.Cell(1, 12).Value = "Estado / observaciones";
        hoja.Cell(1, 9).Value = "Horas registradas";
        if (fila > 2)
        {
            hoja.Range(2, 4, fila - 1, 4).Style.DateFormat.Format = "dd/mm/yyyy";
            foreach (int c in new[] { 5, 6, 7, 8 }) hoja.Range(2, c, fila - 1, c).Style.NumberFormat.Format = "hh:mm:ss";
            hoja.Range(2, 9, fila - 1, 9).Style.NumberFormat.Format = "[h]:mm";
            hoja.Range(1, 1, fila - 1, 12).SetAutoFilter();
        }
        hoja.Columns(1, 11).AdjustToContents(10, 42);
        hoja.Column(12).Width = 78;
        hoja.Column(12).Style.Alignment.WrapText = true;
        hoja.Column(1).Width = 38;
        hoja.Column(2).Width = 22;
        hoja.Column(10).Width = 24;
        foreach (int c in new[] { 5, 6, 7, 8 }) hoja.Column(c).Width = 15;
        hoja.Column(9).Width = 19;
        if (fila > 2) hoja.Rows(2, fila - 1).AdjustToContents();
        using var ms = new MemoryStream(); libro.SaveAs(ms);
        return File(ms.ToArray(), "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", $"INTRANET_Asistencia_{desde:yyyyMMdd}_{hasta:yyyyMMdd}.xlsx");
        static string Identidad(int? id, IEnumerable<string> codigos)
        {
            var bt = string.Join(", ", codigos.Where(x => !string.IsNullOrWhiteSpace(x)).Distinct(StringComparer.OrdinalIgnoreCase).Select(x => "BT:" + x));
            return string.Join(" / ", new[] { id.HasValue ? "RC:" + id.Value.ToString(CultureInfo.InvariantCulture) : "", bt }.Where(x => x.Length > 0));
        }
        static void Encabezado(IXLWorksheet h, string[] cols)
        {
            for (int i = 0; i < cols.Length; i++) h.Cell(1, i + 1).Value = cols[i];
            var r = h.Range(1, 1, 1, cols.Length); r.Style.Font.Bold = true; r.Style.Font.FontColor = XLColor.White; r.Style.Fill.BackgroundColor = XLColor.FromHtml("#21166B"); h.SheetView.FreezeRows(1);
        }
        static void Texto(IXLCell c, string? v)
        {
            var t = v ?? ""; if (t.Length > 32000) t = t[..32000]; if (t.TrimStart() is { Length: > 0 } x && "=+-@".Contains(x[0])) t = "'" + t; c.SetValue(t); c.Style.NumberFormat.Format = "@";
        }
        static void Color(IXLCell c, string estado)
        {
            var colores = estado.StartsWith("A tiempo", StringComparison.Ordinal) ? ("#E6F5EC", "#167347") : estado.Contains("potencial") ? ("#FCE8E8", "#B42318") : estado is "Por revisar" ? ("#FFF3D6", "#986500") : estado == "Sin checadas" ? ("#E8F0FA", "#29527A") : ("#F0F0F3", "#62626D");
            c.Style.Fill.BackgroundColor = XLColor.FromHtml(colores.Item1); c.Style.Font.FontColor = XLColor.FromHtml(colores.Item2);
        }
    }
}
