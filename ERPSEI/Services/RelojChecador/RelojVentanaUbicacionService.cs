using Microsoft.AspNetCore.DataProtection;
using System.Globalization;
using System.Security.Cryptography;

namespace ERPSEI.Services.RelojChecador;

// La ventana acredita la vigencia de la solicitud, no la autenticidad del GPS.
public sealed class RelojVentanaUbicacionService(IDataProtectionProvider provider)
{
    public const int VigenciaSegundos = 60;
    private IDataProtector Protector(string userId, string proposito, Guid clave) =>
        provider.CreateProtector("INTRANET.Reloj.Ubicacion.v1")
            .CreateProtector(userId).CreateProtector(proposito)
            .CreateProtector(clave.ToString("N"));

    public string Emitir(string userId, string proposito, Guid clave) =>
        Protector(userId, proposito, clave).Protect(
            DateTime.UtcNow.Ticks.ToString(CultureInfo.InvariantCulture));

    public bool Validar(string userId, string proposito, Guid clave,
        string? token, out DateTime emitidaUtc)
    {
        emitidaUtc = default;
        if (string.IsNullOrWhiteSpace(token) || token.Length > 2048) return false;
        try
        {
            var texto = Protector(userId, proposito, clave).Unprotect(token);
            if (!long.TryParse(texto, NumberStyles.None, CultureInfo.InvariantCulture, out var ticks)
                || ticks < DateTime.MinValue.Ticks || ticks > DateTime.MaxValue.Ticks) return false;
            emitidaUtc = new DateTime(ticks, DateTimeKind.Utc);
            var ahora = DateTime.UtcNow;
            return emitidaUtc <= ahora && ahora - emitidaUtc <= TimeSpan.FromSeconds(VigenciaSegundos);
        }
        catch (Exception ex) when (ex is CryptographicException or FormatException or ArgumentException) { return false; }
    }
}
