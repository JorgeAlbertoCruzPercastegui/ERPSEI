using ERPSEI.Data;
using ERPSEI.Data.Entities.BioTime;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

using ERPSEI.Data.Entities.RelojChecador;
using ERPSEI.Data.Entities.Empleados;
using ERPSEI.Data.Entities.Usuarios;
using System.Globalization;
using System.Text;

namespace ERPSEI.Services.BioTimeIntegration;

public sealed class BioTimeSyncService
{
    private static readonly SemaphoreSlim Gate = new(1, 1);
    private const int MaxDiasPeriodo = 365;
    private readonly ApplicationDbContext _db;
    private readonly BioTimeApiClient _api;
    private readonly BioTimeOptions _options;
    private readonly ILogger<BioTimeSyncService> _logger;

    public BioTimeSyncService(ApplicationDbContext db, BioTimeApiClient api,
        IOptions<BioTimeOptions> options, ILogger<BioTimeSyncService> logger)
    {
        _db = db;
        _api = api;
        _options = options.Value;
        _logger = logger;
    }

    private static string NormalizarNombre(string? valor)
    {
        if (string.IsNullOrWhiteSpace(valor))
            return string.Empty;

        var texto = valor.Trim()
            .Normalize(NormalizationForm.FormD);

        var builder = new StringBuilder();

        foreach (var caracter in texto)
        {
            if (CharUnicodeInfo.GetUnicodeCategory(caracter) !=
                UnicodeCategory.NonSpacingMark)
            {
                builder.Append(caracter);
            }
        }

        return string.Join(
            " ",
            builder.ToString().Split(
                (char[]?)null,
                StringSplitOptions.RemoveEmptyEntries))
            .Normalize(NormalizationForm.FormC)
            .ToUpperInvariant();
    }

    private static string? LimitarTexto(
    string? valor,
    int longitud)
    {
        if (string.IsNullOrWhiteSpace(valor))
            return null;

        valor = valor.Trim();

        return valor.Length <= longitud
            ? valor
            : null;
    }

    private async Task<Dictionary<string, int>>
    ObtenerOficinasNormalizadasAsync(
        CancellationToken ct)
    {
        var oficinas = await _db.Set<Oficina>()
            .AsNoTracking()
            .Select(x => new
            {
                x.Id,
                x.Nombre
            })
            .ToListAsync(ct);

        return oficinas
            .Where(x => !string.IsNullOrWhiteSpace(x.Nombre))
            .GroupBy(x => NormalizarNombre(x.Nombre))
            .Where(g =>
                !string.IsNullOrWhiteSpace(g.Key) &&
                g.Count() == 1)
            .ToDictionary(
                g => g.Key,
                g => g.Single().Id,
                StringComparer.Ordinal
            );
    }

