
using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <summary>
    /// Sprint 01 - Parte 8
    /// Crea la tabla de detalles específicos
    /// del Portal de Solicitudes de Talento Humano.
    ///
    /// No modifica datos ni estructuras
    /// de otros módulos de la INTRANET.
    /// </summary>
    public partial class AddDetallesSolicitudesTH : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // TALENTO HUMANO - DETALLES DE SOLICITUDES
            // =====================================================

            migrationBuilder.CreateTable(
                name: "TH_DetallesSolicitudes",
                columns: table => new
                {
                    Id = table.Column<long>(
                        type: "bigint",
                        nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),

                    SolicitudId = table.Column<long>(
                        type: "bigint",
                        nullable: false),

                    // Constancia laboral
                    Proposito = table.Column<string>(
                        type: "nvarchar(300)",
                        maxLength: 300,
                        nullable: true),

                    // Nómina y CFDI
                    Mes = table.Column<int>(
                        type: "int",
                        nullable: true),

                    Anio = table.Column<int>(
                        type: "int",
                        nullable: true),

                    // Saldo de vacaciones
                    TipoConsulta = table.Column<string>(
                        type: "nvarchar(60)",
                        maxLength: 60,
                        nullable: true),

                    Observaciones = table.Column<string>(
                        type: "nvarchar(1000)",
                        maxLength: 1000,
                        nullable: true),

                    // Préstamos y fondo de ahorro
                    MontoSolicitado = table.Column<decimal>(
                        type: "decimal(18,2)",
                        precision: 18,
                        scale: 2,
                        nullable: true),

                    Motivo = table.Column<string>(
                        type: "nvarchar(500)",
                        maxLength: 500,
                        nullable: true),

                    // Crédito Infonavit
                    TipoGestion = table.Column<string>(
                        type: "nvarchar(100)",
                        maxLength: 100,
                        nullable: true),

                    Descripcion = table.Column<string>(
                        type: "nvarchar(1000)",
                        maxLength: 1000,
                        nullable: true),

                    // Auditoría de registro
                    FechaRegistroUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: false,
                        defaultValueSql: "SYSUTCDATETIME()")
                },
                constraints: table =>
                {
                    table.PrimaryKey(
                        "PK_TH_DetallesSolicitudes",
                        x => x.Id);

                    table.ForeignKey(
                        name: "FK_TH_DetallesSolicitudes_TH_Solicitudes_SolicitudId",
                        column: x => x.SolicitudId,
                        principalTable: "TH_Solicitudes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            // =====================================================
            // ÍNDICE ÚNICO POR SOLICITUD
            // =====================================================

            // Impide registrar más de un detalle
            // para una misma solicitud.

            migrationBuilder.CreateIndex(
                name: "UX_TH_DetallesSolicitudes_SolicitudId",
                table: "TH_DetallesSolicitudes",
                column: "SolicitudId",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // REVERSIÓN EXCLUSIVA DEL MÓDULO
            // =====================================================

            migrationBuilder.DropTable(
                name: "TH_DetallesSolicitudes");
        }
    }
}