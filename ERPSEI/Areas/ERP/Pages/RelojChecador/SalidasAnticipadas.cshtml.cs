using ERPSEI.Data;
using ERPSEI.Services.RelojChecador;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace ERPSEI.Areas.ERP.Pages.RelojChecador;

[Authorize]
public sealed class SalidasAnticipadasModel(ApplicationDbContext db) : PageModel
{
    [BindProperty] public DateTime HoraPrevista { get; set; }
    [BindProperty] public string? Motivo { get; set; }
    [TempData] public string? Mensaje { get; set; }
    [TempData] public bool Correcto { get; set; }
    public string Actor { get; private set; } = "";
    public bool PuedeSolicitar { get; private set; }
    public bool EsAdministrador { get; private set; }
    public List<RelojSalidaAnticipadaService.Fila> Filas { get; private set; } = new();
    private string? UserId => User.FindFirstValue(ClaimTypes.NameIdentifier);

    public async Task<IActionResult> OnGetAsync(CancellationToken ct)
    {
        var id = UserId;
        if (string.IsNullOrWhiteSpace(id)) return Unauthorized();
        var servicio = new RelojSalidaAnticipadaService(db);
        var alcance = await servicio.AlcanceAsync(id, ct);
        if (!alcance.Valido) return Forbid();
        Actor = id; EsAdministrador = alcance.Admin;
        PuedeSolicitar = await new RelojAccesoService(db).TieneAccesoAsync(id, ct);
        Filas = await servicio.ListarAsync(id, ct);
        var ahora = RelojSalidaAnticipadaService.HoraLocal(DateTime.UtcNow);
        HoraPrevista = ahora.AddMinutes(15).Date == ahora.Date ? ahora.AddMinutes(15) : ahora.Date.AddHours(23).AddMinutes(59);
        return Page();
    }

    public async Task<IActionResult> OnPostSolicitarAsync(CancellationToken ct)
    {
        var id = UserId;
        if (string.IsNullOrWhiteSpace(id)) return Unauthorized();
        if (!ModelState.IsValid) { Mensaje = "Revisa la fecha y el motivo."; Correcto = false; return RedirectToPage(); }
        try
        {
            var r = await new RelojSalidaAnticipadaService(db).SolicitarAsync(id, HoraPrevista, Motivo, ct);
            Mensaje = r.Mensaje; Correcto = r.Ok;
        }
        catch (DbUpdateException) { Mensaje = "No se registró la solicitud. Actualiza e inténtalo nuevamente."; Correcto = false; }
        return RedirectToPage();
    }

    public async Task<IActionResult> OnPostResolverAsync(long solicitudId, string decision, string? comentario, CancellationToken ct)
    {
        var id = UserId;
        if (string.IsNullOrWhiteSpace(id)) return Unauthorized();
        if (!ModelState.IsValid || (decision != "aprobar" && decision != "rechazar") || solicitudId <= 0)
            return BadRequest();
        try
        {
            var r = await new RelojSalidaAnticipadaService(db).ResolverAsync(id, solicitudId, decision == "aprobar", comentario, ct);
            Mensaje = r.Mensaje; Correcto = r.Ok;
        }
        catch (DbUpdateException) { Mensaje = "No se guardó la resolución. Actualiza e inténtalo nuevamente."; Correcto = false; }
        return RedirectToPage();
    }

    public static string Hora(DateTime valor) => RelojSalidaAnticipadaService.HoraLocal(valor).ToString("dd/MM/yyyy HH:mm");
    public static string EstadoVisible(string estado) => estado switch
    {
        "EmergenciaPendiente" => "Emergencia · Por revisar",
        "EmergenciaJustificada" => "Emergencia justificada",
        "EmergenciaNoJustificada" => "Emergencia no justificada",
        _ => estado
    };
}