    private async Task SincronizarTerminalesAsync(
    CancellationToken ct)
    {
        List<BioTimeTerminalDto> terminales;

        try
        {
            terminales =
                await _api.ObtenerTerminalesAsync(ct);
        }
        catch (OperationCanceledException)
            when (ct.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception)
        {
            _logger.LogWarning(
                "No fue posible actualizar el catálogo de " +
                "terminales BioTime. Se continuará con las checadas.");

            return;
        }

        var oficinas =
            await ObtenerOficinasNormalizadasAsync(ct);

        var registros =
            await _db.RC_TerminalesBioTime
                .ToListAsync(ct);

        var existentes = registros.ToDictionary(
            x => x.TerminalSn.Trim(),
            StringComparer.OrdinalIgnoreCase);

        var ahora = DateTime.UtcNow;

        foreach (var terminal in terminales)
        {
            var serial = terminal.TerminalSn.Trim();

            var nombreTerminal =
                LimitarTexto(
                    terminal.NombreTerminal,
                    150);

            if (!existentes.TryGetValue(
                serial, out var entidad))
            {
                entidad = new RC_TerminalBioTime
                {
                    TerminalSn = serial,
                    Activo = true,
                    CreadoUtc = ahora
                };

                _db.RC_TerminalesBioTime.Add(entidad);

                existentes[serial] = entidad;
            }
            else if (nombreTerminal != null &&
                NormalizarNombre(entidad.NombreTerminal) !=
                NormalizarNombre(nombreTerminal))
            {
                // El dispositivo pudo cambiar de ubicación.
                // Requerimos identificar nuevamente su oficina.
                entidad.OficinaId = null;

                entidad.ActualizadoPorUserId = null;
            }

            entidad.NombreTerminal =
                nombreTerminal ?? entidad.NombreTerminal;

            entidad.ModeloTerminal =
                LimitarTexto(
                    terminal.ModeloTerminal,
                    150);

            entidad.AreaBioTimeId =
                terminal.AreaBioTimeId;

            entidad.CodigoAreaBioTime =
                LimitarTexto(
                    terminal.CodigoAreaBioTime,
                    100);

            entidad.NombreAreaBioTime =
                LimitarTexto(
                    terminal.NombreAreaBioTime,
                    150);

            entidad.ActualizadoUtc = ahora;

            // Solo coincidencias exactas normalizadas.
            if (!entidad.OficinaId.HasValue &&
                nombreTerminal != null)
            {
                var nombreNormalizado =
                    NormalizarNombre(nombreTerminal);

                if (oficinas.TryGetValue(
                    nombreNormalizado,
                    out var oficinaId))
                {
                    entidad.OficinaId = oficinaId;
                }
            }
        }

        await _db.SaveChangesAsync(ct);

        _logger.LogInformation(
            "Catálogo de BioTime actualizado. " +
            "Terminales procesadas: {Total}",
            terminales.Count);
    }

