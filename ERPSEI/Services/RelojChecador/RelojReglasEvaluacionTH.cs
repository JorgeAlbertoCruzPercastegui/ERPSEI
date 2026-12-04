using System;
using System.Collections.Generic;

namespace ERPSEI.Services.RelojChecador;

public static class RelojReglasEvaluacionTH
{
    public sealed class DatosJornada
    {
        public TimeSpan? EntradaProgramada { get; set; }
        // Primer minuto de retardo (09:16 para horario ordinario).
        public TimeSpan? LimiteRetardo { get; set; }
        public TimeSpan? SalidaProgramada { get; set; }
        public DateTime? EntradaReal { get; set; }
        public DateTime? SalidaComerReal { get; set; }
        public DateTime? RegresoComerReal { get; set; }
        public DateTime? SalidaReal { get; set; }
        public bool ConflictosSinResolver { get; set; }
        public bool ContextoTHRequiereRevision { get; set; }
        public bool PermisoComidaPorRevisar { get; set; }
    }
    public sealed class Resultado
    {
        public string Puntualidad { get; set; } = "NoEvaluable";
        public string EstadoJornada { get; set; } = "JornadaIncompleta";
        public string EstadoSalida { get; set; } = "NoEvaluable";
        public string EstadoRegresoComida { get; set; } = "NoEvaluable";
        public string IntegridadChecadas { get; set; } = "Incompleta";
        public string CumplimientoHorario { get; set; } = "NoEvaluable";
        public TimeSpan? TiempoTotalRegistrado { get; set; }
        public TimeSpan? TiempoComidaRegistrado { get; set; }
        public TimeSpan? TiempoEfectivoRegistrado { get; set; }
        public int? MinutosRetardoPotencial { get; set; }
        public int? MinutosSalidaAnticipadaPotencial { get; set; }
        public int? MinutosRetardoComidaPotencial { get; set; }
        public bool RequiereRevisionTH { get; set; } = true;
        public bool PermiteCierreAutomatico { get; set; }
        public List<string> Observaciones { get; set; } = new();
    }
    public static Resultado Evaluar(DatosJornada datos)
    {
        ArgumentNullException.ThrowIfNull(datos);
        var r = new Resultado();
        if (datos.ConflictosSinResolver)
        {
            r.EstadoJornada = r.IntegridadChecadas = "RequiereConciliacion";
            r.Observaciones.Add("Existen movimientos duplicados sin resolución administrativa.");
            return r;
        }
        bool entrada = datos.EntradaReal.HasValue, comida = datos.SalidaComerReal.HasValue,
            regreso = datos.RegresoComerReal.HasValue, salida = datos.SalidaReal.HasValue;
        bool cuatro = entrada && comida && regreso && salida;
        bool secuencia = cuatro && datos.EntradaReal!.Value.Date == datos.SalidaReal!.Value.Date &&
            datos.EntradaReal.Value < datos.SalidaComerReal!.Value &&
            datos.SalidaComerReal.Value < datos.RegresoComerReal!.Value && datos.RegresoComerReal.Value < datos.SalidaReal.Value;
        if (!entrada && !comida && !regreso && !salida)
        {
            r.EstadoJornada = r.IntegridadChecadas = "SinMovimientos";
            r.Observaciones.Add("Sin movimientos confirmados; no constituye falta automática.");
        }
        else if (!cuatro) r.Observaciones.Add("Faltan movimientos confirmados; revisar excepciones y jornada en curso.");
        else if (!secuencia)
        {
            r.EstadoJornada = r.IntegridadChecadas = "SecuenciaInconsistente";
            r.Observaciones.Add("Secuencia cronológica inconsistente.");
            return r;
        }
        else
        {
            r.EstadoJornada = "JornadaCompleta"; r.IntegridadChecadas = "Completa";
            r.TiempoTotalRegistrado = datos.SalidaReal!.Value - datos.EntradaReal!.Value;
            r.TiempoComidaRegistrado = datos.RegresoComerReal!.Value - datos.SalidaComerReal!.Value;
            r.TiempoEfectivoRegistrado = r.TiempoTotalRegistrado - r.TiempoComidaRegistrado;
        }
        bool horario = datos.EntradaProgramada.HasValue && datos.LimiteRetardo.HasValue && datos.SalidaProgramada.HasValue;
        if (!horario) return r;
        if (datos.SalidaProgramada!.Value <= datos.EntradaProgramada!.Value || datos.LimiteRetardo!.Value < datos.EntradaProgramada.Value)
        {
            r.EstadoSalida = r.CumplimientoHorario = "RequiereRevisionHorario";
            r.Observaciones.Add("Horario inconsistente o nocturno; requiere evaluación especial."); return r;
        }
        if (entrada)
        {
            var hora = datos.EntradaReal!.Value.TimeOfDay; var limite = datos.LimiteRetardo!.Value;
            r.Puntualidad = hora < limite ? "Puntual" : "RetardoPotencial";
            if (hora >= limite) r.MinutosRetardoPotencial = (int)Math.Floor((hora - limite).TotalMinutes) + 1;
        }
        if (salida)
        {
            var hora = datos.SalidaReal!.Value.TimeOfDay; var esperada = datos.SalidaProgramada.Value;
            r.EstadoSalida = hora < esperada ? "SalidaAnticipadaPotencial" : "SalidaEnHorario";
            if (hora < esperada) r.MinutosSalidaAnticipadaPotencial = (int)Math.Ceiling((esperada - hora).TotalMinutes);
        }
        // POL-TH-04: horario general y recepción. No inferir la comida de horarios especiales.
        bool ordinario = (datos.EntradaProgramada == new TimeSpan(9, 0, 0) || datos.EntradaProgramada == new TimeSpan(8, 45, 0)) && datos.SalidaProgramada == new TimeSpan(18, 0, 0);
        if (regreso && ordinario && !datos.PermisoComidaPorRevisar)
        {
            var hora = datos.RegresoComerReal!.Value.TimeOfDay; var limite = new TimeSpan(15, 6, 0);
            r.EstadoRegresoComida = hora < limite ? "Puntual" : "RetardoPotencial";
            if (hora >= limite) r.MinutosRetardoComidaPotencial = (int)Math.Floor((hora - limite).TotalMinutes) + 1;
        }
        if (r.Puntualidad == "RetardoPotencial") r.Observaciones.Add("Retardo potencial de entrada.");
        if (r.EstadoRegresoComida == "RetardoPotencial") r.Observaciones.Add("Regreso posterior a la tolerancia de comida.");
        if (r.EstadoSalida == "SalidaAnticipadaPotencial") r.Observaciones.Add("Salida anticipada potencial.");
        r.CumplimientoHorario = r.Puntualidad == "RetardoPotencial" || r.EstadoRegresoComida == "RetardoPotencial" || r.EstadoSalida == "SalidaAnticipadaPotencial" ? "DesviacionesPotenciales" : secuencia && r.EstadoRegresoComida != "NoEvaluable" ? "SinDesviacionesDetectadas" : "NoConcluyente";
        if (datos.ContextoTHRequiereRevision) r.Observaciones.Add("Permisos o modalidades requieren revisión contextual TH.");
        if (regreso && r.EstadoRegresoComida == "NoEvaluable") r.Observaciones.Add("Horario de comida especial o permiso pendiente de verificar.");
        return r;
    }
}
