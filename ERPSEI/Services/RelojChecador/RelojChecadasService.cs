using ERPSEI.Data;
using ERPSEI.Data.Entities.RelojChecador;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using System.Data;

namespace ERPSEI.Services.RelojChecador;

public sealed record RelojRegistroSolicitud(
    string UserId,
    string TipoMovimiento,
    double Latitud,
    double Longitud,
    double PrecisionMetros,
    DateTime CapturadaUtc,
    IFormFile Fotografia,
    Guid IdempotencyKey,
    string? IpObservada = null,
    string? MotivoSalidaAnticipada = null,
    string? TipoSalidaAnticipada = null
);

public sealed record RelojRegistroResultado(
    bool Success,
    string Codigo,
    string Mensaje,
    long? JornadaId = null,
    long? ChecadaId = null,
    string? Movimiento = null,
    string? Modalidad = null,
    DateTime? FechaHoraUtc = null,
    int? MinutosEfectivos = null,
    bool RequiereRevision = false
);

public sealed class RelojChecadasService
{
    private readonly ApplicationDbContext _db;
    private readonly RelojEvidenciasService _evidencias;
    private readonly ILogger<RelojChecadasService> _logger;

    private const double PrecisionRemotaMaxima = 1000;

    private static readonly string[] Secuencia =
    [
        "Entrada",
        "SalidaComer",
        "RegresoComer",
        "Salida"
    ];

    public RelojChecadasService(
        ApplicationDbContext db,
        RelojGeocercaService geocercas,
        RelojEvidenciasService evidencias,
        ILogger<RelojChecadasService> logger)
    {
        _db = db;
        _evidencias = evidencias;
        _logger = logger;

        // Se conserva el parámetro del constructor
        // por compatibilidad con la integración existente.
        // Las geocercas no intervienen en el registro HO.
    }

