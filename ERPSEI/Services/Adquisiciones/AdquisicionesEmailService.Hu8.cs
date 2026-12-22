using Microsoft.EntityFrameworkCore;
using System.Net;

namespace ERPSEI.Services.Adquisiciones
{
    public partial class AdquisicionesEmailService
    {
        // =====================================================
        // HU8 - NOTIFICACIONES DE DOBLE VALIDACIÓN
        // =====================================================

        public async Task NotificarRevisionHu8Async(
            int solicitudId,
            string usuarioDestinoId,
            string tipoEvento,
            string? comentario = null)
        {
            // =============================================
            // CONTROL DE ENVÍO DE CORREOS
            // =============================================

            if (!_configuration.GetValue<bool>(
                    "Adquisiciones:NotificacionesHu8:EnviarCorreo"))
            {
                return;
            }

            if (solicitudId <= 0 ||
                string.IsNullOrWhiteSpace(
                    usuarioDestinoId) ||
                string.IsNullOrWhiteSpace(
                    tipoEvento))
            {
                return;
            }

            // =============================================
            // CONSULTAR SOLICITUD HU8
            // =============================================

            var solicitud =
                await _context.AdqSolicitudes
                    .AsNoTracking()
                    .Where(
                        x =>
                            x.Id == solicitudId &&
                            !x.Eliminado &&
                            x.VersionFlujo ==
                                AdquisicionesFlujoHu8
                                    .VersionActual
                    )
                    .Select(
                        x => new
                        {
                            x.Id,
                            x.Folio,
                            x.Titulo,
                            x.EstatusId,
                            x.UsuarioSolicitanteId,
                            x.FechaSolicitud,

                            Area =
                                x.Area.Nombre
                        }
                    )
                    .SingleOrDefaultAsync();

            if (solicitud == null)
            {
                return;
            }

            // =============================================
            // CONSULTAR DESTINATARIO ACTIVO
            // =============================================

            var destinatario =
                await _context.Users
                    .AsNoTracking()
                    .Where(
                        x =>
                            x.Id == usuarioDestinoId &&
                            !x.IsBanned
                    )
                    .Select(
                        x => new
                        {
                            x.Id,
                            x.Email,
                            x.UserName
                        }
                    )
                    .SingleOrDefaultAsync();

            if (destinatario == null ||
                string.IsNullOrWhiteSpace(
                    destinatario.Email))
            {
                return;
            }

            bool esSolicitante =
                destinatario.Id ==
                    solicitud.UsuarioSolicitanteId;

            // =============================================
            // VALIDAR DESTINATARIO SEGÚN EVENTO
            // =============================================

            bool esAdministradorCentral =
                await AdquisicionesFlujoHu8
                    .EsAdministradorCentralAsync(
                        _context,
                        destinatario.Id
                    );

            bool esAgenteSeguimiento = await AdquisicionesFlujoHu8.EsAgenteSeguimientoAsync(
                _context, destinatario.Id);

            bool esJefeAsignado =
                await _context.AdqAprobaciones
                    .AsNoTracking()
                    .AnyAsync(
                        x =>
                            x.SolicitudId ==
                                solicitud.Id &&
                            x.UsuarioAprobadorId ==
                                destinatario.Id &&
                            x.TipoAprobacion ==
                                AdquisicionesFlujoHu8
                                    .TipoAprobacionGerente &&
                            x.Orden == 2 &&
                            x.Estatus == "Pendiente"
                    );

            string titulo;
            string mensaje;
            string estado;
            string colorEstado;

            // =============================================
            // CONFIGURAR NOTIFICACIÓN
            // =============================================

            switch (tipoEvento)
            {
                // =========================================
                // 1. ENVÍO INICIAL A ADQUISICIONES
                // =========================================

                case AdquisicionesFlujoHu8
                    .EventoEnvioInicial:

                    if ((!esAdministradorCentral && !esAgenteSeguimiento) ||
                        esSolicitante ||
                        solicitud.EstatusId !=
                            AdquisicionesFlujoHu8
                                .PendienteRevisionInicial)
                    {
                        return;
                    }

                    titulo =
                        "Nueva solicitud de adquisición";

                    mensaje = esAdministradorCentral
                        ? "Se ha recibido una nueva solicitud de adquisición que requiere tu revisión inicial antes de enviarse al jefe directo del solicitante."
                        : "Hay una nueva solicitud de adquisición disponible para seguimiento. La autorización inicial corresponde a Adquisiciones central.";

                    estado =
                        "Pendiente de revisión inicial";

                    colorEstado =
                        "#B7791F";

                    break;

                // =========================================
                // 2. PRIMERA REVISIÓN COMPLETADA
                // =========================================

                case AdquisicionesFlujoHu8.EventoEnvioGerente:
                    if (!esJefeAsignado || esSolicitante ||
                        solicitud.EstatusId != AdquisicionesFlujoHu8.PendienteGerente)
                        return;
                    titulo = "Solicitud pendiente de autorización";
                    mensaje = "Un colaborador de Adquisiciones requiere tu autorización como jefe directo.";
                    estado = "Pendiente de autorización del jefe directo";
                    colorEstado = "#B7791F";
                    break;

                case AdquisicionesFlujoHu8
                    .EventoRevisionInicial:

                    if (!esJefeAsignado ||
                        esSolicitante ||
                        solicitud.EstatusId !=
                            AdquisicionesFlujoHu8
                                .PendienteGerente)
                    {
                        return;
                    }

                    titulo =
                        "Solicitud pendiente de autorización";

                    mensaje =
                        "Adquisiciones ha completado la revisión inicial de una solicitud de tu personal a cargo. Se requiere tu autorización como jefe directo para continuar con el proceso.";

                    estado =
                        "Pendiente de autorización del jefe directo";

                    colorEstado =
                        "#B7791F";

                    break;

                // =========================================
                // 3. AUTORIZACIÓN DEL JEFE DIRECTO
                // =========================================

                case AdquisicionesFlujoHu8
                    .EventoAprobacionGerente:

                    if ((!esAdministradorCentral &&
                         !esSolicitante) ||
                        solicitud.EstatusId !=
                            AdquisicionesFlujoHu8
                                .PendienteValidacionFinal)
                    {
                        return;
                    }

                    titulo =
                        esSolicitante
                            ? "Tu solicitud fue autorizada por el jefe directo"
                            : "Solicitud pendiente de validación final";

                    mensaje =
                        esSolicitante
                            ? "Tu jefe directo ha autorizado la solicitud. Actualmente se encuentra pendiente de la validación final de Adquisiciones."
                            : "El jefe directo ha autorizado la solicitud. Se requiere la validación final de Adquisiciones para liberar el proceso operativo.";

                    estado =
                        "Pendiente de validación final";

                    colorEstado =
                        "#2563EB";

                    break;

                // =========================================
                // 4. RECHAZO DEL JEFE DIRECTO
                // =========================================

                case AdquisicionesFlujoHu8
                    .EventoRechazoGerente:

                    if ((!esAdministradorCentral &&
                         !esSolicitante) ||
                        solicitud.EstatusId !=
                            AdquisicionesFlujoHu8.Rechazada)
                    {
                        return;
                    }

                    titulo =
                        "Solicitud rechazada por el jefe directo";

                    mensaje =
                        "El jefe directo ha rechazado la solicitud de adquisición. Puedes consultar el motivo y el historial en la INTRANET.";

                    estado =
                        "Rechazada";

                    colorEstado =
                        "#DC2626";

                    break;

                // =========================================
                // 5. VALIDACIÓN FINAL DE ADQUISICIONES
                // =========================================

                case AdquisicionesFlujoHu8
                    .EventoValidacionFinal:

                    if (!esSolicitante ||
                        solicitud.EstatusId !=
                            AdquisicionesFlujoHu8.Aprobada)
                    {
                        return;
                    }

                    titulo =
                        "Solicitud de adquisición aprobada";

                    mensaje =
                        "Adquisiciones ha completado la validación final de tu solicitud. Las autorizaciones requeridas han concluido y la solicitud continuará con el proceso operativo de compras.";

                    estado =
                        "Aprobada";

                    colorEstado =
                        "#198754";

                    break;

                // =========================================
                // 6. RECHAZO POR ADQUISICIONES
                // =========================================

                case AdquisicionesFlujoHu8
                    .EventoRechazoCentral:

                    if ((!esSolicitante && !esAdministradorCentral) ||
                        solicitud.EstatusId !=
                            AdquisicionesFlujoHu8.Rechazada)
                    {
                        return;
                    }

                    titulo =
                        "Solicitud rechazada por Adquisiciones";

                    mensaje =
                        esSolicitante
                        ? "Adquisiciones ha rechazado tu solicitud. Consulta las observaciones registradas en el expediente para conocer el motivo."
                        : "Una solicitud fue rechazada por Adquisiciones. Consulta el motivo y el responsable en el expediente.";

                    estado =
                        "Rechazada";

                    colorEstado =
                        "#DC2626";

                    break;

                default:

                    return;
            }

            // =============================================
            // PROTEGER CONTENIDO HTML
            // =============================================

            string H(string? valor) =>
                WebUtility.HtmlEncode(
                    valor ?? string.Empty
                );

            string enlace =
                H(
                    ConstruirEnlaceSolicitud(
                        solicitud.Id
                    )
                );

            string asunto =
                $"INTRANET | {titulo} | {solicitud.Folio}";

            // =============================================
            // OBSERVACIONES DE LA DECISIÓN
            // =============================================

            string bloqueComentario =
                string.IsNullOrWhiteSpace(comentario)
                    ? string.Empty
                    : $@"
                    <div style=""
                        margin-top:20px;
                        padding:16px;
                        background:#F8F9FC;
                        border-left:4px solid #21166F;
                        border-radius:6px;"">

                        <strong>
                            Observaciones
                        </strong>

                        <div style=""
                            margin-top:8px;
                            white-space:pre-wrap;
                            overflow-wrap:anywhere;"">

                            {H(comentario)}

                        </div>

                    </div>";

            // =============================================
            // PLANTILLA CORPORATIVA
            // =============================================

            string html = $@"
<!DOCTYPE html>

<html lang=""es"">

<head>

    <meta charset=""UTF-8"" />

    <meta name=""viewport""
          content=""width=device-width, initial-scale=1.0"" />

</head>

<body style=""
    margin:0;
    padding:24px 12px;
    background:#F3F4F8;
    font-family:Arial,Helvetica,sans-serif;
    color:#374151;"">

    <table role=""presentation""
           width=""100%""
           cellspacing=""0""
           cellpadding=""0"">

        <tr>

            <td align=""center"">

                <table role=""presentation""
                       width=""100%""
                       cellspacing=""0""
                       cellpadding=""0""
                       style=""
                        max-width:620px;
                        background:#FFFFFF;
                        border:1px solid #E5E7EB;
                        border-radius:12px;
                        overflow:hidden;"">

                    <tr>

                        <td style=""
                            padding:25px;
                            background:#21166F;
                            color:#FFFFFF;"">

                            <div style=""
                                font-size:24px;
                                font-weight:bold;"">

                                INTRANET

                            </div>

                            <div style=""
                                font-size:13px;
                                margin-top:6px;"">

                                Módulo de Adquisiciones

                            </div>

                        </td>

                    </tr>

                    <tr>

                        <td style=""padding:28px;"">

                            <h2 style=""
                                margin:0 0 20px;
                                color:#21166F;
                                font-size:22px;"">

                                {H(titulo)}

                            </h2>

                            <p style=""
                                font-size:14px;
                                line-height:1.7;"">

                                Hola,

                            </p>

                            <p style=""
                                font-size:14px;
                                line-height:1.7;"">

                                {H(mensaje)}

                            </p>

                            <table role=""presentation""
                                   width=""100%""
                                   cellspacing=""0""
                                   cellpadding=""0""
                                   style=""
                                    margin-top:24px;
                                    border:1px solid #E5E7EB;
                                    border-radius:8px;"">

                                <tr>

                                    <td style=""padding:18px;"">

                                        <div style=""
                                            font-size:12px;
                                            color:#6B7280;"">

                                            FOLIO DE SOLICITUD

                                        </div>

                                        <div style=""
                                            color:#21166F;
                                            font-size:19px;
                                            font-weight:bold;
                                            margin-top:6px;"">

                                            {H(solicitud.Folio)}

                                        </div>

                                        <div style=""
                                            margin-top:18px;
                                            font-size:14px;"">

                                            <strong>Solicitud:</strong>

                                            {H(solicitud.Titulo)}

                                        </div>

                                        <div style=""
                                            margin-top:12px;
                                            font-size:14px;"">

                                            <strong>Área:</strong>

                                            {H(solicitud.Area)}

                                        </div>

                                        <div style=""
                                            margin-top:12px;
                                            font-size:14px;"">

                                            <strong>Fecha:</strong>

                                            {solicitud.FechaSolicitud:dd/MM/yyyy}

                                        </div>

                                        <div style=""
                                            margin-top:16px;"">

                                            <span style=""
                                                display:inline-block;
                                                color:#FFFFFF;
                                                background:{colorEstado};
                                                font-size:12px;
                                                font-weight:bold;
                                                padding:8px 12px;
                                                border-radius:5px;"">

                                                {H(estado)}

                                            </span>

                                        </div>

                                    </td>

                                </tr>

                            </table>

                            {bloqueComentario}

                            <div style=""
                                margin-top:28px;
                                text-align:center;"">

                                <a href=""{enlace}""
                                   style=""
                                    display:inline-block;
                                    background:#21166F;
                                    color:#FFFFFF;
                                    text-decoration:none;
                                    padding:14px 24px;
                                    font-weight:bold;
                                    font-size:14px;
                                    border-radius:6px;"">

                                    Consultar solicitud

                                </a>

                            </div>

                            <p style=""
                                margin-top:24px;
                                color:#6B7280;
                                font-size:12px;
                                line-height:1.6;"">

                                Para consultar el expediente completo,
                                las cotizaciones y el historial de
                                autorizaciones, ingresa a la INTRANET.

                            </p>

                        </td>

                    </tr>

                    <tr>

                        <td style=""
                            padding:20px;
                            background:#F8F9FC;
                            border-top:1px solid #E5E7EB;
                            color:#6B7280;
                            text-align:center;
                            font-size:12px;
                            line-height:1.6;"">

                            Notificación automática de la INTRANET.

                            <br />

                            Por favor, no respondas a este mensaje.

                        </td>

                    </tr>

                </table>

            </td>

        </tr>

    </table>

</body>

</html>";

            // =============================================
            // ENVIAR MEDIANTE SERVICIO EXISTENTE
            // =============================================

            await _emailSender.SendEmailAsync(
                destinatario.Email,
                asunto,
                html
            );
        }
    }
}