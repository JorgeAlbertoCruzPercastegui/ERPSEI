using Microsoft.AspNetCore.Mvc.RazorPages;
using ERPSEI.Data;
using ERPSEI.Data.Entities.Empleados;
using ERPSEI.Data.Entities.Usuarios;
using ERPSEI.Data.Managers;
using ERPSEI.Data.Managers.Empleados;
using ERPSEI.Data.Managers.Usuarios;
using ERPSEI.Email;
using ERPSEI.Pages.Shared;
using ERPSEI.Requests;
using ERPSEI.Resources;
using ERPSEI.Utils;
using ExcelDataReader;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.Extensions.Localization;
using Newtonsoft.Json;
using System.ComponentModel.DataAnnotations;
using System.Data;
using System.Net.Mime;
using System.Text;
using System.Web;
using Microsoft.DotNet.MSIdentity.Shared;
using Microsoft.EntityFrameworkCore;
using ERPSEI.Requests;
using OfficeOpenXml;
using NPOI.SS.UserModel;
using NPOI.XSSF.UserModel;
using iText.Layout;
using MathNet.Numerics.Distributions;
using ERPSEI.Data.Entities.Vacaciones;
using ERPSEI.Data.Managers.Vacaciones;
using ERPSEI.Areas.ERP.Pages;
using ERPSEI.Data.Managers.ActivosFijos;
using System.Security.Claims;
using iText.Commons.Actions.Contexts;
using OfficeOpenXml.Style;
using System.Drawing;

namespace ERPSEI.Areas.ERP.Pages
{
    [Authorize]
    public class VacacionesModel : ERPPageModel
    {
        private readonly IStringLocalizer<VacacionesModel> stringLocalizer;
        private readonly ILogger<VacacionesModel> logger;
        private readonly AppUserManager appUserManager;
        private readonly AppUserManager userManager;
        private readonly IStringLocalizer<VacacionesModel> localizer;
        private readonly ISolicitudVacacionesManager solicitudVacacionesManager;
        private readonly IEmailSender _emailSender;
        private readonly IPoliticaVacacionManager politicaVacacionManager;

        //private readonly IActivoFijoManager activoFijoManager;
        //private readonly ICategoriaActivosFijosManager categoriaActivoFijoManager;
        //private readonly ITipoActivosFijosManager tipoActivoFijoManager;
        private readonly IEmpleadoManager empleadoActivoFijoManager;


        //private readonly Data.ApplicationDbContext db;
        ApplicationDbContext db;

        //private static List<(Empleado empleado, decimal nuevoSaldo)> _previewImportacionVacaciones = new();
        private static List<(int empleadoId, decimal nuevoSaldo)> _previewImportacionVacaciones = new();

        public bool EsJefeInmediato { get; set; }
        public bool PuedeAprobarJefeDirecto { get; set; }
        public bool PuedeAprobarTH { get; set; }
        public bool PuedeExportarDetalleVacaciones { get; set; }
        public bool CumplioPrimerAnio { get; set; }


        [BindProperty]
        public SolicitudVacaciones? SolicitudVacacionesList { get; set; }

        [BindProperty]
        public EditarSolicitudVacacionesModel InputEditarSolicitud { get; set; } = new();

        public class EditarSolicitudVacacionesModel
        {
            public int Id { get; set; }
            public DateTime FechaInicio { get; set; }
            public DateTime FechaFin { get; set; }
            public string? ComentarioEmpleado { get; set; }
        }

        [BindProperty]
        public InputFiltroVacacionesModel InputFiltro { get; set; }
        public class InputFiltroVacacionesModel
        {
            [Display(Name = "Empleado")]
            [StringLength(50, ErrorMessage = "FieldLength", MinimumLength = 3)]
            [RegularExpression(RegularExpressions.AlphanumSpaceCommaDotParenthesisAmpersandMiddleDash, ErrorMessage = "PersonName")]
            public string? Empleado { get; set; }

            [Display(Name = "Autorizador")]
            [StringLength(50, ErrorMessage = "FieldLength", MinimumLength = 3)]
            [RegularExpression(RegularExpressions.AlphanumSpaceCommaDotParenthesisAmpersandMiddleDash, ErrorMessage = "PersonName")]
            public string? Autorizador { get; set; }

            [Display(Name = "Estado")]
            public EstadoSolicitud? Estado { get; set; }

            [Display(Name = "Fecha Inicio")]
            [DataType(DataType.Date, ErrorMessage = "Debe seleccionar una fecha válida.")]
            public DateTime? FechaInicioDesde { get; set; }

            [Display(Name = "Fecha Fin")]
            [DataType(DataType.Date, ErrorMessage = "Debe seleccionar una fecha válida.")]
            public DateTime? FechaFinHasta { get; set; }

            // Validación adicional (opcional) para coherencia de fechas
            public bool RangoDeFechasEsValido =>
                !FechaInicioDesde.HasValue || !FechaFinHasta.HasValue || FechaInicioDesde <= FechaFinHasta;
        }

        [BindProperty]
        public VacacionesTableModel InputVacaciones { get; set; }

        public class VacacionesTableModel
        {
            [Display(Name = "ID")]
            public int Id { get; set; }

            [Display(Name = "Empleado")]
            [Required]
            [StringLength(100, ErrorMessage = "El nombre del empleado no puede exceder los 100 caracteres.")]
            public string Empleado { get; set; } = string.Empty;

            [Display(Name = "Fecha Inicio")]
            [DataType(DataType.Date, ErrorMessage = "Debe ser una fecha válida.")]
            public DateTime FechaInicio { get; set; }

            [Display(Name = "Fecha Fin")]
            [DataType(DataType.Date, ErrorMessage = "Debe ser una fecha válida.")]
            public DateTime FechaFin { get; set; }

            [Display(Name = "Días solicitados")]
            [Range(1, 365, ErrorMessage = "Los días solicitados deben ser entre 1 y 365.")]
            public int DiasSolicitados { get; set; }

            [Display(Name = "Estado")]
            [Required]
            [StringLength(20, ErrorMessage = "El estado no puede exceder los 20 caracteres.")]
            public string Estado { get; set; } = string.Empty;

            [Display(Name = "Autorizador")]
            [StringLength(100, ErrorMessage = "El nombre del autorizador no puede exceder los 100 caracteres.")]
            public string Autorizador { get; set; } = string.Empty;

            [Display(Name = "Fecha Solicitud")]
            [DataType(DataType.Date, ErrorMessage = "Debe ser una fecha válida.")]
            public DateTime FechaSolicitud { get; set; }
        }

        public List<Empleado> Empleados { get; set; } = new();
        public List<Empleado> Autorizadores { get; set; } = new();

        //Modal crear, editar y eliminar
        [BindProperty]
        public InputSolicitudVacacionesModel InputSolicitud { get; set; }

        public int EmpleadoId { get; set; } // lo puedes setear al cargar la vista
        public decimal DiasDisponibles { get; set; } // lo puedes calcular desde el backend
        public class InputSolicitudVacacionesModel
        {
            [Required]
            [DataType(DataType.Date)]
            public DateTime FechaInicio { get; set; }

            [Required]
            [DataType(DataType.Date)]
            public DateTime FechaFin { get; set; }

            [StringLength(300)]
            public string? ComentarioEmpleado { get; set; }

            public int EmpleadoId { get; set; }

            public bool EsVacacionAnticipada { get; set; }

            public bool EsVacacionSiguientePeriodo { get; set; }
        }

        public List<VacacionesAcumuladasModel> ListaVacacionesAcumuladas { get; set; } = new();

        public class VacacionesAcumuladasModel
        {
            public DateTime Fecha { get; set; }
            public decimal NumeroDias { get; set; }
            public string Tipo { get; set; } = string.Empty;
            public DateTime? Vencimiento { get; set; }
            public string Periodo { get; set; } = string.Empty;
        }

        public List<VacacionesTomadasModel> ListaVacacionesTomadas { get; set; } = new();
        public class VacacionesTomadasModel
        {
            public DateTime FechaInicio { get; set; }
            public DateTime FechaFin { get; set; }
            public int DiasSolicitados { get; set; }
            public string Tipo { get; set; } = "Legales"; // Por default
            public string Estado { get; set; } = string.Empty;
        }

        public class ImportacionVacacionesPreviewModel
        {
            public int Fila { get; set; }

            public string Empleado { get; set; } = string.Empty;

            public string Email { get; set; } = string.Empty;

            public decimal SaldoAnterior { get; set; }

            public decimal NuevoSaldo { get; set; }
        }

        public class ImportacionVacacionesErrorModel
        {
            public int Fila { get; set; }

            public string Empleado { get; set; } = string.Empty;

            public string Email { get; set; } = string.Empty;

            public string Saldo { get; set; } = string.Empty;

            public string Motivo { get; set; } = string.Empty;
        }

        public class VacacionesEmpleadoInfoModel
        {
            public string Empleado { get; set; } = string.Empty;

            public string Email { get; set; } = string.Empty;

            public decimal SaldoActual { get; set; }

            public decimal SaldoImportado { get; set; }

            public string FechaImportacion { get; set; } = "-";
        }

        private class ResumenVacacionesEmpleadoModel
        {
            public decimal Acumuladas { get; set; }

            public decimal Tomadas { get; set; }

            public decimal Vencidas { get; set; }

            public decimal Futuras { get; set; }

            public decimal Saldo { get; set; }
        }

        private class PeriodoVacacionSaldoModel
        {
            public int Anio { get; set; }
            public DateTime FechaGeneracion { get; set; }
            public DateTime FechaVencimiento { get; set; }
            public decimal DiasGenerados { get; set; }
            public decimal DiasTomados { get; set; }
            public decimal DiasDisponibles { get; set; }
            public bool EstaVigente { get; set; }
        }


        public VacacionesModel(
                IStringLocalizer<VacacionesModel> _stringLocalizer,
                ILogger<VacacionesModel> _logger,
                AppUserManager _appUserManager,
                IStringLocalizer<VacacionesModel> _localizer,
                ApplicationDbContext _db,
                AppUserManager _userManager,
                IEmpleadoManager empleadoManager,
                ISolicitudVacacionesManager _solicitudVacacionesManager,
                IPoliticaVacacionManager _politicaVacacionManager,
                IEmailSender emailSender

            //IActivoFijoManager _activoFijoManager,
            //ICategoriaActivosFijosManager categoriaManager,
            //ITipoActivosFijosManager tipoManager
            )
        {
            stringLocalizer = _stringLocalizer;
            logger = _logger;
            appUserManager = _appUserManager;
            localizer = _localizer;
            db = _db;

            //activoFijoManager = _activoFijoManager;
            userManager = _userManager;
            empleadoActivoFijoManager = empleadoManager;
            solicitudVacacionesManager = _solicitudVacacionesManager;
            politicaVacacionManager = _politicaVacacionManager;
            _emailSender = emailSender;

            InputFiltro = new InputFiltroVacacionesModel();
            InputVacaciones = new VacacionesTableModel();
            SolicitudVacacionesList = new SolicitudVacaciones();
        }

        //Método para mostrar las solicitudes enviadas de vacaciones
        /*public async Task<JsonResult> OnGetVacacionesList()
        {
            var solicitudes = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .ToListAsync();

            var jsonVacaciones = new List<object>();

            foreach (var s in solicitudes)
            {
                jsonVacaciones.Add(new
                {
                    id = s.Id,
                    empleado = s.Empleado?.NombreCompleto ?? "-",
                    fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                    fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                    fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                    diasSolicitados = s.DiasSolicitados,
                    estado = s.Estado.ToString(),
                    autorizador = s.Autorizador?.NombreCompleto ?? "-"
                });
            }

            return new JsonResult(jsonVacaciones);
        }*/
        public async Task<JsonResult> OnGetVacacionesList()
        {
            await ConfigurarPermisosVacacionesAsync();

            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario?.Empleado == null)
                return new JsonResult(new List<object>());

            int empleadoIdActual = usuario.Empleado.Id;

            var solicitudes = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .Where(s => s.EmpleadoId == empleadoIdActual)
                .OrderByDescending(s => s.FechaSolicitud)
                .ToListAsync();

            var jsonVacaciones = solicitudes.Select(s =>
            {
                string estadoVisual = ObtenerEstadoVisualVacaciones(s);

                return new
                {
                    id = s.Id,
                    empleado = s.Empleado?.NombreCompleto ?? "-",
                    empleadoId = s.EmpleadoId,
                    fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                    fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                    fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                    diasSolicitados = s.DiasSolicitados,
                    estado = estadoVisual,
                    autorizador = s.Autorizador?.NombreCompleto ?? "-",
                    autorizadorId = s.AutorizadorId,
                    comentarioEmpleado = s.ComentarioEmpleado ?? "",

                    puedeEditar = s.EstadoJefeDirecto == "Pendiente",
                    puedeEliminar = s.EstadoJefeDirecto == "Pendiente",

                    // En la tabla personal NO se autoriza
                    puedeAprobarJefe = false,
                    puedeAprobarTH = false
                };
            }).ToList();

            return new JsonResult(jsonVacaciones);
        }

        private decimal ObtenerDiasVacacionesPorAntiguedad(int anios)
        {
            if (anios <= 0)
                return 0m;

            if (anios == 1)
                return 12m;

            if (anios == 2)
                return 14m;

            if (anios == 3)
                return 16m;

            if (anios == 4)
                return 18m;

            if (anios == 5)
                return 20m;

            if (anios >= 6 && anios <= 10)
                return 22m;

            if (anios >= 11 && anios <= 15)
                return 24m;

            if (anios >= 16 && anios <= 20)
                return 26m;

            if (anios >= 21 && anios <= 25)
                return 28m;

            if (anios >= 26 && anios <= 30)
                return 30m;

            if (anios >= 31 && anios <= 35)
                return 32m;

            return 34m; 
        }

        // =========================================================
        // DÍAS GENERADOS DESPUÉS DEL CORTE DE IMPORTACIÓN
        // =========================================================

        private decimal ObtenerDiasGeneradosPosterioresImportacion(
            Empleado empleado,
            DateTime fechaHoy
        )
        {
            if (
                !empleado.SaldoVacacionesImportado.HasValue ||
                !empleado.FechaImportacionSaldoVacaciones.HasValue
            )
            {
                return 0m;
            }

            DateTime fechaIngreso =
                empleado.FechaIngreso.Date;

            DateTime fechaImportacion =
                empleado
                    .FechaImportacionSaldoVacaciones
                    .Value
                    .Date;

            decimal diasGenerados =
                0m;

            int aniosCumplidos =
                fechaHoy.Year -
                fechaIngreso.Year;

            if (
                fechaHoy <
                fechaIngreso.AddYears(
                    aniosCumplidos
                )
            )
            {
                aniosCumplidos--;
            }

            for (
                int anio = 1;
                anio <= aniosCumplidos;
                anio++
            )
            {
                DateTime fechaAniversario =
                    fechaIngreso.AddYears(
                        anio
                    );

                /*
                 * El saldo importado ya representa todo
                 * lo ocurrido hasta la fecha de importación.
                 *
                 * Por lo tanto solamente generamos periodos
                 * cuyo aniversario ocurrió DESPUÉS del corte.
                 */
                if (
                    fechaAniversario >
                        fechaImportacion &&
                    fechaAniversario <=
                        fechaHoy.Date
                )
                {
                    diasGenerados +=
                        ObtenerDiasVacacionesPorAntiguedad(
                            anio
                        );
                }
            }

            return diasGenerados;
        }

        // =========================================================
        // RESUMEN DE VACACIONES DESPUÉS DE IMPORTACIÓN
        // =========================================================

        private async Task<ResumenVacacionesEmpleadoModel>
            ObtenerResumenVacacionesImportadasAsync(
                Empleado empleado
            )
        {
            if (
                !empleado.SaldoVacacionesImportado.HasValue
            )
            {
                return new ResumenVacacionesEmpleadoModel();
            }


            DateTime fechaHoy =
                DateTime.Today;


            decimal saldoImportado =
                empleado
                    .SaldoVacacionesImportado
                    .Value;


            /*
             * Si existe fecha de importación, se utiliza
             * como fecha de corte.
             *
             * Si por algún dato antiguo no existiera,
             * conservamos el comportamiento histórico
             * y no inventamos aniversarios.
             */
            DateTime? fechaCorte =
                empleado
                    .FechaImportacionSaldoVacaciones?
                    .Date;


            decimal diasGenerados =
                fechaCorte.HasValue
                    ? ObtenerDiasGeneradosPosterioresImportacion(
                        empleado,
                        fechaHoy
                    )
                    : 0m;


            decimal acumuladas =
                saldoImportado +
                diasGenerados;


            // =====================================================
            // MOVIMIENTOS DEL EMPLEADO
            // =====================================================

            var solicitudes =
                await db.SolicitudesVacaciones
                    .Where(s =>
                        s.EmpleadoId ==
                            empleado.Id
                        &&
                        s.Estado !=
                            EstadoSolicitud.Rechazado
                    )
                    .ToListAsync();


            decimal tomadas =
                0m;


            decimal futuras =
                0m;


            foreach (
                var solicitud
                in solicitudes
            )
            {
                // =================================================
                // VACACIONES ANTICIPADAS
                // =================================================

                if (
                    solicitud.EsVacacionAnticipada
                )
                {
                    /*
                     * Si todavía no se ha llegado al momento
                     * del descuento, únicamente se muestra
                     * como compromiso futuro.
                     */
                    if (
                        !solicitud.DescuentoAnticipadoAplicado
                    )
                    {
                        decimal diasPendientes =
                            solicitud
                                .DiasAnticipadosPendientesDescuento;

                        if (
                            diasPendientes <= 0
                        )
                        {
                            diasPendientes =
                                solicitud.DiasSolicitados;
                        }


                        futuras +=
                            diasPendientes;

                        continue;
                    }


                    /*
                     * Ya fue aplicado.
                     *
                     * Si fue aplicado después del corte de
                     * importación, sí debe afectar el nuevo saldo.
                     *
                     * Si ocurrió antes, asumimos que ya estaba
                     * contemplado dentro del saldo importado.
                     */
                    bool descuentoPosteriorCorte =
                        !fechaCorte.HasValue
                        ||
                        (
                            solicitud
                                .FechaAplicacionDescuentoAnticipado
                                .HasValue
                            &&
                            solicitud
                                .FechaAplicacionDescuentoAnticipado
                                .Value
                                .Date >
                            fechaCorte.Value
                        );


                    if (
                        descuentoPosteriorCorte
                    )
                    {
                        tomadas +=
                            solicitud.DiasSolicitados;
                    }


                    continue;
                }


                // =================================================
                // A CUENTA DEL SIGUIENTE PERIODO
                // =================================================

                if (
                    solicitud.EsVacacionSiguientePeriodo
                )
                {
                    decimal diasSaldoActual =
                        Math.Max(
                            solicitud.DiasSolicitados -
                            solicitud.DiasPendientesSiguientePeriodo,
                            0m
                        );


                    /*
                     * Determinamos si esta solicitud pertenece
                     * a movimientos posteriores al corte.
                     */
                    bool solicitudPosteriorCorte =
                        !fechaCorte.HasValue
                        ||
                        solicitud.FechaSolicitud.Date >
                            fechaCorte.Value
                        ||
                        (
                            solicitud.FechaRevisionTH.HasValue
                            &&
                            solicitud
                                .FechaRevisionTH
                                .Value
                                .Date >
                            fechaCorte.Value
                        );


                    if (
                        solicitudPosteriorCorte
                    )
                    {
                        tomadas +=
                            diasSaldoActual;
                    }


                    /*
                     * Parte comprometida contra el siguiente periodo.
                     */
                    if (
                        solicitud.DescuentoSiguientePeriodoAplicado
                    )
                    {
                        bool descuentoPosteriorCorte =
                            !fechaCorte.HasValue
                            ||
                            (
                                solicitud
                                    .FechaAplicacionDescuentoSiguientePeriodo
                                    .HasValue
                                &&
                                solicitud
                                    .FechaAplicacionDescuentoSiguientePeriodo
                                    .Value
                                    .Date >
                                fechaCorte.Value
                            );


                        if (
                            descuentoPosteriorCorte
                        )
                        {
                            tomadas +=
                                solicitud
                                    .DiasPendientesSiguientePeriodo;
                        }
                    }
                    else
                    {
                        futuras +=
                            solicitud
                                .DiasPendientesSiguientePeriodo;
                    }


                    continue;
                }


                // =================================================
                // VACACIONES NORMALES
                // =================================================

                bool estaAprobada =
                    solicitud.Estado ==
                        EstadoSolicitud.Aprobado
                    ||
                    (
                        solicitud.EstadoJefeDirecto ==
                            "Aprobado"
                        &&
                        solicitud.EstadoTH ==
                            "Aprobado"
                    );


                if (
                    !estaAprobada
                )
                {
                    continue;
                }


                /*
                 * Las vacaciones normales aprobadas antes
                 * del corte ya deben estar incluidas en el
                 * saldo que TH importó.
                 */
                DateTime? fechaAprobacion =
                    solicitud.FechaRevisionTH;


                bool aprobacionPosteriorCorte =
                    !fechaCorte.HasValue
                    ||
                    (
                        fechaAprobacion.HasValue
                        &&
                        fechaAprobacion
                            .Value
                            .Date >
                        fechaCorte.Value
                    )
                    ||
                    (
                        !fechaAprobacion.HasValue
                        &&
                        solicitud.FechaSolicitud.Date >
                            fechaCorte.Value
                    );


                if (
                    aprobacionPosteriorCorte
                )
                {
                    tomadas +=
                        solicitud.DiasSolicitados;
                }
            }


            decimal saldo =
                Math.Max(
                    acumuladas -
                    tomadas,
                    0m
                );


            return new ResumenVacacionesEmpleadoModel
            {
                Acumuladas =
                    acumuladas,

                Tomadas =
                    tomadas,

                Vencidas =
                    0m,

                Futuras =
                    futuras,

                Saldo =
                    saldo
            };
        }

