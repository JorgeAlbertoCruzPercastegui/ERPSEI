
using System;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using ERPSEI.Data.Entities.TalentoHumano;
using ERPSEI.Models.TalentoHumano;
using ERPSEI.Services.TalentoHumano;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace ERPSEI.Areas.ERP.Pages.TalentoHumano
{
    [Authorize]
    public class NuevaSolicitudModel : PageModel
    {
        private readonly ISolicitudesTHService _solicitudesService;
        private readonly ILogger<NuevaSolicitudModel> _logger;

        public NuevaSolicitudModel(
            ISolicitudesTHService solicitudesService,
            ILogger<NuevaSolicitudModel> logger)
        {
            _solicitudesService = solicitudesService;
            _logger = logger;
        }

        // =====================================================
        // MODELO DE CAPTURA
        // =====================================================

        [BindProperty]
        public CapturaSolicitudTHInput Input { get; set; } = new();

        public bool MostrarResumen { get; private set; }

        // =====================================================
        // DATOS DEL TRÁMITE
        // =====================================================

        public string NombreTramite =>
            MisSolicitudesModel.Tramites
                .FirstOrDefault(x => x.Tipo == Input.Tipo)
                ?.Nombre ?? "Trámite no identificado";

        public string DescripcionTramite =>
            MisSolicitudesModel.Tramites
                .FirstOrDefault(x => x.Tipo == Input.Tipo)
                ?.Descripcion ?? string.Empty;

        public bool EsNomina =>
            Input.Tipo == TipoSolicitudTH.DesgloseNomina ||
            Input.Tipo == TipoSolicitudTH.ComprobanteNominaCFDI;

        public bool EsSolicitudEconomica =>
            Input.Tipo == TipoSolicitudTH.Prestamo ||
            Input.Tipo == TipoSolicitudTH.AnticipoFondoAhorro;

        // =====================================================
        // GET - SELECCIONAR TRÁMITE
        // =====================================================

        public IActionResult OnGet(int? tipo)
        {
            if (!tipo.HasValue ||
                !Enum.IsDefined(
                    typeof(TipoSolicitudTH),
                    tipo.Value))
            {
                return RedirectToPage(
                    "/TalentoHumano/MisSolicitudes",
                    new { area = "ERP" });
            }

            Input = new CapturaSolicitudTHInput
            {
                Tipo = (TipoSolicitudTH)tipo.Value
            };

            MostrarResumen = false;

            return Page();
        }

        // =====================================================
        // POST - REVISAR INFORMACIÓN
        // =====================================================

        public IActionResult OnPostRevisar()
        {
            if (!TipoValido())
            {
                return Page();
            }

            if (!ModelState.IsValid)
            {
                MostrarResumen = false;
                return Page();
            }

            // La revisión no genera folios ni guarda datos.
            MostrarResumen = true;

            return Page();
        }

        // =====================================================
        // POST - CONFIRMAR Y GUARDAR
        // =====================================================

        [ValidateAntiForgeryToken]
        public async Task<IActionResult> OnPostConfirmarAsync(
            CancellationToken cancellationToken)
        {
            MostrarResumen = false;

            if (User.Identity?.IsAuthenticated != true)
            {
                return Challenge();
            }

            if (!TipoValido())
            {
                return Page();
            }

            // Validamos nuevamente en el servidor.
            // Una petición POST directa no omite las reglas.
            if (!ModelState.IsValid)
            {
                return Page();
            }

            try
            {
                var solicitud =
                    await _solicitudesService
                        .CrearSolicitudConDetalleAsync(
                            Input,
                            User,
                            cancellationToken);

                _logger.LogInformation(
                    "Solicitud TH registrada. Id: {SolicitudId}, Folio: {Folio}",
                    solicitud.Id,
                    solicitud.Folio);

                // Se usa PRG: Post -> Redirect -> Get.
                // Actualizar el navegador no repite el POST.
                TempData["TH_SolicitudCreada"] =
                    "Tu solicitud se registró correctamente.";

                return RedirectToPage(
                    "/TalentoHumano/DetalleSolicitud",
                    new
                    {
                        area = "ERP",
                        id = solicitud.Id
                    });
            }
            catch (ValidationException ex)
            {
                _logger.LogWarning(
                    "Validación rechazada en solicitud TH: {Motivo}",
                    ex.Message);

                ModelState.AddModelError(
                    string.Empty,
                    "Revisa los datos de tu solicitud: " +
                    ex.Message);
            }
            catch (UnauthorizedAccessException)
            {
                _logger.LogWarning(
                    "Intento de registro TH con cuenta no habilitada.");

                ModelState.AddModelError(
                    string.Empty,
                    "Tu cuenta no está habilitada para " +
                    "registrar solicitudes.");
            }
            catch (ArgumentException)
            {
                ModelState.AddModelError(
                    string.Empty,
                    "El trámite seleccionado no es válido.");
            }
            catch (InvalidOperationException ex)
            {
                _logger.LogWarning(
                    "Solicitud TH no registrada: {Motivo}",
                    ex.Message);

                ModelState.AddModelError(
                    string.Empty,
                    "No fue posible registrar la solicitud. " +
                    "Verifica que tu cuenta esté vinculada " +
                    "a un colaborador activo.");
            }
            catch (DbUpdateException ex)
            {
                _logger.LogError(
                    ex,
                    "Error de base de datos al registrar solicitud TH.");

                ModelState.AddModelError(
                    string.Empty,
                    "Ocurrió un error al guardar la solicitud. " +
                    "No vuelvas a enviarla sin revisar primero " +
                    "Mis Solicitudes.");
            }

            // Si ocurre un error, conservamos los campos
            // capturados y mostramos el mensaje correspondiente.
            return Page();
        }

        // =====================================================
        // VALIDACIÓN DE TIPO DE TRÁMITE
        // =====================================================

        private bool TipoValido()
        {
            if (Enum.IsDefined(
                typeof(TipoSolicitudTH),
                Input.Tipo))
            {
                return true;
            }

            ModelState.AddModelError(
                "Input.Tipo",
                "El trámite seleccionado no es válido.");

            return false;
        }
    }
}
