using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddBioTimeTerminalesOficinas : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.EnsureSchema(
                name: "dbo");

            // =====================================================
            // AMPLIACIÓN DE CHECADAS BIOTIME
            // =====================================================

            migrationBuilder.AddColumn<string>(
                name: "AreaAlias",
                table: "BioTimeChecadas",
                type: "nvarchar(150)",
                maxLength: 150,
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "OficinaId",
                table: "BioTimeChecadas",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "TerminalAlias",
                table: "BioTimeChecadas",
                type: "nvarchar(150)",
                maxLength: 150,
                nullable: true);

            // =====================================================
            // CATÁLOGO DE TERMINALES BIOMÉTRICAS
            // =====================================================

            migrationBuilder.CreateTable(
                name: "RC_TerminalesBioTime",
                schema: "dbo",
                columns: table => new
                {
                    Id = table.Column<int>(
                        type: "int",
                        nullable: false)
                        .Annotation(
                            "SqlServer:Identity", "1, 1"),

                    TerminalSn = table.Column<string>(
                        type: "nvarchar(100)",
                        maxLength: 100,
                        nullable: false),

                    NombreTerminal = table.Column<string>(
                        type: "nvarchar(150)",
                        maxLength: 150,
                        nullable: true),

                    ModeloTerminal = table.Column<string>(
                        type: "nvarchar(150)",
                        maxLength: 150,
                        nullable: true),

                    AreaBioTimeId = table.Column<int>(
                        type: "int",
                        nullable: true),

                    CodigoAreaBioTime = table.Column<string>(
                        type: "nvarchar(100)",
                        maxLength: 100,
                        nullable: true),

                    NombreAreaBioTime = table.Column<string>(
                        type: "nvarchar(150)",
                        maxLength: 150,
                        nullable: true),

                    OficinaId = table.Column<int>(
                        type: "int",
                        nullable: true),

                    Activo = table.Column<bool>(
                        type: "bit",
                        nullable: false,
                        defaultValue: true),

                    CreadoUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: false,
                        defaultValueSql: "SYSUTCDATETIME()"),

                    ActualizadoUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: true),

                    ActualizadoPorUserId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey(
                        "PK_RC_TerminalesBioTime",
                        x => x.Id);

                    table.ForeignKey(
                        name: "FK_RC_TerminalesBioTime_Oficinas_OficinaId",
                        column: x => x.OficinaId,
                        principalTable: "Oficinas",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            // =====================================================
            // ÍNDICES DE CONSULTA
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "IX_BioTimeChecadas_OficinaId_FechaHora",
                table: "BioTimeChecadas",
                columns: new[]
                {
                    "OficinaId",
                    "FechaHora"
                });

            migrationBuilder.CreateIndex(
                name: "IX_RC_TerminalesBioTime_OficinaId",
                schema: "dbo",
                table: "RC_TerminalesBioTime",
                column: "OficinaId");

            migrationBuilder.CreateIndex(
                name: "UX_RC_TerminalesBioTime_TerminalSn",
                schema: "dbo",
                table: "RC_TerminalesBioTime",
                column: "TerminalSn",
                unique: true);

            // =====================================================
            // RELACIÓN ENTRE CHECADAS Y OFICINAS
            // =====================================================

            migrationBuilder.AddForeignKey(
                name: "FK_BioTimeChecadas_Oficinas_OficinaId",
                table: "BioTimeChecadas",
                column: "OficinaId",
                principalTable: "Oficinas",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_BioTimeChecadas_Oficinas_OficinaId",
                table: "BioTimeChecadas");

            migrationBuilder.DropTable(
                name: "RC_TerminalesBioTime",
                schema: "dbo");

            migrationBuilder.DropIndex(
                name: "IX_BioTimeChecadas_OficinaId_FechaHora",
                table: "BioTimeChecadas");

            migrationBuilder.DropColumn(
                name: "AreaAlias",
                table: "BioTimeChecadas");

            migrationBuilder.DropColumn(
                name: "OficinaId",
                table: "BioTimeChecadas");

            migrationBuilder.DropColumn(
                name: "TerminalAlias",
                table: "BioTimeChecadas");
        }
    }
}