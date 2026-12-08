namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // =====================================================
        // HU8 - ENVÍO SEGURO POSTERIOR A LA TRANSACCIÓN
        // =====================================================

        private async Task NotificarCorreoHu8SeguroAsync(
            int solicitudId,
            IEnumerable<string> destinatarios,
            string tipoEvento,
            string? comentario = null)
        {
            var usuarios =
                destinatarios
                    .Where(
                        x =>
                            !string.IsNullOrWhiteSpace(x)
                    )
                    .Distinct()
                    .ToList();

            foreach (string usuarioId in usuarios)
            {
                try
                {
                    await _adquisicionesEmailService
                        .NotificarRevisionHu8Async(
                            solicitudId,
                            usuarioId,
                            tipoEvento,
                            comentario
                        );
                }
                catch (Exception ex)
                {
                    _logger.LogError(
                        ex,
                        "HU8: error enviando correo. Solicitud {SolicitudId}, evento {TipoEvento}, usuario {UsuarioId}",
                        solicitudId,
                        tipoEvento,
                        usuarioId
                    );
                }
            }
        }
    }
}