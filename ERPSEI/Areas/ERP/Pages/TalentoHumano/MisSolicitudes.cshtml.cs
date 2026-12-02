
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
    public class MisSolicitudesModel : PageModel
    {
        private readonly ApplicationDbContext _context;

        public MisSolicitudesModel(ApplicationDbContext context)
        {
            _context = context;
        }

        // ================================================
        // CATÁLOGO DE TRÁMITES
        // ================================================

        public sealed record OpcionTramite(
            TipoSolicitudTH Tipo,
            string Nombre,
            string Descripcion,
            string Icono,
            string Grupo);

        public static readonly IReadOnlyList<OpcionTramite> Tramites =
            new List<OpcionTramite>
            {
                new(
                    TipoSolicitudTH.ConstanciaLaboral,
                    "Constancia laboral",
                    "Solicita tu constancia laboral.",
                    "bi-file-earmark-text",
                    "Documentación laboral"),

                new(
                    TipoSolicitudTH.DesgloseNomina,
                    "Desglose de nómina",
                    "Solicita el desglose de tu nómina.",
                    "bi-receipt",
                    "Nómina"),

                new(
                    TipoSolicitudTH.ComprobanteNominaCFDI,
                    "Comprobante de nómina CFDI",
                    "Solicita tu comprobante fiscal.",
                    "bi-file-earmark-check",
                    "Nómina"),

                new(
                    TipoSolicitudTH.VacacionesSaldo,
                    "Saldo de vacaciones",
                    "Consulta o aclara tu saldo vacacional.",
                    "bi-calendar-check",
                    "Vacaciones y prestaciones"),

                new(
                    TipoSolicitudTH.Prestamo,
                    "Préstamo",
                    "Solicita un préstamo para revisión.",
                    "bi-cash-coin",
                    "Apoyos económicos"),

                new(
                    TipoSolicitudTH.AnticipoFondoAhorro,
                    "Anticipo de fondo de ahorro",
                    "Solicita un anticipo de tu fondo.",
                    "bi-wallet2",
                    "Apoyos económicos"),

                new(
                    TipoSolicitudTH.CreditoInfonavit,
                    "Crédito Infonavit",
                    "Solicita información o aclaraciones.",
                    "bi-house-door",
                    "Vacaciones y prestaciones")
            };

        // ================================================
        // FILTROS GET
        // ================================================

        [BindProperty(SupportsGet = true)]
        public string? BuscarFolio { get; set; }

        [BindProperty(SupportsGet = true)]
        public TipoSolicitudTH? TipoFiltro { get; set; }

        [BindProperty(SupportsGet = true)]
        public EstatusSolicitudTH? EstatusFiltro { get; set; }

        [BindProperty(SupportsGet = true)]
        public int Pagina { get; set; } = 1;

        // ================================================
        // PAGINACIÓN
        // ================================================

        public const int RegistrosPorPagina = 10;

        public int TotalRegistros { get; private set; }

        public int TotalPaginas { get; private set; }

        public int RegistroInicial =>
            TotalRegistros == 0
                ? 0
                : ((Pagina - 1) * RegistrosPorPagina) + 1;

        public int RegistroFinal =>
            Math.Min(
                Pagina * RegistrosPorPagina,
                TotalRegistros);

        public bool TienePaginaAnterior => Pagina > 1;

        public bool TienePaginaSiguiente =>
            Pagina < TotalPaginas;

        public int InicioPaginador =>
            Math.Max(1, Pagina - 2);

        public int FinPaginador =>
            Math.Min(TotalPaginas, Pagina + 2);

        public List<THSolicitud> Solicitudes { get; private set; }
            = new();

        public string NombreTipo(TipoSolicitudTH tipo)
        {
            return Tramites
                .FirstOrDefault(x => x.Tipo == tipo)
                ?.Nombre ?? "Trámite";
        }

        public static string NombreEstatus(
            EstatusSolicitudTH estatus)
        {
            return estatus switch
            {
                EstatusSolicitudTH.Enviada => "Enviada",
                EstatusSolicitudTH.EnProceso => "En proceso",
                EstatusSolicitudTH.Respondida => "Respondida",
                EstatusSolicitudTH.Cerrada => "Cerrada",
                EstatusSolicitudTH.Rechazada => "Rechazada",
                EstatusSolicitudTH.Cancelada => "Cancelada",
                _ => "Sin clasificar"
            };
        }

        public static string ClaseEstatus(
            EstatusSolicitudTH estatus)
        {
            return estatus switch
            {
                EstatusSolicitudTH.Enviada =>
                    "th-status-enviada",

                EstatusSolicitudTH.EnProceso =>
                    "th-status-proceso",

                EstatusSolicitudTH.Respondida =>
                    "th-status-respondida",

                EstatusSolicitudTH.Cerrada =>
                    "th-status-cerrada",

                EstatusSolicitudTH.Rechazada =>
                    "th-status-rechazada",

                EstatusSolicitudTH.Cancelada =>
                    "th-status-cerrada",

                _ => "th-status-cerrada"
            };
        }

        public string FormatearFecha(DateTime fechaUtc)
        {
            return FechaTHHelper.Formatear(fechaUtc);
        }

        // ================================================
        // CONSULTA DE SOLICITUDES
        // ================================================

        public async Task<IActionResult> OnGetAsync(
            CancellationToken cancellationToken)
        {
            string? usuarioId =
                User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrWhiteSpace(usuarioId))
            {
                return Challenge();
            }

            // Obligatorio: todas las consultas se limitan
            // al propietario autenticado.

            IQueryable<THSolicitud> consulta =
                _context.THSolicitudes
                    .AsNoTracking()
                    .Where(x =>
                        x.SolicitanteUserId == usuarioId);

            // ============================================
            // BUSCADOR DE FOLIOS
            // ============================================

            BuscarFolio = BuscarFolio?.Trim();

            if (!string.IsNullOrWhiteSpace(BuscarFolio))
            {
                if (BuscarFolio.Length > 40)
                {
                    TotalRegistros = 0;
                    TotalPaginas = 0;
                    Pagina = 1;

                    return Page();
                }

                string folio = BuscarFolio;

                consulta = consulta.Where(x =>
                    x.Folio.Contains(folio));
            }

            // ============================================
            // FILTRO DE TRÁMITE
            // ============================================

            if (TipoFiltro.HasValue)
            {
                if (!Enum.IsDefined(
                    typeof(TipoSolicitudTH),
                    TipoFiltro.Value))
                {
                    return BadRequest(
                        "El tipo de trámite no es válido.");
                }

                TipoSolicitudTH tipo = TipoFiltro.Value;

                consulta = consulta.Where(x =>
                    x.Tipo == tipo);
            }

            // ============================================
            // FILTRO DE ESTATUS
            // ============================================

            if (EstatusFiltro.HasValue)
            {
                if (!Enum.IsDefined(
                    typeof(EstatusSolicitudTH),
                    EstatusFiltro.Value))
                {
                    return BadRequest(
                        "El estatus seleccionado no es válido.");
                }

                EstatusSolicitudTH estatus =
                    EstatusFiltro.Value;

                consulta = consulta.Where(x =>
                    x.Estatus == estatus);
            }

            // ============================================
            // CONTAR ANTES DE PAGINAR
            // ============================================

            TotalRegistros =
                await consulta.CountAsync(cancellationToken);

            TotalPaginas = (int)Math.Ceiling(
                TotalRegistros / (double)RegistrosPorPagina);

            // ============================================
            // NORMALIZAR NÚMERO DE PÁGINA
            // ============================================

            if (Pagina < 1)
            {
                Pagina = 1;
            }

            if (TotalPaginas > 0 && Pagina > TotalPaginas)
            {
                Pagina = TotalPaginas;
            }

            // ============================================
            // PAGINACIÓN REAL EN SQL SERVER
            // ============================================

            Solicitudes = await consulta
                .OrderByDescending(x => x.FechaEnvioUtc)
                .ThenByDescending(x => x.Id)
                .Skip((Pagina - 1) * RegistrosPorPagina)
                .Take(RegistrosPorPagina)
                .ToListAsync(cancellationToken);

            return Page();
        }

        // ================================================
        // BLOQUEO DEL MÉTODO ANTIGUO DE CREACIÓN
        // ================================================

        public IActionResult OnPostCrear()
        {
            return NotFound();
        }
    }
}
