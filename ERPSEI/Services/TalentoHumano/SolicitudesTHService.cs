
using System;
using System.ComponentModel.DataAnnotations;
using System.Data;
using System.Data.Common;
using System.Linq;
using System.Security.Claims;
using System.Threading;
using System.Threading.Tasks;
using ERPSEI.Data;
using ERPSEI.Data.Entities.Empleados;
using ERPSEI.Data.Entities.TalentoHumano;
using ERPSEI.Models.TalentoHumano;
using Microsoft.AspNetCore.Hosting;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using Microsoft.Extensions.Hosting;

namespace ERPSEI.Services.TalentoHumano
{
    // =========================================================
    // EXCEPCIÓN TEMPORAL PARA LAS PRUEBAS DE ROLLBACK
    // Eliminar junto con PruebasMotor antes de producción.
    // =========================================================

    internal sealed class PruebaRollbackTHException : Exception
    {
        public PruebaRollbackTHException()
            : base("Fallo controlado después de SaveChangesAsync.")
        {
        }
    }

    public sealed class SolicitudesTHService : ISolicitudesTHService
    {
        private readonly ApplicationDbContext _context;
        private readonly IWebHostEnvironment _environment;

        private static readonly TimeZoneInfo ZonaHorariaMexico =
            ObtenerZonaHorariaMexico();

        public SolicitudesTHService(
            ApplicationDbContext context,
            IWebHostEnvironment environment)
        {
            _context = context;
            _environment = environment;
        }

        // =========================================================
        // 1. MÉTODO ANTERIOR - SOLO PRUEBAS EN DEVELOPMENT
        // =========================================================

        public Task<THSolicitud> CrearSolicitudAsync(
            TipoSolicitudTH tipo,
            ClaimsPrincipal usuario,
            CancellationToken cancellationToken = default)
        {
            if (!_environment.IsDevelopment())
            {
                throw new InvalidOperationException(
                    "La creación sin detalle está deshabilitada.");
            }

            return CrearSolicitudInternaAsync(
                tipo,
                usuario,
                detalle: null,
                provocarFalloDespuesDeGuardar: false,
                cancellationToken);
        }

        // =========================================================
        // 2. NUEVO MÉTODO - CREACIÓN CON DETALLE
        // =========================================================

        public Task<THSolicitud> CrearSolicitudConDetalleAsync(
            CapturaSolicitudTHInput captura,
            ClaimsPrincipal usuario,
            CancellationToken cancellationToken = default)
        {
            if (captura == null)
            {
                throw new ArgumentNullException(nameof(captura));
            }

            // Revalidación obligatoria en el servicio.
            // No dependemos únicamente del ModelState
            // de Razor Pages.

            Validator.ValidateObject(
                captura,
                new ValidationContext(captura),
                validateAllProperties: true);

            if (!Enum.IsDefined(
                typeof(TipoSolicitudTH),
                captura.Tipo))
            {
                throw new ValidationException(
                    "El trámite seleccionado no es válido.");
            }

            // Construir únicamente los campos autorizados
            // para el trámite seleccionado.
            // Se descartan campos ajenos que hayan sido
            // enviados manualmente en el POST.

            THDetalleSolicitud detalle =
                ConstruirDetalle(captura);

            return CrearSolicitudInternaAsync(
                captura.Tipo,
                usuario,
                detalle,
                provocarFalloDespuesDeGuardar: false,
                cancellationToken);
        }

        // =========================================================
        // 3. PRUEBA CONTROLADA DE ROLLBACK
        // SOLO DEVELOPMENT
        // =========================================================

        internal Task<THSolicitud> CrearSolicitudParaPruebaRollbackAsync(
            TipoSolicitudTH tipo,
            ClaimsPrincipal usuario,
            CancellationToken cancellationToken = default)
        {
            if (!_environment.IsDevelopment())
            {
                throw new InvalidOperationException(
                    "La prueba de rollback solo está permitida en Development.");
            }

            return CrearSolicitudInternaAsync(
                tipo,
                usuario,
                detalle: null,
                provocarFalloDespuesDeGuardar: true,
                cancellationToken);
        }

        // =========================================================
        // 4. VALIDACIONES REUTILIZABLES
        // =========================================================

        internal static void ValidarCuentaHabilitada(bool isBanned)
        {
            if (isBanned)
            {
                throw new UnauthorizedAccessException(
                    "La cuenta no se encuentra habilitada.");
            }
        }

