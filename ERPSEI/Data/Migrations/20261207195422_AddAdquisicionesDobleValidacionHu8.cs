using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814

namespace ERPSEI.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddAdquisicionesDobleValidacionHu8 : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // HU8 - VERSIONAMIENTO DEL FLUJO DE ADQUISICIONES
            // =====================================================
            // 0 = Flujo anterior.
            // 8 = Doble validación central de Adquisiciones.
            //
            // Las solicitudes existentes conservan la versión 0.
            // =====================================================

            migrationBuilder.AddColumn<int>(
                name: "VersionFlujo",
                table: "ADQ_Solicitudes",
                type: "int",
                nullable: false,
                defaultValue: 0);

            // =====================================================
            // HU8 - NUEVOS ESTADOS DE ADQUISICIONES
            // =====================================================

            migrationBuilder.InsertData(
                table: "ADQ_Estatus",
                columns: new[]
                {
                    "Id",
                    "Activo",
                    "Codigo",
                    "Descripcion",
                    "Nombre",
                    "Orden"
                },
                values: new object[,]
                {
                    {
                        18,
                        true,
                        "PENDIENTE_REVISION_INICIAL",
                        "Solicitud recibida por Adquisiciones central, pendiente de revisión y envío al jefe directo.",
                        "Pendiente de revisión inicial de Adquisiciones",
                        18
                    },
                    {
                        19,
                        true,
                        "PENDIENTE_VALIDACION_FINAL",
                        "Solicitud aprobada por el jefe directo, pendiente de validación final de Adquisiciones central.",
                        "Pendiente de validación final de Adquisiciones",
                        19
                    }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // HU8 - PROTEGER SOLICITUDES EXISTENTES
            // =====================================================
            // No permitir revertir la migración si existen
            // solicitudes que ya utilizan el nuevo flujo.
            // =====================================================

            migrationBuilder.Sql(@"
                IF EXISTS (
                    SELECT 1
                    FROM dbo.ADQ_Solicitudes
                    WHERE VersionFlujo = 8
                       OR EstatusId IN (18, 19)
                )
                BEGIN
                    THROW 51008,
                    N'No se puede revertir HU8 porque existen solicitudes que utilizan el nuevo flujo de Adquisiciones.',
                    1;
                END;
            ");

            // =====================================================
            // ELIMINAR LOS ESTADOS INTRODUCIDOS POR HU8
            // =====================================================

            migrationBuilder.DeleteData(
                table: "ADQ_Estatus",
                keyColumn: "Id",
                keyValue: 19);

            migrationBuilder.DeleteData(
                table: "ADQ_Estatus",
                keyColumn: "Id",
                keyValue: 18);

            // =====================================================
            // ELIMINAR EL VERSIONAMIENTO DEL FLUJO
            // =====================================================

            migrationBuilder.DropColumn(
                name: "VersionFlujo",
                table: "ADQ_Solicitudes");
        }
    }
}