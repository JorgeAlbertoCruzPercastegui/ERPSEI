
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using ERPSEI.Data.Entities.TalentoHumano;

namespace ERPSEI.Models.TalentoHumano
{
    public sealed class CapturaSolicitudTHInput : IValidatableObject
    {
        [Required(ErrorMessage = "Selecciona un trámite.")]
        public TipoSolicitudTH Tipo { get; set; }

        [StringLength(300)]
        public string? Proposito { get; set; }

        [Range(1, 12, ErrorMessage = "Selecciona un mes válido.")]
        public int? Mes { get; set; }

        [Range(2020, 2100, ErrorMessage = "Selecciona un año válido.")]
        public int? Anio { get; set; }

        [StringLength(60)]
        public string? TipoConsulta { get; set; }

        [StringLength(1000)]
        public string? Observaciones { get; set; }

        [Range(
            typeof(decimal),
            "0.01",
            "99999999.99",
            ErrorMessage = "Ingresa un monto mayor a cero.")]
        public decimal? MontoSolicitado { get; set; }

        [StringLength(500)]
        public string? Motivo { get; set; }

        [StringLength(100)]
        public string? TipoGestion { get; set; }

        [StringLength(1000)]
        public string? Descripcion { get; set; }

        public IEnumerable<ValidationResult> Validate(
            ValidationContext validationContext)
        {
            if (!Enum.IsDefined(typeof(TipoSolicitudTH), Tipo))
            {
                yield return new ValidationResult(
                    "El trámite seleccionado no es válido.",
                    new[] { nameof(Tipo) });

                yield break;
            }

            switch (Tipo)
            {
                case TipoSolicitudTH.ConstanciaLaboral:

                    if (string.IsNullOrWhiteSpace(Proposito))
                    {
                        yield return Requerido(
                            nameof(Proposito),
                            "Indica el propósito de la constancia.");
                    }

                    break;

                case TipoSolicitudTH.DesgloseNomina:
                case TipoSolicitudTH.ComprobanteNominaCFDI:

                    if (!Mes.HasValue)
                    {
                        yield return Requerido(
                            nameof(Mes),
                            "Selecciona el mes solicitado.");
                    }

                    if (!Anio.HasValue)
                    {
                        yield return Requerido(
                            nameof(Anio),
                            "Selecciona el año solicitado.");
                    }

                    if (Mes.HasValue &&
                        Anio.HasValue &&
                        (Anio.Value > DateTime.Today.Year ||
                         (Anio.Value == DateTime.Today.Year &&
                          Mes.Value > DateTime.Today.Month)))
                    {
                        yield return new ValidationResult(
                            "El periodo no puede ser futuro.",
                            new[] { nameof(Mes), nameof(Anio) });
                    }

                    break;

                case TipoSolicitudTH.VacacionesSaldo:

                    if (string.IsNullOrWhiteSpace(TipoConsulta))
                    {
                        yield return Requerido(
                            nameof(TipoConsulta),
                            "Selecciona el tipo de consulta.");
                    }

                    break;

                case TipoSolicitudTH.Prestamo:
                case TipoSolicitudTH.AnticipoFondoAhorro:

                    if (!MontoSolicitado.HasValue ||
                        MontoSolicitado.Value <= 0)
                    {
                        yield return Requerido(
                            nameof(MontoSolicitado),
                            "Ingresa el monto solicitado.");
                    }

                    if (string.IsNullOrWhiteSpace(Motivo))
                    {
                        yield return Requerido(
                            nameof(Motivo),
                            "Indica el motivo de tu solicitud.");
                    }

                    break;

                case TipoSolicitudTH.CreditoInfonavit:

                    if (string.IsNullOrWhiteSpace(TipoGestion))
                    {
                        yield return Requerido(
                            nameof(TipoGestion),
                            "Selecciona el tipo de gestión.");
                    }

                    if (string.IsNullOrWhiteSpace(Descripcion))
                    {
                        yield return Requerido(
                            nameof(Descripcion),
                            "Describe brevemente tu solicitud.");
                    }

                    break;
            }
        }

        private static ValidationResult Requerido(
            string propiedad,
            string mensaje)
        {
            return new ValidationResult(
                mensaje,
                new[] { propiedad });
        }
    }
}