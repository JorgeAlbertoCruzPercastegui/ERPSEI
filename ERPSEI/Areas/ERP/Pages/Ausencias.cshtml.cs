using ERPSEI.Data;
using ERPSEI.Data.Entities.RH;
using ERPSEI.Data.Managers.Usuarios;
using ERPSEI.Email;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using OfficeOpenXml;
using OfficeOpenXml.Style;
using System.Drawing;
using ERPSEI.Services.RelojChecador;
using System.Data;

namespace ERPSEI.Areas.ERP.Pages
{
    [Authorize]
    public class AusenciasModel : PageModel
    {
        private readonly ApplicationDbContext _db;
        private readonly AppUserManager _userManager;
        private readonly IEmailSender _emailSender;
        private readonly RelojAutorizacionesAusenciasService _relojHO;

        public AusenciasModel(
            ApplicationDbContext db,
            AppUserManager userManager,
            IEmailSender emailSender,
            RelojAutorizacionesAusenciasService relojHO)
        {
            _db = db;
            _userManager = userManager;
            _emailSender = emailSender;
            _relojHO = relojHO;
        }



        public List<SelectListItem> TiposAusencia { get; set; } = new();
        public List<SelectListItem> TiposIncapacidad { get; set; } = new();

        public bool PuedeAprobarJefeDirecto { get; set; }
        public bool PuedeAprobarTH { get; set; }
        public bool PuedeVerHistorialTH { get; private set; }
        public bool PuedeVerTodasAusencias { get; set; }
        public bool EsJefeInmediato { get; set; }
        public bool PuedeExportarDetalleAusencias { get; set; }
        public bool PuedeVerTrazabilidadAusencias { get; set; }

        [BindProperty] public GuardarInasistenciaInput InasistenciaInput { get; set; } = new();
        [BindProperty] public GuardarIncapacidadInput IncapacidadInput { get; set; } = new();
        [BindProperty] public GuardarPermisoInput PermisoInput { get; set; } = new();
        [BindProperty] public SolicitarPermisoInput SolicitudPermisoInput { get; set; } = new();
        [BindProperty] public EditarAusenciaInput EditarInput { get; set; } = new();

        public class GuardarInasistenciaInput
        {
            public DateTime? FechaInicio { get; set; }
            public DateTime? FechaFin { get; set; }
            public decimal? Dias { get; set; }
            public DateTime? FechaAplicacion { get; set; }
            public bool Suplencia { get; set; }
            public string? Comentario { get; set; }
            public List<IFormFile> Documentos { get; set; } = new();
        }

        public class GuardarIncapacidadInput
        {
            public DateTime? FechaInicio { get; set; }
            public DateTime? FechaFin { get; set; }
            public int? TipoIncapacidadId { get; set; }
            public string? NumeroFolio { get; set; }
            public decimal? Dias { get; set; }
            public DateTime? FechaAplicacion { get; set; }
            public bool Suplencia { get; set; }
            public string? Comentario { get; set; }
            public List<IFormFile> Documentos { get; set; } = new();
        }

        public class GuardarPermisoInput
        {
            public int? TipoAusenciaId { get; set; }
            public DateTime? FechaInicio { get; set; }
            public DateTime? FechaFin { get; set; }
            public string? HoraInicio { get; set; }
            public string? HoraTermino { get; set; }
            public decimal? Dias { get; set; }
            public DateTime? FechaAplicacion { get; set; }
            public bool Suplencia { get; set; }
            public string? Comentario { get; set; }
            public List<IFormFile> Documentos { get; set; } = new();
        }

        public class SolicitarPermisoInput
        {
            public int? TipoAusenciaId { get; set; }
            public DateTime? FechaInicio { get; set; }
            public DateTime? FechaFin { get; set; }
            public string? HoraInicio { get; set; }
            public string? HoraTermino { get; set; }
            public DateTime? FechaAplicacion { get; set; }
            public string? Comentario { get; set; }
            public List<IFormFile> Documentos { get; set; } = new();
        }

        public class EditarAusenciaInput
        {
            public int Id { get; set; }
            public int? TipoAusenciaId { get; set; }
            public int? TipoIncapacidadId { get; set; }
            public DateTime? FechaInicio { get; set; }
            public DateTime? FechaFin { get; set; }
            public string? HoraInicio { get; set; }
            public string? HoraTermino { get; set; }
            public decimal? Dias { get; set; }
            public DateTime? FechaAplicacion { get; set; }
            public string? NumeroFolio { get; set; }
            public bool Suplencia { get; set; }
            public string? Comentario { get; set; }
            public List<IFormFile> Documentos { get; set; } = new();
        }

        public async Task OnGetAsync()
        {
            await ConfigurarPermisosAsync();
            await CargarCatalogosAsync();
        }

        private async Task ConfigurarPermisosAsync()
        {
            var user = await _userManager.GetUserAsync(User);

            PuedeVerHistorialTH = false;

            if (user == null)
            {
                EsJefeInmediato = false;

                PuedeAprobarJefeDirecto = false;

                PuedeAprobarTH = false;

                PuedeVerTodasAusencias = false;

                PuedeExportarDetalleAusencias = false;

                PuedeVerTrazabilidadAusencias = false;

                return;
            }

            var roles = await _userManager.GetRolesAsync(user);

            bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");
            bool esAdministradorTH = roles.Contains("Administrador TH");
            PuedeVerHistorialTH = esAdministradorTH && !user.IsBanned;

            int? empleadoIdActual = await ObtenerEmpleadoIdDelUsuarioActualAsync();

            EsJefeInmediato = empleadoIdActual.HasValue &&
                await _db.Empleados.AsNoTracking().AnyAsync(e => e.JefeId == empleadoIdActual.Value);

            PuedeAprobarJefeDirecto =
            esAdministrador ||
            (!esAdministradorTH && EsJefeInmediato);

            PuedeAprobarTH =
                esAdministradorTH ||
                esAdministrador;
            PuedeVerTodasAusencias = EsJefeInmediato || esAdministradorTH || esAdministrador;

            // Solo estos roles pueden exportar
            PuedeExportarDetalleAusencias = esAdministrador || esAdministradorTH;

            // Solamente Administrador y Administrador TH
            // pueden consultar las fechas de trazabilidad.
            PuedeVerTrazabilidadAusencias =
                roles.Contains("Administrador") ||
                roles.Contains("Administrador TH");
        }

        private async Task CargarCatalogosAsync()
        {
            TiposAusencia = await _db.TiposAusencias
                .Where(x => x.Activo)
                .OrderBy(x => x.Orden)
                .Select(x => new SelectListItem
                {
                    Value = x.Id.ToString(),
                    Text = x.Nombre
                })
                .ToListAsync();

            TiposIncapacidad = await _db.TiposIncapacidades
                .Where(x => x.Activo)
                .OrderBy(x => x.Orden)
                .Select(x => new SelectListItem
                {
                    Value = x.Id.ToString(),
                    Text = x.Nombre
                })
                .ToListAsync();
        }

        private string ObtenerEstadoVisual(Ausencia x)
        {
            if (x.EstadoJefeDirecto == "Rechazado")
                return "Rechazado por jefe directo";

            if (x.EstadoTH == "Rechazado")
                return "Rechazado por TH";

            if (x.EstadoJefeDirecto == "Pendiente")
                return "Pendiente jefe directo";

            if (x.EstadoJefeDirecto == "Aprobado" && x.EstadoTH == "Pendiente")
                return "Pendiente TH";

            if (x.EstadoJefeDirecto == "Aprobado" && x.EstadoTH == "Aprobado")
                return "Aprobado";

            return "Pendiente";
        }

        public async Task<JsonResult> OnGetTiposAusenciaAsync()
        {
            var data = await _db.TiposAusencias
                .Where(x => x.Activo)
                .OrderBy(x => x.Orden)
                .Select(x => new
                {
                    id = x.Id,
                    nombre = x.Nombre,
                    manejaHoras = x.ManejaHoras,
                    manejaDias = x.ManejaDias
                })
                .ToListAsync();

            return new JsonResult(data);
        }

        // =========================================================
        // VALIDAR DOCUMENTOS JUSTIFICANTES
        // PDF / PNG / JPG / JPEG
        // =========================================================

        private async Task<JsonResult?>
            ValidarDocumentosAsync(
                IEnumerable<IFormFile>? archivos)
        {
            if (
                archivos == null ||
                !archivos.Any()
            )
            {
                return null;
            }


            foreach (
                IFormFile archivo
                in archivos
            )
            {
                if (
                    archivo == null ||
                    archivo.Length <= 0
                )
                {
                    continue;
                }


                bool valido =
                    await EsArchivoJustificanteValidoAsync(
                        archivo
                    );


                if (!valido)
                {
                    return new JsonResult(
                        new
                        {
                            tieneError = true,

                            mensaje =
                                "No puedes adjuntar ese archivo. Solo se permiten archivos PDF, PNG o JPG."
                        }
                    );
                }
            }


            return null;
        }


        // =========================================================
        // VALIDAR EXTENSIÓN Y FIRMA BINARIA
        // =========================================================

        private async Task<bool>
            EsArchivoJustificanteValidoAsync(
                IFormFile archivo)
        {
            string extension =
                (
                    Path.GetExtension(
                        archivo.FileName
                    ) ??
                    string.Empty
                )
                .ToLowerInvariant();


            string[] extensionesPermitidas =
            {
        ".pdf",
        ".png",
        ".jpg",
        ".jpeg"
    };


            if (
                !extensionesPermitidas.Contains(
                    extension
                )
            )
            {
                return false;
            }


            byte[] firma =
                new byte[8];


            await using Stream stream =
                archivo.OpenReadStream();


            int bytesLeidos =
                await stream.ReadAsync(
                    firma.AsMemory(
                        0,
                        firma.Length
                    )
                );


            // =============================================
            // PDF
            // %PDF
            // =============================================

            if (
                extension == ".pdf"
            )
            {
                return
                    bytesLeidos >= 4 &&
                    firma[0] == 0x25 &&
                    firma[1] == 0x50 &&
                    firma[2] == 0x44 &&
                    firma[3] == 0x46;
            }


            // =============================================
            // PNG
            // 89 50 4E 47 0D 0A 1A 0A
            // =============================================

            if (
                extension == ".png"
            )
            {
                return
                    bytesLeidos >= 8 &&
                    firma[0] == 0x89 &&
                    firma[1] == 0x50 &&
                    firma[2] == 0x4E &&
                    firma[3] == 0x47 &&
                    firma[4] == 0x0D &&
                    firma[5] == 0x0A &&
                    firma[6] == 0x1A &&
                    firma[7] == 0x0A;
            }


            // =============================================
            // JPG / JPEG
            // FF D8 FF
            // =============================================

            if (
                extension == ".jpg" ||
                extension == ".jpeg"
            )
            {
                return
                    bytesLeidos >= 3 &&
                    firma[0] == 0xFF &&
                    firma[1] == 0xD8 &&
                    firma[2] == 0xFF;
            }


            return false;
        }

