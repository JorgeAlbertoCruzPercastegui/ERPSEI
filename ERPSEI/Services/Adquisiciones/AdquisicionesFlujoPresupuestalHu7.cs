using ERPSEI.Data;
using ERPSEI.Data.Entities.Adquisiciones;
using Microsoft.EntityFrameworkCore;
using System.Security.Cryptography;
using System.Text;
using System.Globalization;

namespace ERPSEI.Services.Adquisiciones
{
    // La configuración por área no se consulta para validar flujos ya iniciados.
    public static class AdquisicionesFlujoPresupuestalHu7
    {
        public const string TipoEvento = "FLUJO_PRESUPUESTAL_HU7";

        private static string Prefijo(int aprobacionId) => $"AprobacionId={aprobacionId};";

        public static string CrearManifiesto(int aprobacionId, IReadOnlyList<AdqAprobacionPresupuestalDetalle> etapas)
        {
            var ordenadas = etapas.OrderBy(x => x.Orden).ToList();
            var ordenes = string.Join(",", ordenadas.Select(x => x.Orden.ToString(CultureInfo.InvariantCulture)));
            var responsables = string.Join("|", ordenadas.Select(x => $"{x.Orden}:{x.UsuarioAprobadorId}"));
            var hash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(responsables)));
            return $"{Prefijo(aprobacionId)}Niveles={ordenes};HashResponsables={hash}";
        }

        public static async Task<bool> ValidarEtapasAsync(ApplicationDbContext context, int solicitudId,
            int aprobacionId, IReadOnlyList<AdqAprobacionPresupuestalDetalle> etapas, CancellationToken ct = default)
        {
            if (etapas.Count < 1 || etapas.Count > 4 ||
                etapas.Any(x => x.Orden < 1 || x.Orden > 4 || x.Eliminado || x.AprobacionPresupuestalId != aprobacionId || string.IsNullOrWhiteSpace(x.UsuarioAprobadorId)) ||
                etapas.Select(x => x.Orden).Distinct().Count() != etapas.Count ||
                etapas.Select(x => x.UsuarioAprobadorId).Distinct(StringComparer.OrdinalIgnoreCase).Count() != etapas.Count)
                return false;

            var prefijo = Prefijo(aprobacionId);
            var manifiestos = await context.AdqHistorial.AsNoTracking()
                .Where(x => x.SolicitudId == solicitudId && x.TipoEvento == TipoEvento && x.Descripcion.StartsWith(prefijo))
                .Select(x => x.Descripcion).Take(2).ToListAsync(ct);

            // Compatibilidad con expedientes anteriores a HU7: siempre se exigían cuatro etapas.
            if (manifiestos.Count == 0)
                return etapas.Select(x => x.Orden).OrderBy(x => x).SequenceEqual(new[] { 1, 2, 3, 4 });

            return manifiestos.Count == 1 && string.Equals(manifiestos[0], CrearManifiesto(aprobacionId, etapas), StringComparison.Ordinal);
        }

        public static bool EtapasAprobadas(IReadOnlyList<AdqAprobacionPresupuestalDetalle> etapas) =>
            etapas.Count > 0 && etapas.All(x => x.Estatus == "Aprobada" && !x.EsActual && x.FechaDecision.HasValue && !string.IsNullOrWhiteSpace(x.UsuarioAprobadorId));

        public static bool FirmasValidas(IReadOnlyList<AdqAprobacionPresupuestalDetalle> etapas,
            IReadOnlyList<AdqFirmaAprobacionPresupuestal> firmas)
        {
            if (firmas.Count != etapas.Count || etapas.Count == 0) return false;
            foreach (var etapa in etapas)
            {
                var evidencias = firmas.Where(f => f.AprobacionPresupuestalDetalleId == etapa.Id).ToList();
                if (evidencias.Count != 1) return false;
                var firma = evidencias[0];
                if (firma.Eliminado || firma.Decision != "APROBAR" || firma.OrdenEtapa != etapa.Orden ||
                    firma.UsuarioFirmanteId != etapa.UsuarioAprobadorId || string.IsNullOrWhiteSpace(firma.HashContextoFirmado)) return false;
            }
            return true;
        }
    }
}