        internal static void ValidarEmpleadoActivo(Empleado empleado)
        {
            if (empleado == null)
            {
                throw new InvalidOperationException(
                    "El empleado no existe.");
            }

            if (empleado.Deshabilitado != 0)
            {
                throw new InvalidOperationException(
                    "El empleado no se encuentra activo.");
            }
        }

        // =========================================================
        // 5. CONSTRUIR DETALLE SEGÚN EL TIPO DE TRÁMITE
        // =========================================================

        private static THDetalleSolicitud ConstruirDetalle(
            CapturaSolicitudTHInput captura)
        {
            var detalle = new THDetalleSolicitud();

            switch (captura.Tipo)
            {
                // CONSTANCIA LABORAL
                case TipoSolicitudTH.ConstanciaLaboral:

                    detalle.Proposito =
                        captura.Proposito?.Trim();

                    break;

                // DESGLOSE DE NÓMINA
                case TipoSolicitudTH.DesgloseNomina:

                    detalle.Mes = captura.Mes;
                    detalle.Anio = captura.Anio;

                    break;

                // COMPROBANTE CFDI
                case TipoSolicitudTH.ComprobanteNominaCFDI:

                    detalle.Mes = captura.Mes;
                    detalle.Anio = captura.Anio;

                    break;

                // SALDO DE VACACIONES
                case TipoSolicitudTH.VacacionesSaldo:

                    detalle.TipoConsulta =
                        captura.TipoConsulta?.Trim();

                    detalle.Observaciones =
                        captura.Observaciones?.Trim();

                    break;

                // PRÉSTAMO
                case TipoSolicitudTH.Prestamo:

                    detalle.MontoSolicitado =
                        captura.MontoSolicitado;

                    detalle.Motivo =
                        captura.Motivo?.Trim();

                    break;

                // ANTICIPO DE FONDO DE AHORRO
                case TipoSolicitudTH.AnticipoFondoAhorro:

                    detalle.MontoSolicitado =
                        captura.MontoSolicitado;

                    detalle.Motivo =
                        captura.Motivo?.Trim();

                    break;

                // CRÉDITO INFONAVIT
                case TipoSolicitudTH.CreditoInfonavit:

                    detalle.TipoGestion =
                        captura.TipoGestion?.Trim();

                    detalle.Descripcion =
                        captura.Descripcion?.Trim();

                    break;

                default:

                    throw new ValidationException(
                        "El trámite seleccionado no es válido.");
            }

            return detalle;
        }

        // =========================================================
        // 6. MOTOR TRANSACCIONAL PRINCIPAL
        // =========================================================