        private async Task GuardarDocumentosAusenciaAsync(
    int ausenciaId,
    IEnumerable<IFormFile>? archivos,
    string usuarioId)
        {
            if (
                archivos == null ||
                !archivos.Any()
            )
            {
                return;
            }


            string carpetaFisica =
                Path.Combine(
                    Directory.GetCurrentDirectory(),
                    "wwwroot",
                    "documentos",
                    "ausencias"
                );


            if (
                !Directory.Exists(
                    carpetaFisica
                )
            )
            {
                Directory.CreateDirectory(
                    carpetaFisica
                );
            }


            string[] extensionesPermitidas =
            {
        ".pdf",
        ".png",
        ".jpg",
        ".jpeg"
    };


            foreach (
                IFormFile archivo
                in archivos
            )
            {
                if (
                    archivo == null ||
                    archivo.Length <= 0
                )
                {
                    continue;
                }


                string extension =
                    (
                        Path.GetExtension(
                            archivo.FileName
                        ) ??
                        string.Empty
                    )
                    .ToLowerInvariant();


                if (
                    !extensionesPermitidas.Contains(
                        extension
                    )
                )
                {
                    continue;
                }


                string nombreGuardado =
                    $"{Guid.NewGuid()}{extension}";


                string rutaFisica =
                    Path.Combine(
                        carpetaFisica,
                        nombreGuardado
                    );


                string rutaRelativa =
                    $"/documentos/ausencias/{nombreGuardado}";


                await using (
                    FileStream stream =
                        new FileStream(
                            rutaFisica,
                            FileMode.Create
                        )
                )
                {
                    await archivo.CopyToAsync(
                        stream
                    );
                }


                AusenciaDocumento doc =
                    new AusenciaDocumento
                    {
                        AusenciaId =
                            ausenciaId,

                        NombreOriginal =
                            archivo.FileName,

                        NombreGuardado =
                            nombreGuardado,

                        RutaArchivo =
                            rutaRelativa,

                        Extension =
                            extension,

                        TamanioBytes =
                            archivo.Length,

                        UsuarioCreadorId =
                            usuarioId,

                        FechaCreacion =
                            DateTime.Now
                    };


                _db.AusenciasDocumentos.Add(
                    doc
                );
            }


            await _db.SaveChangesAsync();
        }

        public async Task<JsonResult> OnGetAusenciasDiasAsync()
        {
            await ConfigurarPermisosAsync();

            var user = await _userManager.GetUserAsync(User);
            if (user == null)
                return new JsonResult(new List<object>());

            int? empleadoIdActual = await ObtenerEmpleadoIdDelUsuarioActualAsync();
            if (empleadoIdActual == null)
                return new JsonResult(new List<object>());

            var roles = await _userManager.GetRolesAsync(user);
            bool esAdministrador = roles.Contains("Administrador");
            bool esJefeDirecto = roles.Contains("Jefe Directo");
            bool esAdministradorTH = roles.Contains("Administrador TH");

            var query = _db.Ausencias
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.Empleado)
                .Include(x => x.JefeDirectoEmpleado)
                .Where(x => x.TipoCaptura == "Dias")
                .AsQueryable();

            // En Días siempre se muestran SOLO los registros del usuario logueado
            query = query.Where(x => x.EmpleadoId == empleadoIdActual);

            var lista = await query
                .OrderByDescending(x => x.FechaInicio)
                .ToListAsync();

            var data = lista.Select(x =>
            {
                string estadoVisual = ObtenerEstadoVisual(x);

                return new
                {
                    id = x.Id,
                    tipo = x.Categoria == "Inasistencia"
                        ? "Inasistencia"
                        : x.Categoria == "Incapacidad"
                            ? "Incapacidad - " + (x.TipoIncapacidad != null ? x.TipoIncapacidad.Nombre : "")
                            : (x.TipoAusencia != null ? x.TipoAusencia.Nombre : x.Categoria),

                    fechaInicio = x.FechaInicio.HasValue ? x.FechaInicio.Value.ToString("dd-MM-yyyy") : "",
                    fechaFin = x.FechaFin.HasValue ? x.FechaFin.Value.ToString("dd-MM-yyyy") : "",
                    dias = x.Dias.HasValue ? x.Dias.Value.ToString("0.##") : "0",
                    estado = estadoVisual,

                    puedeEditar =
                    esAdministrador ||
                    (x.EmpleadoId == empleadoIdActual && x.EstadoJefeDirecto == "Pendiente"),

                    puedeEliminar =
                    esAdministrador ||
                    (x.EmpleadoId == empleadoIdActual && x.EstadoJefeDirecto == "Pendiente"),

                    puedeAprobarJefe = false,
                    puedeAprobarTH = false
                };
            }).ToList();

            return new JsonResult(data);
        }

        public async Task<JsonResult> OnGetAusenciasHorasAsync()
        {
            await ConfigurarPermisosAsync();

            var user = await _userManager.GetUserAsync(User);
            if (user == null)
                return new JsonResult(new List<object>());

            int? empleadoIdActual = await ObtenerEmpleadoIdDelUsuarioActualAsync();
            if (empleadoIdActual == null)
                return new JsonResult(new List<object>());

            var roles = await _userManager.GetRolesAsync(user);
            bool esAdministrador = roles.Contains("Administrador");
            bool esJefeDirecto = roles.Contains("Jefe Directo");
            bool esAdministradorTH = roles.Contains("Administrador TH");

            var query = _db.Ausencias
                .Include(x => x.TipoAusencia)
                .Include(x => x.Empleado)
                .Include(x => x.JefeDirectoEmpleado)
                .Where(x => x.TipoCaptura == "Horas")
                .AsQueryable();

            // En Horas siempre se muestran SOLO los registros del usuario logueado
            query = query.Where(x => x.EmpleadoId == empleadoIdActual);

            var lista = await query
                .OrderByDescending(x => x.FechaInicio)
                .ToListAsync();

            var data = lista.Select(x =>
            {
                string estadoVisual = ObtenerEstadoVisual(x);

                return new
                {
                    id = x.Id,
                    tipo = x.TipoAusencia != null ? x.TipoAusencia.Nombre : x.Categoria,
                    fechaInicio = x.FechaInicio.HasValue ? x.FechaInicio.Value.ToString("dd-MM-yyyy") : "",
                    horaInicio = x.HoraInicio.HasValue ? x.HoraInicio.Value.ToString(@"hh\:mm") + " hrs." : "",
                    horaTermino = x.HoraTermino.HasValue ? x.HoraTermino.Value.ToString(@"hh\:mm") + " hrs." : "",
                    horas = x.Horas.HasValue ? x.Horas.Value.ToString("0.##") + " hrs." : "",
                    estado = estadoVisual,

                    puedeEditar =
                    esAdministrador ||
                    (x.EmpleadoId == empleadoIdActual && x.EstadoJefeDirecto == "Pendiente"),

                    puedeEliminar =
                    esAdministrador ||
                    (x.EmpleadoId == empleadoIdActual && x.EstadoJefeDirecto == "Pendiente"),

                    puedeAprobarJefe = false,
                    puedeAprobarTH = false
                };
            }).ToList();

            return new JsonResult(data);
        }

        public async Task<JsonResult> OnGetAusenciasPendientesJefeAsync()
        {
            await ConfigurarPermisosAsync();

            var user = await _userManager.GetUserAsync(User);
            if (user == null)
                return new JsonResult(new List<object>());

            int? empleadoIdActual = await ObtenerEmpleadoIdDelUsuarioActualAsync();

            var roles = await _userManager.GetRolesAsync(user);
            bool esAdministrador = roles.Contains("Administrador") || roles.Contains("Master");
            bool esAdministradorTH = roles.Contains("Administrador TH");

            bool puedeVerTrazabilidad =
                roles.Contains("Administrador") ||
                roles.Contains("Administrador TH");

            bool esJefeInmediato = empleadoIdActual.HasValue &&
                await _db.Empleados.AsNoTracking().AnyAsync(e => e.JefeId == empleadoIdActual.Value);

            var query = _db.Ausencias
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.Empleado)
                .Include(x => x.JefeDirectoEmpleado)
                .AsQueryable();

            if (esAdministrador)
            {
                // El administrador ve todo lo que entre en el flujo de autorizaciones
                query = query.Where(x =>
                    x.EstadoJefeDirecto == "Pendiente" ||
                    x.EstadoJefeDirecto == "Aprobado" ||
                    x.EstadoJefeDirecto == "Rechazado");
            }
            /*else if (esAdministradorTH)
            {
                // TH ve todos los registros que ya están en seguimiento del flujo
                query = query.Where(x =>
                    x.EstadoJefeDirecto == "Pendiente" ||
                    x.EstadoJefeDirecto == "Aprobado" ||
                    x.EstadoJefeDirecto == "Rechazado");
            }*/
            else if (esAdministradorTH)
            {
                query = query.Where(x =>
                    x.EstadoJefeDirecto == "Pendiente" ||
                    (
                        x.EstadoJefeDirecto == "Aprobado" &&
                        x.EstadoTH == "Pendiente"
                    )
                );
            }

            else if (esJefeInmediato && empleadoIdActual.HasValue)
            {
                // El jefe ve todos los registros de su personal, no solo los pendientes
                query = query.Where(x => x.JefeDirectoEmpleadoId == empleadoIdActual.Value);
            }
            else
            {
                return new JsonResult(new List<object>());
            }

            var lista = await query
                .OrderByDescending(x => x.FechaCreacion)
                .ToListAsync();

