using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddAjustesIndividualesSaldoVacaciones : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // VACACIONES - AJUSTES INDIVIDUALES DE SALDO
            // =====================================================

            migrationBuilder.CreateTable(
                name: "AjustesSaldosVacaciones",
                columns: table => new
                {
                    Id = table.Column<int>(
                        type: "int",
                        nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),

                    EmpleadoId = table.Column<int>(
                        type: "int",
                        nullable: false),

                    SaldoAnterior = table.Column<decimal>(
                        type: "decimal(18,2)",
                        precision: 18,
                        scale: 2,
                        nullable: false),

                    SaldoNuevo = table.Column<decimal>(
                        type: "decimal(18,2)",
                        precision: 18,
                        scale: 2,
                        nullable: false),

                    DiasAjuste = table.Column<decimal>(
                        type: "decimal(18,2)",
                        precision: 18,
                        scale: 2,
                        nullable: false),

                    Motivo = table.Column<string>(
                        type: "nvarchar(500)",
                        maxLength: 500,
                        nullable: false),

                    UsuarioId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: false),

                    UsuarioEjecutor = table.Column<string>(
                        type: "nvarchar(256)",
                        maxLength: 256,
                        nullable: false),

                    FechaCreacion = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: false,
                        defaultValueSql: "SYSUTCDATETIME()")
                },
                constraints: table =>
                {
                    // Llave primaria
                    table.PrimaryKey(
                        "PK_AjustesSaldosVacaciones",
                        x => x.Id);

                    // Validar consistencia matemática del ajuste
                    table.CheckConstraint(
                        "CK_AjustesSaldosVacaciones_Consistencia",
                        "[DiasAjuste] = [SaldoNuevo] - [SaldoAnterior]");

                    // Evitar ajustes sin modificaciones
                    table.CheckConstraint(
                        "CK_AjustesSaldosVacaciones_DiasAjuste",
                        "[DiasAjuste] <> 0");

                    // Evitar saldos nuevos negativos
                    table.CheckConstraint(
                        "CK_AjustesSaldosVacaciones_SaldoNuevo",
                        "[SaldoNuevo] >= 0");

                    // Relación con el colaborador
                    table.ForeignKey(
                        name: "FK_AjustesSaldosVacaciones_Empleados_EmpleadoId",
                        column: x => x.EmpleadoId,
                        principalTable: "Empleados",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            // =====================================================
            // ÍNDICE PARA CONSULTAS E HISTORIAL DE AJUSTES
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "IX_AjustesSaldosVacaciones_Empleado_Fecha",
                table: "AjustesSaldosVacaciones",
                columns: new[]
                {
                    "EmpleadoId",
                    "FechaCreacion"
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // REVERSIÓN DE AJUSTES INDIVIDUALES DE VACACIONES
            // =====================================================

            migrationBuilder.DropTable(
                name: "AjustesSaldosVacaciones");
        }
    }
}