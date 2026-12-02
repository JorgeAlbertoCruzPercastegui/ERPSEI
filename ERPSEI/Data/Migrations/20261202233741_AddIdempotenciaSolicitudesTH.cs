
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <summary>
    /// Sprint 01 - Parte 9.3
    /// Agrega protección de idempotencia al
    /// Portal de Solicitudes de Talento Humano.
    /// </summary>
    public partial class AddIdempotenciaSolicitudesTH : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // NUEVA COLUMNA - CLAVE DE IDEMPOTENCIA
            // =====================================================

            migrationBuilder.AddColumn<string>(
                name: "ClaveIdempotencia",
                table: "TH_Solicitudes",
                type: "nvarchar(36)",
                maxLength: 36,
                nullable: true);

            // =====================================================
            // RESTRICCIÓN ÚNICA POR USUARIO Y CLAVE
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "UX_TH_Solicitudes_Usuario_ClaveIdempotencia",
                table: "TH_Solicitudes",
                columns: new[]
                {
                    "SolicitanteUserId",
                    "ClaveIdempotencia"
                },
                unique: true,
                filter: "[ClaveIdempotencia] IS NOT NULL");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // REVERSIÓN DEL ÍNDICE
            // =====================================================

            migrationBuilder.DropIndex(
                name: "UX_TH_Solicitudes_Usuario_ClaveIdempotencia",
                table: "TH_Solicitudes");

            // =====================================================
            // REVERSIÓN DE LA COLUMNA
            // =====================================================

            migrationBuilder.DropColumn(
                name: "ClaveIdempotencia",
                table: "TH_Solicitudes");
        }
    }
}
