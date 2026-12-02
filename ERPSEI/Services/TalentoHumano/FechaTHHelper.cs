
using System;

namespace ERPSEI.Services.TalentoHumano
{
    public static class FechaTHHelper
    {
        private static readonly TimeZoneInfo ZonaMexico =
            ObtenerZonaMexico();

        public static DateTime ConvertirAMexico(DateTime fechaUtc)
        {
            // SQL Server datetime2 no conserva DateTimeKind.
            // Los campos *Utc de Talento Humano se almacenan
            // en UTC, por lo que restablecemos ese indicador.

            DateTime fechaNormalizada =
                DateTime.SpecifyKind(
                    fechaUtc,
                    DateTimeKind.Utc);

            return TimeZoneInfo.ConvertTimeFromUtc(
                fechaNormalizada,
                ZonaMexico);
        }

        public static string Formatear(DateTime fechaUtc)
        {
            return ConvertirAMexico(fechaUtc)
                .ToString("dd/MM/yyyy HH:mm");
        }

        public static string Formatear(DateTime? fechaUtc)
        {
            return fechaUtc.HasValue
                ? Formatear(fechaUtc.Value)
                : "Sin registrar";
        }

        private static TimeZoneInfo ObtenerZonaMexico()
        {
            try
            {
                return TimeZoneInfo.FindSystemTimeZoneById(
                    "America/Mexico_City");
            }
            catch (TimeZoneNotFoundException)
            {
                return TimeZoneInfo.FindSystemTimeZoneById(
                    "Central Standard Time (Mexico)");
            }
        }
    }
}
