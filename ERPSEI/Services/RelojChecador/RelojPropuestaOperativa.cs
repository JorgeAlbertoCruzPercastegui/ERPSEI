using System;
using System.Collections.Generic;
using System.Linq;

namespace ERPSEI.Services.RelojChecador;

public static class RelojPropuestaOperativa
{
    public static readonly string[] Tipos = { "Entrada", "SalidaComer", "RegresoComer", "Salida" };

    public static Dictionary<string, string> ProponerViernesCorto(IEnumerable<(string Id, DateTime Hora)> marcas)
    {
        var ms = marcas.OrderBy(m => m.Hora).ToList();
        if (ms.Count is < 1 or > 2 || ms.Select(m => m.Id).Distinct().Count() != ms.Count ||
            ms[0].Hora.DayOfWeek != DayOfWeek.Friday || ms.Any(m => m.Hora.Date != ms[0].Hora.Date) ||
            ms[0].Hora.TimeOfDay < new TimeSpan(6, 0, 0) || ms[0].Hora.TimeOfDay >= new TimeSpan(8, 16, 0)) return new();
        // Dos marcas matutinas no son entrada/salida. No inventar una salida.
        if (ms.Count == 2 && (ms[1].Hora.TimeOfDay < new TimeSpan(14, 45, 0) || ms[1].Hora.TimeOfDay > new TimeSpan(16, 30, 0))) return new();
        var r = new Dictionary<string, string> { [ms[0].Id] = "Entrada" };
        if (ms.Count == 2) r[ms[1].Id] = "Salida";
        return r;
    }

    public static bool EsCandidatoViernesCorto(RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado e)
    {
        // Solo horarios General y Polanco (IDs 1 y 4); no recepción ni intendencia.
        if (!e.PermiteEvaluacionLaboral || e.HorarioId is not (1 or 4) ||
            e.EntradaProgramada != new TimeSpan(9, 0, 0) || e.SalidaProgramada != new TimeSpan(18, 0, 0) ||
            e.ContextoTH == null || e.ContextoTH.RequiereRevisionTH || e.ContextoTH.TieneSolicitudesAusencia || e.ContextoTH.HomeOfficeAutorizado ||
            e.ContextoTH.Autorizaciones.Any(a => !string.Equals(a.Estado, "Aprobada", StringComparison.OrdinalIgnoreCase)) ||
            e.Estado == "ConflictoMovimientos" || e.ResolucionesAplicadas > 0 || e.MovimientosExcluidosPorResolucion > 0 ||
            e.Movimientos.Any(m => m.Fuente != "BIOTIME" || m.Confirmado)) return false;
        return ProponerViernesCorto(e.Movimientos.Select(m => (m.IdMovimiento, m.FechaHoraMexico))).Count > 0;
    }