        private async Task<List<PeriodoVacacionSaldoModel>> ObtenerPeriodosVacacionesConSaldoAsync(
        int empleadoId,
        DateTime fechaIngreso,
        DateTime fechaHoy)
        {
            int aniosCumplidos = fechaHoy.Year - fechaIngreso.Year;

            if (fechaHoy < fechaIngreso.AddYears(aniosCumplidos))
                aniosCumplidos--;

            var periodos = new List<PeriodoVacacionSaldoModel>();

            for (int anio = 1; anio <= aniosCumplidos; anio++)
            {
                var fechaGeneracion = fechaIngreso.AddYears(anio);
                var fechaVencimiento = fechaGeneracion.AddYears(2);
                var diasGenerados = ObtenerDiasVacacionesPorAntiguedad(anio);

                periodos.Add(new PeriodoVacacionSaldoModel
                {
                    Anio = anio,
                    FechaGeneracion = fechaGeneracion,
                    FechaVencimiento = fechaVencimiento,
                    DiasGenerados = diasGenerados,
                    DiasDisponibles = diasGenerados,
                    DiasTomados = 0m,
                    EstaVigente = fechaHoy <= fechaVencimiento
                });
            }

            var solicitudesAprobadas = await db.SolicitudesVacaciones
    .Where(s =>
        s.EmpleadoId == empleadoId &&
        (
            s.Estado == EstadoSolicitud.Aprobado ||
            (
                s.EstadoJefeDirecto == "Aprobado" &&
                s.EstadoTH == "Aprobado"
            )
        ))
    .ToListAsync();

            decimal diasTomados = 0m;

            var descuentosSiguientePeriodo =
                new List<(DateTime FechaGeneracion, decimal Dias)>();

            foreach (var solicitud in solicitudesAprobadas)
            {
                // =========================================
                // VACACIONES ANTICIPADAS
                // =========================================
                if (solicitud.EsVacacionAnticipada)
                {
                    if (solicitud.DescuentoAnticipadoAplicado)
                    {
                        diasTomados += solicitud.DiasSolicitados;
                    }

                    continue;
                }

                // =========================================
                // VACACIONES A CUENTA DEL SIGUIENTE PERIODO
                // =========================================
                if (solicitud.EsVacacionSiguientePeriodo)
                {
                    // Parte que se cubrió con saldo del periodo actual
                    decimal diasSaldoActual = Math.Max(
                        solicitud.DiasSolicitados -
                        solicitud.DiasPendientesSiguientePeriodo,
                        0m
                    );

                    diasTomados += diasSaldoActual;

                    // La parte comprometida se aplicará DIRECTAMENTE
                    // al periodo que corresponde
                    if (
                        solicitud.DescuentoSiguientePeriodoAplicado &&
                        solicitud.FechaProgramadaDescuentoSiguientePeriodo.HasValue &&
                        solicitud.DiasPendientesSiguientePeriodo > 0
                    )
                    {
                        descuentosSiguientePeriodo.Add((
                            solicitud.FechaProgramadaDescuentoSiguientePeriodo.Value.Date,
                            solicitud.DiasPendientesSiguientePeriodo
                        ));
                    }

                    continue;
                }

                // =========================================
                // VACACIONES NORMALES
                // =========================================
                diasTomados += solicitud.DiasSolicitados;
            }


            // =====================================================
            // APLICAR PRIMERO LAS DEUDAS AL PERIODO CORRESPONDIENTE
            // =====================================================

            foreach (var descuento in descuentosSiguientePeriodo)
            {
                var periodoDestino = periodos.FirstOrDefault(p =>
                    p.FechaGeneracion.Date ==
                    descuento.FechaGeneracion.Date
                );

                if (periodoDestino == null)
                    continue;

                decimal diasAConsumir = Math.Min(
                    periodoDestino.DiasDisponibles,
                    descuento.Dias
                );

                periodoDestino.DiasTomados += diasAConsumir;
                periodoDestino.DiasDisponibles -= diasAConsumir;
            }


            // =====================================================
            // DESPUÉS CONSUMIR VACACIONES NORMALES
            // DESDE LOS PERIODOS MÁS ANTIGUOS
            // =====================================================

            foreach (var periodo in periodos.OrderBy(p => p.FechaGeneracion))
            {
                if (diasTomados <= 0)
                    break;

                decimal diasAConsumir =
                    Math.Min(
                        periodo.DiasDisponibles,
                        diasTomados
                    );

                periodo.DiasTomados += diasAConsumir;
                periodo.DiasDisponibles -= diasAConsumir;
                diasTomados -= diasAConsumir;
            }

            return periodos;
        }

        private async Task<(int? autorizadorId, string observacion)> ObtenerAutorizadorDisponibleAsync(
            Empleado empleado,
            DateTime fechaInicio,
            DateTime fechaFin)
                {
                    int? jefeId = empleado.JefeId;

                    while (jefeId.HasValue && jefeId.Value > 0)
                    {
                        var jefe = await db.Empleados
                            .Include(e => e.Jefe)
                            .FirstOrDefaultAsync(e => e.Id == jefeId.Value);

                        if (jefe == null)
                            return (null, "No se encontró un jefe disponible para autorizar.");

                        bool jefeEstaDeVacaciones = await db.SolicitudesVacaciones.AnyAsync(s =>
                            s.EmpleadoId == jefe.Id &&
                            s.EstadoJefeDirecto == "Aprobado" &&
                            s.EstadoTH == "Aprobado" &&
                            s.FechaInicio <= fechaFin &&
                            s.FechaFin >= fechaInicio);

                        if (!jefeEstaDeVacaciones)
                        {
                            if (jefe.Id == empleado.JefeId)
                                return (jefe.Id, "Se asignó al jefe directo como autorizador.");

                            return (jefe.Id, $"El jefe directo se encuentra de vacaciones en el periodo solicitado. Se reasignó automáticamente al jefe superior: {jefe.NombreCompleto}.");
                        }

                        jefeId = jefe.JefeId;
                    }

                    return (null, "No se encontró un jefe superior disponible para autorizar.");
        }



        //Vacaciones Vencidas
        private async Task<decimal> ObtenerDiasVencidosAsync(int empleadoId)
        {
            var empleado = await db.Empleados.FirstOrDefaultAsync(e => e.Id == empleadoId);

            if (empleado == null)
                return 0m;

            var fechaHoy = DateTime.Today;
            var fechaIngreso = empleado.FechaIngreso.Date;
            decimal totalVencidos = 0m;

            int aniosCumplidos = fechaHoy.Year - fechaIngreso.Year;

            if (fechaHoy < fechaIngreso.AddYears(aniosCumplidos))
                aniosCumplidos--;

            for (int anio = 1; anio <= aniosCumplidos; anio++)
            {
                var fechaGeneracion = fechaIngreso.AddYears(anio);
                var fechaVencimiento = fechaGeneracion.AddYears(2);

                if (fechaHoy <= fechaVencimiento)
                    continue;

                decimal diasDelPeriodo = ObtenerDiasVacacionesPorAntiguedad(anio);

                var diasTomados = await db.SolicitudesVacaciones
                .Where(s =>
                    s.EmpleadoId == empleadoId &&
                    s.EstadoJefeDirecto == "Aprobado" &&
                    s.EstadoTH == "Aprobado" &&
                    !s.EsVacacionAnticipada &&
                    !s.EsVacacionSiguientePeriodo &&
                    s.FechaInicio >= fechaGeneracion &&
                    s.FechaInicio <= fechaVencimiento)
                .SumAsync(s => (decimal?)s.DiasSolicitados) ?? 0m;

                decimal diasVencidos = Math.Max(diasDelPeriodo - diasTomados, 0m);

                if (diasVencidos <= 0)
                    continue;

                string periodo = $"{fechaGeneracion:dd/MM/yyyy} - {fechaVencimiento:dd/MM/yyyy}";

                bool yaExiste = await db.HistorialVacacionesVencidas.AnyAsync(h =>
                    h.EmpleadoId == empleadoId &&
                    h.FechaGeneracion == fechaGeneracion &&
                    h.FechaVencimiento == fechaVencimiento);

                if (!yaExiste)
                {
                    db.HistorialVacacionesVencidas.Add(new HistorialVacacionVencida
                    {
                        EmpleadoId = empleadoId,
                        FechaGeneracion = fechaGeneracion,
                        FechaVencimiento = fechaVencimiento,
                        DiasVencidos = diasVencidos,
                        Periodo = periodo,
                        Causa = "Días vencidos conforme a las políticas de la firma."
                    });
                }

                totalVencidos += diasVencidos;
            }

            await db.SaveChangesAsync();
            return totalVencidos;
        }

