
using System;

namespace ERPSEI.Data.Entities.TalentoHumano
{
    /// <summary>
    /// Almacena la información específica de cada trámite
    /// solicitado por un colaborador.
    /// </summary>
    public class THDetalleSolicitud
    {
        // Identificador del detalle
        public long Id { get; set; }

        // Relación con la solicitud principal
        public long SolicitudId { get; set; }

        public THSolicitud Solicitud { get; set; } = null!;

        // =========================================
        // CONSTANCIA LABORAL
        // =========================================

        public string? Proposito { get; set; }

        // =========================================
        // NÓMINA Y CFDI
        // =========================================

        public int? Mes { get; set; }

        public int? Anio { get; set; }

        // =========================================
        // SALDO DE VACACIONES
        // =========================================

        public string? TipoConsulta { get; set; }

        public string? Observaciones { get; set; }

        // =========================================
        // PRÉSTAMOS Y FONDO DE AHORRO
        // =========================================

        public decimal? MontoSolicitado { get; set; }

        public string? Motivo { get; set; }

        // =========================================
        // CRÉDITO INFONAVIT
        // =========================================

        public string? TipoGestion { get; set; }

        public string? Descripcion { get; set; }

        // =========================================
        // AUDITORÍA DE REGISTRO
        // =========================================

        public DateTime FechaRegistroUtc { get; set; }
    }
}
