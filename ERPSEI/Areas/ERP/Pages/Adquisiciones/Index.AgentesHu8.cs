using ERPSEI.Services.Adquisiciones;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Areas.ERP.Pages.Adquisiciones
{
    public partial class IndexModel
    {
        // =====================================================
        // HU8 - CATÁLOGO DE AGENTES POR SOLICITUD
        // =====================================================

        public async Task<IActionResult>
            OnGetAgentesAsignacionHu8Async(
                int solicitudId)
        {
            var ct = HttpContext.RequestAborted;

            if (solicitudId <= 0)
            {
                return BadRequest();
            }

            var usuario =
                await ObtenerUsuarioActualAsync();

            if (usuario == null)
            {
                return Challenge();
            }

            if (!await TieneAlcanceAdministrativoSolicitudHu6Async(
                    solicitudId))
            {
                return Forbid();
            }

            if (!await TienePermisoAbacAsync(
                    usuario,
                    "Editar"))
            {
                return Forbid();
            }

            var solicitud =
                await _context.AdqSolicitudes
                    .AsNoTracking()
                    .Where(
                        x =>
                            x.Id == solicitudId &&
                            !x.Eliminado
                    )
                    .Select(
                        x => new
                        {
                            x.Id,
                            x.VersionFlujo,
                            x.EstatusId,
                            x.UsuarioSolicitanteId
                        }
                    )
                    .SingleOrDefaultAsync(ct);

            if (solicitud == null)
            {
                return NotFound();
            }

            if (solicitud.EstatusId !=
                AdquisicionesFlujoHu8.Aprobada)
            {
                return BadRequest();
            }

            // =============================================
            // CONSERVAR CATÁLOGO ANTERIOR PARA HU6
            // =============================================

            if (solicitud.VersionFlujo ==
                AdquisicionesFlujoHu8.VersionAnterior)
            {
                return new JsonResult(
                    new
                    {
                        ok = true,

                        versionFlujo = 0,

                        usarCatalogoAnterior = true
                    }
                );
            }

            // =============================================
            // VALIDAR FLUJO HU8
            // =============================================

            if (solicitud.VersionFlujo !=
                AdquisicionesFlujoHu8.VersionActual)
            {
                return Forbid();
            }

            if (!await AdquisicionesFlujoHu8
                    .EsAdministradorCentralAsync(
                        _context,
                        usuario.Id,
                        ct))
            {
                return Forbid();
            }

            // =============================================
            // OBTENER ADMINISTRADORES CENTRALES ELEGIBLES
            // =============================================

            var idsAdministradores =
                await AdquisicionesFlujoHu8
                    .ObtenerAdministradoresCentralesAsync(
                        _context,
                        ct
                    );

            idsAdministradores =
                idsAdministradores
                    .Where(
                        x =>
                            x !=
                            solicitud.UsuarioSolicitanteId
                    )
                    .Distinct()
                    .ToList();

            // =============================================
            // CONSTRUIR CATÁLOGO DE AGENTES HU8
            // =============================================

            var agentes =
                await _context.Users
                    .AsNoTracking()
                    .Where(
                        x =>
                            idsAdministradores.Contains(
                                x.Id
                            ) &&
                            !x.IsBanned
                    )
                    .Select(
                        x => new
                        {
                            id = x.Id,

                            nombre =
                                _context.Empleados
                                    .Where(
                                        e =>
                                            e.UserId ==
                                                x.Id &&
                                            e.Deshabilitado ==
                                                0
                                    )
                                    .Select(
                                        e =>
                                            e.NombreCompleto
                                    )
                                    .FirstOrDefault()
                                ??
                                x.UserName
                                ??
                                x.Email
                                ??
                                "Usuario",

                            correo = x.Email
                        }
                    )
                    .OrderBy(
                        x => x.nombre
                    )
                    .ToListAsync(ct);

            return new JsonResult(
                new
                {
                    ok = true,

                    versionFlujo = 8,

                    usarCatalogoAnterior = false,

                    agentes
                }
            );
        }
    }
}