        private async Task ConfigurarPermisosVacacionesAsync()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario == null)
            {
                EsJefeInmediato = false;
                PuedeAprobarJefeDirecto = false;
                PuedeAprobarTH = false;
                PuedeExportarDetalleVacaciones = false;
                return;
            }

            var roles = await userManager.GetRolesAsync(usuario);

            bool esAdministrador = roles.Any(r => r.Equals("Administrador", StringComparison.OrdinalIgnoreCase));
            bool esAdministradorTH = roles.Any(r => r.Equals("Administrador TH", StringComparison.OrdinalIgnoreCase));
            bool esMaster = roles.Any(r => r.Equals("Master", StringComparison.OrdinalIgnoreCase));


            int? empleadoIdActual = usuario.Empleado?.Id;

            EsJefeInmediato = empleadoIdActual.HasValue &&
                await db.Empleados.AsNoTracking().AnyAsync(e => e.JefeId == empleadoIdActual.Value);

            PuedeAprobarJefeDirecto = EsJefeInmediato || esAdministrador;
            PuedeAprobarTH = esAdministradorTH || esAdministrador;
            PuedeExportarDetalleVacaciones = esAdministrador || esAdministradorTH || esMaster;
        }

        // =========================================================
        // RESUMEN DE VACACIONES DEL EQUIPO DEL JEFE DIRECTO
        // GET ?handler=VacacionesEquipo
        // =========================================================

        public async Task<JsonResult> OnGetVacacionesEquipoAsync()
        {
            await ConfigurarPermisosVacacionesAsync();

            var userEmail =
                User.Identity?.Name;

            var usuario =
                await userManager
                    .FindByNameWithEmpleadoAsync(
                        userEmail
                    );

            if (
                usuario?.Empleado == null ||
                !EsJefeInmediato
            )
            {
                return new JsonResult(
                    new List<object>()
                );
            }

            int jefeEmpleadoId =
                usuario.Empleado.Id;


            // =====================================================
            // ÚNICAMENTE PERSONAL DIRECTAMENTE A SU CARGO
            // =====================================================

            var empleados =
                await db.Empleados
                    .AsNoTracking()
                    .Where(e =>
                        e.Deshabilitado == 0 &&
                        e.JefeId == jefeEmpleadoId
                    )
                    .OrderBy(e =>
                        e.NombreCompleto
                    )
                    .ToListAsync();


            var resultado =
                new List<object>();


            foreach (
                var empleado
                in empleados
            )
            {
                var resumen =
                    await ObtenerResumenVacacionesEmpleadoAsync(
                        empleado.Id
                    );


                resultado.Add(
                    new
                    {
                        empleadoId = empleado.Id,

                        empleado = empleado.NombreCompleto,

                        email = empleado.Email ?? "",

                        acumuladas = resumen.Acumuladas,

                        tomadas = resumen.Tomadas,

                        vencidas = resumen.Vencidas,

                        futuras = resumen.Futuras,

                        saldo = resumen.Saldo
                    }
                );
            }


            return new JsonResult(
                resultado
            );
        }

        // =========================================================
        // DETALLE DE VACACIONES DE UN EMPLEADO DEL EQUIPO
        // GET ?handler=DetalleVacacionesEquipo&empleadoId=1
        // =========================================================

        public async Task<JsonResult>
            OnGetDetalleVacacionesEquipoAsync(
                int empleadoId)
        {
            await ConfigurarPermisosVacacionesAsync();

            var userEmail =
                User.Identity?.Name;

            var usuario =
                await userManager
                    .FindByNameWithEmpleadoAsync(
                        userEmail
                    );


            // =====================================================
            // VALIDAR USUARIO / JEFE
            // =====================================================

            if (
                usuario?.Empleado == null ||
                !EsJefeInmediato
            )
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "No tienes permisos para consultar esta información."
                });
            }


            if (empleadoId <= 0)
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "El empleado seleccionado no es válido."
                });
            }


            int jefeEmpleadoId =
                usuario.Empleado.Id;


            // =====================================================
            // VALIDAR QUE EL EMPLEADO PERTENEZCA AL JEFE
            // =====================================================

            var empleado =
                await db.Empleados
                    .AsNoTracking()
                    .FirstOrDefaultAsync(e =>
                        e.Id == empleadoId &&
                        e.Deshabilitado == 0 &&
                        e.JefeId == jefeEmpleadoId
                    );


            if (empleado == null)
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "El empleado seleccionado no pertenece a tu equipo."
                });
            }


            // =====================================================
            // RESUMEN
            // =====================================================

            var resumen =
                await ObtenerResumenVacacionesEmpleadoAsync(
                    empleado.Id
                );


            // =====================================================
            // HISTORIAL DE SOLICITUDES
            // =====================================================

            var solicitudes =
                await db.SolicitudesVacaciones
                    .AsNoTracking()
                    .Include(s => s.Autorizador)
                    .Where(s =>
                        s.EmpleadoId ==
                        empleado.Id
                    )
                    .OrderByDescending(s =>
                        s.FechaSolicitud
                    )
                    .ToListAsync();


            var historial =
                solicitudes
                    .Select(s =>
                        new
                        {
                            id =
                                s.Id,

                            fechaSolicitud =
                                s.FechaSolicitud
                                    .ToString(
                                        "dd/MM/yyyy"
                                    ),

                            fechaInicio =
                                s.FechaInicio
                                    .ToString(
                                        "dd/MM/yyyy"
                                    ),

                            fechaFin =
                                s.FechaFin
                                    .ToString(
                                        "dd/MM/yyyy"
                                    ),

                            dias =
                                s.DiasSolicitados,

                            tipo =
                                s.EsVacacionAnticipada
                                    ? "Anticipadas"
                                    : s.EsVacacionSiguientePeriodo
                                        ? "A cuenta del siguiente periodo"
                                        : "Legales",

                            estado =
                                ObtenerEstadoVisualVacaciones(
                                    s
                                ),

                            estadoJefe =
                                s.EstadoJefeDirecto
                                ?? "-",

                            estadoTH =
                                s.EstadoTH
                                ?? "-",

                            autorizador =
                                s.Autorizador
                                    ?.NombreCompleto
                                ?? "-",

                            comentario =
                                s.ComentarioEmpleado
                                ?? ""
                        }
                    )
                    .ToList();


            // =====================================================
            // RESPUESTA
            // =====================================================

            return new JsonResult(new
            {
                tieneError =
                    false,

                empleadoId =
                    empleado.Id,

                empleado =
                    empleado.NombreCompleto,

                email =
                    empleado.Email ?? "",

                acumuladas =
                    resumen.Acumuladas,

                tomadas =
                    resumen.Tomadas,

                vencidas =
                    resumen.Vencidas,

                futuras =
                    resumen.Futuras,

                saldo =
                    resumen.Saldo,

                historial =
                    historial
            });
        }

        // =========================================================
        // OBTENER RESUMEN DE VACACIONES DE UN EMPLEADO
        // =========================================================

        private async Task<ResumenVacacionesEmpleadoModel>
            ObtenerResumenVacacionesEmpleadoAsync(
                int empleadoId
            )
        {
            var empleado =
                await db.Empleados
                    .FirstOrDefaultAsync(
                        e =>
                            e.Id == empleadoId
                    );


            if (
                empleado == null
            )
            {
                return new ResumenVacacionesEmpleadoModel();
            }


            // =====================================================
            // APLICAR DESCUENTOS PENDIENTES
            // =====================================================

            await AplicarDescuentoVacacionesAnticipadasAsync(
                empleado.Id
            );


            await AplicarDescuentoVacacionesSiguientePeriodoAsync(
                empleado.Id
            );


            // =====================================================
            // SALDO IMPORTADO
            // =====================================================
            //
            // Si el empleado cuenta con un saldo importado,
            // utilizamos el cálculo centralizado.
            //
            // Esto garantiza que:
            //
            // - El saldo importado funcione como corte histórico.
            // - Se agreguen aniversarios posteriores al corte.
            // - Se respeten vacaciones anticipadas.
            // - Se respeten vacaciones del siguiente periodo.
            // - No se vuelvan a descontar movimientos históricos.
            // - El jefe vea exactamente el mismo saldo
            //   que el colaborador.
            // =====================================================

            if (
                empleado.SaldoVacacionesImportado.HasValue
            )
            {
                return await
                    ObtenerResumenVacacionesImportadasAsync(
                        empleado
                    );
            }


            // =====================================================
            // CÁLCULO NORMAL
            // EMPLEADOS SIN SALDO IMPORTADO
            // =====================================================

            var fechaHoy =
                DateTime.Today;


            var fechaIngreso =
                empleado.FechaIngreso.Date;


            string tipoAsignacion =
                await ObtenerTipoVisualizacionVacacionesAsync();


            var periodos =
                await ObtenerPeriodosVacacionesConSaldoAsync(
                    empleado.Id,
                    fechaIngreso,
                    fechaHoy
                );


            var periodosVigentes =
                periodos
                    .Where(
                        p =>
                            p.EstaVigente
                    )
                    .ToList();


            decimal diasLegales =
                periodosVigentes
                    .Sum(
                        p =>
                            p.DiasGenerados
                    );


            decimal diasTomados =
                periodosVigentes
                    .Sum(
                        p =>
                            p.DiasTomados
                    );


            // =====================================================
            // ANTIGÜEDAD
            // =====================================================

            int aniosCumplidos =
                fechaHoy.Year -
                fechaIngreso.Year;


            if (
                fechaHoy <
                fechaIngreso.AddYears(
                    aniosCumplidos
                )
            )
            {
                aniosCumplidos--;
            }


            // =====================================================
            // DÍAS PROPORCIONALES
            // =====================================================

            decimal diasProporcionales =
                0m;


            if (
                tipoAsignacion ==
                "LegalesProporcionales"
            )
            {
                var fechaBase =
                    aniosCumplidos >= 1
                        ? fechaIngreso.AddYears(
                            aniosCumplidos
                        )
                        : fechaIngreso;


                decimal diasProximoAnio =
                    ObtenerDiasVacacionesPorAntiguedad(
                        aniosCumplidos + 1
                    );


                diasProporcionales =
                    Math.Round(
                        (
                            diasProximoAnio /
                            365m
                        )
                        *
                        (decimal)(
                            fechaHoy -
                            fechaBase
                        ).TotalDays,
                        1
                    );
            }


            // =====================================================
            // ACUMULADAS
            // =====================================================

            decimal acumuladas =
                tipoAsignacion ==
                    "Legales"
                    ? diasLegales
                    : diasLegales +
                      diasProporcionales;


            // =====================================================
            // VACACIONES ANTICIPADAS VISUALES
            // =====================================================

            decimal diasAnticipadasVisuales =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionAnticipada
                            &&
                            s.Estado !=
                                EstadoSolicitud.Rechazado
                            &&
                            !s.DescuentoAnticipadoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasSolicitados
                    )
                ?? 0m;


            // =====================================================
            // VACACIONES DEL SIGUIENTE PERIODO
            // =====================================================

            decimal diasSiguientePeriodoVisuales =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionSiguientePeriodo
                            &&
                            s.Estado !=
                                EstadoSolicitud.Rechazado
                            &&
                            !s.DescuentoSiguientePeriodoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasPendientesSiguientePeriodo
                    )
                ?? 0m;


            decimal diasFuturasVisuales =
                diasAnticipadasVisuales +
                diasSiguientePeriodoVisuales;


            // =====================================================
            // ANTICIPADAS PENDIENTES DE DESCUENTO
            // =====================================================

            decimal diasFuturasDescontables =
                await db
                    .SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionAnticipada
                            &&
                            s.Estado ==
                                EstadoSolicitud.Aprobado
                            &&
                            !s.DescuentoAnticipadoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasSolicitados
                    )
                ?? 0m;


            // =====================================================
            // VACACIONES VENCIDAS
            // =====================================================

            decimal vencidas =
                await ObtenerDiasVencidosAsync(
                    empleado.Id
                );


            // =====================================================
            // SALDO FINAL
            // =====================================================

            decimal saldo =
                Math.Max(
                    acumuladas -
                    diasTomados -
                    diasFuturasDescontables,
                    0m
                );


            // =====================================================
            // RESULTADO
            // =====================================================

            return new ResumenVacacionesEmpleadoModel
            {
                Acumuladas =
                    acumuladas,

                Tomadas =
                    diasTomados,

                Vencidas =
                    vencidas,

                Futuras =
                    diasFuturasVisuales,

                Saldo =
                    saldo
            };
        }

        public async Task<JsonResult> OnGetVacacionesEmpleadosInfoAsync()
        {
            var empleados = await db.Empleados
                .Where(e => e.Deshabilitado == 0)
                .OrderBy(e => e.NombreCompleto)
                .ToListAsync();

            var result = new List<VacacionesEmpleadoInfoModel>();

            foreach (var empleado in empleados)
            {
                decimal saldoActual = await OnGetObtenerDiasDisponiblesInternoAsync(empleado.Id);

                result.Add(new VacacionesEmpleadoInfoModel
                {
                    Empleado = empleado.NombreCompleto,
                    Email = empleado.Email ?? "",
                    SaldoActual = saldoActual,
                    SaldoImportado = empleado.SaldoVacacionesImportado ?? 0,
                    FechaImportacion = empleado.FechaImportacionSaldoVacaciones.HasValue
                        ? empleado.FechaImportacionSaldoVacaciones.Value.ToString("dd/MM/yyyy HH:mm")
                        : "-"
                });
            }

            return new JsonResult(result);
        }

        public async Task<JsonResult> OnPostGuardarImportacionVacacionesAsync()
        {
            ServerResponse resp = new(true, "No hay datos para guardar.");

            try
            {
                if (_previewImportacionVacaciones == null || !_previewImportacionVacaciones.Any())
                {
                    resp.TieneError = true;
                    return new JsonResult(resp);
                }

                foreach (var item in _previewImportacionVacaciones)
                {
                    var empleado = await db.Empleados.FirstOrDefaultAsync(e => e.Id == item.empleadoId);

                    if (empleado == null)
                        continue;

                    empleado.SaldoVacacionesImportado = item.nuevoSaldo;
                    empleado.FechaImportacionSaldoVacaciones = DateTime.Now;
                }

                await db.SaveChangesAsync();

                _previewImportacionVacaciones.Clear();

                resp.TieneError = false;
                resp.Mensaje = "Importación guardada correctamente.";
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al guardar importación de vacaciones");

                resp.TieneError = true;
                resp.Mensaje = "Ocurrió un error al guardar la importación.";
            }

            return new JsonResult(resp);
        }

        public async Task<IActionResult> OnGetExportarVacacionesEmpleadosInfoAsync()
        {
            try
            {
                ExcelPackage.License.SetNonCommercialOrganization("ERPSEI");

                var empleados = await db.Empleados
                    .Where(e => e.Deshabilitado == 0)
                    .OrderBy(e => e.NombreCompleto)
                    .ToListAsync();

                using var package = new ExcelPackage();

                var ws = package.Workbook.Worksheets.Add("Saldos Vacaciones");

                // Headers
                ws.Cells[1, 1].Value = "Empleado";
                ws.Cells[1, 2].Value = "Email";
                ws.Cells[1, 3].Value = "Saldo Actual";
                ws.Cells[1, 4].Value = "Saldo Base Importado";
                ws.Cells[1, 5].Value = "Fecha Importación";

                using (var header = ws.Cells[1, 1, 1, 5])
                {
                    header.Style.Font.Bold = true;
                    header.Style.Fill.PatternType = ExcelFillStyle.Solid;
                    header.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(31, 20, 102));
                    header.Style.Font.Color.SetColor(Color.White);
                    header.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;
                }

                int row = 2;

                foreach (var empleado in empleados)
                {
                    decimal saldoActual = await OnGetObtenerDiasDisponiblesInternoAsync(empleado.Id);

                    ws.Cells[row, 1].Value = empleado.NombreCompleto;
                    ws.Cells[row, 2].Value = empleado.Email ?? "";
                    ws.Cells[row, 3].Value = saldoActual;
                    ws.Cells[row, 4].Value = empleado.SaldoVacacionesImportado ?? 0;
                    ws.Cells[row, 5].Value = empleado.FechaImportacionSaldoVacaciones.HasValue
                        ? empleado.FechaImportacionSaldoVacaciones.Value.ToString("dd/MM/yyyy HH:mm")
                        : "-";

                    ws.Cells[row, 3].Style.Numberformat.Format = "0.00";
                    ws.Cells[row, 4].Style.Numberformat.Format = "0.00";

                    row++;
                }

                ws.Cells[ws.Dimension.Address].AutoFitColumns();

                var bytes = package.GetAsByteArray();

                return File(
                    bytes,
                    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                    $"Saldos_Vacaciones_Empleados_{DateTime.Now:yyyyMMdd_HHmmss}.xlsx"
                );
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al exportar saldos de vacaciones");

                return Content("Ocurrió un error al exportar el archivo.");
            }
        }


        public async Task<JsonResult> OnPostImportarVacacionesAsync(IFormFile archivoExcel)
        {
            ServerResponse resp = new(true, "No se pudo importar el archivo.");

            try
            {
                if (archivoExcel == null || archivoExcel.Length == 0)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "Debes seleccionar un archivo Excel.";
                    return new JsonResult(resp);
                }

                ExcelPackage.License.SetNonCommercialOrganization("ERPSEI");

                var preview = new List<ImportacionVacacionesPreviewModel>();
                var errores = new List<ImportacionVacacionesErrorModel>();

                _previewImportacionVacaciones.Clear();

                using var stream = new MemoryStream();

                await archivoExcel.CopyToAsync(stream);

                using var package = new ExcelPackage(stream);

                var worksheet = package.Workbook.Worksheets.FirstOrDefault();

                if (worksheet == null)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "El archivo no contiene hojas.";
                    return new JsonResult(resp);
                }

                int totalRows = worksheet.Dimension.Rows;

                for (int row = 2; row <= totalRows; row++)
                {
                    try
                    {
                        string empleadoNombre = worksheet.Cells[row, 1].Text?.Trim() ?? "";
                        string email = worksheet.Cells[row, 2].Text?.Trim() ?? "";
                        string saldoTexto = worksheet.Cells[row, 3].Text?.Trim() ?? "";

                        if (string.IsNullOrWhiteSpace(empleadoNombre))
                            continue;

                        if (!decimal.TryParse(saldoTexto, out decimal nuevoSaldo))
                        {
                            errores.Add(new ImportacionVacacionesErrorModel
                            {
                                Fila = row,
                                Empleado = empleadoNombre,
                                Email = email,
                                Saldo = saldoTexto,
                                Motivo = "El saldo no es válido."
                            });

                            continue;
                        }

                        var empleado = await db.Empleados
                            .FirstOrDefaultAsync(e =>
                                e.NombreCompleto == empleadoNombre);

                        if (empleado == null)
                        {
                            errores.Add(new ImportacionVacacionesErrorModel
                            {
                                Fila = row,
                                Empleado = empleadoNombre,
                                Email = email,
                                Saldo = saldoTexto,
                                Motivo = "Empleado no encontrado."
                            });

                            continue;
                        }

                        preview.Add(new ImportacionVacacionesPreviewModel
                        {
                            Fila = row,
                            Empleado = empleado.NombreCompleto,
                            Email = empleado.Email ?? "",
                            SaldoAnterior = empleado.SaldoVacacionesImportado ?? 0,
                            NuevoSaldo = nuevoSaldo
                        });

                        //_previewImportacionVacaciones.Add((empleado, nuevoSaldo));
                        _previewImportacionVacaciones.Add((empleado.Id, nuevoSaldo));
                    }
                    catch (Exception exFila)
                    {
                        errores.Add(new ImportacionVacacionesErrorModel
                        {
                            Fila = row,
                            Motivo = exFila.Message
                        });
                    }
                }

                resp.TieneError = false;

                resp.Datos = new
                {
                    preview,
                    errores
                };

                resp.Mensaje = "Preview generado correctamente.";
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al importar vacaciones");

                resp.TieneError = true;
                resp.Mensaje = "Ocurrió un error al importar el archivo.";
            }

            return new JsonResult(resp);
        }

        public async Task OnGetAsync()
        {
            await ConfigurarPermisosVacacionesAsync();

            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            CumplioPrimerAnio =
                usuario?.Empleado != null &&
                DateTime.Today >= usuario.Empleado.FechaIngreso.Date.AddYears(1);
        }

        public async Task<JsonResult> OnGetMisVacacionesListAsync()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario?.Empleado == null)
                return new JsonResult(new List<object>());

            int empleadoIdActual = usuario.Empleado.Id;

            var solicitudes = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .Where(s => s.EmpleadoId == empleadoIdActual)
                .OrderByDescending(s => s.FechaSolicitud)
                .ToListAsync();

            var json = solicitudes.Select(s => new
            {
                id = s.Id,
                empleado = s.Empleado?.NombreCompleto ?? "-",
                fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                diasSolicitados = s.DiasSolicitados,
                estado = ObtenerEstadoVisualVacaciones(s),
                autorizador = s.Autorizador?.NombreCompleto ?? "-",
                comentarioEmpleado = s.ComentarioEmpleado ?? "",
                puedeEditar = s.EstadoJefeDirecto == "Pendiente",
                puedeEliminar = s.EstadoJefeDirecto == "Pendiente",
                puedeAprobarJefe = false,
                puedeAprobarTH = false
            }).ToList();

            return new JsonResult(json);
        }

        public async Task<IActionResult> OnGetExportarHistorialVacacionesUsuariosAsync()
        {
            await ConfigurarPermisosVacacionesAsync();

            if (!PuedeExportarDetalleVacaciones)
                return Forbid();

            var solicitudes = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .OrderBy(s => s.Empleado.NombreCompleto)
                .ThenByDescending(s => s.FechaSolicitud)
                .ToListAsync();

            ExcelPackage.License.SetNonCommercialOrganization("ERPSEI");

            using var package = new ExcelPackage();
            var ws = package.Workbook.Worksheets.Add("Historial Vacaciones");

            string[] headers =
            {
            "Id Solicitud",
            "Empleado",
            "Fecha Solicitud",
            "Fecha Inicio",
            "Fecha Fin",
            "Días Solicitados",
            "Acumuladas",
            "Tomadas",
            "Vencidas",
            "Días Comprometidos de Periodos Futuros",
            "Total Saldo",
            "Vacaciones Legales Proporcionales",
            "Estado",
            "Jefe Directo",
            "TH",
            "Autorizador",
            "Comentario"
        };

            for (int i = 0; i < headers.Length; i++)
            {
                ws.Cells[1, i + 1].Value = headers[i];
            }

            using (var range = ws.Cells[1, 1, 1, headers.Length])
            {
                range.Style.Font.Bold = true;
                range.Style.Fill.PatternType = OfficeOpenXml.Style.ExcelFillStyle.Solid;
                range.Style.Fill.BackgroundColor.SetColor(System.Drawing.Color.FromArgb(31, 20, 102));
                range.Style.Font.Color.SetColor(System.Drawing.Color.White);
                range.Style.HorizontalAlignment = OfficeOpenXml.Style.ExcelHorizontalAlignment.Center;
            }

            int row = 2;

            foreach (var s in solicitudes)
            {
                decimal acumuladas = 0m;
                decimal vacacionesLegalesProporcionales = 0m;
                decimal tomadas = 0m;
                decimal vencidas = 0m;
                decimal tomadasFuturo = 0m;
                decimal totalSaldo = 0m;

                if (s.Empleado != null)
                {
                    var fechaHoy = DateTime.Today;
                    var fechaIngreso = s.Empleado.FechaIngreso.Date;

                    int aniosCumplidos = fechaHoy.Year - fechaIngreso.Year;

                    if (fechaHoy < fechaIngreso.AddYears(aniosCumplidos))
                        aniosCumplidos--;

                    if (aniosCumplidos >= 1)
                    {
                        var ultimoAniversario = fechaIngreso.AddYears(aniosCumplidos);

                        acumuladas = ObtenerDiasVacacionesPorAntiguedad(aniosCumplidos);

                        decimal diasDelSiguienteAnio =
                            ObtenerDiasVacacionesPorAntiguedad(aniosCumplidos + 1);

                        decimal diasTranscurridos =
                            (decimal)(fechaHoy - ultimoAniversario).TotalDays;

                        decimal proporcional = Math.Round(
                            (diasDelSiguienteAnio / 365m) * diasTranscurridos, 1);

                        vacacionesLegalesProporcionales = acumuladas + proporcional;
                    }
                    else
                    {
                        acumuladas = 0m;

                        vacacionesLegalesProporcionales = Math.Round(
                            (12m / 365m) *
                            (decimal)(fechaHoy - fechaIngreso).TotalDays, 1);
                    }

                    // =====================================================
                    // VACACIONES TOMADAS NORMALES
                    // =====================================================
                    decimal tomadasNormales =
                        await db.SolicitudesVacaciones
                            .Where(x =>
                                x.EmpleadoId == s.Empleado.Id &&
                                !x.EsVacacionAnticipada &&
                                !x.EsVacacionSiguientePeriodo &&
                                x.EstadoJefeDirecto == "Aprobado" &&
                                x.EstadoTH == "Aprobado")
                            .SumAsync(x => (decimal?)x.DiasSolicitados) ?? 0m;


                    // =====================================================
                    // VACACIONES ANTICIPADAS YA APLICADAS
                    // =====================================================
                    decimal tomadasAnticipadasAplicadas =
                        await db.SolicitudesVacaciones
                            .Where(x =>
                                x.EmpleadoId == s.Empleado.Id &&
                                x.EsVacacionAnticipada &&
                                x.DescuentoAnticipadoAplicado)
                            .SumAsync(x => (decimal?)x.DiasSolicitados) ?? 0m;


                    // =====================================================
                    // VACACIONES A CUENTA DEL SIGUIENTE PERIODO
                    // PARTE CUBIERTA CON SALDO ACTUAL
                    // =====================================================
                    decimal tomadasSiguientePeriodoActual =
                        await db.SolicitudesVacaciones
                            .Where(x =>
                                x.EmpleadoId == s.Empleado.Id &&
                                x.EsVacacionSiguientePeriodo &&
                                x.EstadoJefeDirecto == "Aprobado" &&
                                x.EstadoTH == "Aprobado")
                            .SumAsync(x =>
                                (decimal?)(
                                    x.DiasSolicitados -
                                    x.DiasPendientesSiguientePeriodo
                                )
                            ) ?? 0m;


                    // =====================================================
                    // VACACIONES DEL SIGUIENTE PERIODO YA APLICADAS
                    // =====================================================
                    decimal tomadasSiguientePeriodoAplicadas =
                        await db.SolicitudesVacaciones
                            .Where(x =>
                                x.EmpleadoId == s.Empleado.Id &&
                                x.EsVacacionSiguientePeriodo &&
                                x.DescuentoSiguientePeriodoAplicado)
                            .SumAsync(x =>
                                (decimal?)x.DiasPendientesSiguientePeriodo
                            ) ?? 0m;


                    // =====================================================
                    // TOTAL TOMADAS
                    // =====================================================
                    tomadas =
                        tomadasNormales +
                        tomadasAnticipadasAplicadas +
                        tomadasSiguientePeriodoActual +
                        tomadasSiguientePeriodoAplicadas;


                    // =====================================================
                    // VACACIONES ANTICIPADAS PENDIENTES
                    // =====================================================
                    decimal anticipadasFuturas =
                        await db.SolicitudesVacaciones
                            .Where(x =>
                                x.EmpleadoId == s.Empleado.Id &&
                                x.EsVacacionAnticipada &&
                                x.Estado != EstadoSolicitud.Rechazado &&
                                !x.DescuentoAnticipadoAplicado)
                            .SumAsync(x =>
                                (decimal?)x.DiasSolicitados
                            ) ?? 0m;


                    // =====================================================
                    // VACACIONES COMPROMETIDAS DEL SIGUIENTE PERIODO
                    // =====================================================
                    decimal siguientePeriodoFuturas =
                        await db.SolicitudesVacaciones
                            .Where(x =>
                                x.EmpleadoId == s.Empleado.Id &&
                                x.EsVacacionSiguientePeriodo &&
                                x.Estado != EstadoSolicitud.Rechazado &&
                                !x.DescuentoSiguientePeriodoAplicado)
                            .SumAsync(x =>
                                (decimal?)x.DiasPendientesSiguientePeriodo
                            ) ?? 0m;


                    // =====================================================
                    // TOTAL TOMADAS EN EL FUTURO
                    // =====================================================
                    tomadasFuturo =
                        anticipadasFuturas +
                        siguientePeriodoFuturas;

                    vencidas = await ObtenerDiasVencidosAsync(s.Empleado.Id);

                    totalSaldo = Math.Max(
                        acumuladas -
                        tomadas -
                        vencidas -
                        anticipadasFuturas,
                        0m
                    );
                }

                ws.Cells[row, 1].Value = s.Id;
                ws.Cells[row, 2].Value = s.Empleado?.NombreCompleto ?? "-";
                ws.Cells[row, 3].Value = s.FechaSolicitud.ToString("dd/MM/yyyy");
                ws.Cells[row, 4].Value = s.FechaInicio.ToString("dd/MM/yyyy");
                ws.Cells[row, 5].Value = s.FechaFin.ToString("dd/MM/yyyy");
                ws.Cells[row, 6].Value = s.DiasSolicitados;

                ws.Cells[row, 7].Value = acumuladas;
                ws.Cells[row, 8].Value = tomadas;
                ws.Cells[row, 9].Value = vencidas;
                ws.Cells[row, 10].Value = tomadasFuturo;
                ws.Cells[row, 11].Value = totalSaldo;
                ws.Cells[row, 12].Value = vacacionesLegalesProporcionales;

                ws.Cells[row, 13].Value = ObtenerEstadoVisualVacaciones(s);
                ws.Cells[row, 14].Value = s.EstadoJefeDirecto;
                ws.Cells[row, 15].Value = s.EstadoTH;
                ws.Cells[row, 16].Value = s.Autorizador?.NombreCompleto ?? "-";
                ws.Cells[row, 17].Value = s.ComentarioEmpleado ?? "";

                row++;
            }

            ws.Cells[ws.Dimension.Address].AutoFitColumns();

            var bytes = package.GetAsByteArray();
            var fileName = $"Historial_Vacaciones_Usuarios_{DateTime.Now:yyyyMMdd_HHmmss}.xlsx";

            return File(
                bytes,
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                fileName
            );
        }

        private decimal CalcularVacacionesLegalesProporcionales(DateTime fechaIngreso)
        {
            var fechaHoy = DateTime.Today;

            int aniosCumplidos = fechaHoy.Year - fechaIngreso.Year;

            if (fechaHoy < fechaIngreso.AddYears(aniosCumplidos))
                aniosCumplidos--;

            decimal diasDelAnio = ObtenerDiasVacacionesPorAntiguedad(aniosCumplidos + 1);

            var fechaBase = aniosCumplidos >= 1
                ? fechaIngreso.AddYears(aniosCumplidos)
                : fechaIngreso;

            decimal diasTranscurridos = (decimal)(fechaHoy - fechaBase).TotalDays;

            return Math.Round((diasDelAnio / 365m) * diasTranscurridos, 1);
        }

        public async Task<JsonResult> OnPostEditarSolicitudAsync()
        {
            try
            {
                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario?.Empleado == null)
                    return new JsonResult(new { tieneError = true, mensaje = "No se encontró el empleado actual." });

                var solicitud = await db.SolicitudesVacaciones
                    .FirstOrDefaultAsync(s => s.Id == InputEditarSolicitud.Id);

                if (solicitud == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Solicitud no encontrada." });

                if (solicitud.EmpleadoId != usuario.Empleado.Id)
                    return new JsonResult(new { tieneError = true, mensaje = "No puedes editar esta solicitud." });

                if (solicitud.EstadoJefeDirecto != "Pendiente")
                    return new JsonResult(new { tieneError = true, mensaje = "Solo puedes editar solicitudes pendientes." });

                if (InputEditarSolicitud.FechaFin < InputEditarSolicitud.FechaInicio)
                    return new JsonResult(new { tieneError = true, mensaje = "La fecha fin no puede ser menor que la fecha inicio." });

                var diasSolicitados = Enumerable
                    .Range(0, (InputEditarSolicitud.FechaFin - InputEditarSolicitud.FechaInicio).Days + 1)
                    .Select(offset => InputEditarSolicitud.FechaInicio.AddDays(offset))
                    .Count(date => date.DayOfWeek != DayOfWeek.Saturday && date.DayOfWeek != DayOfWeek.Sunday);

                decimal diasDisponiblesActuales =
                    await OnGetObtenerDiasDisponiblesInternoAsync(
                        usuario.Empleado.Id
                    );

                // Recuperamos la parte que esta misma solicitud
                // ya había reservado del saldo actual
                decimal diasReservadosSolicitudActual = 0m;

                if (solicitud.EsVacacionSiguientePeriodo)
                {
                    diasReservadosSolicitudActual =
                        Math.Max(
                            solicitud.DiasSolicitados -
                            solicitud.DiasPendientesSiguientePeriodo,
                            0m
                        );
                }
                else if (!solicitud.EsVacacionAnticipada)
                {
                    diasReservadosSolicitudActual =
                        solicitud.DiasSolicitados;
                }

                // Saldo real disponible para recalcular la edición,
                // incluyendo lo que esta misma solicitud ya tenía reservado.
                decimal diasDisponibles =
                    diasDisponiblesActuales +
                    diasReservadosSolicitudActual;

                if (solicitud.EsVacacionSiguientePeriodo)
                {
                    if (diasSolicitados <= diasDisponibles)
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                $"Con las nuevas fechas tu saldo actual de {diasDisponibles:0.##} día(s) " +
                                $"ya es suficiente. La solicitud ya no requiere utilizar días del siguiente periodo."
                        });
                    }

                    decimal nuevosDiasPendientes =
                        Math.Max(
                            diasSolicitados - diasDisponibles,
                            0m
                        );

                    var fechaHoy = DateTime.Today;
                    var fechaIngreso = usuario.Empleado.FechaIngreso.Date;

                    int aniosCumplidos =
                        fechaHoy.Year - fechaIngreso.Year;

                    if (fechaHoy < fechaIngreso.AddYears(aniosCumplidos))
                        aniosCumplidos--;

                    decimal diasProximoPeriodo =
                        ObtenerDiasVacacionesPorAntiguedad(
                            aniosCumplidos + 1
                        );

                    decimal otrosDiasPendientes =
                        await db.SolicitudesVacaciones
                            .Where(s =>
                                s.EmpleadoId == usuario.Empleado.Id &&
                                s.Id != solicitud.Id &&
                                s.EsVacacionSiguientePeriodo &&
                                s.Estado != EstadoSolicitud.Rechazado &&
                                !s.DescuentoSiguientePeriodoAplicado)
                            .SumAsync(
                                s => (decimal?)s.DiasPendientesSiguientePeriodo
                            ) ?? 0m;

                    if (
                        otrosDiasPendientes +
                        nuevosDiasPendientes >
                        diasProximoPeriodo
                    )
                    {
                        decimal disponiblesProximoPeriodo =
                            Math.Max(
                                diasProximoPeriodo -
                                otrosDiasPendientes,
                                0m
                            );

                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                $"La edición excede los días disponibles del siguiente periodo. " +
                                $"Únicamente quedan {disponiblesProximoPeriodo:0.##} día(s) disponibles."
                        });
                    }

                    solicitud.DiasPendientesSiguientePeriodo =
                        nuevosDiasPendientes;

                    solicitud.FechaProgramadaDescuentoSiguientePeriodo =
                        fechaIngreso.AddYears(aniosCumplidos + 1);
                }

                solicitud.FechaInicio = InputEditarSolicitud.FechaInicio;
                solicitud.FechaFin = InputEditarSolicitud.FechaFin;
                solicitud.DiasSolicitados = diasSolicitados;
                solicitud.ComentarioEmpleado = InputEditarSolicitud.ComentarioEmpleado;

                db.SolicitudesVacaciones.Update(solicitud);
                await db.SaveChangesAsync();

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "La solicitud se actualizó correctamente."
                });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al editar solicitud de vacaciones");
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un error al editar la solicitud."
                });
            }
        }

        public async Task<JsonResult> OnGetSolicitudesAutorizarAsync()
        {
            await ConfigurarPermisosVacacionesAsync();

            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario == null)
                return new JsonResult(new List<object>());

            int? empleadoIdActual = usuario.Empleado?.Id;

            var roles = await userManager.GetRolesAsync(usuario);
            bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");
            bool esTH = roles.Contains("Administrador TH");

            var query = db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .AsQueryable();

            if (esAdministrador)
            {
                // ve todo
            }
            else if (esTH)
            {
                // ve todo
            }
            else if (EsJefeInmediato && empleadoIdActual.HasValue)
            {
                query = query.Where(s => s.JefeDirectoEmpleadoId == empleadoIdActual.Value);
            }
            else
            {
                return new JsonResult(new List<object>());
            }

            var solicitudes = await query
                .OrderByDescending(s => s.FechaSolicitud)
                .ToListAsync();

            var result = solicitudes.Select(s => new
            {
                id = s.Id,
                empleado = s.Empleado?.NombreCompleto ?? "-",
                fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                diasSolicitados = s.DiasSolicitados,
                estado = ObtenerEstadoVisualVacaciones(s),
                autorizador = s.Autorizador?.NombreCompleto ?? "-",
                comentarioEmpleado = s.ComentarioEmpleado ?? "",

                puedeEditar = false,
                puedeEliminar = false,

                puedeAprobarJefe =
                    (esAdministrador || (empleadoIdActual.HasValue && s.JefeDirectoEmpleadoId == empleadoIdActual.Value)) &&
                    s.EstadoJefeDirecto == "Pendiente",

                puedeAprobarTH =
                    (esAdministrador || esTH) &&
                    s.EstadoJefeDirecto == "Aprobado" &&
                    s.EstadoTH == "Pendiente"
            }).ToList();

            return new JsonResult(result);
        }

        public async Task<JsonResult> OnGetDetalleVacacionAsync(int id)
        {
            await ConfigurarPermisosVacacionesAsync();

            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario == null)
                return new JsonResult(new { tieneError = true, mensaje = "Usuario no encontrado." });

            int? empleadoIdActual = usuario.Empleado?.Id;

            var roles = await userManager.GetRolesAsync(usuario);
            bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");
            bool esAdministradorTH = roles.Contains("Administrador TH");

            var query = db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .AsQueryable();

            if (!esAdministrador && !esAdministradorTH)
            {
                if (EsJefeInmediato && empleadoIdActual.HasValue)
                {
                    query = query.Where(s =>
                        s.EmpleadoId == empleadoIdActual.Value ||
                        s.JefeDirectoEmpleadoId == empleadoIdActual.Value);
                }
                else if (empleadoIdActual.HasValue)
                {
                    query = query.Where(s => s.EmpleadoId == empleadoIdActual.Value);
                }
            }

            var item = await query.FirstOrDefaultAsync(s => s.Id == id);

            if (item == null)
                return new JsonResult(new { tieneError = true, mensaje = "Solicitud no encontrada." });

            return new JsonResult(new
            {
                tieneError = false,
                id = item.Id,
                empleado = item.Empleado?.NombreCompleto ?? "",
                estado = ObtenerEstadoVisualVacaciones(item),
                fechaSolicitud = item.FechaSolicitud.ToString("dd/MM/yyyy"),
                fechaInicio = item.FechaInicio.ToString("dd/MM/yyyy"),
                fechaFin = item.FechaFin.ToString("dd/MM/yyyy"),
                diasSolicitados = item.DiasSolicitados,
                autorizador = item.Autorizador?.NombreCompleto ?? "",
                comentario = item.ComentarioEmpleado ?? "",

                puedeAprobarJefe =
                    (esAdministrador || EsJefeInmediato) &&
                    item.EstadoJefeDirecto == "Pendiente" &&
                    (esAdministrador || (empleadoIdActual.HasValue && item.JefeDirectoEmpleadoId == empleadoIdActual.Value)),

                puedeAprobarTH =
                    (esAdministrador || esAdministradorTH) &&
                    item.EstadoJefeDirecto == "Aprobado" &&
                    item.EstadoTH == "Pendiente"
            });
        }

        private string ObtenerEstadoVisualVacaciones(SolicitudVacaciones s)
        {
            if (s.EstadoJefeDirecto == "Rechazado")
                return "Rechazado por jefe directo";

            if (s.EstadoTH == "Rechazado")
                return "Rechazado por TH";

            if (s.EstadoJefeDirecto == "Pendiente")
                return "Pendiente jefe directo";

            if (s.EstadoJefeDirecto == "Aprobado" && s.EstadoTH == "Pendiente")
                return "Pendiente TH";

            if (s.EstadoJefeDirecto == "Aprobado" && s.EstadoTH == "Aprobado")
                return "Aprobado";

            return s.Estado.ToString();
        }

        public async Task<JsonResult> OnGetPoliticaVacaciones(string tipoVacacion = "Legales")
        {
            try
            {
                var politica = await politicaVacacionManager.GetPorTipoAsync(tipoVacacion);

                if (politica == null)
                {
                    return new JsonResult(new
                    {
                        error = true,
                        mensaje = "No se encontró una política activa para el tipo de vacaciones solicitado."
                    });
                }

                var result = new
                {
                    error = false,
                    politicaId = politica.Id,
                    nombre = politica.Nombre,
                    tipoVacacion = politica.TipoVacacion,
                    detalles = politica.Detalles
                        .OrderBy(d => d.Orden)
                        .Select(d => new
                        {
                            aniosAntiguedad = d.AniosAntiguedad,
                            diasVacaciones = d.DiasVacaciones,
                            primaVacacional = d.PrimaVacacional,
                            diasAguinaldo = d.DiasAguinaldo
                        }).ToList()
                };

                return new JsonResult(result);
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al consultar la política de vacaciones");
                return new JsonResult(new
                {
                    error = true,
                    mensaje = "Ocurrió un error al consultar la política."
                });
            }
        }

        private async Task<string> ObtenerTipoVisualizacionVacacionesAsync()
        {
            var config = await db.ConfiguracionesVacaciones.FirstOrDefaultAsync(c => c.Id == 1);

            if (config == null || string.IsNullOrWhiteSpace(config.TipoVisualizacion))
                return "LegalesProporcionales";

            return config.TipoVisualizacion;
        }

        public async Task<JsonResult> OnGetObtenerAsignacionVacaciones()
        {
            try
            {
                var config = await db.ConfiguracionesVacaciones.FirstOrDefaultAsync(c => c.Id == 1);

                if (config == null)
                {
                    return new JsonResult(new
                    {
                        error = false,
                        tipoAsignacion = "LegalesProporcionales"
                    });
                }

                return new JsonResult(new
                {
                    error = false,
                    tipoAsignacion = config.TipoVisualizacion
                });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al obtener configuración global de vacaciones");
                return new JsonResult(new
                {
                    error = true,
                    mensaje = "No se pudo obtener la configuración."
                });
            }
        }

        public async Task<JsonResult> OnPostGuardarAsignacionVacaciones(string tipoAsignacion)
        {
            ServerResponse resp = new(true, "No se pudo guardar la configuración.");

            try
            {
                if (tipoAsignacion != "Legales" && tipoAsignacion != "LegalesProporcionales")
                {
                    resp.TieneError = true;
                    resp.Mensaje = "Tipo de asignación inválido.";
                    return new JsonResult(resp);
                }

                var config = await db.ConfiguracionesVacaciones.FirstOrDefaultAsync(c => c.Id == 1);

                if (config == null)
                {
                    config = new ConfiguracionVacacion
                    {
                        Id = 1,
                        TipoVisualizacion = tipoAsignacion,
                        FechaActualizacion = DateTime.Now
                    };

                    db.ConfiguracionesVacaciones.Add(config);
                }
                else
                {
                    config.TipoVisualizacion = tipoAsignacion;
                    config.FechaActualizacion = DateTime.Now;

                    db.ConfiguracionesVacaciones.Update(config);
                }

                await db.SaveChangesAsync();

                resp.TieneError = false;
                resp.Mensaje = "Configuración guardada correctamente.";
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al guardar la configuración global de vacaciones");
                resp.TieneError = true;
                resp.Mensaje = "Ocurrió un error inesperado.";
            }

            return new JsonResult(resp);
        }

        /*public async Task<JsonResult> OnGetVacacionesList()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            var esAdmin = User.IsInRole("ADMINISTRADOR");

            var solicitudesQuery = db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .AsQueryable();

            // Solo mostrar sus propias vacaciones si no es administrador
            if (!esAdmin && usuario?.Empleado != null)
                solicitudesQuery = solicitudesQuery.Where(s => s.EmpleadoId == usuario.Empleado.Id);

            var solicitudes = await solicitudesQuery.ToListAsync();

            var jsonVacaciones = solicitudes.Select(s => new
            {
                id = s.Id,
                empleado = s.Empleado?.NombreCompleto ?? "-",
                fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                diasSolicitados = s.DiasSolicitados,
                estado = s.Estado.ToString(),
                autorizador = s.Autorizador?.NombreCompleto ?? "-",
                comentarioEmpleado = s.ComentarioEmpleado?.ToString()
            }).ToList();

            return new JsonResult(jsonVacaciones);
        }*/


        /*public async Task<JsonResult> OnPostFiltrarVacaciones()
        {
            ServerResponse resp = new(true, localizer["ConsultadoUnsuccessfully"]);

            try
            {
                var solicitudes = await solicitudVacacionesManager.GetAllAsync(InputFiltro);

                var result = solicitudes.Select(s => new
                {
                    id = s.Id,
                    empleado = s.Empleado?.NombreCompleto ?? "-",
                    fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                    fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                    fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                    diasSolicitados = s.DiasSolicitados,
                    estado = s.Estado.ToString(),
                    autorizador = s.Autorizador?.NombreCompleto ?? "-"
                }).ToList();

                resp.Datos = result;
                resp.TieneError = false;
                resp.Mensaje = localizer["ConsultadoSuccessfully"];
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al filtrar solicitudes de vacaciones");
            }

            return new JsonResult(resp);
        }*/

        public async Task<JsonResult> OnPostFiltrarVacaciones()
        {
            await ConfigurarPermisosVacacionesAsync();

            ServerResponse resp = new(true, localizer["ConsultadoUnsuccessfully"]);

            try
            {
                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario?.Empleado == null)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "No se pudo identificar al empleado actual.";
                    return new JsonResult(resp);
                }

                int empleadoIdActual = usuario.Empleado.Id;

                var roles = await userManager.GetRolesAsync(usuario);
                bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");
                bool esAdministradorTH = roles.Contains("Administrador TH");

                var solicitudes = await solicitudVacacionesManager.GetAllAsync(InputFiltro);

                // La tabla superior siempre debe mostrar SOLO las vacaciones del usuario logueado
                solicitudes = solicitudes.Where(s => s.EmpleadoId == empleadoIdActual).ToList();

                var result = solicitudes.Select(s =>
                {
                    string estadoVisual = ObtenerEstadoVisualVacaciones(s);

                    return new
                    {
                        id = s.Id,
                        empleado = s.Empleado?.NombreCompleto ?? "-",
                        empleadoId = s.EmpleadoId,
                        fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                        fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                        fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                        diasSolicitados = s.DiasSolicitados,
                        estado = estadoVisual,
                        autorizador = s.Autorizador?.NombreCompleto ?? "-",
                        autorizadorId = s.AutorizadorId,
                        comentarioEmpleado = s.ComentarioEmpleado ?? "",

                        puedeEditar =
                            esAdministrador ||
                            (s.EmpleadoId == empleadoIdActual && s.EstadoJefeDirecto == "Pendiente"),

                        puedeEliminar =
                            esAdministrador ||
                            (s.EmpleadoId == empleadoIdActual && s.EstadoJefeDirecto == "Pendiente"),

                        puedeAprobarJefe =
                            (esAdministrador || EsJefeInmediato) &&
                            s.EstadoJefeDirecto == "Pendiente" &&
                            (esAdministrador || s.JefeDirectoEmpleadoId == empleadoIdActual),

                        puedeAprobarTH =
                            (esAdministrador || esAdministradorTH) &&
                            s.EstadoJefeDirecto == "Aprobado" &&
                            s.EstadoTH == "Pendiente"
                    };
                }).ToList();

                resp.Datos = result;
                resp.TieneError = false;
                resp.Mensaje = localizer["ConsultadoSuccessfully"];
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al filtrar solicitudes de vacaciones");
            }

            return new JsonResult(resp);
        }

        /*public async Task<JsonResult> OnPostFiltrarVacaciones()
        {
            ServerResponse resp = new(true, localizer["ConsultadoUnsuccessfully"]);
            try
            {
                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);
                var esAdmin = User.IsInRole("ADMINISTRADOR");

                var solicitudes = await solicitudVacacionesManager.GetAllAsync(InputFiltro);

                if (!esAdmin && usuario?.Empleado != null)
                    solicitudes = solicitudes.Where(s => s.EmpleadoId == usuario.Empleado.Id).ToList();

                var result = solicitudes.Select(s => new
                {
                    id = s.Id,
                    empleado = s.Empleado?.NombreCompleto ?? "-",
                    fechaSolicitud = s.FechaSolicitud.ToString("dd/MM/yyyy"),
                    fechaInicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                    fechaFin = s.FechaFin.ToString("dd/MM/yyyy"),
                    diasSolicitados = s.DiasSolicitados,
                    estado = s.Estado.ToString(),
                    autorizador = s.Autorizador?.NombreCompleto ?? "-"
                }).ToList();

                resp.Datos = result;
                resp.TieneError = false;
                resp.Mensaje = localizer["ConsultadoSuccessfully"];
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al filtrar solicitudes de vacaciones");
            }

            return new JsonResult(resp);
        }*/

        /*public async Task<JsonResult> OnPostGuardarSolicitud()
        {
            ServerResponse resp = new(false, localizer["SolicitudVacacionesSavedUnsuccessfully"]);

            try
            {
                // Obtener usuario autenticado
                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario == null || usuario.Empleado == null)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "No se pudo identificar al empleado actual.";
                    return new JsonResult(resp);
                }

                var empleado = usuario.Empleado;
                var fechaActual = DateTime.Now;

                // Calcular días solicitados (ej. 06/06 - 09/06 = 4 días)
                var diasSolicitados = Enumerable
                    .Range(0, (InputSolicitud.FechaFin - InputSolicitud.FechaInicio).Days + 1)
                    .Select(offset => InputSolicitud.FechaInicio.AddDays(offset))
                    .Count(date => date.DayOfWeek != DayOfWeek.Saturday && date.DayOfWeek != DayOfWeek.Sunday);


                var solicitud = new SolicitudVacaciones
                {
                    EmpleadoId = empleado.Id,
                    Empleado = empleado,
                    FechaSolicitud = fechaActual,
                    FechaInicio = InputSolicitud.FechaInicio,
                    FechaFin = InputSolicitud.FechaFin,
                    DiasSolicitados = diasSolicitados,
                    ComentarioEmpleado = InputSolicitud.ComentarioEmpleado,
                    ComentarioAutorizador = null,
                    Estado = EstadoSolicitud.Pendiente,
                    AutorizadorId = empleado.Id, 
                    FechaRespuesta = fechaActual
                };

                await solicitudVacacionesManager.CreateAsync(solicitud);

                resp.TieneError = false;
                resp.Mensaje = localizer["SolicitudVacacionesSavedSuccessfully"];
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al guardar la solicitud de vacaciones");
                resp.Mensaje = "Ocurrió un error inesperado.";
            }

            return new JsonResult(resp);
        }*/

        private async Task<decimal> OnGetObtenerDiasDisponiblesInternoAsync(
    int empleadoId
)
        {
            var empleado =
                await db.Empleados
                    .FirstOrDefaultAsync(
                        e =>
                            e.Id == empleadoId
                    );


            if (
                empleado == null
            )
            {
                return 0m;
            }


            // =====================================================
            // APLICAR DESCUENTOS AUTOMÁTICOS PENDIENTES
            // =====================================================

            await AplicarDescuentoVacacionesAnticipadasAsync(
                empleado.Id
            );


            await AplicarDescuentoVacacionesSiguientePeriodoAsync(
                empleado.Id
            );


            // =====================================================
            // SALDO IMPORTADO
            // =====================================================
            //
            // El saldo importado se considera el corte histórico.
            //
            // A partir de FechaImportacionSaldoVacaciones:
            //
            // - Se generan automáticamente nuevos aniversarios.
            // - Se descuentan vacaciones posteriores al corte.
            // - Se aplican vacaciones anticipadas cuando corresponda.
            // - Se aplican días comprometidos del siguiente periodo.
            //
            // NO se vuelven a descontar movimientos anteriores
            // al corte porque ya están contemplados en el saldo
            // importado.
            // =====================================================

            if (
                empleado.SaldoVacacionesImportado.HasValue
            )
            {
                ResumenVacacionesEmpleadoModel resumenImportado =
                    await ObtenerResumenVacacionesImportadasAsync(
                        empleado
                    );


                return resumenImportado.Saldo;
            }


            // =====================================================
            // CÁLCULO NORMAL
            // EMPLEADOS SIN SALDO IMPORTADO
            // =====================================================

            var fechaHoy =
                DateTime.Today;


            string tipoAsignacion =
                await ObtenerTipoVisualizacionVacacionesAsync();


            decimal diasLegales =
                0m;


            decimal diasProporcionales =
                0m;


            int aniosCumplidos =
                fechaHoy.Year -
                empleado.FechaIngreso.Date.Year;


            if (
                fechaHoy <
                empleado.FechaIngreso.Date.AddYears(
                    aniosCumplidos
                )
            )
            {
                aniosCumplidos--;
            }


            decimal diasPorAnio =
                ObtenerDiasVacacionesPorAntiguedad(
                    aniosCumplidos
                );


            decimal diasProximoAnio =
                ObtenerDiasVacacionesPorAntiguedad(
                    aniosCumplidos + 1
                );


            if (
                aniosCumplidos >= 1
            )
            {
                var ultimoAniversario =
                    empleado.FechaIngreso.Date.AddYears(
                        aniosCumplidos
                    );


                diasLegales =
                    diasPorAnio;


                diasProporcionales =
                    Math.Round(
                        (
                            diasProximoAnio /
                            365m
                        )
                        *
                        (decimal)(
                            fechaHoy -
                            ultimoAniversario
                        ).TotalDays,
                        1
                    );
            }
            else
            {
                diasLegales =
                    0m;


                diasProporcionales =
                    Math.Round(
                        (
                            12m /
                            365m
                        )
                        *
                        (decimal)(
                            fechaHoy -
                            empleado.FechaIngreso.Date
                        ).TotalDays,
                        1
                    );
            }


            decimal acumuladas =
                tipoAsignacion == "Legales"
                    ? diasLegales
                    : diasLegales +
                      diasProporcionales;


            // =====================================================
            // SOLICITUDES
            // =====================================================

            var solicitudesSaldo =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleadoId
                            &&
                            s.Estado !=
                                EstadoSolicitud.Rechazado
                    )
                    .ToListAsync();


            decimal diasTomados =
                0m;


            foreach (
                var solicitud
                in solicitudesSaldo
            )
            {
                // =================================================
                // VACACIONES ANTICIPADAS
                // =================================================

                if (
                    solicitud.EsVacacionAnticipada
                )
                {
                    if (
                        solicitud.DescuentoAnticipadoAplicado
                    )
                    {
                        diasTomados +=
                            solicitud.DiasSolicitados;
                    }


                    continue;
                }


                // =================================================
                // VACACIONES A CUENTA DEL SIGUIENTE PERIODO
                // =================================================

                if (
                    solicitud.EsVacacionSiguientePeriodo
                )
                {
                    decimal diasSaldoActual =
                        Math.Max(
                            solicitud.DiasSolicitados -
                            solicitud.DiasPendientesSiguientePeriodo,
                            0m
                        );


                    // Parte cubierta con saldo actual
                    diasTomados +=
                        diasSaldoActual;


                    // Parte del siguiente periodo.
                    // Sólo se descuenta cuando ya llegó
                    // el nuevo periodo.
                    if (
                        solicitud.DescuentoSiguientePeriodoAplicado
                    )
                    {
                        diasTomados +=
                            solicitud
                                .DiasPendientesSiguientePeriodo;
                    }


                    continue;
                }


                // =================================================
                // VACACIONES NORMALES
                // =================================================

                diasTomados +=
                    solicitud.DiasSolicitados;
            }


            decimal diasVencidos =
                await ObtenerDiasVencidosAsync(
                    empleadoId
                );


            return Math.Max(
                acumuladas -
                diasTomados -
                diasVencidos,
                0m
            );
        }

        private async Task AplicarDescuentoVacacionesAnticipadasAsync(int empleadoId)
        {
            var empleado = await db.Empleados.FirstOrDefaultAsync(e => e.Id == empleadoId);

            if (empleado == null)
                return;

            var fechaHoy = DateTime.Today;

            if (fechaHoy < empleado.FechaIngreso.Date.AddYears(1))
                return;

            var solicitudesAnticipadasPendientes = await db.SolicitudesVacaciones
                .Where(s =>
                    s.EmpleadoId == empleadoId &&
                    s.EsVacacionAnticipada &&
                    s.Estado == EstadoSolicitud.Aprobado &&
                    !s.DescuentoAnticipadoAplicado &&
                    s.DiasAnticipadosPendientesDescuento > 0)
                .ToListAsync();

            if (!solicitudesAnticipadasPendientes.Any())
                return;

            foreach (var solicitud in solicitudesAnticipadasPendientes)
            {
                var historial = new HistorialVacaciones
                {
                    EmpleadoId = solicitud.EmpleadoId,
                    FechaInicio = solicitud.FechaInicio,
                    FechaFin = solicitud.FechaFin,
                    DiasTomados = Convert.ToInt32(solicitud.DiasAnticipadosPendientesDescuento),
                    Observaciones = $"Descuento automático por vacaciones anticipadas aprobadas. Solicitud #{solicitud.Id}",
                    SolicitudVacacionesId = solicitud.Id,
                    AutorizadorId = solicitud.AutorizadorId ?? 0
                };

                db.HistorialesVacaciones.Add(historial);

                solicitud.DescuentoAnticipadoAplicado = true;
                solicitud.FechaAplicacionDescuentoAnticipado = fechaHoy;
                solicitud.DiasAnticipadosPendientesDescuento = 0m;
            }

            await db.SaveChangesAsync();
        }

        private async Task AplicarDescuentoVacacionesSiguientePeriodoAsync(int empleadoId)
        {
            var fechaHoy = DateTime.Today;

            var solicitudesPendientes =
                await db.SolicitudesVacaciones
                    .Where(s =>
                        s.EmpleadoId == empleadoId &&
                        s.EsVacacionSiguientePeriodo &&
                        s.Estado == EstadoSolicitud.Aprobado &&
                        !s.DescuentoSiguientePeriodoAplicado &&
                        s.DiasPendientesSiguientePeriodo > 0 &&
                        s.FechaProgramadaDescuentoSiguientePeriodo.HasValue &&
                        s.FechaProgramadaDescuentoSiguientePeriodo.Value.Date <= fechaHoy)
                    .ToListAsync();


            if (!solicitudesPendientes.Any())
                return;


            foreach (var solicitud in solicitudesPendientes)
            {
                var historial = await db.HistorialesVacaciones
    .FirstOrDefaultAsync(h =>
        h.SolicitudVacacionesId == solicitud.Id
    );

                string detalleAplicacion =
                    $"Aplicación automática de {solicitud.DiasPendientesSiguientePeriodo:0.##} " +
                    $"día(s) a cuenta del siguiente periodo realizada el {fechaHoy:dd/MM/yyyy}.";


                if (historial != null)
                {
                    historial.Observaciones =
                        string.IsNullOrWhiteSpace(historial.Observaciones)
                            ? detalleAplicacion
                            : $"{historial.Observaciones} | {detalleAplicacion}";

                    db.HistorialesVacaciones.Update(historial);
                }
                else
                {
                    // Respaldo por si existiera alguna solicitud antigua
                    // sin registro histórico
                    db.HistorialesVacaciones.Add(
                        new HistorialVacaciones
                        {
                            EmpleadoId = solicitud.EmpleadoId,
                            FechaInicio = solicitud.FechaInicio,
                            FechaFin = solicitud.FechaFin,
                            DiasTomados = solicitud.DiasSolicitados,

                            Observaciones =
                                $"Solicitud #{solicitud.Id}. {detalleAplicacion}",

                            SolicitudVacacionesId = solicitud.Id,
                            AutorizadorId = solicitud.AutorizadorId
                        }
                    );
                }


                solicitud.DescuentoSiguientePeriodoAplicado = true;

                solicitud.FechaAplicacionDescuentoSiguientePeriodo =
                    fechaHoy;
            }


            await db.SaveChangesAsync();
        }

        public async Task<JsonResult> OnPostGuardarSolicitud()
        {
            ServerResponse resp = new(false, localizer["SolicitudVacacionesSavedUnsuccessfully"]);

            try
            {
                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario == null || usuario.Empleado == null)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "No se pudo identificar al empleado actual.";
                    return new JsonResult(resp);
                }

                var empleado = usuario.Empleado;
                var fechaActual = DateTime.Now;
                var fechaHoy = DateTime.Today;

                if (empleado.JefeId == null || empleado.JefeId == 0)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "No se pudo identificar al jefe directo del empleado.";
                    return new JsonResult(resp);
                }

                if (InputSolicitud.FechaFin < InputSolicitud.FechaInicio)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "La fecha fin no puede ser menor que la fecha inicio.";
                    return new JsonResult(resp);
                }

                var diasSolicitados = Enumerable
                    .Range(0, (InputSolicitud.FechaFin - InputSolicitud.FechaInicio).Days + 1)
                    .Select(offset => InputSolicitud.FechaInicio.AddDays(offset))
                    .Count(date => date.DayOfWeek != DayOfWeek.Saturday && date.DayOfWeek != DayOfWeek.Sunday);

                if (diasSolicitados <= 0)
                {
                    resp.TieneError = true;
                    resp.Mensaje = "Debes seleccionar al menos un día hábil.";
                    return new JsonResult(resp);
                }

                bool cumpleAnio =
    fechaHoy >= empleado.FechaIngreso.Date.AddYears(1);

                decimal diasDisponibles =
                    await OnGetObtenerDiasDisponiblesInternoAsync(empleado.Id);

                decimal diasPendientesSiguientePeriodo = 0m;
                DateTime? fechaProgramadaSiguientePeriodo = null;


                // =====================================================
                // VALIDACION DE MODALIDADES
                // =====================================================

                if (
                    InputSolicitud.EsVacacionAnticipada &&
                    InputSolicitud.EsVacacionSiguientePeriodo
                )
                {
                    resp.TieneError = true;
                    resp.Mensaje =
                        "No puedes solicitar vacaciones anticipadas y vacaciones a cuenta del siguiente periodo al mismo tiempo.";

                    return new JsonResult(resp);
                }


                // =====================================================
                // VACACIONES ANTICIPADAS
                // SOLO MENOS DE 1 AÑO
                // =====================================================

                if (InputSolicitud.EsVacacionAnticipada)
                {
                    if (cumpleAnio)
                    {
                        resp.TieneError = true;

                        resp.Mensaje =
                            "Las vacaciones anticipadas solo aplican para colaboradores que aún no cumplen un año.";

                        return new JsonResult(resp);
                    }


                    if (diasSolicitados > 12)
                    {
                        resp.TieneError = true;

                        resp.Mensaje =
                            "No puedes solicitar más de 12 días de vacaciones anticipadas.";

                        return new JsonResult(resp);
                    }


                    var diasAnticipadosPendientes =
                        await ObtenerDiasAnticipadosPendientesAsync(empleado.Id);


                    if ((diasAnticipadosPendientes + diasSolicitados) > 12)
                    {
                        resp.TieneError = true;

                        resp.Mensaje =
                            $"Ya tienes {diasAnticipadosPendientes:0.##} día(s) " +
                            $"de vacaciones anticipadas pendientes. " +
                            $"El máximo acumulado es 12.";

                        return new JsonResult(resp);
                    }
                }


                // =====================================================
                // VACACIONES A CUENTA DEL SIGUIENTE PERIODO
                // SOLO 1 AÑO O MAS
                // =====================================================

                else if (InputSolicitud.EsVacacionSiguientePeriodo)
                {
                    if (!cumpleAnio)
                    {
                        resp.TieneError = true;

                        resp.Mensaje =
                            "Las vacaciones a cuenta del siguiente periodo únicamente aplican para colaboradores que ya cumplieron un año.";

                        return new JsonResult(resp);
                    }


                    if (diasSolicitados <= diasDisponibles)
                    {
                        resp.TieneError = true;

                        resp.Mensaje =
                            $"Tu saldo actual de {diasDisponibles:0.##} día(s) es suficiente. " +
                            $"No es necesario utilizar vacaciones a cuenta del siguiente periodo.";

                        return new JsonResult(resp);
                    }


                    // Solamente se manda al siguiente periodo el excedente
                    diasPendientesSiguientePeriodo =
                        Math.Max(diasSolicitados - diasDisponibles, 0m);


                    // Calcular antigüedad actual
                    int aniosCumplidos =
                        fechaHoy.Year - empleado.FechaIngreso.Date.Year;

                    if (
                        fechaHoy <
                        empleado.FechaIngreso.Date.AddYears(aniosCumplidos)
                    )
                    {
                        aniosCumplidos--;
                    }


                    // Fecha en la cual se generará el siguiente periodo
                    fechaProgramadaSiguientePeriodo =
                        empleado.FechaIngreso.Date.AddYears(aniosCumplidos + 1);


                    // Días que corresponderán en el siguiente periodo
                    decimal diasProximoPeriodo =
                        ObtenerDiasVacacionesPorAntiguedad(aniosCumplidos + 1);


                    // Deuda futura ya existente
                    decimal diasPendientesExistentes =
                        await db.SolicitudesVacaciones
                            .Where(s =>
                                s.EmpleadoId == empleado.Id &&
                                s.EsVacacionSiguientePeriodo &&
                                s.Estado != EstadoSolicitud.Rechazado &&
                                !s.DescuentoSiguientePeriodoAplicado)
                            .SumAsync(
                                s => (decimal?)s.DiasPendientesSiguientePeriodo
                            ) ?? 0m;


                    if (
                        diasPendientesExistentes +
                        diasPendientesSiguientePeriodo >
                        diasProximoPeriodo
                    )
                    {
                        decimal disponiblesProximoPeriodo =
                            Math.Max(
                                diasProximoPeriodo -
                                diasPendientesExistentes,
                                0m
                            );


                        resp.TieneError = true;

                        resp.Mensaje =
                            $"No puedes comprometer más días del siguiente periodo. " +
                            $"Tienes {diasPendientesExistentes:0.##} día(s) ya comprometidos " +
                            $"y únicamente quedan {disponiblesProximoPeriodo:0.##} día(s) disponibles.";

                        return new JsonResult(resp);
                    }
                }


                // =====================================================
                // VACACIONES NORMALES
                // =====================================================

                else
                {
                    if (diasSolicitados > diasDisponibles)
                    {
                        resp.TieneError = true;

                        resp.Mensaje =
                            $"No cuentas con saldo suficiente. " +
                            $"Saldo disponible: {diasDisponibles:0.##} día(s). " +
                            $"Puedes utilizar la opción de vacaciones a cuenta del siguiente periodo.";

                        return new JsonResult(resp);
                    }
                }

                var resultadoAutorizador = await ObtenerAutorizadorDisponibleAsync(
                empleado,
                InputSolicitud.FechaInicio.Date,
                InputSolicitud.FechaFin.Date);

                if (!resultadoAutorizador.autorizadorId.HasValue)
                {
                    resp.TieneError = true;
                    resp.Mensaje = resultadoAutorizador.observacion;
                    return new JsonResult(resp);
                }

                var solicitud = new SolicitudVacaciones
                {
                    EmpleadoId = empleado.Id,
                    Empleado = empleado,

                    FechaSolicitud = fechaActual,

                    FechaInicio = InputSolicitud.FechaInicio,
                    FechaFin = InputSolicitud.FechaFin,

                    DiasSolicitados = diasSolicitados,

                    ComentarioEmpleado =
                    string.IsNullOrWhiteSpace(
                        InputSolicitud.ComentarioEmpleado
                    )
                    ? $"[Asignación automática] {resultadoAutorizador.observacion}"
                    : InputSolicitud.ComentarioEmpleado,

                    JefeDirectoEmpleadoId =
                     resultadoAutorizador.autorizadorId,

                    AutorizadorId =
                    resultadoAutorizador.autorizadorId,

                    Estado = EstadoSolicitud.Pendiente,

                    EstadoJefeDirecto = "Pendiente",
                    EstadoTH = "Pendiente",


                    // =========================================
                    // VACACIONES ANTICIPADAS
                    // =========================================

                    EsVacacionAnticipada =
                    InputSolicitud.EsVacacionAnticipada,

                    DiasAnticipadosPendientesDescuento =
                    InputSolicitud.EsVacacionAnticipada
                        ? diasSolicitados
                        : 0m,

                    FechaAplicacionDescuentoAnticipado = null,

                    DescuentoAnticipadoAplicado = false,


                    // =========================================
                    // VACACIONES SIGUIENTE PERIODO
                    // =========================================

                    EsVacacionSiguientePeriodo =
                    InputSolicitud.EsVacacionSiguientePeriodo,

                    DiasPendientesSiguientePeriodo =
                    InputSolicitud.EsVacacionSiguientePeriodo
                        ? diasPendientesSiguientePeriodo
                        : 0m,

                    FechaProgramadaDescuentoSiguientePeriodo =
                    InputSolicitud.EsVacacionSiguientePeriodo
                        ? fechaProgramadaSiguientePeriodo
                        : null,

                    FechaAplicacionDescuentoSiguientePeriodo = null,

                    DescuentoSiguientePeriodoAplicado = false
                };

                await solicitudVacacionesManager.CreateAsync(solicitud);

                await EnviarCorreoSolicitudVacacionesAJefeAsync(solicitud.Id);

                resp.TieneError = false;
                resp.Mensaje = localizer["SolicitudVacacionesSavedSuccessfully"];
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al guardar la solicitud de vacaciones");
                resp.Mensaje = "Ocurrió un error inesperado.";
            }

            return new JsonResult(resp);
        }

        private async Task EnviarCorreoSolicitudVacacionesAJefeAsync(int solicitudId)
        {
            var solicitud = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                    .ThenInclude(e => e.Usuario)
                .Include(s => s.Autorizador)
                    .ThenInclude(a => a.Usuario)
                .FirstOrDefaultAsync(s => s.Id == solicitudId);

            if (solicitud == null)
                return;

            if (solicitud.Autorizador?.Usuario == null || string.IsNullOrWhiteSpace(solicitud.Autorizador.Usuario.Email))
                return;

            var request = HttpContext.Request;
            string baseUrl = $"{request.Scheme}://{request.Host}";
            string urlAprobar = $"{baseUrl}/ERP/Vacaciones?solicitudId={solicitud.Id}&accionCorreo=aprobarJefe";
            string urlRechazar = $"{baseUrl}/ERP/Vacaciones?solicitudId={solicitud.Id}&accionCorreo=rechazarJefe";

            string subject = $"Solicitud de vacaciones pendiente - {solicitud.Empleado?.NombreCompleto}";

            string body = $@"
        <p>Estimado(a) {solicitud.Autorizador?.NombreCompleto},</p>

        <p>Se generó una nueva solicitud de vacaciones en la intranet.</p>

        <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
            <tr>
                <th style='background-color:#f2f2f2;'>Empleado</th>
                <td>{solicitud.Empleado?.NombreCompleto}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Fecha solicitud</th>
                <td>{solicitud.FechaSolicitud:dd/MM/yyyy}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Fecha inicio</th>
                <td>{solicitud.FechaInicio:dd/MM/yyyy}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Fecha fin</th>
                <td>{solicitud.FechaFin:dd/MM/yyyy}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Días solicitados</th>
                <td>{solicitud.DiasSolicitados}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Comentario</th>
                <td>{(string.IsNullOrWhiteSpace(solicitud.ComentarioEmpleado) ? "Sin comentario" : solicitud.ComentarioEmpleado)}</td>
            </tr>
        </table>

        <br>

        <div style='margin-top:20px; display:flex; gap:20px; flex-wrap:wrap;'>
            <a href='{urlAprobar}' style='padding:10px 20px; background-color:#28a745; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                ✅ Revisar para aprobar
            </a>

            <a href='{urlRechazar}' style='padding:10px 20px; background-color:#dc3545; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                ❌ Revisar para rechazar
            </a>
        </div>

        <br>
        <p style='color:gray;'>Este es un mensaje automático de la Intranet SEI Consulting Group.</p>";

            await _emailSender.SendEmailAsync(
                solicitud.Autorizador.Usuario.Email,
                subject,
                body
            );
        }

        private async Task EnviarCorreoSeguimientoVacacionesAsync(int solicitudId, string etapa, string accion)
        {
            var solicitud = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                    .ThenInclude(e => e.Usuario)
                .Include(s => s.Autorizador)
                    .ThenInclude(a => a.Usuario)
                .FirstOrDefaultAsync(s => s.Id == solicitudId);

            if (solicitud == null)
                return;

            var request = HttpContext.Request;
            string baseUrl = $"{request.Scheme}://{request.Host}";
            string urlModulo = $"{baseUrl}/ERP/Vacaciones";

            string estadoVisual = ObtenerEstadoVisualVacaciones(solicitud);

            // correo al colaborador
            if (solicitud.Empleado?.Usuario != null && !string.IsNullOrWhiteSpace(solicitud.Empleado.Usuario.Email))
            {
                string subjectEmpleado = etapa == "JefeDirecto"
                    ? $"Tu solicitud de vacaciones fue {(accion == "Aprobado" ? "aprobada" : "rechazada")} por tu jefe directo"
                    : $"Tu solicitud de vacaciones fue {(accion == "Aprobado" ? "aprobada" : "rechazada")} por Talento Humano";

                string bodyEmpleado = $@"
            <p>Hola {solicitud.Empleado?.NombreCompleto},</p>

            <p>Tu solicitud de vacaciones fue <strong>{accion}</strong> en la etapa de <strong>{(etapa == "JefeDirecto" ? "Jefe Directo" : "Talento Humano")}</strong>.</p>

            <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
                <tr>
                    <th style='background-color:#f2f2f2;'>Fecha inicio</th>
                    <td>{solicitud.FechaInicio:dd/MM/yyyy}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Fecha fin</th>
                    <td>{solicitud.FechaFin:dd/MM/yyyy}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Días solicitados</th>
                    <td>{solicitud.DiasSolicitados}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Estado actual</th>
                    <td>{estadoVisual}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Comentario</th>
                    <td>{(string.IsNullOrWhiteSpace(solicitud.ComentarioEmpleado) ? "Sin comentario" : solicitud.ComentarioEmpleado)}</td>
                </tr>
            </table>

            <br>
            <a href='{urlModulo}' style='padding:10px 20px; background-color:#1f4cd3; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                Ver en intranet
            </a>

            <br><br>
            <p style='color:gray;'>Este es un mensaje automático de la Intranet SEI Consulting Group.</p>";

                await _emailSender.SendEmailAsync(
                    solicitud.Empleado.Usuario.Email,
                    subjectEmpleado,
                    bodyEmpleado
                );
            }

            // si fue TH, también avisar al jefe/autorizador
            if (etapa == "TH" && solicitud.Autorizador?.Usuario != null && !string.IsNullOrWhiteSpace(solicitud.Autorizador.Usuario.Email))
            {
                string subjectJefe = $"Talento Humano {(accion == "Aprobado" ? "aprobó" : "rechazó")} la solicitud de {solicitud.Empleado?.NombreCompleto}";

                string bodyJefe = $@"
            <p>Hola {solicitud.Autorizador?.NombreCompleto},</p>

            <p>Talento Humano ha <strong>{(accion == "Aprobado" ? "aprobado" : "rechazado")}</strong> la solicitud de vacaciones del colaborador <strong>{solicitud.Empleado?.NombreCompleto}</strong>.</p>

            <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
                <tr>
                    <th style='background-color:#f2f2f2;'>Fecha inicio</th>
                    <td>{solicitud.FechaInicio:dd/MM/yyyy}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Fecha fin</th>
                    <td>{solicitud.FechaFin:dd/MM/yyyy}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Días solicitados</th>
                    <td>{solicitud.DiasSolicitados}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Estado actual</th>
                    <td>{estadoVisual}</td>
                </tr>
            </table>

            <br>
            <a href='{urlModulo}' style='padding:10px 20px; background-color:#1f4cd3; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                Ver en intranet
            </a>

            <br><br>
            <p style='color:gray;'>Este es un mensaje automático de la Intranet SEI Consulting Group.</p>";

                await _emailSender.SendEmailAsync(
                    solicitud.Autorizador.Usuario.Email,
                    subjectJefe,
                    bodyJefe
                );
            }
        }

        public async Task<JsonResult> OnGetResumenVacaciones()
        {
            var userEmail =
                User.Identity?.Name;


            var usuario =
                await userManager
                    .FindByNameWithEmpleadoAsync(
                        userEmail
                    );


            if (
                usuario == null ||
                usuario.Empleado == null
            )
            {
                return new JsonResult(
                    new
                    {
                        error =
                            "Empleado no encontrado."
                    }
                );
            }


            var empleado =
                usuario.Empleado;


            // =====================================================
            // APLICAR DESCUENTOS AUTOMÁTICOS PENDIENTES
            // =====================================================

            await AplicarDescuentoVacacionesAnticipadasAsync(
                empleado.Id
            );


            await AplicarDescuentoVacacionesSiguientePeriodoAsync(
                empleado.Id
            );


            // =====================================================
            // SALDO IMPORTADO
            // =====================================================

            if (
                empleado.SaldoVacacionesImportado.HasValue
            )
            {
                ResumenVacacionesEmpleadoModel resumenImportado =
                    await ObtenerResumenVacacionesImportadasAsync(
                        empleado
                    );


                return new JsonResult(
                    new
                    {
                        acumuladas =
                            resumenImportado.Acumuladas,

                        tomadas =
                            resumenImportado.Tomadas,

                        vencidas =
                            resumenImportado.Vencidas,

                        futuras =
                            resumenImportado.Futuras,

                        saldo =
                            resumenImportado.Saldo,

                        fecha =
                            DateTime.Now.ToString(
                                "dd-MM-yyyy"
                            ),

                        tipoAsignacion =
                            "Importado + actualización automática"
                    }
                );
            }


            // =====================================================
            // CÁLCULO NORMAL
            // =====================================================

            var fechaHoy =
                DateTime.Today;


            var fechaIngreso =
                empleado.FechaIngreso.Date;


            string tipoAsignacion =
                await ObtenerTipoVisualizacionVacacionesAsync();


            var periodos =
                await ObtenerPeriodosVacacionesConSaldoAsync(
                    empleado.Id,
                    fechaIngreso,
                    fechaHoy
                );


            var periodosVigentes =
                periodos
                    .Where(
                        p =>
                            p.EstaVigente
                    )
                    .ToList();


            decimal diasLegales =
                periodosVigentes
                    .Sum(
                        p =>
                            p.DiasGenerados
                    );


            decimal diasTomados =
                periodosVigentes
                    .Sum(
                        p =>
                            p.DiasTomados
                    );


            decimal diasVencidos =
                periodos
                    .Where(
                        p =>
                            !p.EstaVigente
                    )
                    .Sum(
                        p =>
                            p.DiasDisponibles
                    );


            int aniosCumplidos =
                fechaHoy.Year -
                fechaIngreso.Year;


            if (
                fechaHoy <
                fechaIngreso.AddYears(
                    aniosCumplidos
                )
            )
            {
                aniosCumplidos--;
            }


            decimal diasProporcionales =
                0m;


            if (
                tipoAsignacion ==
                "LegalesProporcionales"
            )
            {
                var fechaBase =
                    aniosCumplidos >= 1
                        ? fechaIngreso.AddYears(
                            aniosCumplidos
                        )
                        : fechaIngreso;


                decimal diasProximoAnio =
                    ObtenerDiasVacacionesPorAntiguedad(
                        aniosCumplidos + 1
                    );


                diasProporcionales =
                    Math.Round(
                        (
                            diasProximoAnio /
                            365m
                        )
                        *
                        (decimal)(
                            fechaHoy -
                            fechaBase
                        ).TotalDays,
                        1
                    );
            }


            decimal acumuladas =
                tipoAsignacion ==
                    "Legales"
                    ? diasLegales
                    : diasLegales +
                      diasProporcionales;


            // =====================================================
            // VACACIONES FUTURAS VISUALES
            // =====================================================

            decimal diasAnticipadasVisuales =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionAnticipada
                            &&
                            s.Estado !=
                                EstadoSolicitud.Rechazado
                            &&
                            !s.DescuentoAnticipadoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasSolicitados
                    )
                ?? 0m;


            decimal diasSiguientePeriodoVisuales =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionSiguientePeriodo
                            &&
                            s.Estado !=
                                EstadoSolicitud.Rechazado
                            &&
                            !s.DescuentoSiguientePeriodoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasPendientesSiguientePeriodo
                    )
                ?? 0m;


            decimal diasFuturasVisuales =
                diasAnticipadasVisuales +
                diasSiguientePeriodoVisuales;


            // =====================================================
            // ANTICIPADAS PENDIENTES DE DESCUENTO
            // =====================================================

            decimal diasFuturasDescontables =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionAnticipada
                            &&
                            s.Estado ==
                                EstadoSolicitud.Aprobado
                            &&
                            !s.DescuentoAnticipadoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasSolicitados
                    )
                ?? 0m;


            decimal saldo =
                Math.Max(
                    acumuladas -
                    diasTomados -
                    diasFuturasDescontables,
                    0m
                );


            return new JsonResult(
                new
                {
                    acumuladas =
                        acumuladas,

                    tomadas =
                        diasTomados,

                    vencidas =
                        diasVencidos,

                    futuras =
                        diasFuturasVisuales,

                    saldo =
                        saldo,

                    fecha =
                        DateTime.Now.ToString(
                            "dd-MM-yyyy"
                        ),

                    tipoAsignacion =
                        tipoAsignacion
                }
            );
        }

        /*public async Task<JsonResult> OnGetResumenVacaciones()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);
            if (usuario == null || usuario.Empleado == null)
                return new JsonResult(new { error = "Empleado no encontrado." });

            var empleado = usuario.Empleado;
            var fechaHoy = DateTime.Now;

            // 1. Días acumulados proporcionales
            decimal diasAcumulados = Math.Round((12m / 365m) * (fechaHoy - empleado.FechaIngreso).Days, 1);

            // 2. Días tomados (aprobados o solicitados)
            var diasTomados = await db.SolicitudesVacaciones
                .Where(s => s.EmpleadoId == empleado.Id && s.Estado != EstadoSolicitud.Rechazado)
                .SumAsync(s => s.DiasSolicitados);

            // 3. Saldo actual
            decimal saldo = Math.Max(diasAcumulados - diasTomados, 0);

            return new JsonResult(new
            {
                Acumuladas = diasAcumulados,
                Tomadas = diasTomados,
                Vencidas = 0,
                Futuras = 0,
                Saldo = saldo,
                Fecha = DateTime.Now.ToString("dd-MM-yyyy")
            });
        }*/

        public async Task<JsonResult> OnGetAvisoVacacionesPorVencerAsync()
        {
            var userEmail = User.Identity?.Name;

            var usuario = await userManager
                .FindByNameWithEmpleadoAsync(userEmail);

            if (usuario?.Empleado == null)
            {
                return new JsonResult(new { mostrar = false });
            }

            var empleado = usuario.Empleado;

            var fechaHoy = DateTime.Today;

            var fechaIngreso = empleado.FechaIngreso.Date;

            // Obtener el saldo real del colaborador.
            decimal saldoReal =
                await OnGetObtenerDiasDisponiblesInternoAsync(
                    empleado.Id
                );

            if (saldoReal <= 0m)
            {
                return new JsonResult(new { mostrar = false });
            }

            // Obtener los periodos vacacionales.
            var periodos =
                await ObtenerPeriodosVacacionesConSaldoAsync(
                    empleado.Id,
                    fechaIngreso,
                    fechaHoy
                );

            var periodoPorVencer = periodos
                .Where(p =>
                    p.EstaVigente &&
                    p.DiasDisponibles > 0 &&
                    (p.FechaVencimiento - fechaHoy).TotalDays >= 0 &&
                    (p.FechaVencimiento - fechaHoy).TotalDays <= 90
                )
                .OrderBy(p => p.FechaVencimiento)
                .FirstOrDefault();

            if (periodoPorVencer == null)
            {
                return new JsonResult(new { mostrar = false });
            }

            // El aviso nunca debe superar el saldo real.
            decimal diasPorVencer = Math.Min(
                periodoPorVencer.DiasDisponibles,
                saldoReal
            );

            if (diasPorVencer <= 0m)
            {
                return new JsonResult(new { mostrar = false });
            }

            // Un saldo importado no identifica necesariamente
            // el periodo al que pertenecen sus días restantes.
            bool tieneSaldoImportado =
                empleado.SaldoVacacionesImportado.HasValue;

            string mensaje = tieneSaldoImportado
                ? $"Tienes hasta {diasPorVencer:0.##} día(s) de vacaciones " +
                  $"que podrían vencer el " +
                  $"{periodoPorVencer.FechaVencimiento:dd/MM/yyyy}. " +
                  $"Consulta con Talento Humano la vigencia de tu saldo."
                : $"Tienes {diasPorVencer:0.##} día(s) de vacaciones " +
                  $"del año {periodoPorVencer.Anio} próximos a vencer. " +
                  $"Fecha límite: " +
                  $"{periodoPorVencer.FechaVencimiento:dd/MM/yyyy}.";

            return new JsonResult(new
            {
                mostrar = true,
                dias = diasPorVencer,
                fechaVencimiento =
                    periodoPorVencer.FechaVencimiento
                        .ToString("dd/MM/yyyy"),
                anio = periodoPorVencer.Anio,
                mensaje
            });
        }

        public async Task<JsonResult> OnGetObtenerDiasDisponibles()
        {
            var userEmail =
                User.Identity?.Name;


            var usuario =
                await userManager
                    .FindByNameWithEmpleadoAsync(
                        userEmail
                    );


            if (
                usuario == null ||
                usuario.Empleado == null
            )
            {
                return new JsonResult(
                    0
                );
            }


            var empleado =
                usuario.Empleado;


            // =====================================================
            // APLICAR DESCUENTOS AUTOMÁTICOS PENDIENTES
            // =====================================================

            await AplicarDescuentoVacacionesAnticipadasAsync(
                empleado.Id
            );


            await AplicarDescuentoVacacionesSiguientePeriodoAsync(
                empleado.Id
            );


            // =====================================================
            // SALDO IMPORTADO
            // =====================================================

            if (
                empleado.SaldoVacacionesImportado.HasValue
            )
            {
                ResumenVacacionesEmpleadoModel resumenImportado =
                    await ObtenerResumenVacacionesImportadasAsync(
                        empleado
                    );


                return new JsonResult(
                    resumenImportado.Saldo
                );
            }


            // =====================================================
            // CÁLCULO NORMAL
            // =====================================================

            var fechaHoy =
                DateTime.Today;


            var fechaIngreso =
                empleado.FechaIngreso.Date;


            string tipoAsignacion =
                await ObtenerTipoVisualizacionVacacionesAsync();


            var periodos =
                await ObtenerPeriodosVacacionesConSaldoAsync(
                    empleado.Id,
                    fechaIngreso,
                    fechaHoy
                );


            var periodosVigentes =
                periodos
                    .Where(
                        p =>
                            p.EstaVigente
                    )
                    .ToList();


            decimal diasLegales =
                periodosVigentes
                    .Sum(
                        p =>
                            p.DiasGenerados
                    );


            decimal diasTomados =
                periodosVigentes
                    .Sum(
                        p =>
                            p.DiasTomados
                    );


            int aniosCumplidos =
                fechaHoy.Year -
                fechaIngreso.Year;


            if (
                fechaHoy <
                fechaIngreso.AddYears(
                    aniosCumplidos
                )
            )
            {
                aniosCumplidos--;
            }


            decimal diasProporcionales =
                0m;


            if (
                tipoAsignacion ==
                "LegalesProporcionales"
            )
            {
                var fechaBase =
                    aniosCumplidos >= 1
                        ? fechaIngreso.AddYears(
                            aniosCumplidos
                        )
                        : fechaIngreso;


                decimal diasProximoAnio =
                    ObtenerDiasVacacionesPorAntiguedad(
                        aniosCumplidos + 1
                    );


                diasProporcionales =
                    Math.Round(
                        (
                            diasProximoAnio /
                            365m
                        )
                        *
                        (decimal)(
                            fechaHoy -
                            fechaBase
                        ).TotalDays,
                        1
                    );
            }


            decimal acumuladas =
                tipoAsignacion ==
                    "Legales"
                    ? diasLegales
                    : diasLegales +
                      diasProporcionales;


            decimal diasFuturasDescontables =
                await db.SolicitudesVacaciones
                    .Where(
                        s =>
                            s.EmpleadoId ==
                                empleado.Id
                            &&
                            s.EsVacacionAnticipada
                            &&
                            s.Estado ==
                                EstadoSolicitud.Aprobado
                            &&
                            !s.DescuentoAnticipadoAplicado
                    )
                    .SumAsync(
                        s =>
                            (decimal?)
                            s.DiasSolicitados
                    )
                ?? 0m;


            decimal saldo =
                Math.Max(
                    acumuladas -
                    diasTomados -
                    diasFuturasDescontables,
                    0m
                );


            return new JsonResult(
                saldo
            );
        }

        /*public async Task<JsonResult> OnGetObtenerDiasDisponibles()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario == null || usuario.Empleado == null)
                return new JsonResult(0); // o JsonResult(new { error = "Empleado no encontrado" });

            decimal dias = await solicitudVacacionesManager.CalcularDiasDisponiblesAsync(usuario.Empleado.Id);
            return new JsonResult(dias);
        }*/

        public async Task<JsonResult> OnGetVacacionesAcumuladas()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario?.Empleado == null)
                return new JsonResult(new { error = "Empleado no encontrado." });

            var empleado = usuario.Empleado;

            if (empleado.SaldoVacacionesImportado.HasValue)
            {
                return new JsonResult(empleado.SaldoVacacionesImportado.Value);
            }

            var fechaIngreso = empleado.FechaIngreso.Date;
            var fechaActual = DateTime.Today;

            string tipoAsignacion = await ObtenerTipoVisualizacionVacacionesAsync();

            int aniosCumplidos = fechaActual.Year - fechaIngreso.Year;

            if (fechaActual < fechaIngreso.AddYears(aniosCumplidos))
                aniosCumplidos--;

            decimal diasLegales = ObtenerDiasVacacionesPorAntiguedad(aniosCumplidos);
            decimal diasProximoAnio = ObtenerDiasVacacionesPorAntiguedad(aniosCumplidos + 1);

            //const decimal diasLegales = 12m;
            ListaVacacionesAcumuladas.Clear();

            if (fechaActual >= fechaIngreso.AddYears(1))
            {
                var fechaAniversario = fechaIngreso.AddYears(1);
                var vencimiento = fechaAniversario.AddMonths(18);

                ListaVacacionesAcumuladas.Add(new VacacionesAcumuladasModel
                {
                    Fecha = fechaAniversario,
                    NumeroDias = diasLegales,
                    Tipo = "Legales",
                    Vencimiento = vencimiento,
                    Periodo = $"{fechaAniversario.Year}-{vencimiento.Year}"
                });

                if (tipoAsignacion == "LegalesProporcionales")
                {
                    var diasProporcionales = Math.Round((diasProximoAnio / 365m) * (decimal)(fechaActual - fechaAniversario).TotalDays, 1);
                    //var diasProporcionales = Math.Round((diasLegales / 365) * (decimal)(fechaActual - fechaAniversario).TotalDays, 1);

                    if (diasProporcionales > 0)
                    {
                        ListaVacacionesAcumuladas.Add(new VacacionesAcumuladasModel
                        {
                            Fecha = fechaActual,
                            NumeroDias = diasProporcionales,
                            Tipo = "Legales (Proporcionales)",
                            Vencimiento = null,
                            Periodo = ""
                        });
                    }
                }
            }
            else
            {
                if (tipoAsignacion == "LegalesProporcionales")
                {
                    var diasTrabajados = (fechaActual - fechaIngreso).TotalDays;
                    var diasProporcionales = Math.Round((diasLegales / 365) * (decimal)diasTrabajados, 1);

                    ListaVacacionesAcumuladas.Add(new VacacionesAcumuladasModel
                    {
                        Fecha = fechaActual,
                        NumeroDias = diasProporcionales,
                        Tipo = "Legales (Proporcionales)",
                        Vencimiento = null,
                        Periodo = ""
                    });
                }
            }

            return new JsonResult(ListaVacacionesAcumuladas);
        }

        /*public async Task<JsonResult> OnGetVacacionesAcumuladas()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario?.Empleado == null)
                return new JsonResult(new { error = "Empleado no encontrado." });

            var empleado = usuario.Empleado;
            var fechaIngreso = empleado.FechaIngreso.Date;
            var fechaActual = DateTime.Today;

            const decimal diasLegales = 12m;

            if (fechaActual >= fechaIngreso.AddYears(1))
            {
                // Cumplió al menos 1 año
                var fechaAniversario = fechaIngreso.AddYears(1);
                var vencimiento = fechaAniversario.AddMonths(18);

                ListaVacacionesAcumuladas.Add(new VacacionesAcumuladasModel
                {
                    Fecha = fechaAniversario,
                    NumeroDias = diasLegales,
                    Tipo = "Legales",
                    Vencimiento = vencimiento,
                    Periodo = $"{fechaAniversario.Year}-{vencimiento.Year}"
                });

                var diasProporcionales = Math.Round((diasLegales / 365) * (decimal)(fechaActual - fechaAniversario).TotalDays, 1);

                if (diasProporcionales > 0)
                {
                    ListaVacacionesAcumuladas.Add(new VacacionesAcumuladasModel
                    {
                        Fecha = fechaActual,
                        NumeroDias = diasProporcionales,
                        Tipo = "Legales (Proporcionales)",
                        Vencimiento = null,
                        Periodo = ""
                    });
                }
            }
            else
            {
                // Solo proporcionales si no ha cumplido 1 año
                var diasTrabajados = (fechaActual - fechaIngreso).TotalDays;
                var diasProporcionales = Math.Round((diasLegales / 365) * (decimal)diasTrabajados, 1);

                ListaVacacionesAcumuladas.Add(new VacacionesAcumuladasModel
                {
                    Fecha = fechaActual,
                    NumeroDias = diasProporcionales,
                    Tipo = "Legales (Proporcionales)",
                    Vencimiento = null,
                    Periodo = ""
                });
            }

            return new JsonResult(ListaVacacionesAcumuladas);
        }*/

        public async Task<JsonResult> OnGetVacacionesTomadas()
        {
            var userEmail = User.Identity?.Name;
            var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

            if (usuario?.Empleado == null)
                return new JsonResult(new { error = "Empleado no encontrado." });

            var empleado = usuario.Empleado;

            await AplicarDescuentoVacacionesAnticipadasAsync(empleado.Id);

            await AplicarDescuentoVacacionesSiguientePeriodoAsync(
                empleado.Id
            );

            var solicitudes = await db.SolicitudesVacaciones
                .Where(s => s.EmpleadoId == empleado.Id)
                .OrderByDescending(s => s.FechaInicio)
                .ToListAsync();

            var lista = solicitudes.Select(s => new
            {
                inicio = s.FechaInicio.ToString("dd/MM/yyyy"),
                fin = s.FechaFin.ToString("dd/MM/yyyy"),
                dias = s.DiasSolicitados,
                tipo =
    s.EsVacacionAnticipada
        ? (
            s.DescuentoAnticipadoAplicado
                ? "Anticipadas (descontadas)"
                : "Anticipadas"
          )
        : s.EsVacacionSiguientePeriodo
            ? (
                s.DescuentoSiguientePeriodoAplicado
                    ? "A cuenta del siguiente periodo (descontadas)"
                    : "A cuenta del siguiente periodo"
              )
            : "Legales",
                estado = ObtenerEstadoVisualVacaciones(s)
            }).ToList();

            return new JsonResult(lista);
        }

        public async Task<JsonResult> OnPostAprobarJefeDirectoAsync(int idSolicitud)
        {
            try
            {
                await ConfigurarPermisosVacacionesAsync();

                if (!PuedeAprobarJefeDirecto)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes permisos para aprobar como jefe directo." });

                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario?.Empleado == null)
                    return new JsonResult(new { tieneError = true, mensaje = "No se encontró el empleado del usuario actual." });

                var solicitud = await db.SolicitudesVacaciones
                    .Include(s => s.Empleado)
                    .FirstOrDefaultAsync(s => s.Id == idSolicitud);

                if (solicitud == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Solicitud no encontrada." });

                var roles = await userManager.GetRolesAsync(usuario);
                bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");

                if (!esAdministrador)
                {
                    if (!solicitud.JefeDirectoEmpleadoId.HasValue || solicitud.JefeDirectoEmpleadoId.Value != usuario.Empleado.Id)
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje = "No eres el jefe directo asignado a esta solicitud."
                        });
                    }
                }

                if (solicitud.EstadoJefeDirecto != "Pendiente")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "La solicitud ya fue revisada por jefe directo."
                    });
                }

                solicitud.EstadoJefeDirecto = "Aprobado";
                solicitud.UsuarioJefeDirectoId = usuario.Id;
                solicitud.FechaRevisionJefeDirecto = DateTime.Now;

                // Sigue pendiente para TH
                solicitud.Estado = EstadoSolicitud.Pendiente;

                db.SolicitudesVacaciones.Update(solicitud);
                await db.SaveChangesAsync();
                await EnviarCorreoSeguimientoVacacionesAsync(solicitud.Id, "JefeDirecto", "Aprobado");

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "La solicitud fue aprobada por jefe directo."
                });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al aprobar solicitud de vacaciones por jefe directo");
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un error al aprobar la solicitud."
                });
            }
        }

        public async Task<JsonResult> OnPostRechazarJefeDirectoAsync(int idSolicitud)
        {
            try
            {
                await ConfigurarPermisosVacacionesAsync();

                if (!PuedeAprobarJefeDirecto)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes permisos para rechazar como jefe directo." });

                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario?.Empleado == null)
                    return new JsonResult(new { tieneError = true, mensaje = "No se encontró el empleado del usuario actual." });

                var solicitud = await db.SolicitudesVacaciones
                    .Include(s => s.Empleado)
                    .FirstOrDefaultAsync(s => s.Id == idSolicitud);

                if (solicitud == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Solicitud no encontrada." });

                var roles = await userManager.GetRolesAsync(usuario);
                bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");

                if (!esAdministrador)
                {
                    if (!solicitud.JefeDirectoEmpleadoId.HasValue || solicitud.JefeDirectoEmpleadoId.Value != usuario.Empleado.Id)
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje = "No eres el jefe directo asignado a esta solicitud."
                        });
                    }
                }

                if (solicitud.EstadoJefeDirecto != "Pendiente")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "La solicitud ya fue revisada por jefe directo."
                    });
                }

                solicitud.EstadoJefeDirecto = "Rechazado";
                solicitud.UsuarioJefeDirectoId = usuario.Id;
                solicitud.FechaRevisionJefeDirecto = DateTime.Now;
                solicitud.Estado = EstadoSolicitud.Rechazado;

                db.SolicitudesVacaciones.Update(solicitud);
                await db.SaveChangesAsync();
                await EnviarCorreoSeguimientoVacacionesAsync(solicitud.Id, "JefeDirecto", "Rechazado");

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "La solicitud fue rechazada por jefe directo."
                });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al rechazar solicitud de vacaciones por jefe directo");
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un error al rechazar la solicitud."
                });
            }
        }

        public async Task<JsonResult> OnPostAprobarTHAsync(int idSolicitud)
        {
            try
            {
                await ConfigurarPermisosVacacionesAsync();

                if (!PuedeAprobarTH)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes permisos para aprobar como TH." });

                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Usuario no encontrado." });

                var solicitud = await db.SolicitudesVacaciones
                    .Include(s => s.Empleado)
                    .FirstOrDefaultAsync(s => s.Id == idSolicitud);

                if (solicitud == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Solicitud no encontrada." });

                if (solicitud.EstadoJefeDirecto != "Aprobado")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "El jefe directo aún no ha aprobado esta solicitud."
                    });
                }

                if (solicitud.EstadoTH != "Pendiente")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "La solicitud ya fue revisada por TH."
                    });
                }

                solicitud.EstadoTH = "Aprobado";
                solicitud.UsuarioTHId = usuario.Id;
                solicitud.FechaRevisionTH = DateTime.Now;
                solicitud.Estado = EstadoSolicitud.Aprobado;

                db.SolicitudesVacaciones.Update(solicitud);

                var historialExiste = await db.HistorialesVacaciones
                    .AnyAsync(h => h.SolicitudVacacionesId == solicitud.Id);

                if (!historialExiste)
                {
                    var autorizadorId = usuario.Empleado?.Id ?? solicitud.AutorizadorId ?? 0;

                    var historial = new HistorialVacaciones
                    {
                        EmpleadoId = solicitud.EmpleadoId,
                        FechaInicio = solicitud.FechaInicio,
                        FechaFin = solicitud.FechaFin,
                        DiasTomados = solicitud.DiasSolicitados,
                        Observaciones = solicitud.ComentarioEmpleado ?? "",
                        SolicitudVacacionesId = solicitud.Id,
                        AutorizadorId = autorizadorId
                    };

                    db.HistorialesVacaciones.Add(historial);
                }

                await db.SaveChangesAsync();
                await EnviarCorreoSeguimientoVacacionesAsync(solicitud.Id, "TH", "Aprobado");

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "La solicitud fue aprobada por TH."
                });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al aprobar solicitud de vacaciones por TH");
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un error al aprobar la solicitud."
                });
            }
        }

        private async Task<decimal> ObtenerDiasAnticipadosPendientesAsync(int empleadoId)
        {
            return await db.SolicitudesVacaciones
                .Where(s =>
                    s.EmpleadoId == empleadoId &&
                    s.EsVacacionAnticipada &&
                    s.Estado != EstadoSolicitud.Rechazado &&
                    !s.DescuentoAnticipadoAplicado)
                .SumAsync(s => (decimal?)s.DiasAnticipadosPendientesDescuento) ?? 0m;
        }

        public async Task<JsonResult> OnPostRechazarTHAsync(int idSolicitud)
        {
            try
            {
                await ConfigurarPermisosVacacionesAsync();

                if (!PuedeAprobarTH)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes permisos para rechazar como TH." });

                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Usuario no encontrado." });

                var solicitud = await db.SolicitudesVacaciones
                    .Include(s => s.Empleado)
                    .FirstOrDefaultAsync(s => s.Id == idSolicitud);

                if (solicitud == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Solicitud no encontrada." });

                if (solicitud.EstadoJefeDirecto != "Aprobado")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "El jefe directo aún no ha aprobado esta solicitud."
                    });
                }

                if (solicitud.EstadoTH != "Pendiente")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "La solicitud ya fue revisada por TH."
                    });
                }

                solicitud.EstadoTH = "Rechazado";
                solicitud.UsuarioTHId = usuario.Id;
                solicitud.FechaRevisionTH = DateTime.Now;
                solicitud.Estado = EstadoSolicitud.Rechazado;

                db.SolicitudesVacaciones.Update(solicitud);
                await db.SaveChangesAsync();
                await EnviarCorreoSeguimientoVacacionesAsync(solicitud.Id, "TH", "Rechazado");

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "La solicitud fue rechazada por TH."
                });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al rechazar solicitud de vacaciones por TH");
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un error al rechazar la solicitud."
                });
            }
        }

        /*public async Task<IActionResult> OnPostAutorizarSolicitudAsync(int idSolicitud, bool autorizar)
        {
            try
            {
                var solicitud = await db.SolicitudesVacaciones
                    .Include(s => s.Empleado)
                    .FirstOrDefaultAsync(s => s.Id == idSolicitud);

                if (solicitud == null)
                {
                    return new JsonResult(new { exito = false, mensaje = "Solicitud no encontrada." });
                }

                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario?.Empleado == null)
                {
                    return new JsonResult(new { exito = false, mensaje = "Usuario no encontrado." });
                }

                var empleadoIdActual = usuario.Empleado.Id;
                var esAdmin = User.IsInRole("ADMINISTRADOR");

                if (!esAdmin && solicitud.AutorizadorId != empleadoIdActual)
                {
                    return new JsonResult(new
                    {
                        exito = false,
                        mensaje = "No tienes permiso para autorizar esta solicitud."
                    });
                }

                if (solicitud.Estado != EstadoSolicitud.Pendiente)
                {
                    return new JsonResult(new
                    {
                        exito = false,
                        mensaje = "La solicitud ya fue procesada."
                    });
                }

                solicitud.Estado = autorizar ? EstadoSolicitud.Aprobado : EstadoSolicitud.Rechazado;
                solicitud.FechaRespuesta = DateTime.Now;

                db.SolicitudesVacaciones.Update(solicitud);
                await db.SaveChangesAsync();

                var historial = new HistorialVacaciones
                {
                    EmpleadoId = solicitud.EmpleadoId,
                    FechaInicio = solicitud.FechaInicio,
                    FechaFin = solicitud.FechaFin,
                    DiasTomados = solicitud.DiasSolicitados,
                    Observaciones = solicitud.ComentarioEmpleado ?? "",
                    SolicitudVacacionesId = solicitud.Id,
                    AutorizadorId = empleadoIdActual
                };

                db.HistorialesVacaciones.Add(historial);
                await db.SaveChangesAsync();

                return new JsonResult(new { exito = true });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al actualizar el estado de la solicitud");
                return new JsonResult(new { exito = false, mensaje = "Error inesperado." });
            }
        }*/

        /*public async Task<IActionResult> OnPostAutorizarSolicitudAsync(int idSolicitud, bool autorizar)
        {
            try
            {
                var solicitud = await db.SolicitudesVacaciones
                    .Include(s => s.Empleado)
                    .FirstOrDefaultAsync(s => s.Id == idSolicitud);

                if (solicitud == null)
                {
                    return new JsonResult(new { exito = false, mensaje = "Solicitud no encontrada." });
                }

                var userEmail = User.Identity?.Name;
                var usuario = await userManager.FindByNameWithEmpleadoAsync(userEmail);

                if (usuario?.Empleado == null)
                {
                    return new JsonResult(new { exito = false, mensaje = "Usuario no encontrado." });
                }

                solicitud.Estado = autorizar ? EstadoSolicitud.Aprobado : EstadoSolicitud.Rechazado;
                solicitud.FechaRespuesta = DateTime.Now;

                db.SolicitudesVacaciones.Update(solicitud);
                await db.SaveChangesAsync();

                // ✅ Insertar en HistorialVacaciones para ambos casos
                var historial = new HistorialVacaciones
                {
                    EmpleadoId = solicitud.EmpleadoId,                 // Quien solicitó
                    FechaInicio = solicitud.FechaInicio,
                    FechaFin = solicitud.FechaFin,
                    DiasTomados = solicitud.DiasSolicitados,
                    Observaciones = solicitud.ComentarioEmpleado ?? "",
                    SolicitudVacacionesId = solicitud.Id,
                    AutorizadorId = usuario.Empleado.Id,               // Quien autoriza o rechaza
                };

                db.HistorialesVacaciones.Add(historial);
                await db.SaveChangesAsync();

                return new JsonResult(new { exito = true });
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Error al actualizar el estado de la solicitud");
                return new JsonResult(new { exito = false, mensaje = "Error inesperado." });
            }
        }*/


        //Autocompletado Empleado y Autorizador
        public async Task<JsonResult> OnPostGetUsuariosSuggestion(string texto)
        {
            ServerResponse resp = new(true, localizer["ConsultadoUnsuccessfully"]);
            try
            {
                resp.Datos = await GetUsuariosSuggestion(texto);
                resp.TieneError = false;
                resp.Mensaje = localizer["ConsultadoSuccessfully"];
            }
            catch (Exception ex)
            {
                logger.LogError(ex.Message);
            }

            return new JsonResult(resp);
        }

        private async Task<string> GetUsuariosSuggestion(string texto)
        {
            string jsonResponse;
            List<string> jsonUsuarios = [];

            List<AppUser> usuarios = await userManager.SearchUsuarios(texto);

            if (usuarios != null)
            {
                foreach (AppUser u in usuarios)
                {
                    string desc = u.Empleado?.NombreCompleto.Length >= 1 ? $"{u.Empleado?.NombreCompleto}" : $"{u.UserName}";
                    jsonUsuarios.Add($"{{" +
                                        $"\"id\": \"{u.Id}\", " +
                                        $"\"value\": \"{desc}\", " +
                                        $"\"label\": \"{desc}\"" +
                                    $"}}");
                }
            }

            jsonResponse = $"[{string.Join(",", jsonUsuarios)}]";

            return jsonResponse;
        }

        public async Task<IActionResult> OnGetExportarDetalleVacacionesAsync()
        {
            await ConfigurarPermisosVacacionesAsync();

            if (!PuedeExportarDetalleVacaciones)
                return Forbid();

            ExcelPackage.License.SetNonCommercialOrganization("SEI Consulting Group");

            var solicitudes = await db.SolicitudesVacaciones
                .Include(s => s.Empleado)
                .Include(s => s.Autorizador)
                .OrderBy(s => s.Empleado != null ? s.Empleado.NombreCompleto : "")
                .ThenByDescending(s => s.FechaSolicitud)
                .ToListAsync();

            using var package = new ExcelPackage();
            var ws = package.Workbook.Worksheets.Add("Detalle Vacaciones");

            // Título
            ws.Cells["A1"].Value = "Detalle de Vacaciones";
            ws.Cells["A1:L1"].Merge = true;
            ws.Cells["A1"].Style.Font.Bold = true;
            ws.Cells["A1"].Style.Font.Size = 16;
            ws.Cells["A1"].Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;

            // Fecha de generación
            ws.Cells["A2"].Value = "Generado:";
            ws.Cells["B2"].Value = DateTime.Now.ToString("dd/MM/yyyy HH:mm");

            // Encabezados
            int row = 4;
            ws.Cells[row, 1].Value = "Id";
            ws.Cells[row, 2].Value = "Empleado";
            ws.Cells[row, 3].Value = "Fecha Solicitud";
            ws.Cells[row, 4].Value = "Fecha Inicio";
            ws.Cells[row, 5].Value = "Fecha Fin";
            ws.Cells[row, 6].Value = "Días Solicitados";
            ws.Cells[row, 7].Value = "Comentario Empleado";
            ws.Cells[row, 8].Value = "Estado Visual";
            ws.Cells[row, 9].Value = "Estado Jefe Directo";
            ws.Cells[row, 10].Value = "Estado TH";
            ws.Cells[row, 11].Value = "Autorizador";
            ws.Cells[row, 12].Value = "Jefe Directo Id";

            using (var range = ws.Cells[row, 1, row, 12])
            {
                range.Style.Font.Bold = true;
                range.Style.Fill.PatternType = ExcelFillStyle.Solid;
                range.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(31, 76, 211));
                range.Style.Font.Color.SetColor(Color.White);
                range.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;
                range.Style.Border.BorderAround(ExcelBorderStyle.Thin);
            }

            row++;

            string empleadoActual = string.Empty;
            int inicioGrupo = row;

            foreach (var s in solicitudes)
            {
                string nombreEmpleado = s.Empleado?.NombreCompleto ?? "-";

                if (!string.IsNullOrWhiteSpace(empleadoActual) && empleadoActual != nombreEmpleado)
                {
                    // Línea separadora visual entre empleados
                    using (var separator = ws.Cells[row, 1, row, 12])
                    {
                        separator.Style.Fill.PatternType = ExcelFillStyle.Solid;
                        separator.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(242, 242, 242));
                    }
                    row++;
                }

                empleadoActual = nombreEmpleado;

                ws.Cells[row, 1].Value = s.Id;
                ws.Cells[row, 2].Value = nombreEmpleado;
                ws.Cells[row, 3].Value = s.FechaSolicitud.ToString("dd/MM/yyyy");
                ws.Cells[row, 4].Value = s.FechaInicio.ToString("dd/MM/yyyy");
                ws.Cells[row, 5].Value = s.FechaFin.ToString("dd/MM/yyyy");
                ws.Cells[row, 6].Value = s.DiasSolicitados;
                ws.Cells[row, 7].Value = s.ComentarioEmpleado ?? "";
                ws.Cells[row, 8].Value = ObtenerEstadoVisualVacaciones(s);
                ws.Cells[row, 9].Value = s.EstadoJefeDirecto ?? "";
                ws.Cells[row, 10].Value = s.EstadoTH ?? "";
                ws.Cells[row, 11].Value = s.Autorizador?.NombreCompleto ?? "-";
                ws.Cells[row, 12].Value = s.JefeDirectoEmpleadoId;

                for (int col = 1; col <= 12; col++)
                {
                    ws.Cells[row, col].Style.Border.BorderAround(ExcelBorderStyle.Thin);
                    ws.Cells[row, col].Style.VerticalAlignment = ExcelVerticalAlignment.Center;
                }

                row++;
            }

            ws.Cells[ws.Dimension.Address].AutoFitColumns();

            var bytes = package.GetAsByteArray();
            var fileName = $"DetalleVacaciones_{DateTime.Now:yyyyMMdd_HHmmss}.xlsx";

            return File(
                bytes,
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                fileName
            );
        }

        //Para importar vacaciones
        public async Task<IActionResult> OnGetDescargarLayoutImportacionVacacionesAsync()
        {
            await ConfigurarPermisosVacacionesAsync();

            if (!PuedeExportarDetalleVacaciones)
                return Forbid();

            var empleados = await db.Empleados
                .Include(e => e.Usuario)
                .Where(e => e.Deshabilitado == 0)
                .OrderBy(e => e.NombreCompleto)
                .ToListAsync();

            ExcelPackage.License.SetNonCommercialOrganization("ERPSEI");

            using var package = new ExcelPackage();
            var ws = package.Workbook.Worksheets.Add("Importar Vacaciones");

            ws.Cells[1, 1].Value = "Nombre Empleado";
            ws.Cells[1, 2].Value = "Email";
            ws.Cells[1, 3].Value = "Saldo Vacaciones";

            using (var header = ws.Cells[1, 1, 1, 3])
            {
                header.Style.Font.Bold = true;
                header.Style.Fill.PatternType = ExcelFillStyle.Solid;
                header.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(31, 20, 102));
                header.Style.Font.Color.SetColor(Color.White);
                header.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;
            }

            int row = 2;

            foreach (var empleado in empleados)
            {
                string correoEmpleado =
                    !string.IsNullOrWhiteSpace(empleado.Email)
                        ? empleado.Email.Trim()
                        : empleado.Usuario?.Email?.Trim() ?? "";

                ws.Cells[row, 1].Value = empleado.NombreCompleto;
                ws.Cells[row, 2].Value = correoEmpleado;
                decimal saldoImportado = empleado.SaldoVacacionesImportado ?? 0m;

                decimal tomadas = await db.SolicitudesVacaciones
                    .Where(x =>
                        x.EmpleadoId == empleado.Id &&
                        (
                            (x.EsVacacionAnticipada &&
                             x.EstadoJefeDirecto == "Aprobado" &&
                             x.EstadoTH == "Aprobado")
                            ||
                            (x.EsVacacionAnticipada &&
                             x.DescuentoAnticipadoAplicado)
                        ))
                    .SumAsync(x => (decimal?)x.DiasSolicitados) ?? 0m;

                decimal futuras = await db.SolicitudesVacaciones
                    .Where(x =>
                        x.EmpleadoId == empleado.Id &&
                        x.EsVacacionAnticipada &&
                        x.Estado != EstadoSolicitud.Rechazado &&
                        !x.DescuentoAnticipadoAplicado)
                    .SumAsync(x => (decimal?)x.DiasSolicitados) ?? 0m;

                ws.Cells[row, 3].Value = saldoImportado - tomadas - futuras;
                ws.Cells[row, 3].Style.Numberformat.Format = "0.00";

                row++;
            }

            ws.Cells[ws.Dimension.Address].AutoFitColumns();

            var bytes = package.GetAsByteArray();

            return File(
                bytes,
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                $"Layout_Importacion_Vacaciones_{DateTime.Now:yyyyMMdd_HHmmss}.xlsx"
            );
        }

        public async Task<JsonResult> OnPostImportarSaldoVacacionesAsync(IFormFile archivo)
        {
            await ConfigurarPermisosVacacionesAsync();

            if (!PuedeExportarDetalleVacaciones)
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No tienes permisos para importar saldos de vacaciones."
                });
            }

            if (archivo == null || archivo.Length == 0)
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Debes seleccionar un archivo Excel."
                });
            }

            var actualizados = new List<object>();
            var errores = new List<object>();

            ExcelPackage.License.SetNonCommercialOrganization("ERPSEI");

            using var package = new ExcelPackage(archivo.OpenReadStream());
            var ws = package.Workbook.Worksheets.FirstOrDefault();

            if (ws == null)
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "El archivo no contiene hojas válidas."
                });
            }

            string h1 = ws.Cells[1, 1].Text.Trim();
            string h2 = ws.Cells[1, 2].Text.Trim();
            string h3 = ws.Cells[1, 3].Text.Trim();

            if (h1 != "Nombre Empleado" || h2 != "Email" || h3 != "Saldo Vacaciones")
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "El layout no tiene el formato correcto. Descarga nuevamente el layout desde el sistema."
                });
            }

            var empleados = await db.Empleados
                .Include(e => e.Usuario)
                .Where(e => e.Deshabilitado == 0)
                .ToListAsync();

            int totalRows = ws.Dimension.End.Row;

            for (int row = 2; row <= totalRows; row++)
            {
                string nombre = ws.Cells[row, 1].Text.Trim();
                string email = ws.Cells[row, 2].Text.Trim();
                string saldoTexto = ws.Cells[row, 3].Text.Trim();

                if (string.IsNullOrWhiteSpace(nombre) &&
                    string.IsNullOrWhiteSpace(email) &&
                    string.IsNullOrWhiteSpace(saldoTexto))
                {
                    continue;
                }

                if (string.IsNullOrWhiteSpace(nombre))
                {
                    errores.Add(new { fila = row, empleado = nombre, email, saldo = saldoTexto, motivo = "El nombre del empleado está vacío." });
                    continue;
                }

                if (string.IsNullOrWhiteSpace(email))
                {
                    errores.Add(new { fila = row, empleado = nombre, email, saldo = saldoTexto, motivo = "El email está vacío." });
                    continue;
                }

                if (!decimal.TryParse(saldoTexto, out decimal nuevoSaldo))
                {
                    errores.Add(new { fila = row, empleado = nombre, email, saldo = saldoTexto, motivo = "El saldo de vacaciones no es un número válido." });
                    continue;
                }

                var empleado = empleados.FirstOrDefault(e =>
                {
                    string correoEmpleado =
                        !string.IsNullOrWhiteSpace(e.Email)
                            ? e.Email.Trim()
                            : e.Usuario?.Email?.Trim() ?? "";

                    return
                        e.NombreCompleto.Trim().Equals(nombre, StringComparison.OrdinalIgnoreCase) &&
                        correoEmpleado.Equals(email, StringComparison.OrdinalIgnoreCase);
                });

                if (empleado == null)
                {
                    errores.Add(new { fila = row, empleado = nombre, email, saldo = saldoTexto, motivo = "No se encontró un empleado activo con ese nombre y email." });
                    continue;
                }

                decimal saldoAnterior = empleado.SaldoVacacionesImportado ?? 0m;

                empleado.SaldoVacacionesImportado = nuevoSaldo;
                empleado.FechaImportacionSaldoVacaciones = DateTime.Now;

                actualizados.Add(new
                {
                    fila = row,
                    empleado = empleado.NombreCompleto,
                    email,
                    saldoAnterior,
                    nuevoSaldo
                });
            }

            await db.SaveChangesAsync();

            return new JsonResult(new
            {
                tieneError = false,
                mensaje = "Importación procesada correctamente.",
                totalActualizados = actualizados.Count,
                totalErrores = errores.Count,
                actualizados,
                errores
            });
        }
    }
}