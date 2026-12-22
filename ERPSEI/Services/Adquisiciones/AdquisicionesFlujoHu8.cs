using ERPSEI.Data;
using ERPSEI.Data.Entities.Adquisiciones;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Services.Adquisiciones
{
    public static class AdquisicionesFlujoHu8
    {
        // =====================================================
        // VERSIONES DEL FLUJO
        // =====================================================

        public const int VersionAnterior = 0;
        public const int VersionActual = 8;

        // =====================================================
        // ESTADOS
        // =====================================================

        public const int Borrador = 1;
        public const int PendienteGerente = 2;
        public const int Aprobada = 5;
        public const int Rechazada = 6;
        public const int Cancelada = 7;

        public const int PendienteRevisionInicial = 18;
        public const int PendienteValidacionFinal = 19;

        // =====================================================
        // ROLES
        // =====================================================

        public const string RolAdministradorCentral =
            "ADMINISTRADOR ADQUISICIONES";

        public const string RolAdministradorAlternativo =
            "ADQUISICIONES ADMINISTRADOR";

        // =====================================================
        // TIPOS DE APROBACIÓN
        // =====================================================

        public const string TipoRevisionInicial =
            "RevisionInicialAdquisiciones";

        public const string EstadoRevisionNoAplica = "NoAplica";

        public static bool EsRevisionInicialOmitida(AdqAprobacion a, string solicitanteId) =>
            a.Orden == 1 && a.TipoAprobacion == TipoRevisionInicial &&
            a.Estatus == EstadoRevisionNoAplica && a.FechaRespuesta.HasValue &&
            a.UsuarioAprobadorId == solicitanteId;

        public static bool EsRevisionInicialCumplida(AdqAprobacion a, string solicitanteId) =>
            EsRevisionInicialOmitida(a, solicitanteId) ||
            (a.Orden == 1 && a.TipoAprobacion == TipoRevisionInicial &&
             a.Estatus == "Aprobada" && a.FechaRespuesta.HasValue &&
             a.UsuarioAprobadorId != solicitanteId);

        // Para seguimiento se exige rol vigente y Visualizar; Editar solo para decidir/rechazar.
        public static Task<List<string>> ObtenerAgentesSeguimientoAsync(
            ApplicationDbContext context, CancellationToken ct = default) =>
            (from u in context.Users.AsNoTracking()
             join ur in context.UserRoles.AsNoTracking() on u.Id equals ur.UserId
             join r in context.Roles.AsNoTracking() on ur.RoleId equals r.Id
             where !u.IsBanned && r.NormalizedName == "USUARIO ADQUISICIONES" &&
                 context.AdqPermisosUsuarios.Any(p => p.UsuarioId == u.Id &&
                     (p.PuedeTodo || p.PuedeVisualizar))
             select u.Id).Distinct().ToListAsync(ct);

        public static async Task<bool> EsAgenteSeguimientoAsync(
            ApplicationDbContext context, string usuarioId, CancellationToken ct = default) =>
            (await ObtenerAgentesSeguimientoAsync(context, ct)).Contains(usuarioId);

        public static Task<List<string>> ObtenerAgentesElegiblesAsync(
            ApplicationDbContext context, CancellationToken ct = default) =>
            (from u in context.Users.AsNoTracking()
             join ur in context.UserRoles.AsNoTracking() on u.Id equals ur.UserId
             join r in context.Roles.AsNoTracking() on ur.RoleId equals r.Id
             where !u.IsBanned && r.NormalizedName == "USUARIO ADQUISICIONES" &&
                 context.AdqPermisosUsuarios.Any(p => p.UsuarioId == u.Id &&
                     (p.PuedeTodo || (p.PuedeVisualizar && p.PuedeEditar)))
             select u.Id).Distinct().ToListAsync(ct);

        public static async Task<bool> EsAgenteElegibleAsync(
            ApplicationDbContext context, string usuarioId, CancellationToken ct = default) =>
            (await ObtenerAgentesElegiblesAsync(context, ct)).Contains(usuarioId);

        public const string TipoAprobacionGerente =
            "GerenteArea";

        public const string TipoValidacionFinal =
            "ValidacionFinalAdquisiciones";

        // =====================================================
        // EVENTOS DE HISTORIAL
        // =====================================================

        public const string EventoEnvioInicial =
            "HU8_ENVIO_ADQUISICIONES";

        public const string EventoRevisionInicial =
            "HU8_REVISION_INICIAL_APROBADA";

        public const string EventoEnvioGerente =
            "HU8_ENVIO_GERENTE";

        public const string EventoAprobacionGerente =
            "HU8_GERENTE_APROBADA";

        public const string EventoRechazoGerente =
            "HU8_GERENTE_RECHAZADA";

        public const string EventoValidacionFinal =
            "HU8_VALIDACION_FINAL_APROBADA";

        public const string EventoDevolucion =
            "HU8_DEVUELTA_CORRECCION";

        public const string EventoRechazoCentral =
            "HU8_RECHAZADA_ADQUISICIONES";

        // =====================================================
        // VALIDAR VERSIÓN
        // =====================================================

        public static bool Aplica(AdqSolicitud solicitud)
        {
            return solicitud != null &&
                   solicitud.VersionFlujo == VersionActual;
        }

        // =====================================================
        // VALIDAR ADMINISTRADOR CENTRAL
        // =====================================================

        public static async Task<bool>
            EsAdministradorCentralAsync(
                ApplicationDbContext context,
                string usuarioId,
                CancellationToken ct = default)
        {
            if (string.IsNullOrWhiteSpace(usuarioId))
            {
                return false;
            }

            return await (
                from usuario in context.Users.AsNoTracking()

                join usuarioRol in context.UserRoles.AsNoTracking()
                    on usuario.Id equals usuarioRol.UserId

                join rol in context.Roles.AsNoTracking()
                    on usuarioRol.RoleId equals rol.Id

                where usuario.Id == usuarioId &&
                      !usuario.IsBanned &&
                      (
                          rol.NormalizedName ==
                              RolAdministradorCentral ||
                          rol.NormalizedName ==
                              RolAdministradorAlternativo
                      ) &&
                      context.AdqPermisosUsuarios.Any(
                          p => p.UsuarioId == usuario.Id &&
                          (
                              p.PuedeTodo ||
                              (
                                  p.PuedeVisualizar &&
                                  p.PuedeEditar
                              )
                          )
                      )

                select usuario.Id

            ).AnyAsync(ct);
        }

        // =====================================================
        // DESTINATARIOS CENTRALES
        // =====================================================

        public static async Task<List<string>>
            ObtenerAdministradoresCentralesAsync(
                ApplicationDbContext context,
                CancellationToken ct = default)
        {
            return await (
                from usuario in context.Users.AsNoTracking()

                join usuarioRol in context.UserRoles.AsNoTracking()
                    on usuario.Id equals usuarioRol.UserId

                join rol in context.Roles.AsNoTracking()
                    on usuarioRol.RoleId equals rol.Id

                where !usuario.IsBanned &&
                      (
                          rol.NormalizedName ==
                              RolAdministradorCentral ||
                          rol.NormalizedName ==
                              RolAdministradorAlternativo
                      ) &&
                      context.AdqPermisosUsuarios.Any(
                          p => p.UsuarioId == usuario.Id &&
                          (
                              p.PuedeTodo ||
                              (
                                  p.PuedeVisualizar &&
                                  p.PuedeEditar
                              )
                          )
                      )

                select usuario.Id

            )
            .Distinct()
            .OrderBy(x => x)
            .ToListAsync(ct);
        }

        // =====================================================
        // VALIDAR PRIMERA REVISIÓN
        // =====================================================

        public static bool PuedeRevisarInicialmente(
            AdqSolicitud solicitud)
        {
            return Aplica(solicitud) &&
                   !solicitud.Eliminado &&
                   solicitud.EstatusId == PendienteRevisionInicial;
        }

        // =====================================================
        // VALIDAR SEGUNDA REVISIÓN
        // =====================================================

        public static bool PuedeValidarFinalmente(
            AdqSolicitud solicitud)
        {
            return Aplica(solicitud) &&
                   !solicitud.Eliminado &&
                   solicitud.EstatusId == PendienteValidacionFinal;
        }

        // =====================================================
        // BLOQUEAR AUTOAUTORIZACIÓN HU6 EN NUEVAS SOLICITUDES
        // =====================================================

        public static bool PermiteAutoAutorizacion(
            AdqSolicitud solicitud)
        {
            return solicitud != null &&
                   !solicitud.Eliminado &&
                   solicitud.VersionFlujo == VersionAnterior;
        }

        // =====================================================
        // REGISTRAR EVIDENCIA DE DECISIÓN
        // =====================================================

        public static AdqAprobacion CrearDecision(
            int solicitudId,
            string usuarioId,
            string tipoAprobacion,
            int orden,
            bool aprobada,
            string? comentario,
            DateTime fecha)
        {
            if (solicitudId <= 0)
            {
                throw new ArgumentException(
                    "La solicitud no es válida."
                );
            }

            if (string.IsNullOrWhiteSpace(usuarioId))
            {
                throw new ArgumentException(
                    "El usuario responsable no es válido."
                );
            }

            if (
                tipoAprobacion != TipoRevisionInicial &&
                tipoAprobacion != TipoAprobacionGerente &&
                tipoAprobacion != TipoValidacionFinal
            )
            {
                throw new ArgumentException(
                    "El tipo de aprobación no es válido."
                );
            }

            if (
                (tipoAprobacion == TipoRevisionInicial && orden != 1) ||
                (tipoAprobacion == TipoAprobacionGerente && orden != 2) ||
                (tipoAprobacion == TipoValidacionFinal && orden != 3)
            )
            {
                throw new ArgumentException(
                    "El orden de aprobación HU8 no es válido."
                );
            }

            comentario = comentario?.Trim();

            if (comentario?.Length > 2000)
            {
                throw new ArgumentException(
                    "El comentario no puede superar los 2000 caracteres."
                );
            }

            if (!aprobada && string.IsNullOrWhiteSpace(comentario))
            {
                throw new ArgumentException(
                    "Debes indicar el motivo del rechazo."
                );
            }

            return new AdqAprobacion
            {
                SolicitudId = solicitudId,
                UsuarioAprobadorId = usuarioId,
                TipoAprobacion = tipoAprobacion,
                Orden = orden,
                Estatus = aprobada ? "Aprobada" : "Rechazada",
                Comentario = comentario,
                FechaCreacion = fecha,
                FechaRespuesta = fecha
            };
        }
    }
}