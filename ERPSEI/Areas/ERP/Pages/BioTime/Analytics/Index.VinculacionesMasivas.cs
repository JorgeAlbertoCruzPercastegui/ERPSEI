using System.Security.Claims;
using System.Linq;
using System.Collections.Generic;
using ERPSEI.Services.RelojChecador;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace ERPSEI.Areas.ERP.Pages.BioTime.Analytics;

public sealed partial class IndexModel
{
    public sealed class ValidacionMasivaBioTimeInput
    {
        public bool ConfirmarIdentidades { get; set; }
        public List<VinculacionMasivaSolicitud> Vinculaciones { get; set; } = new();
    }

    public sealed class VinculacionMasivaSolicitud { public long Id { get; set; } public DateTime FechaInicio { get; set; } public DateTime? FechaFin { get; set; } }

    [ValidateAntiForgeryToken]
    public async Task<IActionResult> OnPostValidarVinculacionesMasivasAsync(
        [FromBody] ValidacionMasivaBioTimeInput input,
        [FromServices] RelojVinculacionesBioTimeService servicio,
        [FromServices] RelojVinculacionesBioTimeAdminService admin,
        CancellationToken ct)
    {
        if (User.Identity?.IsAuthenticated != true) return Unauthorized();
        if (!PuedeAdministrarVinculaciones) return Forbid();
        var actor = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrWhiteSpace(actor)) return Unauthorized();
        if (input == null || !ModelState.IsValid || !input.ConfirmarIdentidades ||
            input.Vinculaciones == null || input.Vinculaciones.Count is < 1 or > 250 ||
            input.Vinculaciones.Any(x => x == null || x.Id <= 0) ||
            input.Vinculaciones.Select(x => x.Id).Distinct().Count() != input.Vinculaciones.Count)
            return BadRequest(new { success = false, message = "Selecciona entre 1 y 250 vinculaciones distintas y confirma sus identidades." });
        try
        {
            // Revalidar candidatos y fechas en el servidor antes de iniciar el lote.
            var candidatos = (await admin.ObtenerTodasAsync(ct)).Where(x => x.CandidatoMasivo).ToDictionary(x => x.Id);
            foreach (var item in input.Vinculaciones)
            {
                if (!candidatos.TryGetValue(item.Id, out var actual) || item.FechaInicio.Date != actual.FechaInicio.Date || item.FechaFin?.Date != actual.FechaFin?.Date)
                    return StatusCode(409, new { success = false, message = "Una vinculación dejó de ser candidata o cambió su vigencia. Actualiza y revisa la selección." });
            }
            var resultados = new List<RelojVinculacionesBioTimeService.VinculacionResultado>();
            foreach (var item in input.Vinculaciones)
            {
                ct.ThrowIfCancellationRequested();
                resultados.Add(await servicio.ValidarAsync(item.Id, actor, item.FechaInicio, item.FechaFin, ct));
            }
            int validadas = resultados.Count(x => x.Correcto);
            int rechazadas = resultados.Count - validadas;
            return new JsonResult(new { success = rechazadas == 0, totalSolicitadas = resultados.Count, totalValidadas = validadas, totalRechazadas = rechazadas, message = $"Validadas: {validadas}. Rechazadas: {rechazadas}.", resultados });
        }
        catch (ArgumentException ex) { return BadRequest(new { success = false, message = ex.Message }); }
        catch (SqlException ex) when (ex.Number is 1205 or 2601 or 2627)
        {
            return StatusCode(409, new { success = false, message = "Conflicto de concurrencia. Actualiza antes de reintentar; algunas operaciones podrían haberse completado." });
        }
    }
}
