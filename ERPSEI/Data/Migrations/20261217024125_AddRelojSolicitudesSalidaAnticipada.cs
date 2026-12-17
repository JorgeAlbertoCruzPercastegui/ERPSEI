using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    public partial class AddRelojSolicitudesSalidaAnticipada : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // RELOJ CHECADOR - SOLICITUDES DE SALIDA ANTICIPADA
            // EXCLUSIVO PARA HOME OFFICE
            // =====================================================

            migrationBuilder.CreateTable(
                name: "RC_SolicitudesSalidaAnticipada",
                schema: "dbo",
                columns: table => new
                {
                    Id = table.Column<long>(
                        type: "bigint",
                        nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),

                    JornadaId = table.Column<long>(
                        type: "bigint",
                        nullable: false),

                    UserId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: false),

                    Estado = table.Column<string>(
                        type: "nvarchar(30)",
                        maxLength: 30,
                        nullable: false),

                    Motivo = table.Column<string>(
                        type: "nvarchar(180)",
                        maxLength: 180,
                        nullable: false),

                    CreadoUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: false),

                    HoraPrevistaUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: false),

                    MinutosEfectivosSolicitud = table.Column<int>(
                        type: "int",
                        nullable: false),

                    ResueltoPorUserId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: true),

                    ResueltoUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: true),

                    ComentarioResolucion = table.Column<string>(
                        type: "nvarchar(500)",
                        maxLength: 500,
                        nullable: true),

                    SalidaRealUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: true),

                    MinutosEfectivosSalida = table.Column<int>(
                        type: "int",
                        nullable: true)
                },
                constraints: table =>
                {
                    // =============================================
                    // LLAVE PRIMARIA
                    // =============================================

                    table.PrimaryKey(
                        "PK_RC_SolicitudesSalidaAnticipada",
                        x => x.Id);

                    // =============================================
                    // RESTRICCIÓN DE ESTADOS
                    // =============================================

                    table.CheckConstraint(
                        "CK_RC_Salida_Estado",
                        "[Estado] IN (" +
                        "'Pendiente'," +
                        "'Aprobada'," +
                        "'Rechazada'," +
                        "'Cancelada'," +
                        "'Ejecutada'," +
                        "'EmergenciaPendiente'," +
                        "'EmergenciaJustificada'," +
                        "'EmergenciaNoJustificada')");

                    // =============================================
                    // CONSISTENCIA DE FECHAS
                    // =============================================

                    table.CheckConstraint(
                        "CK_RC_Salida_Fechas",
                        "[HoraPrevistaUtc] >= [CreadoUtc] " +
                        "AND ([SalidaRealUtc] IS NULL " +
                        "OR [SalidaRealUtc] >= [CreadoUtc])");

                    // =============================================
                    // CONSISTENCIA DE MINUTOS EFECTIVOS
                    // =============================================

                    table.CheckConstraint(
                        "CK_RC_Salida_Minutos",
                        "[MinutosEfectivosSolicitud] >= 0 " +
                        "AND ([MinutosEfectivosSalida] IS NULL " +
                        "OR [MinutosEfectivosSalida] >= 0)");

                    // =============================================
                    // USUARIO QUE RESUELVE LA SOLICITUD
                    // =============================================

                    table.ForeignKey(
                        name: "FK_RC_SolicitudesSalidaAnticipada_AspNetUsers_ResueltoPorUserId",
                        column: x => x.ResueltoPorUserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);

                    // =============================================
                    // USUARIO SOLICITANTE
                    // =============================================

                    table.ForeignKey(
                        name: "FK_RC_SolicitudesSalidaAnticipada_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);

                    // =============================================
                    // JORNADA HOME OFFICE
                    // =============================================

                    table.ForeignKey(
                        name: "FK_RC_SolicitudesSalidaAnticipada_RC_Jornadas_JornadaId",
                        column: x => x.JornadaId,
                        principalTable: "RC_Jornadas",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            // =====================================================
            // ÍNDICE PARA CONSULTA DE ESTADOS Y FECHAS
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "IX_RC_SolicitudesSalidaAnticipada_Estado_CreadoUtc",
                schema: "dbo",
                table: "RC_SolicitudesSalidaAnticipada",
                columns: new[]
                {
                    "Estado",
                    "CreadoUtc"
                });

            // =====================================================
            // ÍNDICE DE USUARIOS AUTORIZADORES
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "IX_RC_SolicitudesSalidaAnticipada_ResueltoPorUserId",
                schema: "dbo",
                table: "RC_SolicitudesSalidaAnticipada",
                column: "ResueltoPorUserId");

            // =====================================================
            // ÍNDICE DE SOLICITUDES POR COLABORADOR
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "IX_RC_SolicitudesSalidaAnticipada_UserId_CreadoUtc",
                schema: "dbo",
                table: "RC_SolicitudesSalidaAnticipada",
                columns: new[]
                {
                    "UserId",
                    "CreadoUtc"
                });

            // =====================================================
            // IDEMPOTENCIA Y CONTROL DE SOLICITUDES ACTIVAS
            // Una jornada solamente podrá tener una solicitud
            // pendiente o aprobada simultáneamente.
            // =====================================================

            migrationBuilder.CreateIndex(
                name: "UX_RC_Salida_Jornada_Activa",
                schema: "dbo",
                table: "RC_SolicitudesSalidaAnticipada",
                column: "JornadaId",
                unique: true,
                filter: "[Estado] IN ('Pendiente','Aprobada')");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // REVERSIÓN EXCLUSIVA DEL NUEVO MÓDULO
            // =====================================================

            migrationBuilder.DropTable(
                name: "RC_SolicitudesSalidaAnticipada",
                schema: "dbo");
        }
    }
}