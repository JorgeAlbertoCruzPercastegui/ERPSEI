using System.Globalization;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Options;

namespace ERPSEI.Services.BioTimeIntegration;

public sealed record BioTimeEmpleadoDto(string Codigo, string? Nombre, string? Apellidos, string? Departamento, string? Puesto);
public sealed record BioTimeChecadaDto(
    long Id,
    string Codigo,
    DateTime FechaHora,
    string? Estado,
    int? Verificacion,
    string? Dispositivo,
    string? TerminalAlias = null,
    string? AreaAlias = null
);

public sealed record BioTimeTerminalDto(
    string TerminalSn,
    string? NombreTerminal,
    string? ModeloTerminal,
    int? AreaBioTimeId,
    string? CodigoAreaBioTime,
    string? NombreAreaBioTime
);

public sealed class BioTimeApiClient
{
    private readonly HttpClient _http;
    private readonly BioTimeOptions _options;
    public BioTimeApiClient(HttpClient http, IOptions<BioTimeOptions> options)
    {
        _http = http;
        _options = options.Value;
        if (!Uri.TryCreate(_options.BaseUrl, UriKind.Absolute, out var url) || url.Scheme != Uri.UriSchemeHttps)
            throw new InvalidOperationException("BioTime: BaseUrl debe ser HTTPS.");
        _http.BaseAddress = new Uri(url.ToString().TrimEnd('/') + "/");
        _http.Timeout = TimeSpan.FromSeconds(60);
    }

    public async Task<List<BioTimeTerminalDto>>
    ObtenerTerminalesAsync(CancellationToken ct)
    {
        var token = await ObtenerTokenAsync(ct);

        var datos = new List<BioTimeTerminalDto>();

        for (int page = 1; page <= 1000; page++)
        {
            using var doc = await GetAsync(
                $"iclock/api/terminals/?page_size=100&page={page}",
                token,
                ct);

            if (!doc.RootElement.TryGetProperty(
                    "data", out var data) ||
                data.ValueKind != JsonValueKind.Array)
            {
                throw new InvalidOperationException(
                    "BioTime: respuesta de terminales inválida.");
            }

            foreach (var item in data.EnumerateArray())
            {
                if (item.ValueKind != JsonValueKind.Object)
                    continue;

                var serial = String(item, "sn")?.Trim();

                if (string.IsNullOrWhiteSpace(serial) ||
                    serial.Length > 100)
                {
                    continue;
                }

                string? alias = String(item, "alias");

                string? modelo =
                    String(item, "terminal_name");

                string? nombreArea =
                    String(item, "area_name");

                string? codigoArea = null;

                int? areaId = null;

                if (item.TryGetProperty("area", out var area) &&
                    area.ValueKind == JsonValueKind.Object)
                {
                    if (int.TryParse(
                        String(area, "id"), out var id))
                    {
                        areaId = id;
                    }

                    codigoArea = String(area, "area_code");

                    nombreArea ??=
                        String(area, "area_name");
                }

                datos.Add(new BioTimeTerminalDto(
                    serial,
                    alias,
                    modelo,
                    areaId,
                    codigoArea,
                    nombreArea
                ));
            }

            if (!doc.RootElement.TryGetProperty(
                    "next", out var next) ||
                next.ValueKind == JsonValueKind.Null ||
                string.IsNullOrWhiteSpace(next.ToString()))
            {
                return datos
                    .DistinctBy(
                        x => x.TerminalSn,
                        StringComparer.OrdinalIgnoreCase)
                    .ToList();
            }
        }

        throw new InvalidOperationException(
            "BioTime: límite de paginación de terminales alcanzado.");
    }


    private async Task<string> ObtenerTokenAsync(
        CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(_options.Email) ||
            string.IsNullOrWhiteSpace(_options.Password) ||
            string.IsNullOrWhiteSpace(_options.Company))
        {
            throw new InvalidOperationException(
                "BioTime: credenciales incompletas.");
        }

        using var response = await _http.PostAsJsonAsync(
            "api-token-auth/",
            new
            {
                email = _options.Email,
                password = _options.Password,
                company = _options.Company
            },
            ct);

        if (!response.IsSuccessStatusCode)
        {
            // No se registran credenciales, tokens ni
            // contenido sensible de la respuesta.
            throw new HttpRequestException(
                $"BioTime AUTH /api-token-auth/: " +
                $"HTTP {(int)response.StatusCode} " +
                $"({response.ReasonPhrase}). " +
                "Revisar credenciales, compañía y formato de autenticación.",
                null,
                response.StatusCode);
        }

