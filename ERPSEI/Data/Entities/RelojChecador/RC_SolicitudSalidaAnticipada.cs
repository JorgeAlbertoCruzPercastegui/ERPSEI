namespace ERPSEI.Data.Entities.RelojChecador;

public sealed class RC_SolicitudSalidaAnticipada
{
    public long Id { get; set; }
    public long JornadaId { get; set; }
    public string UserId { get; set; } = string.Empty;
    public string Estado { get; set; } = "Pendiente";
    public string Motivo { get; set; } = string.Empty;
    public DateTime CreadoUtc { get; set; }
    public DateTime HoraPrevistaUtc { get; set; }
    public int MinutosEfectivosSolicitud { get; set; }
    public string? ResueltoPorUserId { get; set; }
    public DateTime? ResueltoUtc { get; set; }
    public string? ComentarioResolucion { get; set; }
    public DateTime? SalidaRealUtc { get; set; }
    public int? MinutosEfectivosSalida { get; set; }
}