    public async Task<RelojRegistroResultado> RegistrarAsync(
        RelojRegistroSolicitud solicitud,
        CancellationToken ct = default)
    {
        // =====================================================
        // VALIDACIONES GENERALES
        // =====================================================

        if (string.IsNullOrWhiteSpace(solicitud.UserId))
        {
            return Error(
                "SESION_INVALIDA",
                "Sesión no válida.");
        }

        if (!Secuencia.Contains(solicitud.TipoMovimiento))
        {
            return Error(
                "MOVIMIENTO_INVALIDO",
                "El movimiento solicitado no es válido.");
        }

        if (solicitud.IdempotencyKey == Guid.Empty)
        {
            return Error(
                "SOLICITUD_INVALIDA",
                "No se recibió el identificador del movimiento.");
        }

        if (solicitud.Fotografia == null)
        {
            return Error(
                "FOTO_REQUERIDA",
                "Debes capturar una fotografía.");
        }

        var ahoraUtc = DateTime.UtcNow;

        // =====================================================
        // VALIDACIÓN DE COORDENADAS
        // =====================================================

        if (!double.IsFinite(solicitud.Latitud) ||
            !double.IsFinite(solicitud.Longitud) ||
            !double.IsFinite(solicitud.PrecisionMetros) ||
            solicitud.Latitud < -90 ||
            solicitud.Latitud > 90 ||
            solicitud.Longitud < -180 ||
            solicitud.Longitud > 180 ||
            solicitud.PrecisionMetros <= 0)
        {
            return Error(
                "UBICACION_INVALIDA",
                "Las coordenadas recibidas no son válidas.");
        }

        var capturaUtc = solicitud.CapturadaUtc.Kind switch
        {
            DateTimeKind.Utc =>
                solicitud.CapturadaUtc,

            DateTimeKind.Local =>
                solicitud.CapturadaUtc.ToUniversalTime(),

            _ => DateTime.SpecifyKind(
                solicitud.CapturadaUtc,
                DateTimeKind.Utc)
        };

        if (solicitud.CapturadaUtc == default ||
            capturaUtc > ahoraUtc.AddSeconds(5) ||
            ahoraUtc - capturaUtc > TimeSpan.FromSeconds(15))
        {
            return Error(
                "UBICACION_CADUCADA",
                "Obtén nuevamente tu ubicación.");
        }

        // =====================================================
        // TRANSACCIÓN
        // =====================================================

        await using var transaccion =
            await _db.Database.BeginTransactionAsync(
                IsolationLevel.Serializable,
                ct);

        RelojEvidenciaGuardada? archivoGuardado = null;

        try
        {
            // =====================================================
            // IDENTIFICAR AL COLABORADOR
            // =====================================================

            var empleado = await _db.Empleados
                .AsNoTracking()
                .Where(x => x.UserId == solicitud.UserId && x.Deshabilitado == 0 && _db.Users.Any(u => u.Id == solicitud.UserId && !u.IsBanned && u.EmpleadoId == x.Id))
                .Select(x => new
                {
                    x.Id
                })
                .FirstOrDefaultAsync(ct);

            if (empleado == null)
            {
                return Error(
                    "EMPLEADO_NO_VINCULADO",
                    "Tu cuenta no tiene un empleado asociado.");
            }

            // =====================================================
            // IDEMPOTENCIA
            // =====================================================

            var existente = await _db.RC_Checadas
                .AsNoTracking()
                .Where(x =>
                    x.IdempotencyKey ==
                    solicitud.IdempotencyKey)
                .Select(x => new
                {
                    x.Id,
                    x.JornadaId,
                    x.UserId,
                    x.TipoMovimiento,
                    x.FechaHoraUtc
                })
                .FirstOrDefaultAsync(ct);

            if (existente != null)
            {
                if (existente.UserId != solicitud.UserId ||
                    existente.TipoMovimiento != solicitud.TipoMovimiento)
                {
                    return Error(
                        "SOLICITUD_DUPLICADA",
                        "Identificador de solicitud no disponible.");
                }

                return new RelojRegistroResultado(
                    true,
                    "YA_REGISTRADA",
                    "Este movimiento ya estaba registrado.",
                    existente.JornadaId,
                    existente.Id,
                    existente.TipoMovimiento,
                    FechaHoraUtc: existente.FechaHoraUtc);
            }

            // =====================================================
            // FECHA LOCAL MÉXICO
            // =====================================================

            var zona = TimeZoneInfo.FindSystemTimeZoneById(
                "America/Mexico_City");

            var fechaLocal = TimeZoneInfo
                .ConvertTimeFromUtc(ahoraUtc, zona)
                .Date;

            var siguienteDia = fechaLocal.AddDays(1);

            // =====================================================
            // HOME OFFICE AUTORIZADO
            // =====================================================

            var permisoHO = await _db
                .RC_AutorizacionesModalidades
                .AsNoTracking()
                .Where(x =>
                    x.UserId == solicitud.UserId &&
                    x.Estado == "Aprobada" &&
                    x.Modalidad == "Remoto" &&
                    x.FechaInicio < siguienteDia &&
                    x.FechaFin >= fechaLocal &&
                (!x.AusenciaId.HasValue ||
                 _db.Ausencias.Any(a =>
                    a.Id == x.AusenciaId.Value &&
                    a.TipoAusenciaId == 14 &&
                    a.Categoria == "SolicitudPermiso" &&
                    a.EstadoJefeDirecto == "Aprobado" &&
                    a.EstadoTH != "Rechazado" &&
                    a.FechaInicio.HasValue &&
                    a.FechaFin.HasValue &&
                    a.FechaInicio.Value < siguienteDia &&
                    a.FechaFin.Value >= fechaLocal &&
                    _db.Empleados.Any(e =>
                        e.Id == a.EmpleadoId &&
                        e.UserId == solicitud.UserId &&
                        e.Deshabilitado == 0))))
                .OrderByDescending(x => x.FechaInicio)
                .FirstOrDefaultAsync(ct);

            if (permisoHO == null)
            {
                return Error(
                    "HO_NO_AUTORIZADO",
                    "No tienes una autorización vigente de Home Office. " +
                    "Para asistencia presencial utiliza el biométrico de tu oficina.");
            }

            if (solicitud.PrecisionMetros > PrecisionRemotaMaxima)
            {
                return Error(
                    "PRECISION_REMOTA_INSUFICIENTE",
                    "La ubicación de Home Office es demasiado imprecisa. " +
                    "Actualiza tu ubicación e inténtalo nuevamente.");
            }

            // No se requiere una oficina asignada
            // ni se valida ninguna geocerca.

            const string modalidad = "Remoto";

            const string resultadoUbicacion = "HO_AUTORIZADO";

            // =====================================================
            // CONSULTAR JORNADA ABIERTA
            // =====================================================

            var abiertas = await _db.RC_Jornadas
                .Where(x =>
                    x.UserId == solicitud.UserId &&
                    x.Estado == "Abierta")
                .Take(2)
                .ToListAsync(ct);

            if (abiertas.Count > 1)
            {
                return Error(
                    "JORNADAS_ABIERTAS_MULTIPLES",
                    "Existen varias jornadas abiertas. " +
                    "Solicita su regularización a Talento Humano.");
            }

            var jornada = abiertas.SingleOrDefault();

            if (jornada != null &&
                jornada.Modalidad != "Remoto")
            {
                return Error(
                    "MODALIDAD_NO_PERMITIDA",
                    "Existe una jornada presencial abierta. " +
                    "Solicita su regularización a Talento Humano.");
            }

            if (jornada != null)
            {
                var inicioJornadaLocal =
                    TimeZoneInfo.ConvertTimeFromUtc(
                        DateTime.SpecifyKind(
                            jornada.InicioUtc,
                            DateTimeKind.Utc),
                        zona).Date;

                if (inicioJornadaLocal != fechaLocal)
                {
                    return Error(
                        "JORNADA_ANTERIOR_ABIERTA",
                        "Existe una jornada de un día anterior sin cerrar. " +
                        "Solicita su regularización a Talento Humano.");
                }
            }

            // =====================================================
            // VALIDAR SECUENCIA DE MOVIMIENTOS
            // =====================================================

            var anteriores = jornada == null

                ? new List<RC_Checada>()

                : await _db.RC_Checadas
                    .AsNoTracking()
                    .Where(x =>
                        x.JornadaId == jornada.Id &&
                        x.EstadoValidacion == "Validada")
                    .OrderBy(x => x.FechaHoraUtc)
                    .ThenBy(x => x.Id)
                    .ToListAsync(ct);

            var indice = anteriores.Count;

            if (indice >= Secuencia.Length)
            {
                return Error(
                    "JORNADA_INCONSISTENTE",
                    "La jornada ya tiene todos sus movimientos.");
            }

            if (!anteriores
                .Select(x => x.TipoMovimiento)
                .SequenceEqual(Secuencia.Take(indice)))
            {
                return Error(
                    "SECUENCIA_INCONSISTENTE",
                    "Los movimientos registrados requieren revisión de Talento Humano.");
            }

            var siguiente = Secuencia[indice];

            var motivoSalida = solicitud.MotivoSalidaAnticipada?.Trim();
            var tipoAnticipada = solicitud.TipoSalidaAnticipada;
            bool anticipada = tipoAnticipada == "Autorizada" || tipoAnticipada == "Emergencia";
            if ((tipoAnticipada != null && !anticipada) ||
                (anticipada && solicitud.TipoMovimiento != "Salida") ||
                (!anticipada && !string.IsNullOrWhiteSpace(motivoSalida)))
                return Error("TIPO_SALIDA_INVALIDO", "Selecciona el flujo de salida correspondiente.");
            if (tipoAnticipada == "Emergencia" && (string.IsNullOrWhiteSpace(motivoSalida) || motivoSalida.Length > 180))
                return Error("MOTIVO_INVALIDO", "Indica el motivo de emergencia (máximo 180 caracteres).");

            var servicioSalida = new RelojSalidaAnticipadaService(_db);
            RC_SolicitudSalidaAnticipada? salidaActiva = null;
            if (jornada != null && solicitud.TipoMovimiento == "Salida")
                salidaActiva = await servicioSalida.ActivaAsync(jornada.Id, solicitud.UserId, ct);
            if (tipoAnticipada == "Autorizada" &&
                (salidaActiva?.Estado != "Aprobada" || salidaActiva.HoraPrevistaUtc > ahoraUtc))
                return Error("SALIDA_NO_AUTORIZADA", "No existe una autorización vigente para esta hora. Si es una emergencia, utiliza el registro de emergencia.");
            if (anticipada && (jornada == null || indice < 1))
                return Error("JORNADA_INCONSISTENTE", "Debes registrar tu entrada antes de una salida anticipada.");

            if (solicitud.TipoMovimiento != siguiente &&
                !(anticipada && jornada != null && indice >= 1))
            {
                return Error(
                    "SECUENCIA_INVALIDA",
                    $"El siguiente movimiento permitido es {siguiente}.");
            }

            if (anteriores.Count > 0 &&
                ahoraUtc <= anteriores[^1].FechaHoraUtc)
            {
                return Error(
                    "HORA_INVALIDA",
                    "No fue posible establecer un orden válido de movimientos.");
            }

            // =====================================================
            // CREAR JORNADA SI NO EXISTE
            // =====================================================

            if (jornada == null)
            {
                var inicioDiaUtc =
                    TimeZoneInfo.ConvertTimeToUtc(
                        fechaLocal, zona);

                var finDiaUtc =
                    TimeZoneInfo.ConvertTimeToUtc(
                        siguienteDia, zona);

                var yaCerroHoy = await _db.RC_Jornadas
                    .AsNoTracking()
                    .AnyAsync(x =>
                        x.UserId == solicitud.UserId &&
                        x.Estado == "Cerrada" &&
                        x.InicioUtc >= inicioDiaUtc &&
                        x.InicioUtc < finDiaUtc,
                        ct);

                if (yaCerroHoy)
                {
                    return Error(
                        "JORNADA_YA_CERRADA",
                        "Ya registraste una jornada completa hoy.");
                }

                jornada = new RC_Jornada
                {
                    UserId = solicitud.UserId,
                    EmpleadoId = empleado.Id,
                    Estado = "Abierta",
                    Modalidad = modalidad,
                    InicioUtc = ahoraUtc,
                    MinutosObjetivo = (await new RelojActividadHOService(_db).ConfiguracionAsync(ct)).Objetivo,
                    RequiereRevision = false,
                    CreadoUtc = ahoraUtc
                };

                _db.RC_Jornadas.Add(jornada);
            }

            // Validar cierre y pausas antes de guardar evidencia.
            var actividadHO = new RelojActividadHOService(_db);
            RelojActividadHOService.Estado? estadoHO = jornada.Id > 0
                ? await actividadHO.CalcularAsync(jornada, ahoraUtc, anteriores, ct)
                : null;
            if (solicitud.TipoMovimiento == "Salida" && estadoHO == null)
                return Error("JORNADA_INCONSISTENTE", "No se encontró una jornada válida.");
            if (estadoHO?.Pausada == true && !anticipada)
                return Error("PAUSA_ACTIVA", "Reanuda tu pausa personal antes de registrar el movimiento.");
            if (solicitud.TipoMovimiento == "Salida" && estadoHO != null &&
                estadoHO.ValidarObjetivo && estadoHO.SegundosEfectivos < jornada.MinutosObjetivo * 60d &&
                !anticipada)
                return Error("OBJETIVO_PENDIENTE", "No has cumplido el objetivo de jornada. Solicita autorización de salida anticipada o registra la salida real de emergencia.");

            // Señal orientativa: distancia mínima descontando la precisión
            // de ambas posiciones. Nunca rechaza ni altera la checada.
            var anterior = anteriores.LastOrDefault();
            bool desplazamientoImprobable = false;
            if (anterior?.Latitud is decimal lat &&
                anterior.Longitud is decimal lon &&
                anterior.PrecisionMetros is decimal precision &&
                precision > 0m && (double)precision <= PrecisionRemotaMaxima)
            {
                var horas = (ahoraUtc - anterior.FechaHoraUtc).TotalHours;
                var distancia = DistanciaKm((double)lat, (double)lon,
                    solicitud.Latitud, solicitud.Longitud);
                var minima = Math.Max(0, distancia -
                    ((double)precision + solicitud.PrecisionMetros) / 1000d);
                desplazamientoImprobable = horas > 0 &&
                    minima >= 5 && minima / horas > 200;
            }

            var ip = System.Net.IPAddress.TryParse(solicitud.IpObservada, out var ipParsed)
                ? (ipParsed.IsIPv4MappedToIPv6 ? ipParsed.MapToIPv4() : ipParsed).ToString()
                : null;

            string? ipAnterior = null;
            if (anterior != null && ip != null)
            {
                ipAnterior = await _db.RC_Auditoria.AsNoTracking()
                    .Where(x => x.ChecadaId == anterior.Id &&
                        x.AfectadoUserId == solicitud.UserId &&
                        x.Accion == "CHECADA_IP_OBSERVADA")
                    .OrderByDescending(x => x.Id)
                    .Select(x => x.CodigoDetalle)
                    .FirstOrDefaultAsync(ct);
            }

            bool cambioIp = ip != null && ipAnterior != null &&
                !string.Equals(ip, ipAnterior, StringComparison.Ordinal);

            // =====================================================
            // GUARDAR EVIDENCIA FOTOGRÁFICA
            // =====================================================

            archivoGuardado =
                await _evidencias.GuardarAsync(
                    solicitud.Fotografia,
                    ct);

            // =====================================================
            // REGISTRAR CHECADA HOME OFFICE
            // =====================================================

            var checada = new RC_Checada
            {
                Jornada = jornada,

                UserId = solicitud.UserId,

                TipoMovimiento =
                    solicitud.TipoMovimiento,

                Origen = "INTRANET_WEB",

                FechaHoraUtc = ahoraUtc,

                Latitud =
                    Convert.ToDecimal(solicitud.Latitud),

                Longitud =
                    Convert.ToDecimal(solicitud.Longitud),

                PrecisionMetros =
                    Convert.ToDecimal(
                        solicitud.PrecisionMetros),

                OficinaId = null,

                DistanciaOficinaMetros = null,

                ResultadoUbicacion =
                    resultadoUbicacion,

                EstadoValidacion = "Validada",

                IdempotencyKey =
                    solicitud.IdempotencyKey,

                CreadoUtc = ahoraUtc
            };

            _db.RC_Checadas.Add(checada);

            _db.RC_Evidencias.Add(new RC_Evidencia
            {
                Checada = checada,

                RutaPrivada =
                    archivoGuardado.RutaPrivada,

                HashSha256 =
                    archivoGuardado.HashSha256,

                TipoContenido =
                    archivoGuardado.TipoContenido,

                TamanoBytes =
                    archivoGuardado.TamanoBytes,

                CapturadaUtc =
                    archivoGuardado.CapturadaUtc,

                CreadoUtc = ahoraUtc
            });

            // =====================================================
            // CIERRE DE JORNADA
            // =====================================================

            int? minutosEfectivos = null;

            bool requiereRevision = jornada.RequiereRevision;

            if (solicitud.TipoMovimiento == "Salida")
            {
                minutosEfectivos = Math.Max(0, (int)Math.Floor(estadoHO!.SegundosEfectivos / 60d));
                var menorObjetivo = minutosEfectivos.Value < jornada.MinutosObjetivo;
                jornada.Estado = "Cerrada";
                jornada.FinUtc = ahoraUtc;
                jornada.MinutosEfectivos = minutosEfectivos;

                if (estadoHO.Pausada)
                    actividadHO.Agregar(solicitud.UserId, RelojActividadHOService.Fin, "CIERRE", null, jornada.Id, ahoraUtc);
                if (menorObjetivo)
                    AgregarRevision(jornada, "JORNADA_MENOR_OBJETIVO");
                if (estadoHO.Pendiente)
                    AgregarRevision(jornada, "HO_INACTIVIDAD_PENDIENTE");
                if (anticipada)
                {
                    // Una autorización no altera las horas realmente trabajadas.
                    AgregarRevision(jornada, tipoAnticipada == "Emergencia" ? "HO_SALIDA_EMERGENCIA" : "HO_SALIDA_AUTORIZADA");
                    actividadHO.Agregar(solicitud.UserId, RelojActividadHOService.SalidaAnticipada,
                        tipoAnticipada == "Emergencia" ? "REVISION" : "AUTORIZADA", null, jornada.Id, ahoraUtc);
                }
            }

            if (desplazamientoImprobable)
                AgregarRevision(jornada, "DESPLAZAMIENTO_IMPROBABLE");

            requiereRevision = jornada.RequiereRevision;

            jornada.ActualizadoUtc = ahoraUtc;

            // =====================================================
            // GUARDAR JORNADA, CHECADA Y EVIDENCIA
            // =====================================================

            await _db.SaveChangesAsync(ct);

            if (jornada.Id <= 0 ||
                checada.Id <= 0)
            {
                throw new InvalidOperationException(
                    "No fue posible obtener los identificadores de registro.");
            }

            if (solicitud.TipoMovimiento == "Salida")
                await servicioSalida.RegistrarCierreAsync(jornada, salidaActiva, tipoAnticipada,
                    motivoSalida, minutosEfectivos!.Value, ahoraUtc, ct);

            // =====================================================
            // AUDITORÍA
            // =====================================================

            _db.RC_Auditoria.Add(new RC_Auditoria
            {
                ActorUserId = solicitud.UserId,

                AfectadoUserId = solicitud.UserId,

                Accion = "CHECADA_REGISTRAR",

                Resultado = "CORRECTO",

                CodigoDetalle =
                    $"MOVIMIENTO:{solicitud.TipoMovimiento};" +
                    $"MODALIDAD:{modalidad}",

                JornadaId = jornada.Id,

                ChecadaId = checada.Id,

                FechaUtc = ahoraUtc
            });

            // Datos de conexión observados por el servidor, no enviados
            // por el formulario. Un cambio de IP no prueba uso de VPN.
            if (ip != null)
                _db.RC_Auditoria.Add(new RC_Auditoria
                {
                    ActorUserId = solicitud.UserId,
                    AfectadoUserId = solicitud.UserId,
                    Accion = "CHECADA_IP_OBSERVADA",
                    Resultado = cambioIp ? "CAMBIO_IP" : "INFORMATIVO",
                    CodigoDetalle = ip,
                    JornadaId = jornada.Id,
                    ChecadaId = checada.Id,
                    FechaUtc = ahoraUtc
                });

            if (desplazamientoImprobable)
                _db.RC_Auditoria.Add(new RC_Auditoria
                {
                    ActorUserId = solicitud.UserId,
                    AfectadoUserId = solicitud.UserId,
                    Accion = "CHECADA_RIESGO_GEOGRAFICO",
                    Resultado = "REVISION",
                    CodigoDetalle = "DISTANCIA_MIN_5KM_VELOCIDAD_200KMH",
                    JornadaId = jornada.Id,
                    ChecadaId = checada.Id,
                    FechaUtc = ahoraUtc
                });

            await _db.SaveChangesAsync(ct);

            // =====================================================
            // CONFIRMAR OPERACIÓN
            // =====================================================

            await transaccion.CommitAsync(ct);

            return new RelojRegistroResultado(
                true,
                "CHECADA_REGISTRADA",
                "Movimiento registrado correctamente.",
                jornada.Id,
                checada.Id,
                solicitud.TipoMovimiento,
                modalidad,
                ahoraUtc,
                minutosEfectivos,
                requiereRevision);
        }
        catch
        {
            await transaccion.RollbackAsync(
                CancellationToken.None);

            // Eliminar evidencia huérfana cuando
            // la operación no fue confirmada.

            if (archivoGuardado != null)
            {
                try
                {
                    await _evidencias.EliminarAsync(
                        archivoGuardado.RutaPrivada,
                        CancellationToken.None);
                }
                catch (Exception ex)
                {
                    _logger.LogError(
                        ex,
                        "No se pudo limpiar una evidencia huérfana.");
                }
            }

            _logger.LogError(
                "Falló el registro de una checada.");

            return Error(
                "REGISTRO_NO_COMPLETADO",
                "No fue posible registrar el movimiento. " +
                "Inténtalo nuevamente.");
        }
    }

    private static RelojRegistroResultado Error(
        string codigo,
        string mensaje)
    {
        return new RelojRegistroResultado(
            false,
            codigo,
            mensaje);
    }
    private static void AgregarRevision(RC_Jornada jornada, string motivo)
    {
        jornada.RequiereRevision = true;
        var motivos = (jornada.MotivoRevision ?? "").Split(';',
            StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        if (motivos.Contains(motivo, StringComparer.Ordinal)) return;
        var nuevo = string.Join(";", motivos.Append(motivo));
        // La columna admite hasta 500 caracteres.
        if (nuevo.Length <= 500) jornada.MotivoRevision = nuevo;
    }

    private static double DistanciaKm(double lat1, double lon1, double lat2, double lon2)
    {
        const double rad = Math.PI / 180d;
        var dLat = (lat2 - lat1) * rad;
        var dLon = (lon2 - lon1) * rad;
        var a = Math.Pow(Math.Sin(dLat / 2), 2) +
            Math.Cos(lat1 * rad) * Math.Cos(lat2 * rad) *
            Math.Pow(Math.Sin(dLon / 2), 2);
        return 6371d * 2d * Math.Asin(Math.Sqrt(Math.Clamp(a, 0d, 1d)));
    }

}
