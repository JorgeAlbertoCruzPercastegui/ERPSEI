using ERPSEI.Data.Entities.Adquisiciones;
using ERPSEI.Services.Adquisiciones;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // =====================================================
        // HU8 - PRIMERA REVISIÓN DE ADQUISICIONES
        // =====================================================

        public async Task<IActionResult>
            OnPostRevisionInicialHu8Async(
                int solicitudId,
                string? comentario)
        {
            return await ProcesarRevisionCentralHu8Async(
                solicitudId,
                comentario,
                esRevisionInicial: true,
                aprobar: true
            );
        }

        // =====================================================
        // HU8 - SEGUNDA VALIDACIÓN DE ADQUISICIONES
        // =====================================================

        public async Task<IActionResult>
            OnPostValidacionFinalHu8Async(
                int solicitudId,
                string? comentario)
        {
            return await ProcesarRevisionCentralHu8Async(
                solicitudId,
                comentario,
                esRevisionInicial: false,
                aprobar: true
            );
        }

        // =====================================================
        // HU8 - RECHAZO DE ADQUISICIONES
        // =====================================================

        public async Task<IActionResult>
            OnPostRechazarRevisionHu8Async(
                int solicitudId,
                string? comentario,
                bool esRevisionInicial)
        {
            return await ProcesarRevisionCentralHu8Async(
                solicitudId,
                comentario,
                esRevisionInicial,
                aprobar: false
            );
        }

        // =====================================================
        // HU8 - PROCESAMIENTO CENTRAL
        // =====================================================

        private async Task<IActionResult>
            ProcesarRevisionCentralHu8Async(
                int solicitudId,
                string? comentario,
                bool esRevisionInicial,
                bool aprobar)
        {
            var ct = HttpContext.RequestAborted;

            var usuario =
                await ObtenerUsuarioActualAsync();

            if (usuario == null)
                return Challenge();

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

            string? jefeNotificarId = null;

            await using var transaccion =
                await _context.Database.BeginTransactionAsync(
                    IsolationLevel.Serializable,
                    ct
                );

            try
            {
                bool autorizado =
                    await AdquisicionesFlujoHu8
                        .EsAdministradorCentralAsync(
                            _context,
                            usuario.Id,
                            ct
                        );

                bool rechazoAgente = !autorizado && !aprobar && esRevisionInicial &&
                    await AdquisicionesFlujoHu8.EsAgenteElegibleAsync(_context, usuario.Id, ct);

                if (!autorizado && !rechazoAgente)
                    return Forbid();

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

                if (rechazoAgente && !solicitud.FechaEnvio.HasValue)
                    return Forbid();

                // No permitir autoaprobación central ni rechazo propio durante revisión inicial.
                if (solicitud.UsuarioSolicitanteId == usuario.Id &&
                    (esRevisionInicial || !await _context.AdqAprobaciones.AsNoTracking().AnyAsync(
                        a => a.SolicitudId == solicitud.Id && a.Orden == 1 &&
                             a.TipoAprobacion == AdquisicionesFlujoHu8.TipoRevisionInicial &&
                             a.Estatus == AdquisicionesFlujoHu8.EstadoRevisionNoAplica &&
                             a.UsuarioAprobadorId == usuario.Id && a.FechaRespuesta.HasValue, ct)))
                    return Forbid();

                int estadoEsperado =
                    esRevisionInicial
                        ? AdquisicionesFlujoHu8
                            .PendienteRevisionInicial
                        : AdquisicionesFlujoHu8
                            .PendienteValidacionFinal;

                if (!AdquisicionesFlujoHu8.Aplica(
                        solicitud) ||
                    solicitud.EstatusId != estadoEsperado)
                {
                    TempData["MensajeError"] =
                        "La solicitud no se encuentra en la etapa de revisión correspondiente.";

                    return RedirectToPage(
                        new { openId = solicitudId }
                    );
                }

                var aprobaciones =
                    await _context.AdqAprobaciones
                        .Where(
                            x =>
                                x.SolicitudId ==
                                solicitudId
                        )
                        .ToListAsync(ct);

                DateTime ahora = DateTime.Now;

                int estadoAnterior =
                    solicitud.EstatusId;

                string tipoRevision =
                    esRevisionInicial
                        ? AdquisicionesFlujoHu8
                            .TipoRevisionInicial
                        : AdquisicionesFlujoHu8
                            .TipoValidacionFinal;

                int ordenRevision =
                    esRevisionInicial ? 1 : 3;

                // Evitar decisiones duplicadas.
                if (aprobaciones.Any(
                    x => x.TipoAprobacion ==
                         tipoRevision))
                {
                    TempData["MensajeError"] =
                        "Esta revisión ya cuenta con una decisión registrada.";

                    return RedirectToPage(
                        new { openId = solicitudId }
                    );
                }

                // =============================================
                // VALIDAR EVIDENCIAS PREVIAS
                // =============================================

                if (esRevisionInicial)
                {
                    if (aprobaciones.Count != 0)
                    {
                        TempData["MensajeError"] =
                            "La solicitud contiene aprobaciones previas incompatibles.";

                        return RedirectToPage(
                            new { openId = solicitudId }
                        );
                    }
                }
                else
                {
                    bool revisionInicialValida = aprobaciones.Count(x =>
                        AdquisicionesFlujoHu8.EsRevisionInicialCumplida(x, solicitud.UsuarioSolicitanteId)) == 1;

                    bool gerenteValido =
                        aprobaciones.Count(
                            x =>
                                x.TipoAprobacion ==
                                    AdquisicionesFlujoHu8
                                        .TipoAprobacionGerente &&
                                x.Orden == 2 &&
                                x.Estatus == "Aprobada" &&
                                x.FechaRespuesta.HasValue &&
                                x.UsuarioAprobadorId !=
                                    solicitud.UsuarioSolicitanteId
                        ) == 1;

                    if (!revisionInicialValida ||
                        !gerenteValido ||
                        aprobaciones.Count != 2)
                    {
                        TempData["MensajeError"] =
                            "No existen todas las autorizaciones previas requeridas.";

                        return RedirectToPage(
                            new { openId = solicitudId }
                        );
                    }
                }

                // =============================================
                // RESOLVER JEFE DEL SOLICITANTE ORIGINAL
                // =============================================

                if (esRevisionInicial && aprobar)
                {
                    var empleado =
                        await _context.Empleados
                            .AsNoTracking()
                            .SingleOrDefaultAsync(
                                x =>
                                    x.Id ==
                                        solicitud.EmpleadoSolicitanteId &&
                                    x.UserId ==
                                        solicitud.UsuarioSolicitanteId &&
                                    x.Deshabilitado == 0,
                                ct
                            );

                    if (empleado == null)
                    {
                        TempData["MensajeError"] =
                            "No se encontró al empleado solicitante.";

                        return RedirectToPage(
                            new { openId = solicitudId }
                        );
                    }

                    var jefe =
                        await ObtenerJefeAsync(empleado);

                    if (jefe == null ||
                        string.IsNullOrWhiteSpace(
                            jefe.UserId) ||
                        jefe.UserId ==
                            solicitud.UsuarioSolicitanteId)
                    {
                        TempData["MensajeError"] =
                            "El solicitante no tiene un jefe directo válido.";

                        return RedirectToPage(
                            new { openId = solicitudId }
                        );
                    }

                    bool jefeActivo =
                        await _context.Users
                            .AsNoTracking()
                            .AnyAsync(
                                x =>
                                    x.Id == jefe.UserId &&
                                    !x.IsBanned,
                                ct
                            );

                    if (!jefeActivo)
                    {
                        TempData["MensajeError"] =
                            "El usuario del jefe directo no está habilitado.";

                        return RedirectToPage(
                            new { openId = solicitudId }
                        );
                    }

                    jefeNotificarId = jefe.UserId;

                    _context.AdqAprobaciones.Add(
                        new AdqAprobacion
                        {
                            SolicitudId = solicitud.Id,

                            TipoAprobacion =
                                AdquisicionesFlujoHu8
                                    .TipoAprobacionGerente,

                            Orden = 2,

                            UsuarioAprobadorId =
                                jefe.UserId,

                            Estatus = "Pendiente",

                            FechaCreacion = ahora
                        }
                    );
                }

                // =============================================
                // REGISTRAR DECISIÓN CENTRAL
                // =============================================

                _context.AdqAprobaciones.Add(
                    AdquisicionesFlujoHu8.CrearDecision(
                        solicitud.Id,
                        usuario.Id,
                        tipoRevision,
                        ordenRevision,
                        aprobar,
                        comentario,
                        ahora
                    )
                );

                // =============================================
                // ACTUALIZAR ESTADO
                // =============================================

                solicitud.EstatusId =
                    !aprobar
                        ? AdquisicionesFlujoHu8.Rechazada
                        : esRevisionInicial
                            ? AdquisicionesFlujoHu8
                                .PendienteGerente
                            : AdquisicionesFlujoHu8
                                .Aprobada;

                solicitud.FechaModificacion = ahora;

                string evento =
                    !aprobar
                        ? AdquisicionesFlujoHu8
                            .EventoRechazoCentral
                        : esRevisionInicial
                            ? AdquisicionesFlujoHu8
                                .EventoRevisionInicial
                            : AdquisicionesFlujoHu8
                                .EventoValidacionFinal;

                string descripcion =
                    !aprobar
                        ? (rechazoAgente ? "El agente de Adquisiciones rechazó la solicitud en revisión inicial." : "Adquisiciones rechazó la solicitud.")
                        : esRevisionInicial
                            ? "Adquisiciones completó la revisión inicial y envió la solicitud al jefe directo."
                            : "Adquisiciones completó la validación final y liberó la solicitud al proceso operativo.";

                if (!string.IsNullOrWhiteSpace(
                        comentario))
                {
                    descripcion +=
                        $" Comentario: {comentario}";
                }

                // ADQ_Historial.Descripcion admite 2000 caracteres.
                // El comentario íntegro permanece en ADQ_Aprobaciones.
                if (descripcion.Length > 2000)
                {
                    descripcion =
                        descripcion[..2000];
                }

                _context.AdqHistorial.Add(
                    new AdqHistorial
                    {
                        SolicitudId = solicitud.Id,

                        UsuarioId = usuario.Id,

                        TipoEvento = evento,

                        Descripcion = descripcion,

                        EstatusAnteriorId =
                            estadoAnterior,

                        EstatusNuevoId =
                            solicitud.EstatusId,

                        FechaEvento = ahora,

                        DireccionIp =
                            ObtenerDireccionIp()
                    }
                );

                await _context.SaveChangesAsync(ct);

                // =============================================
                // NOTIFICACIONES INTERNAS
                // =============================================

                if (aprobar &&
                    esRevisionInicial &&
                    !string.IsNullOrWhiteSpace(
                        jefeNotificarId))
                {
                    await CrearNotificacionAdquisicionesAsync(
                        new[] { jefeNotificarId },

                        "Solicitud pendiente de autorización",

                        $"La solicitud {solicitud.Folio} fue revisada por Adquisiciones y requiere tu autorización como jefe directo.",

                        $"/ERP/Adquisiciones?openId={solicitud.Id}",

                        usuario.Id
                    );
                }

                await CrearNotificacionAdquisicionesAsync(
                    new[]
                    {
                        solicitud.UsuarioSolicitanteId
                    },

                    !aprobar
                        ? "Solicitud rechazada"
                        : esRevisionInicial
                            ? "Solicitud enviada al jefe directo"
                            : "Solicitud aprobada por Adquisiciones",

                    $"La solicitud {solicitud.Folio} cambió de etapa. {(!aprobar ? "Consulta el motivo del rechazo." : "Consulta el seguimiento de tu solicitud.")}",

                    $"/ERP/Adquisiciones?openId={solicitud.Id}",

                    usuario.Id
                );

                // Si se rechaza, mantener informada a administración central.
                var destinatariosRechazo = new List<string>();
                if (!aprobar)
                {
                    destinatariosRechazo = (await AdquisicionesFlujoHu8.ObtenerAdministradoresCentralesAsync(
                        _context, ct)).Where(id => id != usuario.Id && id != solicitud.UsuarioSolicitanteId)
                        .Distinct().ToList();
                    await CrearNotificacionAdquisicionesAsync(destinatariosRechazo,
                        "Solicitud rechazada en Adquisiciones",
                        $"La solicitud {solicitud.Folio} fue rechazada. Consulta el motivo y responsable en el expediente.",
                        $"/ERP/Adquisiciones?openId={solicitud.Id}", usuario.Id);
                }

                await transaccion.CommitAsync(ct);

                // =================================================
                // HU8 - CORREOS POSTERIORES A LA REVISIÓN CENTRAL
                // =================================================

                try
                {
                    if (aprobar && esRevisionInicial)
                    {
                        if (!string.IsNullOrWhiteSpace(
                                jefeNotificarId))
                        {
                            await NotificarCorreoHu8SeguroAsync(
                                solicitud.Id,
                                new[]
                                {
                    jefeNotificarId
                                },
                                AdquisicionesFlujoHu8
                                    .EventoRevisionInicial,
                                comentario
                            );
                        }
                    }
                    else if (aprobar && !esRevisionInicial)
                    {
                        await NotificarCorreoHu8SeguroAsync(
                            solicitud.Id,
                            new[]
                            {
                solicitud.UsuarioSolicitanteId
                            },
                            AdquisicionesFlujoHu8
                                .EventoValidacionFinal,
                            comentario
                        );
                    }
                    else
                    {
                        await NotificarCorreoHu8SeguroAsync(
                            solicitud.Id,
                            destinatariosRechazo.Append(solicitud.UsuarioSolicitanteId).Distinct(),
                            AdquisicionesFlujoHu8.EventoRechazoCentral,
                            comentario
                        );
                    }
                }
                catch (Exception exCorreo)
                {
                    _logger.LogError(
                        exCorreo,
                        "HU8: error enviando correo de revisión central de la solicitud {SolicitudId}.",
                        solicitud.Id
                    );
                }

                TempData["MensajeExito"] =
                    !aprobar
                        ? "La solicitud fue rechazada correctamente."
                        : esRevisionInicial
                            ? "La revisión inicial fue completada y la solicitud se envió al jefe directo."
                            : "La validación final fue completada. La solicitud puede continuar con el proceso de adquisición.";

                return RedirectToPage(
                    new { openId = solicitudId }
                );
            }
            catch (DbUpdateConcurrencyException ex)
            {
                _logger.LogWarning(
                    ex,
                    "Conflicto de concurrencia HU8. Solicitud {SolicitudId}",
                    solicitudId
                );

                TempData["MensajeError"] =
                    "Otro usuario modificó la solicitud. Actualiza la información antes de continuar.";
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    ex,
                    "Error al procesar revisión central HU8. Solicitud {SolicitudId}",
                    solicitudId
                );

                TempData["MensajeError"] =
                    "No fue posible procesar la revisión de Adquisiciones.";
            }

            return RedirectToPage(
                new { openId = solicitudId }
            );
        }
    }
}