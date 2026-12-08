using ERPSEI.Data.Entities.Adquisiciones;
using ERPSEI.Data.Entities.Usuarios;
using ERPSEI.Services.Adquisiciones;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // =====================================================
        // HU8 - IDENTIFICAR VERSIÓN DE LA SOLICITUD
        // =====================================================

        private async Task<bool> EsSolicitudHu8Async(
            int solicitudId)
        {
            return await _context.AdqSolicitudes
                .AsNoTracking()
                .AnyAsync(
                    x =>
                        x.Id == solicitudId &&
                        !x.Eliminado &&
                        x.VersionFlujo ==
                            AdquisicionesFlujoHu8.VersionActual,
                    HttpContext.RequestAborted
                );
        }

        // =====================================================
        // HU8 - PROCESAR DECISIÓN DEL JEFE DIRECTO
        // =====================================================

        private async Task<IActionResult>
            ProcesarDecisionGerenteHu8Async(
                AppUser usuario,
                int solicitudId,
                string? comentario,
                bool aprobar)
        {
            var ct = HttpContext.RequestAborted;

            if (solicitudId <= 0)
                return BadRequest();

            comentario = comentario?.Trim();

            if (comentario?.Length > 2000)
            {
                TempData["MensajeError"] =
                    "El comentario no puede superar los 2000 caracteres.";

                return RedirectToPage(
                    new { openId = solicitudId }
                );
            }

            if (!aprobar &&
                string.IsNullOrWhiteSpace(comentario))
            {
                TempData["MensajeError"] =
                    "Debes indicar el motivo del rechazo.";

                return RedirectToPage(
                    new { openId = solicitudId }
                );
            }

            await using var transaccion =
                await _context.Database
                    .BeginTransactionAsync(
                        IsolationLevel.Serializable,
                        ct
                    );

            try
            {
                // =============================================
                // VALIDAR USUARIO ACTIVO
                // =============================================

                var alcance =
                    await _adquisicionesAlcanceService
                        .ObtenerAlcanceAsync(User, ct);

                if (!alcance.UsuarioValido ||
                    alcance.UsuarioId != usuario.Id)
                {
                    return Forbid();
                }

                // =============================================
                // OBTENER SOLICITUD
                // =============================================

                var solicitud =
                    await _context.AdqSolicitudes
                        .SingleOrDefaultAsync(
                            x =>
                                x.Id == solicitudId &&
                                !x.Eliminado,
                            ct
                        );

                if (solicitud == null)
                    return NotFound();

                // =============================================
                // VALIDAR FLUJO Y ESTADO
                // =============================================

                if (!AdquisicionesFlujoHu8.Aplica(
                        solicitud) ||
                    solicitud.EstatusId !=
                        AdquisicionesFlujoHu8.PendienteGerente)
                {
                    TempData["MensajeError"] =
                        "La solicitud no se encuentra pendiente de autorización del jefe directo.";

                    return RedirectToPage(
                        new { openId = solicitudId }
                    );
                }

                // =============================================
                // IMPEDIR AUTOAUTORIZACIÓN
                // =============================================

                if (solicitud.UsuarioSolicitanteId ==
                    usuario.Id)
                {
                    return Forbid();
                }

                // =============================================
                // OBTENER EVIDENCIAS DE APROBACIÓN
                // =============================================

                var aprobaciones =
                    await _context.AdqAprobaciones
                        .Where(
                            x =>
                                x.SolicitudId ==
                                solicitud.Id
                        )
                        .ToListAsync(ct);

                var revisionesIniciales =
                    aprobaciones.Where(
                        x =>
                            x.TipoAprobacion ==
                                AdquisicionesFlujoHu8
                                    .TipoRevisionInicial &&
                            x.Orden == 1 &&
                            x.Estatus == "Aprobada" &&
                            x.FechaRespuesta.HasValue
                    )
                    .ToList();

                var pendientesGerente =
                    aprobaciones.Where(
                        x =>
                            x.TipoAprobacion ==
                                AdquisicionesFlujoHu8
                                    .TipoAprobacionGerente &&
                            x.Orden == 2 &&
                            x.Estatus == "Pendiente" &&
                            !x.FechaRespuesta.HasValue
                    )
                    .ToList();

                // =============================================
                // VALIDAR SECUENCIA DE APROBACIONES
                // =============================================

                if (aprobaciones.Count != 2 ||
                    revisionesIniciales.Count != 1 ||
                    pendientesGerente.Count != 1)
                {
                    TempData["MensajeError"] =
                        "La solicitud no cuenta con una revisión inicial válida o contiene aprobaciones incompatibles.";

                    return RedirectToPage(
                        new { openId = solicitudId }
                    );
                }

                var aprobacion =
                    pendientesGerente[0];

                // =============================================
                // VALIDAR JEFE ASIGNADO
                // =============================================
                //
                // El rol Administrador no sustituye al
                // jefe directo asignado.
                //
                // Si el Administrador es realmente el jefe
                // asignado, podrá autorizar normalmente.
                //
                // =============================================

                if (aprobacion.UsuarioAprobadorId !=
                    usuario.Id)
                {
                    return Forbid();
                }

                // =============================================
                // OBTENER ADMINISTRADORES CENTRALES
                // =============================================

                var administradores =
                    await AdquisicionesFlujoHu8
                        .ObtenerAdministradoresCentralesAsync(
                            _context,
                            ct
                        );

                if (aprobar &&
                    !administradores.Any(
                        x => x != solicitud.UsuarioSolicitanteId
                    ))
                {
                    TempData["MensajeError"] =
                        "No existe un administrador de Adquisiciones habilitado para realizar la validación final.";

                    return RedirectToPage(
                        new { openId = solicitudId }
                    );
                }

                var ahora =
                    DateTime.Now;

                int estatusAnterior =
                    solicitud.EstatusId;

                // =============================================
                // REGISTRAR DECISIÓN DEL JEFE DIRECTO
                // =============================================

                aprobacion.Estatus =
                    aprobar
                        ? "Aprobada"
                        : "Rechazada";

                aprobacion.Comentario =
                    string.IsNullOrWhiteSpace(comentario)
                        ? null
                        : comentario;

                aprobacion.FechaRespuesta =
                    ahora;

                // =============================================
                // ACTUALIZAR SOLICITUD
                // =============================================

                solicitud.EstatusId =
                    aprobar
                        ? AdquisicionesFlujoHu8
                            .PendienteValidacionFinal
                        : AdquisicionesFlujoHu8
                            .Rechazada;

                solicitud.FechaModificacion =
                    ahora;

                // =============================================
                // HISTORIAL
                // =============================================

                string descripcion =
                    aprobar
                        ? "El jefe directo autorizó la solicitud. Se requiere la validación final de Adquisiciones central."
                        : "El jefe directo rechazó la solicitud.";

                if (!string.IsNullOrWhiteSpace(
                        comentario))
                {
                    descripcion +=
                        $" Comentario: {comentario}";
                }

                if (descripcion.Length > 2000)
                {
                    descripcion =
                        descripcion[..2000];
                }

                _context.AdqHistorial.Add(
                    new AdqHistorial
                    {
                        SolicitudId =
                            solicitud.Id,

                        UsuarioId =
                            usuario.Id,

                        TipoEvento =
                            aprobar
                                ? AdquisicionesFlujoHu8
                                    .EventoAprobacionGerente
                                : AdquisicionesFlujoHu8
                                    .EventoRechazoGerente,

                        Descripcion =
                            descripcion,

                        EstatusAnteriorId =
                            estatusAnterior,

                        EstatusNuevoId =
                            solicitud.EstatusId,

                        FechaEvento =
                            ahora,

                        DireccionIp =
                            ObtenerDireccionIp()
                    }
                );

                await _context.SaveChangesAsync(ct);

                // =============================================
                // NOTIFICAR A ADQUISICIONES CENTRAL
                // =============================================

                if (administradores.Count > 0)
                {
                    await CrearNotificacionAdquisicionesAsync(
                        administradores,

                        aprobar
                            ? "Solicitud pendiente de validación final"
                            : "Solicitud rechazada por el jefe directo",

                        aprobar
                            ? $"La solicitud {solicitud.Folio} fue autorizada por el jefe directo y requiere la validación final de Adquisiciones."
                            : $"El jefe directo rechazó la solicitud {solicitud.Folio}. Consulta el motivo en el expediente.",

                        $"/ERP/Adquisiciones?openId={solicitud.Id}",

                        usuario.Id
                    );
                }

                // =============================================
                // NOTIFICAR AL SOLICITANTE
                // =============================================

                await CrearNotificacionAdquisicionesAsync(
                    new List<string>
                    {
                        solicitud.UsuarioSolicitanteId
                    },

                    aprobar
                        ? "Solicitud autorizada por tu jefe directo"
                        : "Solicitud rechazada",

                    aprobar
                        ? $"Tu solicitud {solicitud.Folio} fue autorizada por tu jefe directo y se encuentra pendiente de validación final de Adquisiciones."
                        : $"Tu solicitud {solicitud.Folio} fue rechazada. Consulta el motivo registrado.",

                    $"/ERP/Adquisiciones?openId={solicitud.Id}",

                    usuario.Id
                );

                // =============================================
                // CONFIRMAR TRANSACCIÓN
                // =============================================

                await transaccion.CommitAsync(ct);

                // =================================================
                // HU8 - NOTIFICAR DECISIÓN DEL JEFE DIRECTO
                // =================================================

                try
                {
                    var destinatariosCorreo =
                        administradores
                            .Concat(
                                new[]
                                {
                    solicitud.UsuarioSolicitanteId
                                }
                            )
                            .Where(
                                x =>
                                    !string.IsNullOrWhiteSpace(x)
                            )
                            .Distinct()
                            .ToList();

                    await NotificarCorreoHu8SeguroAsync(
                        solicitud.Id,
                        destinatariosCorreo,
                        aprobar
                            ? AdquisicionesFlujoHu8
                                .EventoAprobacionGerente
                            : AdquisicionesFlujoHu8
                                .EventoRechazoGerente,
                        comentario
                    );
                }
                catch (Exception exCorreo)
                {
                    _logger.LogError(
                        exCorreo,
                        "HU8: error notificando la decisión del jefe directo de la solicitud {SolicitudId}.",
                        solicitud.Id
                    );
                }

                TempData["MensajeExito"] =
                    aprobar
                        ? "La solicitud fue autorizada y enviada a Adquisiciones para su validación final."
                        : "La solicitud fue rechazada correctamente.";

                return RedirectToPage(
                    new { openId = solicitudId }
                );
            }
            catch (DbUpdateConcurrencyException ex)
            {
                _logger.LogWarning(
                    ex,
                    "Conflicto de concurrencia HU8 durante la decisión del jefe. Solicitud {SolicitudId}",
                    solicitudId
                );

                TempData["MensajeError"] =
                    "Otro usuario modificó la solicitud. Actualiza la información antes de continuar.";
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    ex,
                    "Error al procesar decisión del jefe directo HU8. Solicitud {SolicitudId}",
                    solicitudId
                );

                TempData["MensajeError"] =
                    "No fue posible registrar la decisión del jefe directo.";
            }

            return RedirectToPage(
                new { openId = solicitudId }
            );
        }
    }
}