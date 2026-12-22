using ERPSEI.Services.Adquisiciones;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // =====================================================
        // HU8 - ESTADOS PERMITIDOS PARA COTIZAR
        // =====================================================

        private static bool EsEstadoCotizacionHu8(
            int estatusId)
        {
            return estatusId ==
                       AdquisicionesFlujoHu8
                           .PendienteRevisionInicial ||
                   estatusId == 5 ||
                   estatusId == 8 ||
                   estatusId == 9;
        }

        // =====================================================
        // HU8 - AUTORIZACIÓN ESPECÍFICA DE COTIZACIONES
        // =====================================================

        private async Task<bool>
            AutorizarCotizacionHu8Async(
                int solicitudId,
                AdquisicionesOperacion operacion,
                int? cotizacionId = null)
        {
            var ct = HttpContext.RequestAborted;

            if (solicitudId <= 0)
            {
                return false;
            }

            var usuario =
                await ObtenerUsuarioActualAsync();

            if (usuario == null)
            {
                return false;
            }

            var alcance =
                await _adquisicionesAlcanceService
                    .ObtenerAlcanceAsync(
                        User,
                        ct
                    );

            if (!alcance.UsuarioValido ||
                alcance.UsuarioId != usuario.Id)
            {
                return false;
            }

            var solicitud =
                await _context.AdqSolicitudes
                    .AsNoTracking()
                    .Where(
                        x =>
                            x.Id == solicitudId &&
                            !x.Eliminado
                    )
                    .Select(
                        x => new
                        {
                            x.Id,
                            x.VersionFlujo,
                            x.EstatusId,
                            x.UsuarioSolicitanteId
                        }
                    )
                    .SingleOrDefaultAsync(ct);

            if (solicitud == null)
            {
                return false;
            }

            // =============================================
            // CONSERVAR AUTORIZACIÓN DEL FLUJO ANTERIOR
            // =============================================

            if (solicitud.VersionFlujo ==
                AdquisicionesFlujoHu8.VersionAnterior)
            {
                return await AutorizarOperacionHu6Async(
                    solicitudId,
                    operacion
                );
            }

            if (solicitud.VersionFlujo !=
                AdquisicionesFlujoHu8.VersionActual)
            {
                return false;
            }

            // =============================================
            // VALIDAR ESTADO DE LA SOLICITUD
            // =============================================

            if (!EsEstadoCotizacionHu8(
                    solicitud.EstatusId))
            {
                return false;
            }

            // =============================================
            // IDENTIFICAR RESPONSABILIDADES
            // =============================================

            bool esSolicitante =
                solicitud.UsuarioSolicitanteId ==
                    usuario.Id;

            bool esAdministradorCentral =
                await AdquisicionesFlujoHu8
                    .EsAdministradorCentralAsync(
                        _context,
                        usuario.Id,
                        ct
                    );

            bool agenteAsignado = !esSolicitante &&
                await AdquisicionesFlujoHu8.EsAgenteElegibleAsync(_context, usuario.Id, ct) &&
                await _context.AdqAsignaciones.AnyAsync(a => a.SolicitudId == solicitud.Id &&
                    a.UsuarioAsignadoId == usuario.Id && a.Activa && a.FechaFin == null, ct) &&
                await _context.AdqSolicitudes.AnyAsync(s => s.Id == solicitud.Id &&
                    s.UsuarioAsignadoId == usuario.Id, ct) &&
                (solicitud.EstatusId == 8 || solicitud.EstatusId == 9);

            if (!esSolicitante && !esAdministradorCentral && !agenteAsignado)
            {
                return false;
            }

            // =============================================
            // VALIDAR PERMISOS ABAC
            // =============================================

            string permisoRequerido =
                operacion switch
                {
                    AdquisicionesOperacion
                        .CrearDocumentacion => "Crear",

                    AdquisicionesOperacion
                        .Gestionar => "Editar",

                    AdquisicionesOperacion
                        .EliminarDocumentacion => "Eliminar",

                    _ => string.Empty
                };

            if (string.IsNullOrWhiteSpace(
                    permisoRequerido))
            {
                return false;
            }

            if (!await TienePermisoAbacAsync(
                    usuario,
                    permisoRequerido))
            {
                return false;
            }

            // =============================================
            // CREACIÓN DE NUEVAS COTIZACIONES
            // =============================================

            if (operacion ==
                AdquisicionesOperacion
                    .CrearDocumentacion)
            {
                return !cotizacionId.HasValue;
            }

            // =============================================
            // EDICIÓN Y ELIMINACIÓN
            // =============================================

            if (!cotizacionId.HasValue ||
                cotizacionId.Value <= 0)
            {
                return false;
            }

            var cotizacion =
                await _context.AdqCotizaciones
                    .AsNoTracking()
                    .Where(
                        x =>
                            x.Id ==
                                cotizacionId.Value &&
                            x.SolicitudId ==
                                solicitud.Id &&
                            !x.Eliminado
                    )
                    .Select(
                        x => new
                        {
                            x.UsuarioCreadorId,
                            x.Finalizada,
                            x.EsPrincipal
                        }
                    )
                    .SingleOrDefaultAsync(ct);

            if (cotizacion == null ||
                cotizacion.Finalizada)
            {
                return false;
            }

            // El solicitante no puede modificar una
            // cotización seleccionada como principal.

            if (esSolicitante &&
                cotizacion.EsPrincipal)
            {
                return false;
            }

            // Adquisiciones central puede complementar
            // cotizaciones de solicitudes ajenas.

            if ((esAdministradorCentral || agenteAsignado) && !esSolicitante)
            {
                return true;
            }

            // El solicitante únicamente puede modificar
            // las cotizaciones que él mismo registró.

            return cotizacion.UsuarioCreadorId ==
                usuario.Id;
        }

        // =====================================================
        // HU8 - CONTROL DE AVANCE DE ETAPA
        // =====================================================

        private async Task<bool>
            PuedeAvanzarEtapaCotizacionHu8Async(
                int solicitudId,
                string usuarioId)
        {
            var ct = HttpContext.RequestAborted;

            var solicitud =
                await _context.AdqSolicitudes
                    .AsNoTracking()
                    .Where(
                        x =>
                            x.Id == solicitudId &&
                            !x.Eliminado
                    )
                    .Select(
                        x => new
                        {
                            x.VersionFlujo,
                            x.EstatusId,
                            x.UsuarioSolicitanteId
                        }
                    )
                    .SingleOrDefaultAsync(ct);

            if (solicitud == null ||
                solicitud.EstatusId != 8)
            {
                return false;
            }

            if (solicitud.VersionFlujo ==
                AdquisicionesFlujoHu8.VersionAnterior)
            {
                return true;
            }

            if (solicitud.VersionFlujo !=
                AdquisicionesFlujoHu8.VersionActual)
            {
                return false;
            }

            if (solicitud.UsuarioSolicitanteId ==
                usuarioId)
            {
                return false;
            }

            return await AdquisicionesFlujoHu8.EsAdministradorCentralAsync(_context, usuarioId, ct) ||
                (await AdquisicionesFlujoHu8.EsAgenteElegibleAsync(_context, usuarioId, ct) &&
                 await _context.AdqSolicitudes.AnyAsync(s => s.Id == solicitudId && s.UsuarioAsignadoId == usuarioId, ct) &&
                 await _context.AdqAsignaciones.AnyAsync(a => a.SolicitudId == solicitudId &&
                     a.UsuarioAsignadoId == usuarioId && a.Activa && a.FechaFin == null, ct));
        }
    }
}