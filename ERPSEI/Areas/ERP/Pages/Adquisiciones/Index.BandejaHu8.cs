using ERPSEI.Services.Adquisiciones;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // =====================================================
        // HU8 - CONFIGURACIÓN DE BANDEJA CENTRAL
        // =====================================================

        private const int TamanoPaginaHu8 = 10;

        public bool PuedeVerBandejaHu8
        {
            get;
            private set;
        }

        [BindProperty(SupportsGet = true)]
        public string? BuscarRevisionHu8 { get; set; }

        [BindProperty(SupportsGet = true)]
        public int PaginaRevisionHu8 { get; set; } = 1;

        [BindProperty(SupportsGet = true)]
        public int FiltroEtapaHu8 { get; set; }

        public int TotalRevisionInicialHu8
        {
            get;
            private set;
        }

        public int TotalValidacionFinalHu8
        {
            get;
            private set;
        }

        public int TotalResultadosHu8
        {
            get;
            private set;
        }

        public int TotalPaginasHu8
        {
            get;
            private set;
        } = 1;

        public List<RevisionCentralHu8Dto>
            SolicitudesRevisionHu8
        {
            get;
            private set;
        } = new();

        // =====================================================
        // DTO DE SOLICITUDES PENDIENTES
        // =====================================================

        public sealed class RevisionCentralHu8Dto
        {
            public int Id { get; set; }

            public string Folio { get; set; }
                = string.Empty;

            public string Titulo { get; set; }
                = string.Empty;

            public string Area { get; set; }
                = string.Empty;

            public string Solicitante { get; set; }
                = string.Empty;

            public string UsuarioSolicitanteId { get; set; }
                = string.Empty;

            public int EstatusId { get; set; }

            public DateTime FechaSolicitud { get; set; }

            public DateTime? FechaEnvio { get; set; }

            public bool PuedeDecidir { get; set; }
            public bool PuedeRechazar { get; set; }

            public bool EsRevisionInicial =>
                EstatusId ==
                    AdquisicionesFlujoHu8
                        .PendienteRevisionInicial;

            public bool EsValidacionFinal =>
                EstatusId ==
                    AdquisicionesFlujoHu8
                        .PendienteValidacionFinal;
        }

        // =====================================================
        // CARGAR BANDEJA CENTRAL
        // =====================================================

        private async Task CargarBandejaHu8Async(
            string usuarioId)
        {
            var ct = HttpContext.RequestAborted;

            SolicitudesRevisionHu8 = new();

            TotalRevisionInicialHu8 = 0;
            TotalValidacionFinalHu8 = 0;
            TotalResultadosHu8 = 0;
            TotalPaginasHu8 = 1;

            // =============================================
            // VALIDAR ROL Y PERMISOS CENTRALES
            // =============================================

            bool esCentral =
                await AdquisicionesFlujoHu8
                    .EsAdministradorCentralAsync(
                        _context,
                        usuarioId,
                        ct
                    );

            bool agenteSeguimiento = await AdquisicionesFlujoHu8.EsAgenteSeguimientoAsync(_context, usuarioId, ct);
            bool agenteRechazo = await AdquisicionesFlujoHu8.EsAgenteElegibleAsync(_context, usuarioId, ct);
            PuedeVerBandejaHu8 = esCentral || agenteSeguimiento;
            if (!PuedeVerBandejaHu8)
            {
                return;
            }

            // =============================================
            // CONSULTA BASE
            // =============================================

            var consultaBase =
                _context.AdqSolicitudes
                    .AsNoTracking()
                    .Where(
                        x =>
                            !x.Eliminado &&
                            x.VersionFlujo ==
                                AdquisicionesFlujoHu8
                                    .VersionActual &&
                            (esCentral || (x.FechaEnvio.HasValue &&
                                x.EstatusId == AdquisicionesFlujoHu8.PendienteRevisionInicial)) &&
                            (
                                x.EstatusId ==
                                    AdquisicionesFlujoHu8
                                        .PendienteRevisionInicial ||
                                x.EstatusId ==
                                    AdquisicionesFlujoHu8
                                        .PendienteValidacionFinal
                            )
                    );

            // =============================================
            // INDICADORES
            // =============================================

            TotalRevisionInicialHu8 =
                await consultaBase.CountAsync(
                    x =>
                        x.EstatusId ==
                            AdquisicionesFlujoHu8
                                .PendienteRevisionInicial,
                    ct
                );

            TotalValidacionFinalHu8 =
                await consultaBase.CountAsync(
                    x =>
                        x.EstatusId ==
                            AdquisicionesFlujoHu8
                                .PendienteValidacionFinal,
                    ct
                );

            // =============================================
            // FILTRO POR ETAPA
            // =============================================

            if (FiltroEtapaHu8 ==
                    AdquisicionesFlujoHu8
                        .PendienteRevisionInicial ||
                FiltroEtapaHu8 ==
                    AdquisicionesFlujoHu8
                        .PendienteValidacionFinal)
            {
                consultaBase =
                    consultaBase.Where(
                        x =>
                            x.EstatusId ==
                                FiltroEtapaHu8
                    );
            }
            else
            {
                FiltroEtapaHu8 = 0;
            }

            // =============================================
            // BÚSQUEDA
            // =============================================

            BuscarRevisionHu8 =
                BuscarRevisionHu8?.Trim();

            if (!string.IsNullOrWhiteSpace(
                    BuscarRevisionHu8))
            {
                if (BuscarRevisionHu8.Length > 100)
                {
                    BuscarRevisionHu8 =
                        BuscarRevisionHu8[..100];
                }

                string busqueda =
                    BuscarRevisionHu8;

                consultaBase =
                    consultaBase.Where(
                        x =>
                            x.Folio.Contains(busqueda) ||
                            x.Titulo.Contains(busqueda) ||
                            x.Area.Nombre.Contains(busqueda)
                    );
            }

            // =============================================
            // PAGINACIÓN
            // =============================================

            TotalResultadosHu8 =
                await consultaBase.CountAsync(ct);

            TotalPaginasHu8 =
                Math.Max(
                    1,
                    (int)Math.Ceiling(
                        TotalResultadosHu8 /
                        (double)TamanoPaginaHu8
                    )
                );

            PaginaRevisionHu8 =
                Math.Clamp(
                    PaginaRevisionHu8,
                    1,
                    TotalPaginasHu8
                );

            // =============================================
            // OBTENER SOLICITUDES
            // =============================================

            SolicitudesRevisionHu8 =
                await consultaBase

                    .OrderBy(
                        x => x.FechaEnvio
                    )

                    .ThenBy(
                        x => x.Id
                    )

                    .Skip(
                        (PaginaRevisionHu8 - 1) *
                        TamanoPaginaHu8
                    )

                    .Take(
                        TamanoPaginaHu8
                    )

                    .Select(
                        x => new RevisionCentralHu8Dto
                        {
                            Id = x.Id,

                            Folio = x.Folio,

                            Titulo = x.Titulo,

                            Area =
                                x.Area.Nombre,

                            Solicitante =
                                x.EmpleadoSolicitante != null
                                    ? x.EmpleadoSolicitante.NombreCompleto
                                    : (
                                        x.UsuarioSolicitante.UserName ??
                                        x.UsuarioSolicitante.Email ??
                                        "Solicitante"
                                    ),

                            UsuarioSolicitanteId =
                                x.UsuarioSolicitanteId,

                            EstatusId =
                                x.EstatusId,

                            FechaSolicitud =
                                x.FechaSolicitud,

                            FechaEnvio =
                                x.FechaEnvio,

                            PuedeDecidir = esCentral && (x.UsuarioSolicitanteId != usuarioId ||
                                (x.EstatusId == AdquisicionesFlujoHu8.PendienteValidacionFinal &&
                                 x.Aprobaciones.Any(a => a.Orden == 1 &&
                                     a.TipoAprobacion == AdquisicionesFlujoHu8.TipoRevisionInicial &&
                                     a.Estatus == AdquisicionesFlujoHu8.EstadoRevisionNoAplica &&
                                     a.UsuarioAprobadorId == usuarioId && a.FechaRespuesta.HasValue))),
                            PuedeRechazar = (esCentral && (x.UsuarioSolicitanteId != usuarioId ||
                                (x.EstatusId == AdquisicionesFlujoHu8.PendienteValidacionFinal &&
                                 x.Aprobaciones.Any(a => a.Orden == 1 &&
                                     a.TipoAprobacion == AdquisicionesFlujoHu8.TipoRevisionInicial &&
                                     a.Estatus == AdquisicionesFlujoHu8.EstadoRevisionNoAplica &&
                                     a.UsuarioAprobadorId == usuarioId && a.FechaRespuesta.HasValue)))) ||
                                (agenteRechazo && x.UsuarioSolicitanteId != usuarioId &&
                                 x.EstatusId == AdquisicionesFlujoHu8.PendienteRevisionInicial)
                        }
                    )

                    .ToListAsync(ct);
        }
    }
}