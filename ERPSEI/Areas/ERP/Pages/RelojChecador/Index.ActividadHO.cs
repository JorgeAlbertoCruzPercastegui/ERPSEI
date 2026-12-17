using ERPSEI.Services.RelojChecador;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.RelojChecador;

public sealed partial class IndexModel
{
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> OnPostActividadHOAsync(
        [FromForm] long jornadaId, [FromForm] string accion, CancellationToken ct)
    {
        var userId = ObtenerUserId();
        if (string.IsNullOrWhiteSpace(userId)) return Unauthorized();
        if (!await _relojAcceso.TieneAccesoAsync(userId, ct)) return AccesoDenegado();
        if (jornadaId <= 0 || string.IsNullOrWhiteSpace(accion)) return BadRequest();
        try
        {
            var r = await new RelojActividadHOService(_db).ActuarAsync(userId, jornadaId, accion, ct);
            return new JsonResult(new { success = r.Ok, message = r.Mensaje })
            { StatusCode = r.Ok ? 200 : 400 };
        }
        catch (DbUpdateException)
        {
            return new JsonResult(new { success = false, message = "Actualiza el reloj e inténtalo nuevamente." })
            { StatusCode = 409 };
        }
    }
}