    // Una asignación cronológica única, no una confirmación administrativa.
    public static Dictionary<string, string> Proponer(RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado e)
    {
        var vacio = new Dictionary<string, string>();
        if (!e.PermiteEvaluacionLaboral || !e.EntradaProgramada.HasValue || !e.SalidaProgramada.HasValue ||
            e.ContextoTH == null || e.ContextoTH.RequiereRevisionTH || e.ContextoTH.TieneSolicitudesAusencia || e.ContextoTH.HomeOfficeAutorizado || e.ContextoTH.Autorizaciones.Any(a => !string.Equals(a.Estado, "Aprobada", StringComparison.OrdinalIgnoreCase)) ||
            e.Estado == "ConflictoMovimientos" || e.MovimientosExcluidosPorResolucion > 0 || e.ResolucionesAplicadas > 0)
            return vacio;
        var entrada = e.EntradaProgramada.Value; var salida = e.SalidaProgramada.Value;
        // No inferir comida para horarios especiales ni viernes con salida corta.
        if ((entrada != new TimeSpan(9, 0, 0) && entrada != new TimeSpan(8, 45, 0)) || salida != new TimeSpan(18, 0, 0)) return vacio;
        var ms = e.Movimientos.OrderBy(x => x.FechaHoraUtc).ToList();
        if (ms.Count < 1 || ms.Count > 4 || ms.Any(x => x.FechaHoraMexico.Date != e.FechaLocal.Date) || ms.Select(x => x.IdMovimiento).Distinct().Count() != ms.Count) return vacio;
        for (int i = 1; i < ms.Count; i++) if (ms[i].FechaHoraUtc - ms[i - 1].FechaHoraUtc < TimeSpan.FromMinutes(5)) return vacio;
        if (EsCandidatoViernesCorto(e)) return ProponerViernesCorto(ms.Select(m => (m.IdMovimiento, m.FechaHoraMexico)));
        // Para secuencias tempranas parciales ambiguas, no elegir una modalidad.
        if (e.FechaLocal.DayOfWeek == DayOfWeek.Friday && ms[0].FechaHoraMexico.TimeOfDay < new TimeSpan(8, 16, 0) && ms.Count < 4 && e.HorarioId is (1 or 4)) return vacio;
        var soluciones = new List<int[]>(); var asignacion = new int[ms.Count];
        bool Compatible(int i, int t)
        {
            var m = ms[i];
            if (m.Confirmado) return m.ParticipaEnEvaluacion && m.TipoEvaluacion == Tipos[t];
            if (m.Fuente != "BIOTIME") return false;
            var h = m.FechaHoraMexico.TimeOfDay;
            return t switch
            {
                0 => h >= entrada - TimeSpan.FromHours(2) && h <= entrada + TimeSpan.FromHours(2),
                1 => h >= new TimeSpan(12, 30, 0) && h <= new TimeSpan(14, 45, 0),
                2 => h >= new TimeSpan(14, 30, 0) && h <= new TimeSpan(16, 30, 0),
                3 => h >= salida - TimeSpan.FromMinutes(90) && h <= salida + TimeSpan.FromHours(4),
                _ => false
            };
        }
        void Buscar(int i, int anterior)
        {
            if (i == ms.Count)
            {
                int a = Array.IndexOf(asignacion, 1), b = Array.IndexOf(asignacion, 2);
                if (a >= 0 && b >= 0 && (ms[b].FechaHoraUtc - ms[a].FechaHoraUtc < TimeSpan.FromMinutes(20) || ms[b].FechaHoraUtc - ms[a].FechaHoraUtc > TimeSpan.FromHours(2))) return;
                soluciones.Add((int[])asignacion.Clone()); return;
            }
            for (int t = anterior + 1; t < 4; t++) if (Compatible(i, t)) { asignacion[i] = t; Buscar(i + 1, t); }
        }
        Buscar(0, -1);
        if (soluciones.Count == 0) return vacio;
        for (int i = 0; i < ms.Count; i++) if (!ms[i].Confirmado && soluciones.All(s => s[i] == soluciones[0][i])) vacio[ms[i].IdMovimiento] = Tipos[soluciones[0][i]];
        return vacio;
    }

