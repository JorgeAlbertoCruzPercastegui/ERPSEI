using System;

namespace ERPSEI.Data.Entities.RelojChecador;

public sealed class RC_TerminalBioTime
{
    public int Id { get; set; }

    // Identificador único del dispositivo en BioTime.
    public string TerminalSn { get; set; } = string.Empty;

    // Alias descriptivo del biométrico.
    public string? NombreTerminal { get; set; }

    // Modelo físico del dispositivo.
    public string? ModeloTerminal { get; set; }

    // Información del área asignada en BioTime Cloud.
    public int? AreaBioTimeId { get; set; }

    public string? CodigoAreaBioTime { get; set; }

    public string? NombreAreaBioTime { get; set; }

    // Oficina física validada en la INTRANET.
    // Null significa pendiente de identificación.
    public int? OficinaId { get; set; }

    public bool Activo { get; set; } = true;

    // Auditoría.
    public DateTime CreadoUtc { get; set; } = DateTime.UtcNow;

    public DateTime? ActualizadoUtc { get; set; }

    public string? ActualizadoPorUserId { get; set; }
}