using System;

namespace ERPSEI.Data.Entities.BioTime;

public class BioTimeChecada
{
    // Identificador original de la transacción BioTime.
    public long Id { get; set; }

    public string EmpCode { get; set; } = "";

    // Fecha y hora local proporcionada por BioTime.
    public DateTime FechaHora { get; set; }

    public string? PunchState { get; set; }

    public int? VerifyType { get; set; }

    public string? TerminalSn { get; set; }

    // Nombre del biométrico reportado por la API.
    public string? TerminalAlias { get; set; }

    // Área reportada por la API.
    public string? AreaAlias { get; set; }

    // Oficina física identificada para esta checada.
    public int? OficinaId { get; set; }

    public DateTime SincronizadoUtc { get; set; }
}