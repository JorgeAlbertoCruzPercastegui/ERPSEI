
using System.Security.Claims;
using ERPSEI.Data.Entities.TalentoHumano;
using ERPSEI.Models.TalentoHumano;

namespace ERPSEI.Services.TalentoHumano
{
    public interface ISolicitudesTHService
    {
        // Método anterior: conservado temporalmente para
        // las pruebas del motor, solo en Development.
        Task<THSolicitud> CrearSolicitudAsync(
            TipoSolicitudTH tipo,
            ClaimsPrincipal usuario,
            CancellationToken cancellationToken = default);

        // Nuevo método: creación definitiva con los datos
        // específicos del trámite.
        Task<THSolicitud> CrearSolicitudConDetalleAsync(
            CapturaSolicitudTHInput captura,
            ClaimsPrincipal usuario,
            CancellationToken cancellationToken = default);
    }
}
