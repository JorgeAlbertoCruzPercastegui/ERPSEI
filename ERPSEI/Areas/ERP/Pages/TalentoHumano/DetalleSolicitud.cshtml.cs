
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading;
using System.Threading.Tasks;
using ERPSEI.Data;
using ERPSEI.Data.Entities.TalentoHumano;
using ERPSEI.Services.TalentoHumano;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.TalentoHumano
{
    [Authorize]
    public class DetalleSolicitudModel : PageModel
    {
        private readonly ApplicationDbContext _context;

        public DetalleSolicitudModel(
            ApplicationDbContext context)
        {
            _context = context;
        }

        public THSolicitud Solicitud { get; private set; } = null!;

        public THDetalleSolicitud? Detalle { get; private set; }

        public List<THHistorialSolicitud> Historial
        {
            get;
            private set;
        } = new();

        public List<THRespuesta> Respuestas
        {
            get;
            private set;
        } = new();

        public string NombreTramite =>
            MisSolicitudesModel.Tramites
                .FirstOrDefault(x =>
                    x.Tipo == Solicitud.Tipo)
                ?.Nombre ?? "Trámite";

        public string NombreEstatus =>
            MisSolicitudesModel.NombreEstatus(
                Solicitud.Estatus);

        public string ClaseEstatus =>
            Solicitud.Estatus switch
            {
                EstatusSolicitudTH.Enviada => "bg-primary",
                EstatusSolicitudTH.EnProceso => "bg-warning text-dark",
                EstatusSolicitudTH.Respondida => "bg-success",
                EstatusSolicitudTH.Cerrada => "bg-secondary",
                EstatusSolicitudTH.Rechazada => "bg-danger",
                EstatusSolicitudTH.Cancelada => "bg-secondary",
                _ => "bg-secondary"
            };

        public string FormatearFecha(DateTime fechaUtc)
        {
            return FechaTHHelper.Formatear(fechaUtc);
        }

        public string FormatearFecha(DateTime? fechaUtc)
        {
            return FechaTHHelper.Formatear(fechaUtc);
        }

        public string NombreEstatusMovimiento(
            EstatusSolicitudTH estatus)
        {
            return MisSolicitudesModel.NombreEstatus(estatus);
        }

        // ================================================
        // CONSULTA SEGURA
        // ================================================

        public async Task<IActionResult> OnGetAsync(
            long id,
            CancellationToken cancellationToken)
        {
            if (id <= 0)
            {
                return NotFound();
            }

            string? usuarioId =
                User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrWhiteSpace(usuarioId))
            {
                return Challenge();
            }

            // Nunca permitimos leer la solicitud de
            // otro colaborador.

            var solicitud = await _context.THSolicitudes
                .AsNoTracking()
                .SingleOrDefaultAsync(
                    x => x.Id == id &&
                         x.SolicitanteUserId == usuarioId,
                    cancellationToken);

            if (solicitud == null)
            {
                return NotFound();
            }

            Solicitud = solicitud;

            // ============================================
            // DETALLE DE CAPTURA
            // ============================================

            // Esta consulta se ejecuta únicamente después
            // de validar al propietario.

            Detalle = await _context.THDetallesSolicitudes
                .AsNoTracking()
                .SingleOrDefaultAsync(
                    x => x.SolicitudId == solicitud.Id,
                    cancellationToken);

            // ============================================
            // HISTORIAL
            // ============================================

            Historial = await _context.THHistorialSolicitudes
                .AsNoTracking()
                .Where(x => x.SolicitudId == solicitud.Id)
                .OrderBy(x => x.FechaHoraUtc)
                .ThenBy(x => x.Id)
                .ToListAsync(cancellationToken);

            // ============================================
            // RESPUESTAS FINALES
            // ============================================

            Respuestas = await _context.THRespuestas
                .AsNoTracking()
                .Where(x =>
                    x.SolicitudId == solicitud.Id &&
                    x.EsRespuestaFinal)
                .OrderByDescending(x => x.FechaRespuestaUtc)
                .ThenByDescending(x => x.Id)
                .ToListAsync(cancellationToken);

            return Page();
        }
    }
}
