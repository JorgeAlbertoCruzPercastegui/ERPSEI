using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace ERPSEI.Services.RelojChecador;

public sealed class RelojCierreAutomaticoBackgroundService(
    IServiceScopeFactory scopes, ILogger<RelojCierreAutomaticoBackgroundService> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(1));
        do
        {
            try
            {
                int n;
                do
                {
                    using var scope = scopes.CreateScope();
                    n = await scope.ServiceProvider.GetRequiredService<RelojCierreAutomaticoService>()
                        .CerrarLoteAsync(stoppingToken);
                    if (n > 0) logger.LogInformation("Jornadas digitales enviadas a revisión: {Cantidad}", n);
                } while (n == 100 && !stoppingToken.IsCancellationRequested);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested) { return; }
            catch (Exception ex) { logger.LogError(ex, "Error en cierre automático del reloj digital; se reintentará."); }
        } while (await timer.WaitForNextTickAsync(stoppingToken));
    }
}
