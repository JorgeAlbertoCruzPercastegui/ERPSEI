using ERPSEI.Services.RelojChecador;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.BioTime.Analytics;

public sealed partial class IndexModel
{
    private static readonly string[] TiposReporte = { "Entrada", "SalidaComer", "RegresoComer", "Salida" };
    private sealed record MarcaVista(ChecadaUnificadaFila Marca, string Tipo, string Cumplimiento, bool Propuesta, bool ViernesCorto = false, string Motivo = "");
    private async Task<List<MarcaVista>> PrepararMarcasAsync(List<ChecadaUnificadaFila> marcas,
        RelojEvaluacionAsistenciaUnificadaService evaluador, RelojClasificacionMovimientosService clasificador, CancellationToken ct,
        RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado? evaluacionPrevia = null)
    {
        var orden = marcas.OrderBy(x => x.FechaHora).ThenBy(x => x.Fuente).ThenBy(x => x.Id).ToList();
        if (orden.Count == 0) return new();
        var primero = orden[0]; var dia = primero.FechaHora.Date;
        RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado? ev = evaluacionPrevia;

        if (ev == null && primero.EmpleadoId is int id)
        {
            ev = await evaluador.EvaluarDiaAsync(id, dia, ct);

        }
        bool coincide = ev != null && ev.Movimientos.Count == orden.Count &&
            ev.Movimientos.Select(x => (x.Fuente, x.FechaHoraMexico)).OrderBy(x => x.Fuente).ThenBy(x => x.FechaHoraMexico)
                .SequenceEqual(orden.Select(x => (x.Fuente, FechaHoraMexico: x.FechaHora)).OrderBy(x => x.Fuente).ThenBy(x => x.FechaHoraMexico)) &&
            ev.Movimientos.Where(x => x.Fuente == "BIOTIME").Select(x => x.IdMovimiento).OrderBy(x => x, StringComparer.Ordinal)
                .SequenceEqual(orden.Where(x => x.Fuente == "BIOTIME").Select(x => "BIOTIME:" + x.Id).OrderBy(x => x, StringComparer.Ordinal));
        var propuestas = coincide && ev != null ? RelojPropuestaOperativa.Proponer(ev) : new Dictionary<string, string>();
        if (coincide && ev != null && !ev.PermiteEvaluacionLaboral) propuestas = RelojPropuestaOperativa.ProponerSoloVista(ev);
        if (ev == null && orden.All(x => x.Fuente == "BIOTIME")) propuestas = RelojPropuestaOperativa.ProponerSinHorario(orden.Select(x => ("BIOTIME:" + x.Id, x.FechaHora)));
        bool evaluable = ev?.PermiteEvaluacionLaboral == true;
        var thVista = !evaluable || ev == null ? null : propuestas.Count > 0 ? RelojPropuestaOperativa.EvaluarVista(ev, propuestas) : ev.EvaluacionTH;
        // Sin vínculo: mostrar TODAS las marcas, sin atribuirles horario ni tipo confirmado.
        bool viernesCorto = coincide && ev != null && RelojPropuestaOperativa.EsCandidatoViernesCorto(ev) && propuestas.Count > 0;
        bool viernesSoloVista = !evaluable && dia.DayOfWeek == DayOfWeek.Friday && propuestas.Count > 0 &&
            RelojPropuestaOperativa.ProponerViernesCorto(orden.Select(x => ("BIOTIME:" + x.Id, x.FechaHora))).Count == propuestas.Count;
        var resultado = new List<MarcaVista>();
        foreach (var m in orden)
        {
            var coincidencias = ev?.Movimientos.Where(x => x.Fuente == m.Fuente && x.FechaHoraMexico == m.FechaHora &&
                (m.Fuente != "BIOTIME" || x.IdMovimiento == "BIOTIME:" + m.Id)).Take(2).ToList();
            var confirmado = coincidencias?.Count == 1 ? coincidencias[0] : null;
            string tipo = "SinClasificar"; bool preliminar = false;
            if (confirmado?.Confirmado == true && confirmado.ParticipaEnEvaluacion) tipo = confirmado.TipoEvaluacion;
            else if (m.Fuente == "INTRANET" && m.Validacion == "Validada" && TiposReporte.Contains(m.Estado) && (ev == null || ev.Movimientos.Count == 0)) tipo = m.Estado;
            else if (m.Fuente == "BIOTIME" && propuestas.TryGetValue("BIOTIME:" + m.Id, out var tipoPropuesto))
            { tipo = tipoPropuesto; preliminar = true; }
            string cumplimiento = ev == null ? (tipo == "SinClasificar" ? "Por revisar" : "Sin evaluar") : !evaluable ? "Sin evaluar" : "Por revisar";
            if (coincide && tipo != "SinClasificar" && thVista is { } th && th.IntegridadChecadas != "RequiereConciliacion" && th.IntegridadChecadas != "SecuenciaInconsistente" && ev?.ContextoTH?.TieneSolicitudesAusencia == false && ev.ContextoTH.RequiereRevisionTH == false)
            {
                cumplimiento = tipo switch
                {
                    "Entrada" => th.Puntualidad == "Puntual" ? "A tiempo" : th.Puntualidad == "RetardoPotencial" ? "Retardo potencial" : "Por revisar",
                    "RegresoComer" => th.EstadoRegresoComida == "Puntual" ? "A tiempo" : th.EstadoRegresoComida == "RetardoPotencial" ? "Retardo potencial" : "Por revisar",
                    "Salida" => th.EstadoSalida == "SalidaEnHorario" ? "A tiempo" : th.EstadoSalida == "SalidaAnticipadaPotencial" ? "Salida anticipada potencial" : "Por revisar",
                    "SalidaComer" => "Registrada",
                    _ => "Por revisar"
                };
            }
            if (preliminar && cumplimiento != "Por revisar" && cumplimiento != "Registrada" && cumplimiento != "Sin evaluar") cumplimiento += " (propuesto)";
            string motivo = ev == null ? "Sin vinculación de identidad vigente; no se evalúa el horario." :
                !evaluable ? (string.IsNullOrWhiteSpace(ev.Mensaje) ? "Sin configuración laboral aplicable." : ev.Mensaje) :
                !coincide ? "Las marcas originales no coinciden con las normalizadas." :
                ev.ContextoTH?.TieneSolicitudesAusencia == true || ev.ContextoTH?.RequiereRevisionTH != false ? "Permisos o contexto de TH requieren revisión." :
                ev.Estado == "ConflictoMovimientos" ? "Conflicto de movimientos pendiente de conciliación." : "";
            resultado.Add(new MarcaVista(m, tipo, cumplimiento, preliminar, viernesCorto || viernesSoloVista, motivo));
        }
        // Completar la vista sin alterar confirmaciones ni resoluciones.
        if (orden.All(x => x.Fuente == "BIOTIME") &&
            (ev == null || (ev.ResolucionesAplicadas == 0 && ev.MovimientosExcluidosPorResolucion == 0 &&
            !ev.Movimientos.Any(x => x.Confirmado) && ev.Estado != "ConflictoMovimientos")))
        {
            var visual = RelojPropuestaOperativa.ProponerRespaldoVisual(
                orden.Select(x => ("BIOTIME:" + x.Id, x.FechaHora)),
                ev == null || !ev.PermiteEvaluacionLaboral || ev.HorarioId is (1 or 4));
            var existentes = resultado.Where(x => TiposReporte.Contains(x.Tipo)).ToList();
            bool compatible = existentes.All(x => !visual.TryGetValue("BIOTIME:" + x.Marca.Id, out var t) || t == x.Tipo) &&
                existentes.All(x => !visual.Any(v => v.Value == x.Tipo && v.Key != "BIOTIME:" + x.Marca.Id));
            if (compatible)
            {
                var usados = existentes.Select(x => x.Tipo).ToHashSet();
                var nuevos = resultado.Select(x => x.Tipo == "SinClasificar" && visual.TryGetValue("BIOTIME:" + x.Marca.Id, out var t) && !usados.Contains(t)
                    ? x with
                    {
                        Tipo = t,
                        Propuesta = true,
                        Cumplimiento = evaluable ? "Por revisar" : "Sin evaluar",
                        ViernesCorto = visual.Values.All(v => v is "Entrada" or "Salida") && dia.DayOfWeek == DayOfWeek.Friday &&
                            (ev == null || !ev.PermiteEvaluacionLaboral || ev.HorarioId is (1 or 4)) &&
                            visual.Any(v => v.Value == "Entrada" && orden.Any(m => "BIOTIME:" + m.Id == v.Key && m.FechaHora.TimeOfDay >= TimeSpan.FromHours(6) && m.FechaHora.TimeOfDay < new TimeSpan(8, 16, 0))) &&
                            !visual.Any(v => v.Value == "Salida" && orden.Any(m => "BIOTIME:" + m.Id == v.Key && m.FechaHora.TimeOfDay >= new TimeSpan(16, 30, 0))),
                        Motivo = "Clasificación visual por secuencia; confirmar tipo y horario. Las marcas adicionales se conservan."
                    } : x).ToList();
                var asignados = nuevos.Where(x => TiposReporte.Contains(x.Tipo)).ToList();
                if (asignados.Select(x => Array.IndexOf(TiposReporte, x.Tipo)).SequenceEqual(asignados.Select(x => Array.IndexOf(TiposReporte, x.Tipo)).OrderBy(x => x)) && asignados.Select(x => x.Tipo).Distinct().Count() == asignados.Count)
                    resultado = nuevos;
            }
        }
        // No elegir arbitrariamente entre duplicados o resolver conflictos por posición.
        var duplicados = resultado.Where(x => TiposReporte.Contains(x.Tipo)).GroupBy(x => x.Tipo).Where(g => g.Count() > 1).Select(g => g.Key).ToHashSet();
        return resultado.Select(x => duplicados.Contains(x.Tipo) ? x with { Tipo = "SinClasificar", Cumplimiento = "Por revisar", Propuesta = false } : x).ToList();
    }
}
