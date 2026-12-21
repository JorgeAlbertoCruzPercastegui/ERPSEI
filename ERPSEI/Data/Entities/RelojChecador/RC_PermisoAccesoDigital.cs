namespace ERPSEI.Data.Entities.RelojChecador;

// Permiso de captura digital independiente de las solicitudes de Home Office.
public sealed class RC_PermisoAccesoDigital
{
    public long Id { get; set; }
    public string UserId { get; set; } = string.Empty;
    public bool Activo { get; set; }
    public DateTime CreadoUtc { get; set; }
    public string CreadoPorUserId { get; set; } = string.Empty;
    public DateTime? ActualizadoUtc { get; set; }
    public string? ActualizadoPorUserId { get; set; }
}