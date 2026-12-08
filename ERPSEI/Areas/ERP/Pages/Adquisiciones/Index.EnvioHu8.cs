using ERPSEI.Data.Entities.Adquisiciones;
using ERPSEI.Data.Entities.Usuarios;
using ERPSEI.Services.Adquisiciones;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // Activar solamente después de integrar la bandeja
        // central, las acciones y las notificaciones HU8.
        private bool FlujoHu8Habilitado => _environment.IsDevelopment();

        private async Task<List<string>>
            ObtenerDestinatariosRevisionInicialHu8Async(
                string solicitanteId)
        {
            var destinatarios =
                await AdquisicionesFlujoHu8
                    .ObtenerAdministradoresCentralesAsync(
                        _context,
                        HttpContext.RequestAborted
                    );

            return destinatarios
                .Where(x => x != solicitanteId)
                .Distinct()
                .ToList();
        }

        private async Task RegistrarEnvioInicialHu8Async(
            AdqSolicitud solicitud,
            AppUser usuarioEjecutor,
            DateTime fecha,
            int? estatusAnterior)
        {
            var ct = HttpContext.RequestAborted;

            var destinatarios =
                await ObtenerDestinatariosRevisionInicialHu8Async(
                    solicitud.UsuarioSolicitanteId
                );

            if (destinatarios.Count == 0)
            {
                throw new InvalidOperationException(
                    "No existe un administrador de Adquisiciones habilitado para revisar esta solicitud."
                );
            }

            if (solicitud.Id <= 0 ||
                solicitud.Eliminado ||
                solicitud.VersionFlujo !=
                    AdquisicionesFlujoHu8.VersionActual ||
                solicitud.EstatusId !=
                    AdquisicionesFlujoHu8.PendienteRevisionInicial)
            {
                throw new InvalidOperationException(
                    "La solicitud no es válida para el envío inicial HU8."
                );
            }

            bool tieneAprobaciones =
                await _context.AdqAprobaciones
                    .AnyAsync(
                        x => x.SolicitudId == solicitud.Id,
                        ct
                    );

            if (tieneAprobaciones)
            {
                throw new InvalidOperationException(
                    "La solicitud contiene aprobaciones previas incompatibles con HU8."
                );
            }

            solicitud.FechaEnvio = fecha;
            solicitud.FechaModificacion = fecha;

            _context.AdqHistorial.Add(
                new AdqHistorial
                {
                    SolicitudId = solicitud.Id,
                    UsuarioId = usuarioEjecutor.Id,

                    TipoEvento =
                        AdquisicionesFlujoHu8.EventoEnvioInicial,

                    Descripcion =
                        "La solicitud fue enviada a Adquisiciones central para su revisión inicial.",

                    EstatusAnteriorId = estatusAnterior,

                    EstatusNuevoId =
                        AdquisicionesFlujoHu8.PendienteRevisionInicial,

                    FechaEvento = fecha,
                    DireccionIp = ObtenerDireccionIp()
                }
            );

            await _context.SaveChangesAsync(ct);

            await CrearNotificacionAdquisicionesAsync(
                destinatarios,

                "Nueva solicitud pendiente de revisión inicial",

                $"La solicitud {solicitud.Folio} - {solicitud.Titulo} requiere la revisión inicial de Adquisiciones.",

                $"/ERP/Adquisiciones?openId={solicitud.Id}",

                usuarioEjecutor.Id
            );
        }
    }
}