        private async Task<THSolicitud> CrearSolicitudInternaAsync(
            TipoSolicitudTH tipo,
            ClaimsPrincipal usuario,
            THDetalleSolicitud? detalle,
            bool provocarFalloDespuesDeGuardar,
            CancellationToken cancellationToken)
        {
            // Las operaciones de prueba, sin detalle o con
            // fallo provocado, están prohibidas fuera
            // de Development.

            if ((detalle == null || provocarFalloDespuesDeGuardar)
                && !_environment.IsDevelopment())
            {
                throw new InvalidOperationException(
                    "La operación de prueba no está habilitada.");
            }

            // =====================================================
            // 6.1. AUTENTICACIÓN
            // =====================================================

            if (usuario?.Identity?.IsAuthenticated != true)
            {
                throw new UnauthorizedAccessException(
                    "Es necesario iniciar sesión.");
            }

            string? usuarioId = usuario.FindFirst(
                ClaimTypes.NameIdentifier)?.Value;

            if (string.IsNullOrWhiteSpace(usuarioId))
            {
                throw new UnauthorizedAccessException(
                    "No se pudo identificar al usuario.");
            }

            // =====================================================
            // 6.2. VALIDACIÓN DE TRÁMITE
            // =====================================================

            if (!Enum.IsDefined(typeof(TipoSolicitudTH), tipo))
            {
                throw new ArgumentException(
                    "El tipo de solicitud no es válido.",
                    nameof(tipo));
            }

            var definicion =
                CatalogoSolicitudesTH.ObtenerPorTipo(tipo);

            // =====================================================
            // 6.3. VALIDACIÓN DE CUENTA
            // =====================================================

            var cuenta = await _context.Users
                .AsNoTracking()
                .Where(x => x.Id == usuarioId)
                .Select(x => new
                {
                    x.Id,
                    x.EmpleadoId,
                    x.IsBanned
                })
                .SingleOrDefaultAsync(cancellationToken);

            if (cuenta == null)
            {
                throw new UnauthorizedAccessException(
                    "La cuenta del usuario no existe.");
            }

            ValidarCuentaHabilitada(cuenta.IsBanned);

            // =====================================================
            // 6.4. VALIDACIÓN DE EMPLEADO
            // =====================================================

            Empleado? empleado;

            if (cuenta.EmpleadoId.HasValue)
            {
                empleado = await _context.Empleados
                    .AsNoTracking()
                    .SingleOrDefaultAsync(
                        x => x.Id == cuenta.EmpleadoId.Value,
                        cancellationToken);
            }
            else
            {
                empleado = await _context.Empleados
                    .AsNoTracking()
                    .SingleOrDefaultAsync(
                        x => x.UserId == usuarioId,
                        cancellationToken);
            }

            if (empleado == null)
            {
                throw new InvalidOperationException(
                    "El usuario no tiene un empleado asociado.");
            }

            ValidarEmpleadoActivo(empleado);

            if (!string.IsNullOrWhiteSpace(empleado.UserId)
                && empleado.UserId != usuarioId)
            {
                throw new InvalidOperationException(
                    "La vinculación del empleado no coincide con la cuenta.");
            }

            if (cuenta.EmpleadoId.HasValue
                && cuenta.EmpleadoId.Value != empleado.Id)
            {
                throw new InvalidOperationException(
                    "La vinculación del empleado es inconsistente.");
            }

            // =====================================================
            // 6.5. NOMBRE DEL SOLICITANTE
            // =====================================================

            string nombreCompleto = empleado.NombreCompleto;

            if (string.IsNullOrWhiteSpace(nombreCompleto))
            {
                nombreCompleto = string.Join(
                    " ",
                    new[]
                    {
                        empleado.Nombre,
                        empleado.ApellidoPaterno,
                        empleado.ApellidoMaterno
                    }.Where(x => !string.IsNullOrWhiteSpace(x)));
            }

            if (string.IsNullOrWhiteSpace(nombreCompleto))
            {
                throw new InvalidOperationException(
                    "El empleado no tiene un nombre válido.");
            }

            // =====================================================
            // 6.6. FECHA Y AÑO DEL FOLIO
            // =====================================================

            DateTime ahoraUtc = DateTime.UtcNow;

            DateTime ahoraMexico =
                TimeZoneInfo.ConvertTimeFromUtc(
                    ahoraUtc,
                    ZonaHorariaMexico);

            int anio = ahoraMexico.Year;

            // =====================================================
            // 6.7. INICIAR TRANSACCIÓN SQL SERVER
            // =====================================================

            await using var transaccion =
                await _context.Database.BeginTransactionAsync(
                    IsolationLevel.ReadCommitted,
                    cancellationToken);

            // =====================================================
            // 6.8. BLOQUEAR CONSECUTIVO POR TIPO Y AÑO
            // =====================================================

            await AdquirirBloqueoConsecutivoAsync(
                tipo,
                anio,
                transaccion,
                cancellationToken);

            // =====================================================
            // 6.9. RESERVAR CONSECUTIVO
            // =====================================================

            var registro = await _context.THFolioConsecutivos
                .SingleOrDefaultAsync(
                    x => x.Tipo == tipo && x.Anio == anio,
                    cancellationToken);

            int siguiente;

            if (registro == null)
            {
                siguiente = 1;

                registro = new THFolioConsecutivo
                {
                    Tipo = tipo,
                    Anio = anio,
                    UltimoConsecutivo = siguiente,
                    FechaActualizacionUtc = ahoraUtc
                };

                _context.THFolioConsecutivos.Add(registro);
            }
            else
            {
                if (registro.UltimoConsecutivo == int.MaxValue)
                {
                    throw new InvalidOperationException(
                        "Se alcanzó el límite de consecutivos.");
                }

                siguiente = registro.UltimoConsecutivo + 1;

                registro.UltimoConsecutivo = siguiente;
                registro.FechaActualizacionUtc = ahoraUtc;
            }

            // =====================================================
            // 6.10. GENERAR FOLIO
            // =====================================================

            string folio =
                $"SOL-{definicion.CodigoFolio}-{anio}-{siguiente:D4}";

            if (folio.Length > 40)
            {
                throw new InvalidOperationException(
                    "El folio supera la longitud permitida.");
            }

            // =====================================================
            // 6.11. CREAR SOLICITUD
            // =====================================================

            var solicitud = new THSolicitud
            {
                Folio = folio,
                Tipo = tipo,
                Estatus = EstatusSolicitudTH.Enviada,

                EmpleadoId = empleado.Id,
                SolicitanteUserId = usuarioId,

                // Pendiente: sustituir Id interno por el
                // número real de empleado al identificar
                // la propiedad correcta del catálogo.
                NumeroEmpleado = empleado.Id.ToString(),

                NombreSolicitante = nombreCompleto,

                AreaSolicitante = null,
                OficinaSolicitante = null,

                FechaEnvioUtc = ahoraUtc,
                FechaActualizacionUtc = ahoraUtc,

                RespondidaAutomaticamente = false
            };

            _context.THSolicitudes.Add(solicitud);

            // =====================================================
            // 6.12. AGREGAR DETALLE DEL TRÁMITE
            // =====================================================

            if (detalle != null)
            {
                // Usamos la navegación Solicitud para que
                // EF Core resuelva la clave foránea.
                // El Id se obtiene al guardar la operación.

                detalle.Solicitud = solicitud;
                detalle.FechaRegistroUtc = ahoraUtc;

                _context.THDetallesSolicitudes.Add(detalle);
            }

            // =====================================================
            // 6.13. AGREGAR HISTORIAL INICIAL
            // =====================================================

            var historial = new THHistorialSolicitud
            {
                Solicitud = solicitud,
                UsuarioId = usuarioId,

                RolEjecutor = "Solicitante",
                Accion = "Creación de solicitud",

                EstatusAnterior = null,
                EstatusNuevo = EstatusSolicitudTH.Enviada,

                // No incluimos datos financieros ni
                // información sensible en el comentario.
                Comentario =
                    "Solicitud registrada en el portal de Talento Humano.",

                FechaHoraUtc = ahoraUtc,
                EjecutadoPorSistema = false,
                IpOrigen = null
            };

            _context.THHistorialSolicitudes.Add(historial);

            // =====================================================
            // 6.14. GUARDAR DENTRO DE LA TRANSACCIÓN
            // =====================================================

            // EF Core inserta la solicitud y obtiene su Id.
            // Después utiliza esa clave para insertar
            // tanto el detalle como el historial.
            //
            // Todo se ejecuta antes del CommitAsync.

            await _context.SaveChangesAsync(cancellationToken);

            // =====================================================
            // 6.15. PRUEBA CONTROLADA DE ROLLBACK
            // SOLO DEVELOPMENT
            // =====================================================

            if (provocarFalloDespuesDeGuardar)
            {
                throw new PruebaRollbackTHException();
            }

            // =====================================================
            // 6.16. CONFIRMAR TRANSACCIÓN
            // =====================================================

            await transaccion.CommitAsync(cancellationToken);

            return solicitud;
        }