            var data = lista.Select(x =>
            {
                string tipoVisual = x.Categoria == "Inasistencia"
                    ? "Inasistencia"
                    : x.Categoria == "Incapacidad"
                        ? "Incapacidad - " + (x.TipoIncapacidad != null ? x.TipoIncapacidad.Nombre : "")
                        : (x.TipoAusencia != null ? x.TipoAusencia.Nombre : x.Categoria);

                return new
                {
                    id = x.Id,
                    empleado = x.Empleado != null ? x.Empleado.NombreCompleto : "",
                    categoria = x.Categoria,
                    tipo = tipoVisual,
                    captura = x.TipoCaptura,
                    fechaCreacion =
                    puedeVerTrazabilidad
                        ? x.FechaCreacion.ToString(
                            "dd-MM-yyyy HH:mm"
                        )
                        : null,

                    fechaRevisionJefeDirecto =
                    puedeVerTrazabilidad &&
                    x.FechaRevisionJefeDirecto.HasValue
                        ? x.FechaRevisionJefeDirecto.Value.ToString(
                            "dd-MM-yyyy HH:mm"
                        )
                        : null,

                    estadoJefeDirecto =
                    puedeVerTrazabilidad
                        ? x.EstadoJefeDirecto
                        : null,
                    fechaInicio = x.FechaInicio.HasValue ? x.FechaInicio.Value.ToString("dd-MM-yyyy") : "",
                    fechaFin = x.FechaFin.HasValue ? x.FechaFin.Value.ToString("dd-MM-yyyy") : "",
                    horaInicio = x.HoraInicio.HasValue ? x.HoraInicio.Value.ToString(@"hh\:mm") + " hrs." : "",
                    horaTermino = x.HoraTermino.HasValue ? x.HoraTermino.Value.ToString(@"hh\:mm") + " hrs." : "",
                    dias = x.Dias.HasValue ? x.Dias.Value.ToString("0.##") : "",
                    horas = x.Horas.HasValue ? x.Horas.Value.ToString("0.##") + " hrs." : "",
                    estado = ObtenerEstadoVisual(x),

                    mensajeTH =
                        (esAdministradorTH && x.EstadoJefeDirecto == "Pendiente")
                            ? "En espera de aprobación del jefe directo"
                            : "",

                    puedeEditar = false,
                    puedeEliminar = false,

                    // Solo puede aprobar jefe si sigue pendiente con jefe
                    puedeAprobarJefe =
                    (
                        esAdministrador ||
                        (!esAdministradorTH && esJefeInmediato)
                    ) &&
                    x.EstadoJefeDirecto == "Pendiente" &&
                    (
                        esAdministrador ||
                        (
                            empleadoIdActual.HasValue &&
                            x.JefeDirectoEmpleadoId == empleadoIdActual.Value
                        )
                    ),

                    // Solo puede aprobar TH si ya aprobó jefe y sigue pendiente TH
                    puedeAprobarTH =
                        (esAdministrador || esAdministradorTH) &&
                        x.EstadoJefeDirecto == "Aprobado" &&
                        x.EstadoTH == "Pendiente"
                };
            }).ToList();

