using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <inheritdoc />
    public partial class UpdatePoliticaVacacionesDiasAguinaldo20 : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // VACACIONES - ACTUALIZACIÓN DE POLÍTICA DE AGUINALDO
            // Política Legal 2023: 15 a 20 días
            // =====================================================

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 1,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 2,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 3,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 4,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 5,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 6,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 7,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 8,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 9,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 10,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 11,
                column: "DiasAguinaldo",
                value: 20.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 12,
                column: "DiasAguinaldo",
                value: 20.0m);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // VACACIONES - REVERSIÓN DE POLÍTICA DE AGUINALDO
            // Política Legal 2023: 20 a 15 días
            // =====================================================

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 1,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 2,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 3,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 4,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 5,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 6,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 7,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 8,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 9,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 10,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 11,
                column: "DiasAguinaldo",
                value: 15.0m);

            migrationBuilder.UpdateData(
                table: "PoliticasVacacionesDetalles",
                keyColumn: "Id",
                keyValue: 12,
                column: "DiasAguinaldo",
                value: 15.0m);
        }
    }
}