    // Servicio programado: no bloquea un ciclo si ya hay otra sincronización.
    public async Task SincronizarAsync(CancellationToken ct)
    {
        if (!await Gate.WaitAsync(0, ct)) return;
        try
        {
            var zona = TimeZoneInfo.FindSystemTimeZoneById(_options.TimeZoneId);
            var hoy = TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, zona).Date;
            var dias = Math.Clamp(_options.LookbackDays, 1, 31);
            for (var offset = dias - 1; offset >= 0; offset--)
            {
                ct.ThrowIfCancellationRequested();
                var dia = hoy.AddDays(-offset);
                await SincronizarDiaAsync(dia, dia.AddDays(1).AddTicks(-1), ct);
            }
        }
        finally { Gate.Release(); }
    }

    // Permite que otras sincronizaciones utilicen el servidor entre días.
    // El worker histórico crea un scope diferente por día para limitar el ChangeTracker.
    public async Task<(bool Consultado, int Insertadas)> SincronizarDiaHistoricoAsync(
        DateTime dia, bool actualizarEmpleados, CancellationToken ct)
    {
        dia = dia.Date;
        var zona = TimeZoneInfo.FindSystemTimeZoneById(_options.TimeZoneId);
        var hoy = TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, zona).Date;
        if (dia > hoy) throw new ArgumentException("No se permiten fechas futuras.");

        await Gate.WaitAsync(ct);
        try
        {
            var finDia = dia.AddDays(1).AddTicks(-1);
            var ultimoExito = await _db.BioTimeSincronizaciones.AsNoTracking()
                .Where(x => x.FechaInicioConsulta == dia && x.FechaFinConsulta == finDia && x.Estado == "Correcta")
                .OrderByDescending(x => x.FinUtc)
                .Select(x => x.FinUtc)
                .FirstOrDefaultAsync(ct);
            var vigencia = dia >= hoy.AddDays(-1) ? TimeSpan.FromMinutes(5) : TimeSpan.FromHours(24);
            if (ultimoExito.HasValue && DateTime.UtcNow - ultimoExito.Value < vigencia)
                return (false, 0);
            var insertadas = await SincronizarDiaAsync(dia, finDia, ct, actualizarEmpleados);
            return (true, insertadas);
        }
        finally { Gate.Release(); }
    }

    // Se conserva para quienes ya lo utilicen desde otro código.
    public async Task<(int DiasConsultados, int DiasOmitidos, int ChecadasInsertadas)> SincronizarPeriodoAsync(
        DateTime fechaInicio, DateTime fechaFin, CancellationToken ct)
    {
        var inicio = fechaInicio.Date;
        var fin = fechaFin.Date;
        if (fin < inicio || (fin - inicio).Days + 1 > MaxDiasPeriodo)
            throw new ArgumentException($"Selecciona un periodo de 1 a {MaxDiasPeriodo} días.");
        var consultados = 0;
        var omitidos = 0;
        var insertadas = 0;
        var empleadosActualizados = false;
        for (var dia = inicio; dia <= fin; dia = dia.AddDays(1))
        {
            var resultado = await SincronizarDiaHistoricoAsync(dia, !empleadosActualizados, ct);
            if (resultado.Consultado) { consultados++; empleadosActualizados = true; }
            else omitidos++;
            insertadas += resultado.Insertadas;
        }
        return (consultados, omitidos, insertadas);
    }

    private async Task<int> SincronizarDiaAsync(DateTime inicio, DateTime fin, CancellationToken ct, bool actualizarEmpleados = true)
    {
        var auditoria = new BioTimeSincronizacion
        {
            InicioUtc = DateTime.UtcNow,
            FechaInicioConsulta = inicio,
            FechaFinConsulta = fin,
            Estado = "Iniciada"
        };
        _db.BioTimeSincronizaciones.Add(auditoria);
        await _db.SaveChangesAsync(ct);
        try
        {
            if (actualizarEmpleados)
            {
                await SincronizarTerminalesAsync(ct);

                var empleados = (await _api.ObtenerEmpleadosAsync(ct))
                    .Where(x => !string.IsNullOrWhiteSpace(x.Codigo))
                    .DistinctBy(x => x.Codigo)
                    .ToList();
                auditoria.EmpleadosProcesados = empleados.Count;
                foreach (var lote in empleados.Chunk(500))
                {
                    var codigos = lote.Select(x => x.Codigo).ToArray();
                    var existentes = await _db.BioTimeEmpleados
                        .Where(x => codigos.Contains(x.EmpCode))
                        .ToDictionaryAsync(x => x.EmpCode, ct);
                    foreach (var e in lote)
                    {
                        if (!existentes.TryGetValue(e.Codigo, out var entidad))
                        {
                            entidad = new BioTimeEmpleado { EmpCode = e.Codigo };
                            _db.BioTimeEmpleados.Add(entidad);
                        }
                        entidad.Nombre = e.Nombre;
                        entidad.Apellidos = e.Apellidos;
                        entidad.Departamento = e.Departamento;
                        entidad.Puesto = e.Puesto;
                        entidad.ActualizadoUtc = DateTime.UtcNow;
                    }
                    await _db.SaveChangesAsync(ct);
                }

            }

            // =====================================================
            // SINCRONIZACIÓN Y ENRIQUECIMIENTO DE CHECADAS
            // =====================================================

            var catalogoTerminales =
                await _db.RC_TerminalesBioTime
                    .AsNoTracking()
                    .Where(x => x.Activo)
                    .ToListAsync(ct);

            var terminalesPorSerial =
                catalogoTerminales.ToDictionary(
                    x => x.TerminalSn.Trim(),
                    StringComparer.OrdinalIgnoreCase);

            var checadas =
                (await _api.ObtenerChecadasAsync(
                    inicio,
                    fin,
                    ct))
                .DistinctBy(x => x.Id)
                .ToList();

            foreach (var lote in checadas.Chunk(500))
            {
                var ids = lote
                    .Select(x => x.Id)
                    .ToArray();

                var existentes =
                    await _db.BioTimeChecadas
                        .Where(x => ids.Contains(x.Id))
                        .ToDictionaryAsync(
                            x => x.Id,
                            ct);

                int nuevasInsertadas = 0;

                foreach (var c in lote)
                {
                    ct.ThrowIfCancellationRequested();

                    var serial =
                        LimitarTexto(c.Dispositivo, 100);

                    var aliasTerminal =
                        LimitarTexto(c.TerminalAlias, 150);

                    var aliasArea =
                        LimitarTexto(c.AreaAlias, 150);

                    int? oficinaId = null;

                    // Tanto en el histórico como en las checadas nuevas,
                    // exigir serial y alias original coincidentes.
                    // Un serial por sí solo no acredita la ubicación histórica.
                    if (serial != null &&
                        aliasTerminal != null &&
                        terminalesPorSerial.TryGetValue(serial, out var terminal) &&
                        terminal.OficinaId.HasValue &&
                        NormalizarNombre(aliasTerminal) ==
                            NormalizarNombre(terminal.NombreTerminal))
                    {
                        oficinaId = terminal.OficinaId;
                    }

                    // =============================================
                    // CHECADA EXISTENTE
                    // =============================================

                    if (existentes.TryGetValue(
                        c.Id,
                        out var existente))
                    {
                        // Evitar alterar una checada si BioTime
                        // devuelve datos incompatibles con el original.
                        if (!string.Equals(
                                existente.EmpCode,
                                c.Codigo,
                                StringComparison.OrdinalIgnoreCase) ||
                            existente.FechaHora != c.FechaHora ||
                            (!string.IsNullOrWhiteSpace(
                                existente.TerminalSn) &&
                             !string.Equals(
                                existente.TerminalSn,
                                serial,
                                StringComparison.OrdinalIgnoreCase)))
                        {
                            continue;
                        }

                        if (string.IsNullOrWhiteSpace(
                            existente.TerminalAlias))
                        {
                            existente.TerminalAlias =
                                aliasTerminal;
                        }

                        if (string.IsNullOrWhiteSpace(
                            existente.AreaAlias))
                        {
                            existente.AreaAlias =
                                aliasArea;
                        }

                        if (!existente.OficinaId.HasValue &&
                            oficinaId.HasValue &&
                            !string.IsNullOrWhiteSpace(existente.TerminalSn) &&
                            NormalizarNombre(
                                existente.TerminalAlias) ==
                            NormalizarNombre(aliasTerminal))
                        {
                            existente.OficinaId =
                                oficinaId;
                        }

                        continue;
                    }

                    // =============================================
                    // NUEVA CHECADA
                    // =============================================

                    _db.BioTimeChecadas.Add(
                        new BioTimeChecada
                        {
                            Id = c.Id,

                            EmpCode = c.Codigo,

                            FechaHora = c.FechaHora,

                            PunchState = c.Estado,

                            VerifyType = c.Verificacion,

                            TerminalSn = serial,

                            TerminalAlias = aliasTerminal,

                            AreaAlias = aliasArea,

                            OficinaId = oficinaId,

                            SincronizadoUtc =
                                DateTime.UtcNow
                        });

                    nuevasInsertadas++;
                }

                await _db.SaveChangesAsync(ct);

                auditoria.ChecadasInsertadas +=
                    nuevasInsertadas;

                // Mantener el ChangeTracker acotado.
                foreach (var entrada in
                    _db.ChangeTracker
                        .Entries<BioTimeChecada>()
                        .Where(e =>
                            e.State == EntityState.Unchanged)
                        .ToList())
                {
                    entrada.State =
                        EntityState.Detached;
                }
            }
            auditoria.Estado = "Correcta";
            return auditoria.ChecadasInsertadas;
        }
        catch (OperationCanceledException) when (ct.IsCancellationRequested)
        {
            auditoria.Estado = "Cancelada";
            DescartarCambiosPendientesYReanexarAuditoria(auditoria);
            throw;
        }
        catch (Exception ex)
        {
            auditoria.Estado = "Error";
            auditoria.Error = ex is HttpRequestException httpEx
            ? $"HTTP {(int?)httpEx.StatusCode}: {httpEx.Message}"
            : $"{ex.GetType().Name}: {ex.Message}";

            if (auditoria.Error.Length > 1000)
                auditoria.Error = auditoria.Error[..1000];

            _logger.LogError(
                ex,
                "Fallo en la sincronización BioTime del periodo {Inicio} al {Fin}",
                inicio,
                fin);
            DescartarCambiosPendientesYReanexarAuditoria(auditoria);
            throw;
        }
        finally
        {
            auditoria.FinUtc = DateTime.UtcNow;
            await _db.SaveChangesAsync(CancellationToken.None);
        }
    }

    private void DescartarCambiosPendientesYReanexarAuditoria(BioTimeSincronizacion auditoria)
    {
        _db.ChangeTracker.Clear();
        _db.BioTimeSincronizaciones.Attach(auditoria);
        _db.Entry(auditoria).State = EntityState.Modified;
    }
}
