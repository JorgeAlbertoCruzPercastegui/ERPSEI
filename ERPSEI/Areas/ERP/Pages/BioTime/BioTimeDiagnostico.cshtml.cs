using ERPSEI.Services.BioTimeIntegration;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using System.Text.Json;

namespace ERPSEI.Areas.ERP.Pages.BioTime;

[Authorize(Roles = "Administrador,Master")]
public class BioTimeDiagnosticoModel : PageModel
{
    private readonly BioTimeApiClient _api;
    private readonly IWebHostEnvironment _environment;

    public BioTimeDiagnosticoModel(
        BioTimeApiClient api,
        IWebHostEnvironment environment)
    {
        _api = api;
        _environment = environment;
    }

    public string? Resultado { get; private set; }

    public string? Error { get; private set; }

    public async Task<IActionResult> OnGetAsync()
    {
        if (!_environment.IsDevelopment())
        {
            return NotFound();
        }

        Response.Headers["Cache-Control"] =
            "no-store, no-cache";

        try
        {
            var resultado =
                await _api.DiagnosticarTerminalesAsync(
                    HttpContext.RequestAborted);

            Resultado = JsonSerializer.Serialize(
                resultado,
                new JsonSerializerOptions
                {
                    WriteIndented = true
                });
        }
        catch (OperationCanceledException)
            when (HttpContext.RequestAborted.IsCancellationRequested)
        {
            throw;
        }
        catch (HttpRequestException ex)
        {
            Error = ex.StatusCode.HasValue
                ? $"BioTime rechazó la solicitud. HTTP {(int)ex.StatusCode.Value}."
                : "No fue posible establecer conexión con BioTime.";
        }
        catch (Exception)
        {
            Error =
                "No fue posible completar el diagnóstico.";
        }

        return Page();
    }
}