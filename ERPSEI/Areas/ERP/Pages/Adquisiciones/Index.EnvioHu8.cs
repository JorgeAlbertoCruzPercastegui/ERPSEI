using ERPSEI.Data.Entities.Adquisiciones;
using ERPSEI.Data.Entities.Usuarios;
using ERPSEI.Services.Adquisiciones;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {

        // =====================================================
        // HU8 - PRESENTACIÓN DEL FLUJO DE AUTORIZACIÓN
        // =====================================================

        public bool MostrarFlujoHu8 =>
            FlujoHu8Habilitado;

        public bool MostrarRevisionInicialAdquisiciones =>
            MostrarFlujoHu8 &&
            !EsAdministradorAdquisiciones;

        public string EtiquetaResponsableInicial =>
            MostrarRevisionInicialAdquisiciones
                ? "Responsable de revisión inicial"
                : "Gerente / jefe responsable";

        public string NombreResponsableInicial =>
            MostrarRevisionInicialAdquisiciones
                ? "Administrador Adquisiciones"
                : NombreJefe;

        // Activar solamente después de integrar la bandeja
        // central, las acciones y las notificaciones HU8.
        private bool FlujoHu8Habilitado
        {
            get
            {
                var config = HttpContext.RequestServices.GetService(
                    typeof(Microsoft.Extensions.Configuration.IConfiguration))
                    as Microsoft.Extensions.Configuration.IConfiguration;
                return bool.TryParse(config?["Adquisiciones:FlujoHu8Habilitado"], out var habilitado)
                    ? habilitado : _environment.IsDevelopment();
            }
        }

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

        private async Task<List<string>> ObtenerDestinatariosSeguimientoHu8Async(string solicitanteId)
        {
            return (await AdquisicionesFlujoHu8.ObtenerAgentesSeguimientoAsync(
                _context, HttpContext.RequestAborted))
                .Where(id => id != solicitanteId).Distinct().ToList();
        }

        private async Task RegistrarEnvioDirectoGerenteHu8Async(
            AdqSolicitud solicitud, AppUser usuario, DateTime fecha, int? anterior)
        {
            var ct = HttpContext.RequestAborted;
            if (solicitud.Id <= 0 || solicitud.Eliminado ||
                solicitud.VersionFlujo != AdquisicionesFlujoHu8.VersionActual ||
                solicitud.EstatusId != AdquisicionesFlujoHu8.PendienteRevisionInicial ||
                solicitud.UsuarioSolicitanteId != usuario.Id ||
                await _context.AdqAprobaciones.AnyAsync(a => a.SolicitudId == solicitud.Id, ct))
                throw new InvalidOperationException("Solicitud HU8 incompatible con envío directo.");

            var empleado = await ObtenerEmpleadoActualAsync(usuario);
            var jefe = empleado == null ? null : await ObtenerJefeAsync(empleado);
            if (jefe == null || string.IsNullOrWhiteSpace(jefe.UserId) ||
                jefe.UserId == usuario.Id ||
                !await _context.Users.AnyAsync(u => u.Id == jefe.UserId && !u.IsBanned, ct))
                throw new InvalidOperationException("No existe un jefe directo activo y distinto del solicitante.");

            solicitud.EstatusId = AdquisicionesFlujoHu8.PendienteGerente;
            solicitud.FechaEnvio = fecha;
            solicitud.FechaModificacion = fecha;
            _context.AdqAprobaciones.AddRange(
                new AdqAprobacion
                {
                    SolicitudId = solicitud.Id,
                    UsuarioAprobadorId = usuario.Id,
                    TipoAprobacion = AdquisicionesFlujoHu8.TipoRevisionInicial,
                    Orden = 1,
                    Estatus = AdquisicionesFlujoHu8.EstadoRevisionNoAplica,
                    Comentario = "No aplica: solicitante de administración central; envío al jefe directo.",
                    FechaCreacion = fecha,
                    FechaRespuesta = fecha
                },
                new AdqAprobacion
                {
                    SolicitudId = solicitud.Id,
                    UsuarioAprobadorId = jefe.UserId,
                    TipoAprobacion = AdquisicionesFlujoHu8.TipoAprobacionGerente,
                    Orden = 2,
                    Estatus = "Pendiente",
                    FechaCreacion = fecha
                });
            _context.AdqHistorial.Add(new AdqHistorial
            {
                SolicitudId = solicitud.Id,
                UsuarioId = usuario.Id,
                TipoEvento = AdquisicionesFlujoHu8.EventoEnvioGerente,
                Descripcion = "Solicitud de administrador central enviada al jefe directo; revisión inicial no aplica.",
                EstatusAnteriorId = anterior,
                EstatusNuevoId = solicitud.EstatusId,
                FechaEvento = fecha,
                DireccionIp = ObtenerDireccionIp()
            });
            await _context.SaveChangesAsync(ct);
            await CrearNotificacionAdquisicionesAsync(new[] { jefe.UserId },
                "Solicitud pendiente de autorización",
                $"La solicitud {solicitud.Folio} requiere tu autorización como jefe directo.",
                $"/ERP/Adquisiciones?openId={solicitud.Id}", usuario.Id);
        }

        private async Task NotificarEnvioHu8Async(AdqSolicitud solicitud)
        {
            if (solicitud.EstatusId == AdquisicionesFlujoHu8.PendienteGerente)
            {
                var jefes = await _context.AdqAprobaciones.AsNoTracking()
                    .Where(a => a.SolicitudId == solicitud.Id && a.Orden == 2 && a.Estatus == "Pendiente")
                    .Select(a => a.UsuarioAprobadorId).ToListAsync(HttpContext.RequestAborted);
                await NotificarCorreoHu8SeguroAsync(solicitud.Id, jefes,
                    AdquisicionesFlujoHu8.EventoEnvioGerente);
                return;
            }
            var centrales = await ObtenerDestinatariosRevisionInicialHu8Async(solicitud.UsuarioSolicitanteId);
            var agentes = await ObtenerDestinatariosSeguimientoHu8Async(solicitud.UsuarioSolicitanteId);
            await NotificarCorreoHu8SeguroAsync(solicitud.Id,
                centrales.Concat(agentes).Distinct(),
                AdquisicionesFlujoHu8.EventoEnvioInicial);
        }

        private async Task RegistrarEnvioInicialHu8Async(
            AdqSolicitud solicitud,
            AppUser usuarioEjecutor,
            DateTime fecha,
            int? estatusAnterior)
        {
            var ct = HttpContext.RequestAborted;

            var alcanceSolicitante = await _adquisicionesAlcanceService.ObtenerAlcanceAsync(User, ct);
            bool esCentral = alcanceSolicitante.UsuarioValido &&
                alcanceSolicitante.UsuarioId == solicitud.UsuarioSolicitanteId &&
                alcanceSolicitante.EsAdministradorAdquisiciones;
            if (esCentral)
            {
                await RegistrarEnvioDirectoGerenteHu8Async(solicitud, usuarioEjecutor, fecha, estatusAnterior);
                return;
            }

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

            // Una cuenta con ambos roles recibe solo la notificación central.
            var agentes = (await ObtenerDestinatariosSeguimientoHu8Async(solicitud.UsuarioSolicitanteId))
                .Except(destinatarios).ToList();
            await CrearNotificacionAdquisicionesAsync(agentes,
                "Nueva solicitud para seguimiento",
                $"La solicitud {solicitud.Folio} - {solicitud.Titulo} está disponible para seguimiento. La autorización corresponde a Adquisiciones central.",
                $"/ERP/Adquisiciones?openId={solicitud.Id}", usuarioEjecutor.Id);
        }
    }
}