        using var json = await JsonDocument.ParseAsync(
            await response.Content.ReadAsStreamAsync(ct),
            cancellationToken: ct);

        if (!json.RootElement.TryGetProperty(
                "token", out var token) ||
            string.IsNullOrWhiteSpace(token.GetString()))
        {
            throw new InvalidOperationException(
                "BioTime AUTH: la respuesta no contiene un token válido.");
        }

        return token.GetString()!;
    }


    private async Task<JsonDocument> GetAsync(
        string path,
        string token,
        CancellationToken ct)
    {
        using var request = new HttpRequestMessage(
            HttpMethod.Get,
            path);

        request.Headers.Authorization =
            new AuthenticationHeaderValue("Token", token);

        request.Headers.Accept.Add(
            new MediaTypeWithQualityHeaderValue(
                "application/json"));

        using var response = await _http.SendAsync(
            request,
            HttpCompletionOption.ResponseHeadersRead,
            ct);

        if (!response.IsSuccessStatusCode)
        {
            // Solo se registra el nombre del endpoint,
            // sin parámetros ni datos de autenticación.
            string endpoint =
                path.StartsWith(
                    "personnel/api/employees/",
                    StringComparison.OrdinalIgnoreCase)
                    ? "EMPLOYEES"
                    : path.StartsWith(
                        "iclock/api/transactions/",
                        StringComparison.OrdinalIgnoreCase)
                        ? "TRANSACTIONS"
                        : "OTHER";

            throw new HttpRequestException(
                $"BioTime GET {endpoint}: " +
                $"HTTP {(int)response.StatusCode} " +
                $"({response.ReasonPhrase}).",
                null,
                response.StatusCode);
        }

        var doc = await JsonDocument.ParseAsync(
            await response.Content.ReadAsStreamAsync(ct),
            cancellationToken: ct);

        if (doc.RootElement.TryGetProperty(
                "code", out var code) &&
            code.ValueKind == JsonValueKind.Number &&
            code.GetInt32() != 0)
        {
            doc.Dispose();

            throw new InvalidOperationException(
                "BioTime devolvió un código de error en el cuerpo JSON.");
        }

        return doc;
    }

    private static string? String(JsonElement obj, string key)
    {
        if (!obj.TryGetProperty(key, out var value) || value.ValueKind == JsonValueKind.Null) return null;
        return value.ToString();
    }

    public async Task<List<BioTimeEmpleadoDto>> ObtenerEmpleadosAsync(CancellationToken ct)
    {
        var token = await ObtenerTokenAsync(ct);
        var datos = new List<BioTimeEmpleadoDto>();
        for (int page = 1; page <= 1000; page++)
        {
            using var doc = await GetAsync($"personnel/api/employees/?page_size=100&page={page}", token, ct);
            foreach (var e in doc.RootElement.GetProperty("data").EnumerateArray())
            {
                var codigo = String(e, "emp_code");
                if (string.IsNullOrWhiteSpace(codigo)) continue;
                string? dept = null; string? puesto = null;
                if (e.TryGetProperty("department", out var d) && d.ValueKind == JsonValueKind.Object) dept = String(d, "dept_name");
                if (e.TryGetProperty("position", out var p) && p.ValueKind == JsonValueKind.Object) puesto = String(p, "position_name");
                datos.Add(new BioTimeEmpleadoDto(codigo, String(e, "first_name"), String(e, "last_name"), dept, puesto));
            }
            if (!doc.RootElement.TryGetProperty("next", out var next) || next.ValueKind == JsonValueKind.Null || string.IsNullOrEmpty(next.ToString())) return datos;
        }
        throw new InvalidOperationException("BioTime: límite de paginación de empleados alcanzado.");
    }

    public async Task<List<BioTimeChecadaDto>> ObtenerChecadasAsync(DateTime inicio, DateTime fin, CancellationToken ct)
    {
        var token = await ObtenerTokenAsync(ct);
        var datos = new List<BioTimeChecadaDto>();
        var desde = Uri.EscapeDataString(inicio.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture));
        var hasta = Uri.EscapeDataString(fin.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture));
        for (int page = 1; page <= 10000; page++)
        {
            using var doc = await GetAsync($"iclock/api/transactions/?start_time={desde}&end_time={hasta}&page_size=100&page={page}", token, ct);
            foreach (var e in doc.RootElement.GetProperty("data").EnumerateArray())
            {
                var codigo = String(e, "emp_code");
                if (!long.TryParse(String(e, "id"), out var id) || string.IsNullOrWhiteSpace(codigo)) continue;
                if (!DateTime.TryParseExact(String(e, "punch_time"), "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture, DateTimeStyles.None, out var fecha)) continue;
                // Validación local porque algunos servidores ignoran ciertos filtros.
                if (fecha < inicio || fecha > fin) continue;
                int? verif = int.TryParse(String(e, "verify_type"), out var num) ? num : null;
                datos.Add(new BioTimeChecadaDto(
                    id,
                    codigo,
                    fecha,
                    String(e, "punch_state"),
                    verif,
                    String(e, "terminal_sn"),
                    String(e, "terminal_alias"),
                    String(e, "area_alias")
                ));
            }
            if (!doc.RootElement.TryGetProperty("next", out var next) || next.ValueKind == JsonValueKind.Null || string.IsNullOrEmpty(next.ToString())) return datos;
        }
        throw new InvalidOperationException("BioTime: límite de paginación de checadas alcanzado.");
    }

    public async Task<object> DiagnosticarTerminalesAsync(
    CancellationToken ct)
    {
        var token = await ObtenerTokenAsync(ct);

        var resultados = new List<object>();

        string[] endpoints =
        {
        "iclock/api/terminals/?page_size=100",
        "iclock/api/transactions/?page_size=10&start_time=2026-12-08%2000:00:00&end_time=2026-12-08%2023:59:59"
    };

        string[] camposPermitidos =
        {
        "sn",
        "alias",
        "terminal_sn",
        "terminal_alias",
        "terminal_name",
        "area_code",
        "area_alias",
        "area_name"
    };

        foreach (var endpoint in endpoints)
        {
            try
            {
                using var doc = await GetAsync(
                    endpoint,
                    token,
                    ct);

                var root = doc.RootElement;

                var registros = new List<object>();
                var campos = new HashSet<string>();

                if (root.TryGetProperty("data", out var data) &&
                    data.ValueKind == JsonValueKind.Array)
                {
                    foreach (var item in data.EnumerateArray())
                    {
                        if (item.ValueKind != JsonValueKind.Object)
                            continue;

                        var registro =
                            new Dictionary<string, object?>();

                        foreach (var propiedad in item.EnumerateObject())
                        {
                            campos.Add(propiedad.Name);

                            if (camposPermitidos.Contains(
                                propiedad.Name,
                                StringComparer.OrdinalIgnoreCase))
                            {
                                registro[propiedad.Name] =
                                    propiedad.Value.ToString();
                            }

                            if (propiedad.Name == "area" &&
                                propiedad.Value.ValueKind ==
                                JsonValueKind.Object)
                            {
                                var area =
                                    new Dictionary<string, string?>();

                                foreach (var campo in
                                    propiedad.Value.EnumerateObject())
                                {
                                    if (campo.Name is
                                        "id" or
                                        "area_code" or
                                        "area_name" or
                                        "area_alias")
                                    {
                                        area[campo.Name] =
                                            campo.Value.ToString();
                                    }
                                }

                                registro["area"] = area;
                            }
                            else if (propiedad.Name == "area" &&
                                propiedad.Value.ValueKind is
                                    JsonValueKind.String or
                                    JsonValueKind.Number)
                            {
                                registro["area"] =
                                    propiedad.Value.ToString();
                            }
                        }

                        registros.Add(registro);
                    }
                }

                resultados.Add(new
                {
                    endpoint,
                    correcto = true,
                    camposDisponibles =
                        campos.OrderBy(x => x).ToArray(),
                    totalMuestra = registros.Count,
                    registros
                });
            }
            catch (OperationCanceledException)
                when (ct.IsCancellationRequested)
            {
                throw;
            }
            catch (HttpRequestException ex)
            {
                resultados.Add(new
                {
                    endpoint,
                    correcto = false,
                    codigoHttp = ex.StatusCode.HasValue
                        ? (int?)ex.StatusCode.Value
                        : null,
                    error = "No fue posible consultar el endpoint."
                });
            }
            catch (Exception)
            {
                resultados.Add(new
                {
                    endpoint,
                    correcto = false,
                    error = "No fue posible procesar la respuesta."
                });
            }
        }

        return new
        {
            origen = "BioTime Cloud 2.0",
            fechaConsultaUtc = DateTime.UtcNow,
            resultados
        };
    }
}
