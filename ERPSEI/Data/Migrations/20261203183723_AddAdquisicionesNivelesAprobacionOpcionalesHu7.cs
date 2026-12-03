using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddAdquisicionesNivelesAprobacionOpcionalesHu7 : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // HU7 - NIVELES OPCIONALES DE APROBACIÓN PRESUPUESTAL
            // =====================================================
            // Permitir que los niveles deshabilitados no tengan
            // un usuario responsable asignado.
            //
            // Los niveles activos seguirán requiriendo un responsable
            // mediante las validaciones del backend.
            // =====================================================

            migrationBuilder.AlterColumn<string>(
                name: "UsuarioResponsableId",
                table: "ADQ_ConfiguracionAprobacionPresupuestal",
                type: "nvarchar(450)",
                maxLength: 450,
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(450)",
                oldMaxLength: 450);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // HU7 - REVERSIÓN DE NIVELES OPCIONALES
            // =====================================================
            // Impedir la reversión si existen niveles sin responsable.
            // Estos deberán configurarse antes de regresar al
            // esquema anterior, para no generar responsables inválidos.
            // =====================================================

            migrationBuilder.Sql(@"
                IF EXISTS (
                    SELECT 1
                    FROM dbo.ADQ_ConfiguracionAprobacionPresupuestal
                    WHERE UsuarioResponsableId IS NULL
                )
                BEGIN
                    THROW 51000, 'No se puede revertir HU7: existen niveles de aprobacion sin responsable asignado.', 1;
                END;
            ");

            migrationBuilder.AlterColumn<string>(
                name: "UsuarioResponsableId",
                table: "ADQ_ConfiguracionAprobacionPresupuestal",
                type: "nvarchar(450)",
                maxLength: 450,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "nvarchar(450)",
                oldMaxLength: 450,
                oldNullable: true);
        }
    }
}