            return new JsonResult(data);
        }

        // Historial compartido de las decisiones registradas por Talento Humano.
        // No modifica la bandeja de pendientes ni los manejadores de aprobación.
        public async Task<JsonResult> OnGetHistorialTHAsync(
            int limit = 10, int offset = 0, string? search = null,
            string? estado = null)
        {
            await ConfigurarPermisosAsync();

            var user = await _userManager.GetUserAsync(User);
            if (user == null || !PuedeVerHistorialTH)
                return new JsonResult(new { tieneError = true, mensaje = "No tienes acceso al historial de TH." })
                { StatusCode = StatusCodes.Status403Forbidden };

            var ct = HttpContext.RequestAborted;
            limit = Math.Clamp(limit, 1, 100);
            offset = Math.Max(0, offset);

            // Todos los Administradores TH pueden consultar las decisiones, sin importar quién las registró.
            var query = _db.Ausencias.AsNoTracking()
                .Where(x =>
                    x.EstadoTH == "Aprobado" ||
                    x.EstadoTH == "Rechazado");

            if (estado == "Aprobado" || estado == "Rechazado")
                query = query.Where(x => x.EstadoTH == estado);

            var texto = search?.Trim();
            if (!string.IsNullOrEmpty(texto))
            {
                if (texto.Length > 100) texto = texto.Substring(0, 100);
                query = query.Where(x =>
                    (x.Empleado != null && x.Empleado.NombreCompleto.Contains(texto)) ||
                    x.Categoria.Contains(texto) ||
                    (x.TipoAusencia != null && x.TipoAusencia.Nombre.Contains(texto)) ||
                    (x.TipoIncapacidad != null && x.TipoIncapacidad.Nombre.Contains(texto)) ||
                    x.EstadoTH.Contains(texto));
            }

            var total = await query.CountAsync(ct);

            var lista = await query
                .OrderByDescending(x => x.FechaRevisionTH)
                .ThenByDescending(x => x.Id)
                .Skip(offset)
                .Take(limit)
                .Select(x => new
                {
                    x.Id,
                    empleado = x.Empleado != null ? x.Empleado.NombreCompleto : "",
                    x.Categoria,
                    tipo = x.Categoria == "Inasistencia" ? "Inasistencia" :
                        x.Categoria == "Incapacidad" ? "Incapacidad - " +
                            (x.TipoIncapacidad != null ? x.TipoIncapacidad.Nombre : "") :
                        (x.TipoAusencia != null ? x.TipoAusencia.Nombre : x.Categoria),
                    x.TipoCaptura,
                    x.FechaCreacion,
                    x.FechaInicio,
                    x.FechaFin,
                    x.HoraInicio,
                    x.HoraTermino,
                    x.Dias,
                    x.Horas,
                    x.EstadoTH,
                    x.FechaRevisionTH,
                    responsableNombre = x.UsuarioTH != null && x.UsuarioTH.Empleado != null
                        ? x.UsuarioTH.Empleado.NombreCompleto : null,
                    responsableCorreo = x.UsuarioTH != null ? x.UsuarioTH.Email : null,
                    responsableUsuario = x.UsuarioTH != null ? x.UsuarioTH.UserName : null
                })
                .ToListAsync(ct);

            var rows = lista.Select(x => new
            {
                id = x.Id,
                x.empleado,
                categoria = x.Categoria,
                x.tipo,
                fechaCreacion = x.FechaCreacion.ToString("dd-MM-yyyy HH:mm"),
                periodo = x.TipoCaptura == "Horas"
                    ? $"{x.FechaInicio:dd-MM-yyyy} {x.HoraInicio?.ToString(@"hh\:mm")} - {x.HoraTermino?.ToString(@"hh\:mm")}"
                    : $"{x.FechaInicio:dd-MM-yyyy} al {x.FechaFin:dd-MM-yyyy}",
                duracion = x.TipoCaptura == "Horas"
                    ? (x.Horas.HasValue ? x.Horas.Value.ToString("0.##") + " hrs." : "-")
                    : (x.Dias.HasValue ? x.Dias.Value.ToString("0.##") : "-"),
                estado = x.EstadoTH == "Aprobado" ? "Aprobado" : "Rechazado por TH",
                fechaRevisionTH = x.FechaRevisionTH?.ToString("dd-MM-yyyy HH:mm") ?? "-",
                responsable = !string.IsNullOrWhiteSpace(x.responsableNombre)
                    ? x.responsableNombre
                    : !string.IsNullOrWhiteSpace(x.responsableCorreo)
                        ? x.responsableCorreo
                        : !string.IsNullOrWhiteSpace(x.responsableUsuario)
                            ? x.responsableUsuario
                            : "Sin responsable registrado"
            }).ToList();

            return new JsonResult(new { total, rows });
        }

        private async Task<int?> ObtenerEmpleadoIdDelUsuarioActualAsync()
        {
            var user = await _userManager.GetUserAsync(User);

            if (user == null)
                return null;

            var empleado = await _db.Empleados
                .AsNoTracking()
                .FirstOrDefaultAsync(e => e.UserId == user.Id);

            return empleado?.Id;
        }

        public async Task<JsonResult> OnGetDetalleAsync(int id, bool historialTH = false)
        {
            await ConfigurarPermisosAsync();

            var user = await _userManager.GetUserAsync(User);
            if (user == null)
                return new JsonResult(new { tieneError = true, mensaje = "Usuario no encontrado." });

            int? empleadoIdActual = await ObtenerEmpleadoIdDelUsuarioActualAsync();

            var query = _db.Ausencias
                .Include(x => x.Empleado)
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.UsuarioCreador)
                .Include(x => x.Documentos)
                .AsQueryable();

            if (historialTH)
            {
                if (!PuedeVerHistorialTH)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes acceso al historial de TH." })
                    { StatusCode = StatusCodes.Status403Forbidden };

                query = query.Where(x =>
                    x.EstadoTH == "Aprobado" || x.EstadoTH == "Rechazado");
            }
            else if (!PuedeVerTodasAusencias && user.EmpleadoId != null)
                query = query.Where(x => x.EmpleadoId == user.EmpleadoId);

            var item = await query.FirstOrDefaultAsync(x => x.Id == id);

            if (item == null)
                return new JsonResult(new { tieneError = true, mensaje = "Registro no encontrado." })
                { StatusCode = historialTH ? StatusCodes.Status404NotFound : StatusCodes.Status200OK };

            return new JsonResult(new
            {
                tieneError = false,
                id = item.Id,
                empleado = item.Empleado != null ? item.Empleado.Nombre : "",
                categoria = item.Categoria,
                tipo = item.TipoAusencia != null ? item.TipoAusencia.Nombre :
                       item.TipoIncapacidad != null ? item.TipoIncapacidad.Nombre : item.Categoria,
                estado = ObtenerEstadoVisual(item),
                fechaInicio = item.FechaInicio?.ToString("yyyy-MM-dd"),
                fechaFin = item.FechaFin?.ToString("yyyy-MM-dd"),
                horaInicio = item.HoraInicio?.ToString(@"hh\:mm"),
                horaTermino = item.HoraTermino?.ToString(@"hh\:mm"),
                dias = item.Dias,
                horas = item.Horas,
                fechaAplicacion = item.FechaAplicacion?.ToString("yyyy-MM-dd"),
                suplencia = item.Suplencia,
                numeroFolio = item.NumeroFolio,
                comentario = item.Comentario,
                documentos = item.Documentos
                .OrderBy(d => d.FechaCreacion)
                .Select(d => new
                {
                    id = d.Id,
                    nombre = d.NombreOriginal,
                    ruta = d.RutaArchivo
                })
                .ToList(),
                tipoAusenciaId = item.TipoAusenciaId,
                tipoIncapacidadId = item.TipoIncapacidadId,
                usuarioCreador = item.UsuarioCreador != null ? item.UsuarioCreador.UserName : "",
                puedeVerTrazabilidad =
                PuedeVerTrazabilidadAusencias,

                fechaCreacion =
                PuedeVerTrazabilidadAusencias
                    ? item.FechaCreacion.ToString(
                        "dd-MM-yyyy HH:mm"
                    )
                    : null,

                fechaRevisionJefeDirecto =
                PuedeVerTrazabilidadAusencias &&
                item.FechaRevisionJefeDirecto.HasValue
                    ? item.FechaRevisionJefeDirecto.Value.ToString(
                        "dd-MM-yyyy HH:mm"
                    )
                    : null,

                estadoRevisionJefeDirecto =
                PuedeVerTrazabilidadAusencias
                    ? item.EstadoJefeDirecto
                    : null,

                puedeAprobarJefe =
                    !historialTH && PuedeAprobarJefeDirecto &&
                    item.EstadoJefeDirecto == "Pendiente" &&
                    empleadoIdActual.HasValue &&
                    item.JefeDirectoEmpleadoId == empleadoIdActual.Value,

                puedeAprobarTH =
                    !historialTH && PuedeAprobarTH &&
                    item.EstadoJefeDirecto == "Aprobado" &&
                    item.EstadoTH == "Pendiente"
            });
        }


        public async Task<JsonResult> OnPostEditarAsync()
        {
            try
            {
                // =====================================================
                // 1. VALIDAR PERMISOS Y USUARIO
                // =====================================================

                await ConfigurarPermisosAsync();

                var user = await _userManager.GetUserAsync(User);

                if (user == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Usuario no encontrado."
                    });
                }

                // =====================================================
                // 2. VALIDAR COMENTARIO
                // =====================================================

                var validacionComentario =
                    ValidarComentario(EditarInput.Comentario);

                if (validacionComentario != null)
                {
                    return validacionComentario;
                }

                // =====================================================
                // 3. VALIDAR FECHAS
                // =====================================================

                var validacionFechas = ValidarRangoFechas(
                    EditarInput.FechaInicio,
                    EditarInput.FechaFin
                );

                if (validacionFechas != null)
                {
                    return validacionFechas;
                }

                // =====================================================
                // 4. OBTENER REGISTRO
                // =====================================================

                var item = await _db.Ausencias
                    .FirstOrDefaultAsync(x =>
                        x.Id == EditarInput.Id);

                if (item == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Registro no encontrado."
                    });
                }

                // =====================================================
                // 5. PROTECCIÓN HOME OFFICE - RELOJ CHECADOR
                // =====================================================

                const int tipoHomeOfficeId = 14;

                bool esSolicitudHO =
                    item.TipoAusenciaId == tipoHomeOfficeId &&
                    item.Categoria == "SolicitudPermiso";

                // No permitir modificaciones cuando el jefe
                // ya autorizó la solicitud Home Office.
                //
                // Esto evita cambios de fechas, tipo de permiso
                // o empleado que pudieran dejar una autorización
                // inconsistente en el Reloj Checador.

                if (esSolicitudHO &&
                    item.EstadoJefeDirecto == "Aprobado")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje =
                            "Esta solicitud Home Office ya fue aprobada " +
                            "por el jefe directo y no puede modificarse. " +
                            "Para realizar cambios, solicita su revisión " +
                            "a Talento Humano."
                    });
                }

                // Protección adicional:
                // impedir cambios cuando ya existe una autorización
                // de reloj relacionada con esta solicitud.
                //
                // También cubre inconsistencias de estado.

                bool tieneAutorizacionReloj = await _db
                    .RC_AutorizacionesModalidades
                    .AsNoTracking()
                    .AnyAsync(x => x.AusenciaId == item.Id);

                if (tieneAutorizacionReloj)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje =
                            "Este registro tiene una autorización " +
                            "Home Office vinculada al Reloj Checador. " +
                            "No puede modificarse directamente."
                    });
                }

                // =====================================================
                // 6. VALIDAR PERMISOS DE EDICIÓN
                // =====================================================

                if (!PuedeVerTodasAusencias)
                {
                    if (user.EmpleadoId == null ||
                        item.EmpleadoId != user.EmpleadoId)
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                "No tienes permisos para editar este registro."
                        });
                    }

                    if (item.EstadoJefeDirecto != "Pendiente")
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                "Solo puedes editar registros pendientes."
                        });
                    }
                }

                // =====================================================
                // 7. ACTUALIZAR INFORMACIÓN
                // =====================================================

                item.TipoAusenciaId =
                    EditarInput.TipoAusenciaId;

                item.TipoIncapacidadId =
                    EditarInput.TipoIncapacidadId;

                item.FechaInicio =
                    EditarInput.FechaInicio;

                item.FechaFin =
                    EditarInput.FechaFin;

                item.NumeroFolio =
                    EditarInput.NumeroFolio;

                item.Dias =
                    EditarInput.Dias;

                item.FechaAplicacion =
                    EditarInput.FechaAplicacion;

                item.Suplencia =
                    EditarInput.Suplencia;

                item.Comentario =
                    EditarInput.Comentario;

                // =====================================================
                // 8. VALIDAR MODALIDAD DE CAPTURA
                // =====================================================

                if (!string.IsNullOrWhiteSpace(
                        EditarInput.HoraInicio) &&
                    !string.IsNullOrWhiteSpace(
                        EditarInput.HoraTermino))
                {
                    if (!TimeSpan.TryParse(
                            EditarInput.HoraInicio,
                            out var horaInicio) ||
                        !TimeSpan.TryParse(
                            EditarInput.HoraTermino,
                            out var horaTermino))
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                "El formato de las horas no es válido."
                        });
                    }

                    if (horaTermino <= horaInicio)
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                "La hora de término debe ser " +
                                "posterior a la hora de inicio."
                        });
                    }

                    item.HoraInicio = horaInicio;
                    item.HoraTermino = horaTermino;

                    item.Horas = Convert.ToDecimal(
                        (horaTermino - horaInicio).TotalHours);

                    item.TipoCaptura = "Horas";
                    item.Dias = null;
                }
                else
                {
                    item.HoraInicio = null;
                    item.HoraTermino = null;
                    item.Horas = null;

                    item.TipoCaptura = "Dias";
                }

                // Home Office solamente permite días completos.
                if (item.TipoAusenciaId == tipoHomeOfficeId &&
                    item.Categoria == "SolicitudPermiso" &&
                    item.TipoCaptura != "Dias")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje =
                            "El permiso Home Office debe registrarse " +
                            "por días completos, no por horas."
                    });
                }

                // =====================================================
                // 9. GUARDAR CAMBIOS
                // =====================================================

                await _db.SaveChangesAsync();

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "Registro actualizado correctamente."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(
                    ex.InnerException?.Message ??
                    ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "No fue posible guardar la información. " +
                        "Verifica los datos capturados e inténtalo nuevamente."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "Ocurrió un problema al procesar la solicitud. " +
                        "Inténtalo nuevamente."
                });
            }
        }



        public async Task<JsonResult> OnPostEliminarAsync(int id)
        {
            try
            {
                // =====================================================
                // 1. VALIDAR PERMISOS Y USUARIO
                // =====================================================

                await ConfigurarPermisosAsync();

                var user = await _userManager.GetUserAsync(User);

                if (user == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Usuario no encontrado."
                    });
                }

                // =====================================================
                // 2. OBTENER REGISTRO
                // =====================================================

                var item = await _db.Ausencias
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (item == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Registro no encontrado."
                    });
                }

                // =====================================================
                // 3. PROTECCIÓN HOME OFFICE
                // =====================================================

                const int tipoHomeOfficeId = 14;

                bool esSolicitudHO =
                    item.TipoAusenciaId == tipoHomeOfficeId &&
                    item.Categoria == "SolicitudPermiso";

                // Una solicitud HO aprobada no debe eliminarse.
                // La autorización puede tener checadas,
                // jornadas y evidencias relacionadas.

                if (esSolicitudHO &&
                    item.EstadoJefeDirecto == "Aprobado")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje =
                            "No puedes eliminar esta solicitud " +
                            "Home Office porque ya fue aprobada " +
                            "por el jefe directo. " +
                            "Solicita su revocación a Talento Humano."
                    });
                }

                // =====================================================
                // 4. VERIFICAR AUTORIZACIONES VINCULADAS
                // =====================================================

                // Se bloquea la eliminación cuando existe
                // cualquier autorización relacionada,
                // incluso si fue revocada.
                //
                // Esto conserva la trazabilidad histórica.

                bool tieneAutorizacionReloj = await _db
                    .RC_AutorizacionesModalidades
                    .AsNoTracking()
                    .AnyAsync(x => x.AusenciaId == item.Id);

                if (tieneAutorizacionReloj)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje =
                            "No se puede eliminar este registro " +
                            "porque tiene una autorización vinculada " +
                            "al Reloj Checador. " +
                            "Debe conservarse su historial."
                    });
                }

                // =====================================================
                // 5. VALIDAR PERMISOS DE ELIMINACIÓN
                // =====================================================

                if (!PuedeVerTodasAusencias)
                {
                    if (user.EmpleadoId == null ||
                        item.EmpleadoId != user.EmpleadoId)
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                "No tienes permisos para eliminar este registro."
                        });
                    }

                    if (item.EstadoJefeDirecto != "Pendiente")
                    {
                        return new JsonResult(new
                        {
                            tieneError = true,
                            mensaje =
                                "Solo puedes eliminar registros pendientes."
                        });
                    }
                }

                // =====================================================
                // 6. ELIMINAR REGISTRO
                // =====================================================

                _db.Ausencias.Remove(item);

                await _db.SaveChangesAsync();

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "Registro eliminado correctamente."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(
                    ex.InnerException?.Message ??
                    ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "No fue posible eliminar el registro. " +
                        "Verifica si tiene información relacionada."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje =
                        "Ocurrió un problema al procesar la solicitud. " +
                        "Inténtalo nuevamente."
                });
            }
        }

        public async Task<JsonResult> OnPostAprobarJefeDirectoAsync(int id)
        {
            try
            {
                await ConfigurarPermisosAsync();

                if (!PuedeAprobarJefeDirecto)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "No tienes permisos para aprobar como jefe directo."
                    });
                }

                var user = await _userManager.GetUserAsync(User);

                if (user == null || user.EmpleadoId == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "El usuario actual no tiene empleado relacionado."
                    });
                }

                await using var transaccion =
                    await _db.Database.BeginTransactionAsync(
                        IsolationLevel.Serializable);

                var item = await _db.Ausencias
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (item == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Registro no encontrado."
                    });
                }

                // Mantener la validación de jefe directo.
                if (item.JefeDirectoEmpleadoId != user.EmpleadoId)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "No eres el jefe directo asignado a este registro."
                    });
                }

                if (item.EstadoJefeDirecto != "Pendiente")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Este registro ya fue revisado por el jefe directo."
                    });
                }

                if (item.EstadoTH == "Rechazado")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "La solicitud fue rechazada por Talento Humano."
                    });
                }

                // =====================================================
                // APROBACIÓN DEL JEFE
                // =====================================================

                item.EstadoJefeDirecto = "Aprobado";
                item.UsuarioJefeDirectoId = user.Id;
                item.FechaRevisionJefeDirecto = DateTime.Now;

                // =====================================================
                // INTEGRACIÓN CON RELOJ CHECADOR
                // =====================================================

                if (item.TipoAusenciaId ==
                        RelojAutorizacionesAusenciasService.TipoHomeOfficeId &&
                    item.Categoria == "SolicitudPermiso")
                {
                    await _relojHO.AutorizarDesdeJefeAsync(
                        item,
                        user.Id);
                }

                // Aprobar solicitud y crear autorización juntos.
                await _db.SaveChangesAsync();
                await transaccion.CommitAsync();

                // El fallo de correo no revierte una aprobación
                // que ya quedó confirmada en la base de datos.
                try
                {
                    await EnviarCorreoSeguimientoAusenciaAsync(
                        item.Id,
                        "JefeDirecto",
                        "Aprobado");
                }
                catch (Exception exCorreo)
                {
                    Console.WriteLine(
                        $"La aprobación {item.Id} fue guardada, " +
                        $"pero falló el correo: {exCorreo}");
                }

                var esHO =
                    item.TipoAusenciaId ==
                        RelojAutorizacionesAusenciasService.TipoHomeOfficeId &&
                    item.Categoria == "SolicitudPermiso";

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = esHO
                        ? "Home Office aprobado. El Reloj Checador estará disponible durante las fechas autorizadas."
                        : "El jefe directo aprobó correctamente el registro."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(
                    ex.InnerException?.Message ?? ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar la aprobación."
                });
            }
            catch (InvalidOperationException ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = ex.Message
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al aprobar la solicitud."
                });
            }
        }


        public async Task<JsonResult> OnPostRechazarJefeDirectoAsync(int id)
        {
            try
            {
                await ConfigurarPermisosAsync();

                if (!PuedeAprobarJefeDirecto)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes permisos para rechazar como jefe directo." });

                var user = await _userManager.GetUserAsync(User);
                if (user?.EmpleadoId == null)
                    return new JsonResult(new { tieneError = true, mensaje = "El usuario actual no tiene empleado relacionado." });

                var item = await _db.Ausencias
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (item == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Registro no encontrado." });

                if (item.JefeDirectoEmpleadoId != user.EmpleadoId)
                    return new JsonResult(new { tieneError = true, mensaje = "No eres el jefe directo asignado a este registro." });

                if (item.EstadoJefeDirecto != "Pendiente")
                    return new JsonResult(new { tieneError = true, mensaje = "Este registro ya fue revisado por el jefe directo." });

                item.EstadoJefeDirecto = "Rechazado";
                item.UsuarioJefeDirectoId = user.Id;
                item.FechaRevisionJefeDirecto = DateTime.Now;

                await _db.SaveChangesAsync();
                await EnviarCorreoSeguimientoAusenciaAsync(item.Id, "JefeDirecto", "Rechazado");

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "El jefe directo rechazó correctamente el registro."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(ex.InnerException?.Message ?? ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar la información. Verifica los datos capturados e inténtalo nuevamente."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al procesar la solicitud. Inténtalo nuevamente."
                });
            }
        }

        public async Task<JsonResult> OnPostAprobarTHAsync(int id)
        {
            try
            {
                await ConfigurarPermisosAsync();

                var user = await _userManager.GetUserAsync(User);
                if (user == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Usuario no encontrado." });

                var roles = await _userManager.GetRolesAsync(user);
                bool esAdministrador = roles.Contains("Administrador");
                bool esAdministradorTH = roles.Contains("Administrador TH");

                if (!esAdministradorTH && !esAdministrador)
                    return new JsonResult(new { tieneError = true, mensaje = "No tienes permisos para aprobar como Talento Humano." });

                var item = await _db.Ausencias.FirstOrDefaultAsync(x => x.Id == id);

                if (item == null)
                    return new JsonResult(new { tieneError = true, mensaje = "Registro no encontrado." });

                if (item.EstadoJefeDirecto != "Aprobado")
                    return new JsonResult(new { tieneError = true, mensaje = "Primero debe aprobar el jefe directo." });

                if (item.EstadoTH != "Pendiente")
                    return new JsonResult(new { tieneError = true, mensaje = "Este registro ya fue revisado por TH." });

                item.EstadoTH = "Aprobado";
                item.UsuarioTHId = user.Id;
                item.FechaRevisionTH = DateTime.Now;

                await _db.SaveChangesAsync();
                await EnviarCorreoSeguimientoAusenciaAsync(item.Id, "TH", "Aprobado");

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "Talento Humano aprobó correctamente el registro."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(ex.InnerException?.Message ?? ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar la información. Verifica los datos capturados e inténtalo nuevamente."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al procesar la solicitud. Inténtalo nuevamente."
                });
            }
        }


        public async Task<JsonResult> OnPostRechazarTHAsync(int id)
        {
            try
            {
                await ConfigurarPermisosAsync();

                var user = await _userManager.GetUserAsync(User);

                if (user == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Usuario no encontrado."
                    });
                }

                var roles = await _userManager.GetRolesAsync(user);

                bool esAdministrador =
                    roles.Contains("Administrador") ||
                    roles.Contains("Master");

                bool esAdministradorTH =
                    roles.Contains("Administrador TH");

                if (!esAdministrador && !esAdministradorTH)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "No tienes permisos para rechazar como Talento Humano."
                    });
                }

                await using var transaccion =
                    await _db.Database.BeginTransactionAsync(
                        IsolationLevel.Serializable);

                var item = await _db.Ausencias
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (item == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Registro no encontrado."
                    });
                }

                if (item.EstadoJefeDirecto != "Aprobado")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Primero debe aprobar el jefe directo."
                    });
                }

                if (item.EstadoTH != "Pendiente")
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "Este registro ya fue revisado por TH."
                    });
                }

                item.EstadoTH = "Rechazado";
                item.UsuarioTHId = user.Id;
                item.FechaRevisionTH = DateTime.Now;

                // Revocar únicamente el permiso vinculado
                // a la solicitud de Home Office.
                if (item.TipoAusenciaId ==
                        RelojAutorizacionesAusenciasService.TipoHomeOfficeId &&
                    item.Categoria == "SolicitudPermiso")
                {
                    await _relojHO.RevocarPorRechazoTHAsync(item);
                }

                await _db.SaveChangesAsync();
                await transaccion.CommitAsync();

                try
                {
                    await EnviarCorreoSeguimientoAusenciaAsync(
                        item.Id,
                        "TH",
                        "Rechazado");
                }
                catch (Exception exCorreo)
                {
                    Console.WriteLine(
                        $"La solicitud {item.Id} fue rechazada, " +
                        $"pero falló el correo: {exCorreo}");
                }

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = item.TipoAusenciaId ==
                        RelojAutorizacionesAusenciasService.TipoHomeOfficeId
                            ? "Solicitud HO rechazada y autorización del reloj revocada."
                            : "Talento Humano rechazó correctamente el registro."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(
                    ex.InnerException?.Message ?? ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar el rechazo."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al procesar el rechazo."
                });
            }
        }


        public async Task<JsonResult> OnPostGuardarInasistenciaAsync()
        {
            try
            {
                // =====================================================
                // USUARIO ACTUAL
                // =====================================================

                var user =
                    await _userManager.GetUserAsync(
                        User
                    );


                if (
                    user == null ||
                    user.EmpleadoId == null
                )
                {
                    return new JsonResult(
                        new
                        {
                            tieneError = true,

                            mensaje =
                                "No se encontró el empleado del usuario actual."
                        }
                    );
                }


                // =====================================================
                // VALIDAR COMENTARIO
                // =====================================================

                var validacionComentario =
                    ValidarComentario(
                        InasistenciaInput.Comentario
                    );


                if (
                    validacionComentario != null
                )
                {
                    return validacionComentario;
                }


                // =====================================================
                // VALIDAR FECHAS
                // =====================================================

                var validacionFechas =
                    ValidarRangoFechas(
                        InasistenciaInput.FechaInicio,
                        InasistenciaInput.FechaFin
                    );


                if (
                    validacionFechas != null
                )
                {
                    return validacionFechas;
                }


                // =====================================================
                // VALIDAR JUSTIFICANTES
                // PDF / PNG / JPG / JPEG
                // =====================================================

                var validacionDocumentos =
                    await ValidarDocumentosAsync(
                        InasistenciaInput.Documentos
                    );


                if (
                    validacionDocumentos != null
                )
                {
                    return validacionDocumentos;
                }


                // =====================================================
                // JEFE DIRECTO
                // =====================================================

                var jefeDirectoEmpleadoId =
                    await ObtenerJefeDirectoEmpleadoIdAsync(
                        user.EmpleadoId.Value
                    );


                if (
                    !jefeDirectoEmpleadoId.HasValue
                )
                {
                    return new JsonResult(
                        new
                        {
                            tieneError = true,

                            mensaje =
                                "El empleado no tiene jefe directo asignado."
                        }
                    );
                }


                // =====================================================
                // CREAR AUSENCIA
                // =====================================================

                var ausencia =
                    new Ausencia
                    {
                        EmpleadoId =
                            user.EmpleadoId,

                        JefeDirectoEmpleadoId =
                            jefeDirectoEmpleadoId,

                        Categoria =
                            "Inasistencia",

                        TipoCaptura =
                            "Dias",

                        FechaInicio =
                            InasistenciaInput.FechaInicio,

                        FechaFin =
                            InasistenciaInput.FechaFin,

                        Dias =
                            InasistenciaInput.Dias,

                        FechaAplicacion =
                            InasistenciaInput.FechaAplicacion,

                        Suplencia =
                            InasistenciaInput.Suplencia,

                        Comentario =
                            InasistenciaInput.Comentario,

                        EstadoJefeDirecto =
                            "Pendiente",

                        EstadoTH =
                            "Pendiente",

                        UsuarioCreadorId =
                            user.Id,

                        FechaCreacion =
                            DateTime.Now
                    };


                _db.Ausencias.Add(
                    ausencia
                );


                await _db.SaveChangesAsync();


                // =====================================================
                // GUARDAR JUSTIFICANTES
                // =====================================================

                await GuardarDocumentosAusenciaAsync(
                    ausencia.Id,
                    InasistenciaInput.Documentos,
                    user.Id
                );


                // =====================================================
                // NOTIFICAR JEFE DIRECTO
                // =====================================================

                await EnviarCorreoAusenciaAJefeDirectoAsync(
                    ausencia.Id
                );


                // =====================================================
                // RESPUESTA
                // =====================================================

                return new JsonResult(
                    new
                    {
                        tieneError = false,

                        mensaje =
                            "Inasistencia registrada correctamente y enviada a aprobación del jefe directo."
                    }
                );
            }
            catch (
                DbUpdateException ex
            )
            {
                Console.WriteLine(
                    ex.InnerException?.Message ??
                    ex.Message
                );


                return new JsonResult(
                    new
                    {
                        tieneError = true,

                        mensaje =
                            "No fue posible guardar la información. Verifica los datos capturados e inténtalo nuevamente."
                    }
                );
            }
            catch (
                Exception ex
            )
            {
                Console.WriteLine(
                    ex
                );


                return new JsonResult(
                    new
                    {
                        tieneError = true,

                        mensaje =
                            "Ocurrió un problema al procesar la solicitud. Inténtalo nuevamente."
                    }
                );
            }
        }

        public async Task<JsonResult> OnPostGuardarIncapacidadAsync()
        {
            await using var transaction = await _db.Database.BeginTransactionAsync();

            try
            {
                var user = await _userManager.GetUserAsync(User);

                if (user == null || user.EmpleadoId == null)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "No se encontró el empleado del usuario actual."
                    });
                }

                var validacionComentario =
                    ValidarComentario(IncapacidadInput.Comentario);

                if (validacionComentario != null)
                    return validacionComentario;

                var validacionFechas =
                ValidarRangoFechas(
                    IncapacidadInput.FechaInicio,
                    IncapacidadInput.FechaFin
                );

                if (validacionFechas != null)
                    return validacionFechas;

                var validacionDocumentos =
                    await ValidarDocumentosAsync(
                        IncapacidadInput.Documentos
                    );

                if (validacionDocumentos != null)
                    return validacionDocumentos;

                var jefeDirectoEmpleadoId =
                    await ObtenerJefeDirectoEmpleadoIdAsync(user.EmpleadoId.Value);

                if (!jefeDirectoEmpleadoId.HasValue)
                {
                    return new JsonResult(new
                    {
                        tieneError = true,
                        mensaje = "El empleado no tiene jefe directo asignado."
                    });
                }

                var ausencia = new Ausencia
                {
                    EmpleadoId = user.EmpleadoId,
                    JefeDirectoEmpleadoId = jefeDirectoEmpleadoId,

                    Categoria = "Incapacidad",
                    TipoCaptura = "Dias",

                    TipoIncapacidadId = IncapacidadInput.TipoIncapacidadId,
                    NumeroFolio = IncapacidadInput.NumeroFolio,

                    FechaInicio = IncapacidadInput.FechaInicio,
                    FechaFin = IncapacidadInput.FechaFin,
                    Dias = IncapacidadInput.Dias,

                    FechaAplicacion = IncapacidadInput.FechaAplicacion,
                    Suplencia = IncapacidadInput.Suplencia,
                    Comentario = IncapacidadInput.Comentario,

                    EstadoJefeDirecto = "Pendiente",
                    EstadoTH = "Pendiente",

                    UsuarioCreadorId = user.Id,
                    FechaCreacion = DateTime.Now
                };

                _db.Ausencias.Add(ausencia);

                await _db.SaveChangesAsync();

                await GuardarDocumentosAusenciaAsync(
                    ausencia.Id,
                    IncapacidadInput.Documentos,
                    user.Id
                );

                // Hasta aquí, ausencia + documentos deben haberse guardado correctamente
                await transaction.CommitAsync();

                // El correo NO debe provocar rollback ni mostrar error al usuario
                try
                {
                    await EnviarCorreoAusenciaAJefeDirectoAsync(ausencia.Id);
                }
                catch (Exception exCorreo)
                {
                    Console.WriteLine(
                        $"No fue posible enviar el correo de la incapacidad {ausencia.Id}: {exCorreo}"
                    );
                }

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "Incapacidad registrada correctamente y enviada a aprobación del jefe directo."
                });
            }
            catch (DbUpdateException ex)
            {
                await transaction.RollbackAsync();

                Console.WriteLine(
                    ex.InnerException?.Message ?? ex.Message
                );

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar la información. Verifica los datos capturados e inténtalo nuevamente."
                });
            }
            catch (Exception ex)
            {
                await transaction.RollbackAsync();

                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al procesar la solicitud. Inténtalo nuevamente."
                });
            }
        }

        public async Task<JsonResult> OnPostGuardarPermisoAsync()
        {
            try
            {
                var user = await _userManager.GetUserAsync(User);
                if (user == null || user.EmpleadoId == null)
                    return new JsonResult(new { tieneError = true, mensaje = "No se encontró el empleado del usuario actual." });

                var validacionComentario =
                    ValidarComentario(PermisoInput.Comentario);

                if (validacionComentario != null)
                    return validacionComentario;

                var validacionFechas =
                ValidarRangoFechas(
                    PermisoInput.FechaInicio,
                    PermisoInput.FechaFin
                );

                if (validacionFechas != null)
                    return validacionFechas;

                var validacionDocumentos =
                    await ValidarDocumentosAsync(
                        PermisoInput.Documentos
                    );

                if (validacionDocumentos != null)
                    return validacionDocumentos;

                var jefeDirectoEmpleadoId = await ObtenerJefeDirectoEmpleadoIdAsync(user.EmpleadoId.Value);

                if (!jefeDirectoEmpleadoId.HasValue)
                    return new JsonResult(new { tieneError = true, mensaje = "El empleado no tiene jefe directo asignado." });

                TimeSpan? horaInicio = null;
                TimeSpan? horaTermino = null;
                decimal? horas = null;
                string tipoCaptura = "Dias";

                if (!string.IsNullOrWhiteSpace(PermisoInput.HoraInicio) &&
                    !string.IsNullOrWhiteSpace(PermisoInput.HoraTermino))
                {
                    horaInicio = TimeSpan.Parse(PermisoInput.HoraInicio);
                    horaTermino = TimeSpan.Parse(PermisoInput.HoraTermino);
                    horas = Convert.ToDecimal((horaTermino.Value - horaInicio.Value).TotalHours);
                    tipoCaptura = "Horas";
                }

                var ausencia = new Ausencia
                {
                    EmpleadoId = user.EmpleadoId,
                    JefeDirectoEmpleadoId = jefeDirectoEmpleadoId,

                    Categoria = "Permiso",
                    TipoCaptura = tipoCaptura,
                    TipoAusenciaId = PermisoInput.TipoAusenciaId,
                    FechaInicio = PermisoInput.FechaInicio,
                    FechaFin = PermisoInput.FechaFin,
                    HoraInicio = horaInicio,
                    HoraTermino = horaTermino,
                    Horas = horas,
                    Dias = tipoCaptura == "Dias" ? PermisoInput.Dias : null,
                    FechaAplicacion = PermisoInput.FechaAplicacion,
                    Suplencia = PermisoInput.Suplencia,
                    Comentario = PermisoInput.Comentario,

                    EstadoJefeDirecto = "Pendiente",
                    EstadoTH = "Pendiente",

                    UsuarioCreadorId = user.Id,
                    FechaCreacion = DateTime.Now
                };

                _db.Ausencias.Add(ausencia);
                await _db.SaveChangesAsync();

                await GuardarDocumentosAusenciaAsync(
                    ausencia.Id,
                    PermisoInput.Documentos,
                    user.Id
                );

                await EnviarCorreoAusenciaAJefeDirectoAsync(ausencia.Id);

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "Permiso registrado correctamente y enviado a aprobación del jefe directo."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(ex.InnerException?.Message ?? ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar la información. Verifica los datos capturados e inténtalo nuevamente."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al procesar la solicitud. Inténtalo nuevamente."
                });
            }
        }

        public async Task<JsonResult> OnPostSolicitarPermisoAsync()
        {
            try
            {
                var user = await _userManager.GetUserAsync(User);
                if (user == null || user.EmpleadoId == null)
                    return new JsonResult(new { tieneError = true, mensaje = "No se encontró el empleado del usuario actual." });

                // VALIDAR COMENTARIO ANTES DE GUARDAR
                var validacionComentario =
                    ValidarComentario(SolicitudPermisoInput.Comentario);

                if (validacionComentario != null)
                    return validacionComentario;

                var validacionFechas =
                ValidarRangoFechas(
                    SolicitudPermisoInput.FechaInicio,
                    SolicitudPermisoInput.FechaFin
                );

                if (validacionFechas != null)
                    return validacionFechas;

                var validacionDocumentos =
                    await ValidarDocumentosAsync(
                        SolicitudPermisoInput.Documentos
                    );

                if (validacionDocumentos != null)
                    return validacionDocumentos;

                var jefeDirectoEmpleadoId = await ObtenerJefeDirectoEmpleadoIdAsync(user.EmpleadoId.Value);

                if (!jefeDirectoEmpleadoId.HasValue)
                    return new JsonResult(new { tieneError = true, mensaje = "El empleado no tiene jefe directo asignado." });

                TimeSpan? horaInicio = null;
                TimeSpan? horaTermino = null;
                decimal? horas = null;
                decimal? dias = null;
                string tipoCaptura = "Dias";

                if (!string.IsNullOrWhiteSpace(SolicitudPermisoInput.HoraInicio) &&
                    !string.IsNullOrWhiteSpace(SolicitudPermisoInput.HoraTermino))
                {
                    horaInicio = TimeSpan.Parse(SolicitudPermisoInput.HoraInicio);
                    horaTermino = TimeSpan.Parse(SolicitudPermisoInput.HoraTermino);

                    horas = Convert.ToDecimal(
                        (horaTermino.Value - horaInicio.Value).TotalHours
                    );

                    tipoCaptura = "Horas";
                }
                else if (SolicitudPermisoInput.FechaInicio.HasValue &&
                         SolicitudPermisoInput.FechaFin.HasValue)
                {
                    dias = Convert.ToDecimal(
                        CalcularDiasHabiles(
                            SolicitudPermisoInput.FechaInicio.Value,
                            SolicitudPermisoInput.FechaFin.Value
                        )
                    );

                    tipoCaptura = "Dias";
                }

                var ausencia = new Ausencia
                {
                    EmpleadoId = user.EmpleadoId,
                    JefeDirectoEmpleadoId = jefeDirectoEmpleadoId,

                    Categoria = "SolicitudPermiso",
                    TipoCaptura = tipoCaptura,
                    TipoAusenciaId = SolicitudPermisoInput.TipoAusenciaId,

                    FechaInicio = SolicitudPermisoInput.FechaInicio,
                    FechaFin = SolicitudPermisoInput.FechaFin,

                    HoraInicio = horaInicio,
                    HoraTermino = horaTermino,

                    Horas = horas,
                    Dias = tipoCaptura == "Dias" ? dias : null,

                    FechaAplicacion = SolicitudPermisoInput.FechaAplicacion,
                    Suplencia = false,
                    Comentario = SolicitudPermisoInput.Comentario,

                    EstadoJefeDirecto = "Pendiente",
                    EstadoTH = "Pendiente",

                    UsuarioCreadorId = user.Id,
                    FechaCreacion = DateTime.Now
                };

                _db.Ausencias.Add(ausencia);
                await _db.SaveChangesAsync();

                await GuardarDocumentosAusenciaAsync(
                    ausencia.Id,
                    SolicitudPermisoInput.Documentos,
                    user.Id
                );

                await EnviarCorreoAusenciaAJefeDirectoAsync(ausencia.Id);

                return new JsonResult(new
                {
                    tieneError = false,
                    mensaje = "Permiso solicitado correctamente y enviado a aprobación del jefe directo."
                });
            }
            catch (DbUpdateException ex)
            {
                Console.WriteLine(ex.InnerException?.Message ?? ex.Message);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "No fue posible guardar la solicitud. Verifica la información capturada e inténtalo nuevamente."
                });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);

                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "Ocurrió un problema al procesar la solicitud. Inténtalo nuevamente."
                });
            }
        }

        private JsonResult? ValidarComentario(string? comentario)
        {
            if (string.IsNullOrEmpty(comentario))
                return null;

            if (comentario.Length > 1000)
            {
                return new JsonResult(new
                {
                    tieneError = true,
                    mensaje = "El comentario excede el límite de 1000 caracteres. Por favor, haz más corto tu comentario."
                });
            }

            return null;
        }

        private int CalcularDiasHabiles(
            DateTime fechaInicio,
            DateTime fechaFin)
        {
            int diasHabiles = 0;

            DateTime fechaActual =
                fechaInicio.Date;

            DateTime fin =
                fechaFin.Date;

            while (
                fechaActual <= fin
            )
            {
                if (
                    fechaActual.DayOfWeek != DayOfWeek.Saturday &&
                    fechaActual.DayOfWeek != DayOfWeek.Sunday
                )
                {
                    diasHabiles++;
                }

                fechaActual =
                    fechaActual.AddDays(1);
            }

            return diasHabiles;
        }

        private JsonResult? ValidarRangoFechas(
            DateTime? fechaInicio,
            DateTime? fechaFin)
        {
            const int maximoDiasHabiles = 40;

            if (
                !fechaInicio.HasValue ||
                !fechaFin.HasValue
            )
            {
                return null;
            }

            DateTime inicio =
                fechaInicio.Value.Date;

            DateTime fin =
                fechaFin.Value.Date;

            if (
                fin < inicio
            )
            {
                return new JsonResult(
                    new
                    {
                        tieneError = true,
                        mensaje =
                            "La fecha de término debe ser igual o posterior a la fecha de inicio."
                    }
                );
            }

            int diasHabiles =
                CalcularDiasHabiles(
                    inicio,
                    fin
                );

            if (
                diasHabiles > maximoDiasHabiles
            )
            {
                return new JsonResult(
                    new
                    {
                        tieneError = true,
                        mensaje =
                            $"El periodo seleccionado no puede superar los {maximoDiasHabiles} días hábiles."
                    }
                );
            }

            return null;
        }

        private async Task EnviarCorreoPermisoAJefeDirectoAsync(int ausenciaId, int empleadoId)
        {
            var ausencia = await _db.Ausencias
                .Include(x => x.Empleado)
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.JefeDirectoEmpleado)
                    .ThenInclude(j => j.Usuario)
                .FirstOrDefaultAsync(x => x.Id == ausenciaId);

            if (ausencia == null)
                return;

            var jefe = ausencia.JefeDirectoEmpleado;
            if (jefe?.Usuario == null || string.IsNullOrWhiteSpace(jefe.Usuario.Email))
                return;

            string tipoVisual = ausencia.Categoria == "Inasistencia"
                ? "Inasistencia"
                : ausencia.Categoria == "Incapacidad"
                    ? "Incapacidad - " + (ausencia.TipoIncapacidad != null ? ausencia.TipoIncapacidad.Nombre : "")
                    : (ausencia.TipoAusencia != null ? ausencia.TipoAusencia.Nombre : ausencia.Categoria);

            var request = HttpContext.Request;
            string baseUrl = $"{request.Scheme}://{request.Host}";

            // Ambos botones llevan al módulo, pero con el registro identificado
            string urlAutorizar = $"{baseUrl}/ERP/Ausencias?ausenciaId={ausencia.Id}&accionCorreo=aprobarJefe";
            string urlRechazar = $"{baseUrl}/ERP/Ausencias?ausenciaId={ausencia.Id}&accionCorreo=rechazarJefe";

            string fechaInicio = ausencia.FechaInicio?.ToString("dd/MM/yyyy") ?? "";
            string fechaFin = ausencia.FechaFin?.ToString("dd/MM/yyyy") ?? "";
            string horaInicio = ausencia.HoraInicio?.ToString(@"hh\:mm") ?? "";
            string horaFin = ausencia.HoraTermino?.ToString(@"hh\:mm") ?? "";
            string dias = ausencia.Dias?.ToString("0.##") ?? "";
            string horas = ausencia.Horas?.ToString("0.##") ?? "";
            string comentario = string.IsNullOrWhiteSpace(ausencia.Comentario) ? "Sin comentario" : ausencia.Comentario;

            string detalleDuracion = ausencia.TipoCaptura == "Horas"
                ? $"{horaInicio} - {horaFin} ({horas} horas)"
                : $"{fechaInicio} al {fechaFin} ({dias} días)";

            string subject = $"Permiso pendiente de autorización - {ausencia.Empleado?.NombreCompleto}";

            string body = $@"
        <p>Estimado(a) {jefe.NombreCompleto},</p>

        <p>Tienes una solicitud pendiente de revisión en el módulo de <strong>Ausencias</strong>.</p>

        <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
            <tr>
                <th style='background-color:#f2f2f2;'>Empleado</th>
                <td>{ausencia.Empleado?.NombreCompleto}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Categoría</th>
                <td>{ausencia.Categoria}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Tipo</th>
                <td>{tipoVisual}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Captura</th>
                <td>{ausencia.TipoCaptura}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Detalle</th>
                <td>{detalleDuracion}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Fecha de aplicación</th>
                <td>{ausencia.FechaAplicacion?.ToString("dd/MM/yyyy") ?? ""}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Comentario</th>
                <td>{comentario}</td>
            </tr>
        </table>

        <br>

        <p style='font-weight:bold;'>Acciones disponibles:</p>

        <div style='margin-top:20px; display:flex; gap:20px; flex-wrap:wrap;'>
            <a href='{urlAutorizar}' style='padding:10px 20px; background-color:#28a745; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                ✅ Autorizar en intranet
            </a>

            <a href='{urlRechazar}' style='padding:10px 20px; background-color:#dc3545; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                ❌ Rechazar en intranet
            </a>
        </div>

        <br>
        <p style='color:gray;'>Este es un mensaje automático de la intranet SEI Consulting Group.</p>";

            await _emailSender.SendEmailAsync(jefe.Usuario.Email, subject, body);
        }

        private async Task EnviarCorreoSeguimientoAusenciaAsync(int ausenciaId, string etapa, string accion)
        {
            var ausencia = await _db.Ausencias
                .Include(x => x.Empleado)
                    .ThenInclude(e => e.Usuario)
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.JefeDirectoEmpleado)
                    .ThenInclude(j => j.Usuario)
                .FirstOrDefaultAsync(x => x.Id == ausenciaId);

            if (ausencia == null)
                return;

            string tipoVisual = ausencia.Categoria == "Inasistencia"
                ? "Inasistencia"
                : ausencia.Categoria == "Incapacidad"
                    ? "Incapacidad - " + (ausencia.TipoIncapacidad != null ? ausencia.TipoIncapacidad.Nombre : "")
                    : (ausencia.TipoAusencia != null ? ausencia.TipoAusencia.Nombre : ausencia.Categoria);

            string fechaInicio = ausencia.FechaInicio?.ToString("dd/MM/yyyy") ?? "";
            string fechaFin = ausencia.FechaFin?.ToString("dd/MM/yyyy") ?? "";
            string horaInicio = ausencia.HoraInicio?.ToString(@"hh\:mm") ?? "";
            string horaFin = ausencia.HoraTermino?.ToString(@"hh\:mm") ?? "";
            string dias = ausencia.Dias?.ToString("0.##") ?? "";
            string horas = ausencia.Horas?.ToString("0.##") ?? "";
            string comentario = string.IsNullOrWhiteSpace(ausencia.Comentario) ? "Sin comentario" : ausencia.Comentario;
            string estadoVisual = ObtenerEstadoVisual(ausencia);

            string detalleDuracion = ausencia.TipoCaptura == "Horas"
                ? $"{horaInicio} - {horaFin} ({horas} horas)"
                : $"{fechaInicio} al {fechaFin} ({dias} días)";

            var request = HttpContext.Request;
            string baseUrl = $"{request.Scheme}://{request.Host}";
            string urlModulo = $"{baseUrl}/ERP/Ausencias";

            // =========================
            // 1. CORREO AL USUARIO
            // =========================
            if (!string.IsNullOrWhiteSpace(ausencia.Empleado?.Usuario?.Email))
            {
                string subjectUsuario = etapa == "JefeDirecto"
                    ? $"Tu solicitud fue {(accion == "Aprobado" ? "aprobada" : "rechazada")} por tu jefe directo"
                    : $"Tu solicitud fue {(accion == "Aprobado" ? "aprobada" : "rechazada")} por Talento Humano";

                string bodyUsuario = $@"
            <p>Hola {ausencia.Empleado?.NombreCompleto},</p>

            <p>Tu solicitud en el módulo de <strong>Ausencias</strong> fue <strong>{accion}</strong> en la etapa de <strong>{(etapa == "JefeDirecto" ? "Jefe Directo" : "Talento Humano")}</strong>.</p>

            <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
                <tr>
                    <th style='background-color:#f2f2f2;'>Categoría</th>
                    <td>{ausencia.Categoria}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Tipo</th>
                    <td>{tipoVisual}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Detalle</th>
                    <td>{detalleDuracion}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Fecha de aplicación</th>
                    <td>{ausencia.FechaAplicacion?.ToString("dd/MM/yyyy") ?? ""}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Estado actual</th>
                    <td>{estadoVisual}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Comentario</th>
                    <td>{comentario}</td>
                </tr>
            </table>

            <br>

            <a href='{urlModulo}' style='padding:10px 20px; background-color:#1f4cd3; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                Ver en intranet
            </a>

            <br><br>
            <p style='color:gray;'>Este es un mensaje automático de la intranet SEI Consulting Group..</p>";

                await _emailSender.SendEmailAsync(
                    ausencia.Empleado.Usuario.Email,
                    subjectUsuario,
                    bodyUsuario
                );
            }

            // =========================
            // 2. SI FUE TH, TAMBIÉN AL JEFE
            // =========================
            if (etapa == "TH" && !string.IsNullOrWhiteSpace(ausencia.JefeDirectoEmpleado?.Usuario?.Email))
            {
                string subjectJefe = $"Talento Humano {(accion == "Aprobado" ? "aprobó" : "rechazó")} la solicitud de {ausencia.Empleado?.NombreCompleto}";

                string bodyJefe = $@"
            <p>Hola {ausencia.JefeDirectoEmpleado?.NombreCompleto},</p>

            <p>Talento Humano ha <strong>{(accion == "Aprobado" ? "aprobado" : "rechazado")}</strong> la solicitud del colaborador <strong>{ausencia.Empleado?.NombreCompleto}</strong>.</p>

            <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
                <tr>
                    <th style='background-color:#f2f2f2;'>Categoría</th>
                    <td>{ausencia.Categoria}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Tipo</th>
                    <td>{tipoVisual}</td>
                </tr>
                <tr>
                    <th style='background-color:#f2f2f2;'>Detalle</th>
                    <td>{detalleDuracion}</td>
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
            <p style='color:gray;'>Este es un mensaje automático de la intranet SEI Consulting Group..</p>";

                await _emailSender.SendEmailAsync(
                    ausencia.JefeDirectoEmpleado.Usuario.Email,
                    subjectJefe,
                    bodyJefe
                );
            }
        }

        private async Task EnviarCorreoAusenciaAJefeDirectoAsync(int ausenciaId)
        {
            var ausencia = await _db.Ausencias
                .Include(x => x.Empleado)
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.JefeDirectoEmpleado)
                    .ThenInclude(j => j.Usuario)
                .FirstOrDefaultAsync(x => x.Id == ausenciaId);

            if (ausencia == null)
                return;

            var jefe = ausencia.JefeDirectoEmpleado;
            if (jefe?.Usuario == null || string.IsNullOrWhiteSpace(jefe.Usuario.Email))
                return;

            string tipoVisual = ausencia.Categoria == "Inasistencia"
                ? "Inasistencia"
                : ausencia.Categoria == "Incapacidad"
                    ? "Incapacidad - " + (ausencia.TipoIncapacidad != null ? ausencia.TipoIncapacidad.Nombre : "")
                    : (ausencia.TipoAusencia != null ? ausencia.TipoAusencia.Nombre : ausencia.Categoria);

            var request = HttpContext.Request;
            string baseUrl = $"{request.Scheme}://{request.Host}";
            string urlAutorizar = $"{baseUrl}/ERP/Ausencias?ausenciaId={ausencia.Id}&accionCorreo=aprobarJefe";
            string urlRechazar = $"{baseUrl}/ERP/Ausencias?ausenciaId={ausencia.Id}&accionCorreo=rechazarJefe";

            string fechaInicio = ausencia.FechaInicio?.ToString("dd/MM/yyyy") ?? "";
            string fechaFin = ausencia.FechaFin?.ToString("dd/MM/yyyy") ?? "";
            string horaInicio = ausencia.HoraInicio?.ToString(@"hh\:mm") ?? "";
            string horaFin = ausencia.HoraTermino?.ToString(@"hh\:mm") ?? "";
            string dias = ausencia.Dias?.ToString("0.##") ?? "";
            string horas = ausencia.Horas?.ToString("0.##") ?? "";
            string comentario = string.IsNullOrWhiteSpace(ausencia.Comentario) ? "Sin comentario" : ausencia.Comentario;

            string detalleDuracion = ausencia.TipoCaptura == "Horas"
                ? $"{horaInicio} - {horaFin} ({horas} horas)"
                : $"{fechaInicio} al {fechaFin} ({dias} días)";

            string subject = $"{ausencia.Categoria} pendiente de autorización - {ausencia.Empleado?.NombreCompleto}";

            string body = $@"
        <p>Estimado(a) {jefe.NombreCompleto},</p>

        <p>Tienes una nueva solicitud pendiente de revisión en el módulo de <strong>Ausencias</strong>.</p>

        <table border='1' cellpadding='8' cellspacing='0' style='border-collapse: collapse; font-family: Arial, sans-serif; font-size: 14px;'>
            <tr>
                <th style='background-color:#f2f2f2;'>Empleado</th>
                <td>{ausencia.Empleado?.NombreCompleto}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Categoría</th>
                <td>{ausencia.Categoria}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Tipo</th>
                <td>{tipoVisual}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Captura</th>
                <td>{ausencia.TipoCaptura}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Detalle</th>
                <td>{detalleDuracion}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Fecha de aplicación</th>
                <td>{ausencia.FechaAplicacion?.ToString("dd/MM/yyyy") ?? ""}</td>
            </tr>
            <tr>
                <th style='background-color:#f2f2f2;'>Comentario</th>
                <td>{comentario}</td>
            </tr>
        </table>

        <br>

        <p style='font-weight:bold;'>Acciones disponibles:</p>

        <div style='margin-top:20px; display:flex; gap:20px; flex-wrap:wrap;'>
            <a href='{urlAutorizar}' style='padding:10px 20px; background-color:#28a745; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                ✅ Autorizar en intranet
            </a>

            <a href='{urlRechazar}' style='padding:10px 20px; background-color:#dc3545; color:white; text-decoration:none; border-radius:5px; font-weight:bold;'>
                ❌ Rechazar en intranet
            </a>
        </div>

        <br>
        <p style='color:gray;'>Este es un mensaje automático de la intranet SEI Consulting Group.</p>";

            await _emailSender.SendEmailAsync(jefe.Usuario.Email, subject, body);
        }

        private async Task<int?> ObtenerJefeDirectoEmpleadoIdAsync(int empleadoId)
        {
            return await _db.Empleados
                .Where(x => x.Id == empleadoId)
                .Select(x => x.JefeId)
                .FirstOrDefaultAsync();
        }

        public async Task<IActionResult> OnGetExportarDetalleAusenciasAsync()
        {
            await ConfigurarPermisosAsync();

            if (!PuedeExportarDetalleAusencias)
                return Forbid();

            ExcelPackage.License.SetNonCommercialOrganization("SEI Consulting Group");

            var ausencias = await _db.Ausencias
                .Include(x => x.Empleado)
                .Include(x => x.TipoAusencia)
                .Include(x => x.TipoIncapacidad)
                .Include(x => x.JefeDirectoEmpleado)
                .Include(x => x.UsuarioCreador)
                .OrderBy(x => x.Empleado != null ? x.Empleado.NombreCompleto : "")
                .ThenByDescending(x => x.FechaCreacion)
                .ToListAsync();

            using var package = new ExcelPackage();
            var ws = package.Workbook.Worksheets.Add("Detalle Ausencias");

            ws.Cells["A1"].Value = "Detalle de Ausencias";
            ws.Cells["A1:Q1"].Merge = true;
            ws.Cells["A1"].Style.Font.Bold = true;
            ws.Cells["A1"].Style.Font.Size = 16;
            ws.Cells["A1"].Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;

            ws.Cells["A2"].Value = "Generado:";
            ws.Cells["B2"].Value = DateTime.Now.ToString("dd/MM/yyyy HH:mm");

            int row = 4;

            ws.Cells[row, 1].Value = "Id";
            ws.Cells[row, 2].Value = "Empleado";
            ws.Cells[row, 3].Value = "Categoría";
            ws.Cells[row, 4].Value = "Tipo";
            ws.Cells[row, 5].Value = "Tipo Captura";
            ws.Cells[row, 6].Value = "Fecha Inicio";
            ws.Cells[row, 7].Value = "Fecha Fin";
            ws.Cells[row, 8].Value = "Hora Inicio";
            ws.Cells[row, 9].Value = "Hora Término";
            ws.Cells[row, 10].Value = "Días";
            ws.Cells[row, 11].Value = "Horas";
            ws.Cells[row, 12].Value = "Fecha Aplicación";
            ws.Cells[row, 13].Value = "Suplencia";
            ws.Cells[row, 14].Value = "Número Folio";
            ws.Cells[row, 15].Value = "Estado Visual";
            ws.Cells[row, 16].Value = "Estado Jefe Directo";
            ws.Cells[row, 17].Value = "Estado TH";
            ws.Cells[row, 18].Value = "Jefe Directo";
            ws.Cells[row, 19].Value = "Creado por";
            ws.Cells[row, 20].Value = "Comentario";

            using (var headerRange = ws.Cells[row, 1, row, 20])
            {
                headerRange.Style.Font.Bold = true;
                headerRange.Style.Fill.PatternType = ExcelFillStyle.Solid;
                headerRange.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(31, 76, 211));
                headerRange.Style.Font.Color.SetColor(Color.White);
                headerRange.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;
            }

            row++;

            foreach (var x in ausencias)
            {
                string tipoVisual = x.Categoria == "Inasistencia"
                    ? "Inasistencia"
                    : x.Categoria == "Incapacidad"
                        ? "Incapacidad - " + (x.TipoIncapacidad != null ? x.TipoIncapacidad.Nombre : "")
                        : (x.TipoAusencia != null ? x.TipoAusencia.Nombre : x.Categoria);

                ws.Cells[row, 1].Value = x.Id;
                ws.Cells[row, 2].Value = x.Empleado?.NombreCompleto ?? "";
                ws.Cells[row, 3].Value = x.Categoria ?? "";
                ws.Cells[row, 4].Value = tipoVisual;
                ws.Cells[row, 5].Value = x.TipoCaptura ?? "";
                ws.Cells[row, 6].Value = x.FechaInicio?.ToString("dd/MM/yyyy") ?? "";
                ws.Cells[row, 7].Value = x.FechaFin?.ToString("dd/MM/yyyy") ?? "";
                ws.Cells[row, 8].Value = x.HoraInicio?.ToString(@"hh\:mm") ?? "";
                ws.Cells[row, 9].Value = x.HoraTermino?.ToString(@"hh\:mm") ?? "";
                ws.Cells[row, 10].Value = x.Dias;
                ws.Cells[row, 11].Value = x.Horas;
                ws.Cells[row, 12].Value = x.FechaAplicacion?.ToString("dd/MM/yyyy") ?? "";
                ws.Cells[row, 13].Value = x.Suplencia ? "Sí" : "No";
                ws.Cells[row, 14].Value = x.NumeroFolio ?? "";
                ws.Cells[row, 15].Value = ObtenerEstadoVisual(x);
                ws.Cells[row, 16].Value = x.EstadoJefeDirecto ?? "";
                ws.Cells[row, 17].Value = x.EstadoTH ?? "";
                ws.Cells[row, 18].Value = x.JefeDirectoEmpleado?.NombreCompleto ?? "";
                ws.Cells[row, 19].Value = x.UsuarioCreador?.UserName ?? "";
                ws.Cells[row, 20].Value = x.Comentario ?? "";

                for (int col = 1; col <= 20; col++)
                {
                    ws.Cells[row, col].Style.Border.BorderAround(ExcelBorderStyle.Thin);
                    ws.Cells[row, col].Style.VerticalAlignment = ExcelVerticalAlignment.Center;
                }

                row++;
            }

            ws.Cells[ws.Dimension.Address].AutoFitColumns();

            var bytes = package.GetAsByteArray();
            var fileName = $"DetalleAusencias_{DateTime.Now:yyyyMMdd_HHmmss}.xlsx";

            return File(
                bytes,
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                fileName
            );
        }
    }
}