        // =========================================================
        // 7. BLOQUEO DE CONSECUTIVOS SQL SERVER
        // =========================================================

        private async Task AdquirirBloqueoConsecutivoAsync(
            TipoSolicitudTH tipo,
            int anio,
            IDbContextTransaction transaccion,
            CancellationToken cancellationToken)
        {
            string recurso = $"TH-FOLIO-{(int)tipo}-{anio}";

            DbConnection conexion =
                _context.Database.GetDbConnection();

            await using DbCommand comando =
                conexion.CreateCommand();

            comando.Transaction =
                transaccion.GetDbTransaction();

            comando.CommandText = @"
                DECLARE @Resultado int;

                EXEC @Resultado = sys.sp_getapplock
                    @Resource = @Recurso,
                    @LockMode = 'Exclusive',
                    @LockOwner = 'Transaction',
                    @LockTimeout = 15000;

                SELECT @Resultado;";

            DbParameter parametro =
                comando.CreateParameter();

            parametro.ParameterName = "@Recurso";
            parametro.DbType = DbType.String;
            parametro.Size = 255;
            parametro.Value = recurso;

            comando.Parameters.Add(parametro);

            object? resultado =
                await comando.ExecuteScalarAsync(cancellationToken);

            int codigo = Convert.ToInt32(resultado);

            if (codigo < 0)
            {
                throw new InvalidOperationException(
                    $"No se pudo reservar el folio. Código: {codigo}.");
            }
        }

        // =========================================================
        // 8. ZONA HORARIA MÉXICO
        // =========================================================

        private static TimeZoneInfo ObtenerZonaHorariaMexico()
        {
            try
            {
                return TimeZoneInfo.FindSystemTimeZoneById(
                    "America/Mexico_City");
            }
            catch (TimeZoneNotFoundException)
            {
                return TimeZoneInfo.FindSystemTimeZoneById(
                    "Central Standard Time (Mexico)");
            }
        }
    }
}