    // Sin horario: hipótesis visual basada en ventanas ordinarias, nunca evaluación TH.
    // Ventanas orientativas, no horarios laborales. Se conserva la regla especial del viernes.
    public static Dictionary<string, string> ProponerSinHorario(IEnumerable<(string Id, DateTime Hora)> marcas)
    {
        var ms = marcas.OrderBy(x => x.Hora).ThenBy(x => x.Id).ToList();
        var resultado = new Dictionary<string, string>();
        if (ms.Count == 0 || ms.Count > 4 || ms.Select(x => x.Id).Distinct().Count() != ms.Count) return resultado;
        var dia = ms[0].Hora.Date;
        if (dia.DayOfWeek is DayOfWeek.Saturday or DayOfWeek.Sunday || ms.Any(x => x.Hora.Date != dia)) return resultado;
        if (dia.DayOfWeek == DayOfWeek.Friday)
        {
            var corto = ProponerViernesCorto(ms);
            if (corto.Count > 0) return corto;
            if (ms[0].Hora.TimeOfDay < new TimeSpan(8, 16, 0) && ms.Count < 4) return resultado;
        }
        for (int i = 1; i < ms.Count; i++)
            if (ms[i].Hora - ms[i - 1].Hora < TimeSpan.FromMinutes(5)) return new();
        var soluciones = new List<int[]>();
        var asignacion = new int[ms.Count];
        bool Compatible(int i, int tipo)
        {
            var hora = ms[i].Hora.TimeOfDay;
            return tipo switch
            {
                0 => hora >= new TimeSpan(6, 0, 0) && hora < new TimeSpan(11, 0, 0),
                1 => hora >= new TimeSpan(12, 30, 0) && hora <= new TimeSpan(14, 45, 0),
                2 => hora >= new TimeSpan(14, 30, 0) && hora <= new TimeSpan(16, 30, 0),
                3 => hora >= new TimeSpan(16, 30, 0) && hora <= new TimeSpan(22, 0, 0),
                _ => false
            };
        }
        void Buscar(int i, int anterior)
        {
            if (i == ms.Count)
            {
                int comida = Array.IndexOf(asignacion, 1), regreso = Array.IndexOf(asignacion, 2);
                if (comida >= 0 && regreso >= 0 && (ms[regreso].Hora - ms[comida].Hora < TimeSpan.FromMinutes(20) || ms[regreso].Hora - ms[comida].Hora > TimeSpan.FromHours(2))) return;
                soluciones.Add((int[])asignacion.Clone());
                return;
            }
            for (int t = anterior + 1; t < 4; t++) if (Compatible(i, t)) { asignacion[i] = t; Buscar(i + 1, t); }
        }
        Buscar(0, -1);
        if (soluciones.Count == 0) return resultado;
        // Mostrar solamente las asignaciones comunes a todas las secuencias compatibles.
        for (int i = 0; i < ms.Count; i++)
            if (soluciones.All(s => s[i] == soluciones[0][i])) resultado[ms[i].Id] = Tipos[soluciones[0][i]];
        return resultado;
    }

    // Respaldo visual: no confirma tipos, no modifica datos y no evalúa puntualidad.
    // Agrupa marcas próximas únicamente para proponer movimientos. Conserva todos los IDs.
    public static Dictionary<string, string> ProponerRespaldoVisual(IEnumerable<(string Id, DateTime Hora)> marcas, bool permiteViernesCorto)
    {
        var ms = marcas.OrderBy(x => x.Hora).ThenBy(x => x.Id, StringComparer.Ordinal).ToList();
        var r = new Dictionary<string, string>();
        if (ms.Count == 0 || ms.Select(x => x.Id).Distinct().Count() != ms.Count || ms.Any(x => x.Hora.Date != ms[0].Hora.Date)) return r;
        // Ventanas exclusivamente visuales; las marcas extraordinarias siguen en el reporte.
        var utiles = ms.Where(x => x.Hora.TimeOfDay >= TimeSpan.FromHours(5) && x.Hora.TimeOfDay <= TimeSpan.FromHours(22)).ToList();
        if (utiles.Count == 0) return r;
        var bloques = new List<List<(string Id, DateTime Hora)>>();
        foreach (var m in utiles)
        {
            if (bloques.Count == 0 || m.Hora - bloques[^1][0].Hora > TimeSpan.FromMinutes(5)) bloques.Add(new());
            bloques[^1].Add(m);
        }
        var primera = utiles[0]; var ultima = utiles[^1];
        bool entrada = primera.Hora.TimeOfDay < TimeSpan.FromHours(12);
        if (entrada) r[primera.Id] = "Entrada";
        var tarde = bloques.Where(b => b[0].Hora.TimeOfDay >= TimeSpan.FromHours(12)).ToList();
        bool viernes = permiteViernesCorto && entrada && primera.Hora.DayOfWeek == DayOfWeek.Friday &&
            primera.Hora.TimeOfDay >= TimeSpan.FromHours(6) && primera.Hora.TimeOfDay < new TimeSpan(8, 16, 0) &&
            tarde.Count <= 1 && (tarde.Count == 0 || ultima.Hora.TimeOfDay >= new TimeSpan(14, 45, 0) && ultima.Hora.TimeOfDay < new TimeSpan(16, 30, 0));
        // Una marca aislada de tarde no basta para afirmar que sea salida.
        bool salida = bloques.Count >= 2 && (ultima.Hora.TimeOfDay >= new TimeSpan(17, 0, 0) || viernes && tarde.Count == 1) &&
            (!entrada || ultima.Hora - primera.Hora >= TimeSpan.FromHours(4));
        if (salida) r[ultima.Id] = "Salida";
        if (!viernes && salida)
        {
            var intermedios = tarde.Where(b => !b.Any(m => m.Id == ultima.Id)).ToList();
            var pares = new List<((string Id, DateTime Hora) A, (string Id, DateTime Hora) B)>();
            for (int i = 0; i < intermedios.Count; i++)
                for (int j = i + 1; j < intermedios.Count; j++)
                {
                    var a = intermedios[i][0]; var b = intermedios[j][0]; var pausa = b.Hora - a.Hora;
                    if (a.Hora.TimeOfDay <= new TimeSpan(16, 0, 0) && b.Hora.TimeOfDay <= new TimeSpan(17, 30, 0) &&
                        pausa >= TimeSpan.FromMinutes(20) && pausa <= TimeSpan.FromHours(2)) pares.Add((a, b));
                }
            if (pares.Count == 1) { r[pares[0].A.Id] = "SalidaComer"; r[pares[0].B.Id] = "RegresoComer"; }
        }
        return r;
    }

