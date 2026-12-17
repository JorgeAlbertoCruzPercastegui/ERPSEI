using ERPSEI.Data;
using ERPSEI.Services.RelojChecador;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using System.Data;
using System.Security.Claims;

namespace ERPSEI.Areas.ERP.Pages.RelojChecador;

[Authorize(Roles = "Administrador,Administrador TH")]
public sealed class PoliticasHOModel(ApplicationDbContext db) : PageModel
{
    [BindProperty] public int Objetivo { get; set; } = 480;
    [BindProperty] public int Inactividad { get; set; } = 20;
    [BindProperty] public bool Detectar { get; set; } = true;
    [BindProperty] public bool ValidarObjetivo { get; set; } = true;
    [TempData] public string? Mensaje { get; set; }
    public sealed record Evento(DateTime FechaUtc, string? Usuario, string Accion, string Resultado, string? Detalle, long? Jornada);
    public List<Evento> Eventos { get; private set; } = new();

    private async Task CargarEventosAsync(CancellationToken ct)
    {
        Eventos = await db.RC_Auditoria.AsNoTracking().Where(a =>
            a.Accion == RelojActividadHOService.Politica || a.Accion == "HO_POLITICA_CAMBIO" ||
            a.Accion == RelojActividadHOService.Aviso ||
            a.Accion == RelojActividadHOService.Confirmacion ||
            a.Accion == RelojActividadHOService.Inicio ||
            a.Accion == RelojActividadHOService.Fin ||
            a.Accion == RelojActividadHOService.SalidaAnticipada)
            .OrderByDescending(a => a.Id).Take(100)
            .Select(a => new Evento(a.FechaUtc,
                db.Users.Where(u => u.Id == a.AfectadoUserId).Select(u => u.UserName).FirstOrDefault(),
                a.Accion, a.Resultado, a.CodigoDetalle, a.JornadaId)).ToListAsync(ct);
    }

    public async Task OnGetAsync(CancellationToken ct)
    {
        var c = await new RelojActividadHOService(db).ConfiguracionAsync(ct);
        Objetivo = c.Objetivo; Inactividad = c.Inactividad;
        Detectar = c.Detectar; ValidarObjetivo = c.ValidarObjetivo;
        await CargarEventosAsync(ct);
    }

    public async Task<IActionResult> OnPostAsync(CancellationToken ct)
    {
        if (!ModelState.IsValid || Objetivo is < 1 or > 1440 || Inactividad is < 5 or > 120)
        {
            ModelState.AddModelError("", "El objetivo debe ser de 1 a 1440 minutos; la inactividad, de 5 a 120.");
            await CargarEventosAsync(ct);
            return Page();
        }
        var usuario = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrWhiteSpace(usuario)) return Unauthorized();
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        var servicio = new RelojActividadHOService(db);
        var antes = await servicio.ConfiguracionAsync(ct);
        var ahora = DateTime.UtcNow;
        var nuevo = $"{Objetivo}|{Inactividad}|{(Detectar ? 1 : 0)}|{(ValidarObjetivo ? 1 : 0)}";
        servicio.Agregar(usuario, RelojActividadHOService.Politica, "ACTUALIZADA", nuevo, null, ahora);
        servicio.Agregar(usuario, "HO_POLITICA_CAMBIO", "AUDITORIA",
            $"ANTES:{antes.Objetivo}|{antes.Inactividad}|{(antes.Detectar ? 1 : 0)}|{(antes.ValidarObjetivo ? 1 : 0)};DESPUES:{nuevo}",
            null, ahora);
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        Mensaje = "Política de Home Office actualizada.";
        return RedirectToPage();
    }

    public string MostrarDetalle(Evento e)
    {
        if ((e.Accion == RelojActividadHOService.Inicio || e.Accion == RelojActividadHOService.Fin ||
             e.Accion == RelojActividadHOService.Aviso) && long.TryParse(e.Detalle, out var ticks) &&
             ticks >= DateTime.MinValue.Ticks && ticks <= DateTime.MaxValue.Ticks)
            return Hora(new DateTime(ticks, DateTimeKind.Utc));
        return e.Detalle ?? "—";
    }

    public string Hora(DateTime valor) => TimeZoneInfo.ConvertTimeFromUtc(
        DateTime.SpecifyKind(valor, DateTimeKind.Utc),
        TimeZoneInfo.FindSystemTimeZoneById("America/Mexico_City")).ToString("dd/MM/yyyy HH:mm:ss");
}
