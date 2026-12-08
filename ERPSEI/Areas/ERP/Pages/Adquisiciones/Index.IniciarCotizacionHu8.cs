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
        // HU8 - INICIAR PROCESO CON COTIZACIONES EXISTENTES
        // =====================================================

        public async Task<IActionResult>
            OnPostIniciarCotizacionHu8Async(
                int solicitudId)
        {
            var ct = HttpContext.RequestAborted;

            if (solicitudId <= 0)
            {
                return new JsonResult(
                    new
                    {
                        success = false,
                        message = "La solicitud no es válida."
                    })
                {
                    StatusCode = 400
                };
            }

            var usuario =
                await ObtenerUsuarioActualAsync();

            if (usuario == null)
            {
                return Challenge();
            }

            try
            {
                await using var transaccion =
                    await _context.Database
                        .BeginTransactionAsync(
                            IsolationLevel.Serializable,
                            ct
                        );

                // =============================================
                // VALIDAR AUTORIZACIÓN ADMINISTRATIVA
                // =============================================

                if (!await AutorizarOperacionHu6Async(
                        solicitudId,
                        AdquisicionesOperacion.Gestionar))
                {
                    return AccesoDenegadoHu6();
                }

                // =============================================
                // CONSULTAR SOLICITUD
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
                {
                    return NotFound();
                }

                if (!AdquisicionesFlujoHu8.Aplica(
                        solicitud))
                {
                    return new JsonResult(
                        new
                        {
                            success = false,
                            message = "Esta operación solamente está disponible para solicitudes HU8."
                        })
                    {
                        StatusCode = 400
                    };
                }

                // =============================================
                // VALIDAR ESTADO ACTUAL
                // =============================================

                if (solicitud.EstatusId != 8)
                {
                    return new JsonResult(
                        new
                        {
                            success = false,
                            message = "La solicitud debe estar asignada para iniciar el proceso de cotización."
                        })
                    {
                        StatusCode = 409
                    };
                }

                // =============================================
                // VALIDAR AGENTE ASIGNADO
                // =============================================

                if (solicitud.UsuarioAsignadoId !=
                    usuario.Id)
                {
                    return AccesoDenegadoHu6();
                }

                bool tieneAsignacionActiva =
                    await _context.AdqAsignaciones
                        .AsNoTracking()
                        .AnyAsync(
                            x =>
                                x.SolicitudId ==
                                    solicitud.Id &&
                                x.UsuarioAsignadoId ==
                                    usuario.Id &&
                                x.Activa &&
                                x.FechaFin == null,
                            ct
                        );

                if (!tieneAsignacionActiva)
                {
                    return AccesoDenegadoHu6();
                }

                // =============================================
                // VALIDAR LAS TRES AUTORIZACIONES HU8
                // =============================================

                var aprobaciones =
                    await _context.AdqAprobaciones
                        .AsNoTracking()
                        .Where(
                            x =>
                                x.SolicitudId ==
                                    solicitud.Id
                        )
                        .ToListAsync(ct);

                bool autorizacionesCompletas =
                    aprobaciones.Count == 3 &&

                    aprobaciones.Count(
                        x =>
                            x.Orden == 1 &&
                            x.TipoAprobacion ==
                                AdquisicionesFlujoHu8
                                    .TipoRevisionInicial &&
                            x.Estatus == "Aprobada" &&
                            x.FechaRespuesta != null
                    ) == 1 &&

                    aprobaciones.Count(
                        x =>
                            x.Orden == 2 &&
                            x.TipoAprobacion ==
                                AdquisicionesFlujoHu8
                                    .TipoAprobacionGerente &&
                            x.Estatus == "Aprobada" &&
                            x.FechaRespuesta != null
                    ) == 1 &&

                    aprobaciones.Count(
                        x =>
                            x.Orden == 3 &&
                            x.TipoAprobacion ==
                                AdquisicionesFlujoHu8
                                    .TipoValidacionFinal &&
                            x.Estatus == "Aprobada" &&
                            x.FechaRespuesta != null
                    ) == 1;

                if (!autorizacionesCompletas)
                {
                    return new JsonResult(
                        new
                        {
                            success = false,
                            message = "La solicitud no cuenta con las tres autorizaciones requeridas."
                        })
                    {
                        StatusCode = 409
                    };
                }

                // =============================================
                // VALIDAR COTIZACIONES EXISTENTES
                // =============================================

                var cotizaciones =
                    await _context.AdqCotizaciones
                        .AsNoTracking()
                        .Where(
                            x =>
                                x.SolicitudId ==
                                    solicitud.Id &&
                                !x.Eliminado
                        )
                        .ToListAsync(ct);

                if (cotizaciones.Count == 0)
                {
                    return new JsonResult(
                        new
                        {
                            success = false,
                            message = "Debes registrar al menos una cotización para continuar."
                        })
                    {
                        StatusCode = 400
                    };
                }

                if (cotizaciones.Any(
                        x =>
                            x.Finalizada ||
                            x.EsPrincipal ||
                            x.Total <= 0))
                {
                    return new JsonResult(
                        new
                        {
                            success = false,
                            message = "Las cotizaciones presentan inconsistencias que deben revisarse."
                        })
                    {
                        StatusCode = 409
                    };
                }

                // =============================================
                // INICIAR PROCESO DE COTIZACIÓN
                // =============================================

                DateTime ahora =
                    DateTime.Now;

                solicitud.EstatusId = 9;

                solicitud.FechaModificacion =
                    ahora;

                // =============================================
                // REGISTRAR HISTORIAL
                // =============================================

                _context.AdqHistorial.Add(
                    new AdqHistorial
                    {
                        SolicitudId =
                            solicitud.Id,

                        UsuarioId =
                            usuario.Id,

                        TipoEvento =
                            "HU8_COTIZACION_INICIADA",

                        Descripcion =
                            $"Se inició el proceso de cotización reutilizando {cotizaciones.Count} cotización(es) previamente registradas.",

                        EstatusAnteriorId = 8,

                        EstatusNuevoId = 9,

                        FechaEvento =
                            ahora,

                        DireccionIp =
                            ObtenerDireccionIp()
                    }
                );

                await _context.SaveChangesAsync(ct);

                await transaccion.CommitAsync(ct);

                return new JsonResult(
                    new
                    {
                        success = true,

                        solicitudId =
                            solicitud.Id,

                        estatusId = 9,

                        totalCotizaciones =
                            cotizaciones.Count,

                        message =
                            "El proceso de cotización se inició correctamente."
                    }
                );
            }
            catch (DbUpdateConcurrencyException ex)
            {
                _logger.LogWarning(
                    ex,
                    "HU8: conflicto de concurrencia al iniciar cotización de solicitud {SolicitudId}.",
                    solicitudId
                );

                return new JsonResult(
                    new
                    {
                        success = false,
                        message = "La solicitud fue modificada por otro usuario. Actualiza la información."
                    })
                {
                    StatusCode = 409
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    ex,
                    "HU8: error iniciando cotización de solicitud {SolicitudId}.",
                    solicitudId
                );

                return new JsonResult(
                    new
                    {
                        success = false,
                        message = "No fue posible iniciar el proceso de cotización."
                    })
                {
                    StatusCode = 500
                };
            }
        }
    }
}