    public static Dictionary<string, string> ProponerSoloVista(RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado e)
    {
        if (e.PermiteEvaluacionLaboral || e.Estado != "SinConfiguracion" || e.ResolucionesAplicadas > 0 || e.MovimientosExcluidosPorResolucion > 0 || e.Movimientos.Any(m => m.Confirmado || m.Fuente != "BIOTIME")) return new();
        return ProponerSinHorario(e.Movimientos.Select(m => (m.IdMovimiento, m.FechaHoraMexico)));
    }

    public static RelojReglasEvaluacionTH.Resultado EvaluarVista(RelojEvaluacionAsistenciaUnificadaService.ResultadoUnificado e, Dictionary<string, string> propuestas)
    {
        DateTime? Hora(string tipo)
        {
            var ms = e.Movimientos.Where(m => (m.Confirmado && m.ParticipaEnEvaluacion && m.TipoEvaluacion == tipo) || (propuestas.TryGetValue(m.IdMovimiento, out var t) && t == tipo)).Take(2).ToList();
            return ms.Count == 1 ? ms[0].FechaHoraMexico : null;
        }
        if (EsCandidatoViernesCorto(e) && propuestas.Count > 0)
        {
            var entrada = Hora("Entrada"); var salida = Hora("Salida");
            return new RelojReglasEvaluacionTH.Resultado
            {
                Puntualidad = entrada.HasValue ? "Puntual" : "NoEvaluable",
                EstadoJornada = salida.HasValue ? "ViernesCortoCandidato" : "ViernesCortoEnCurso",
                IntegridadChecadas = salida.HasValue ? "Completa" : "Incompleta",
                EstadoSalida = "NoEvaluable",
                RequiereRevisionTH = true,
                Observaciones = new List<string> { "Posible viernes corto: entrada dentro de tolerancia 08:15. Verificar autorización, puesto, guardia y TIME; salida de las 15:00 no evaluada hasta confirmar beneficio." }
            };
        }
        return RelojReglasEvaluacionTH.Evaluar(new RelojReglasEvaluacionTH.DatosJornada
        {
            EntradaProgramada = e.EntradaProgramada,
            LimiteRetardo = e.LimiteRetardo,
            SalidaProgramada = e.SalidaProgramada,
            EntradaReal = Hora("Entrada"),
            SalidaComerReal = Hora("SalidaComer"),
            RegresoComerReal = Hora("RegresoComer"),
            SalidaReal = Hora("Salida"),
            ConflictosSinResolver = e.Estado == "ConflictoMovimientos",
            PermisoComidaPorRevisar = e.ContextoTH?.TieneSolicitudesAusencia != false,
            ContextoTHRequiereRevision = e.ContextoTH?.RequiereRevisionTH != false
        });
    }
}
