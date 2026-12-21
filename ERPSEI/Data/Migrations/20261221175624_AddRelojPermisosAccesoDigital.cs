using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ERPSEI.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddRelojPermisosAccesoDigital : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // RELOJ CHECADOR DIGITAL - PERMISOS PERMANENTES
            // =====================================================

            migrationBuilder.CreateTable(
                name: "RC_PermisosAccesoDigital",
                schema: "dbo",
                columns: table => new
                {
                    Id = table.Column<long>(
                        type: "bigint",
                        nullable: false
                    )
                    .Annotation("SqlServer:Identity", "1, 1"),

                    UserId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: false
                    ),

                    Activo = table.Column<bool>(
                        type: "bit",
                        nullable: false
                    ),

                    CreadoUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: false
                    ),

                    CreadoPorUserId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: false
                    ),

                    ActualizadoUtc = table.Column<DateTime>(
                        type: "datetime2",
                        nullable: true
                    ),

                    ActualizadoPorUserId = table.Column<string>(
                        type: "nvarchar(450)",
                        maxLength: 450,
                        nullable: true
                    )
                },
                constraints: table =>
                {
                    table.PrimaryKey(
                        "PK_RC_PermisosAccesoDigital",
                        x => x.Id
                    );

                    table.ForeignKey(
                        name: "FK_RC_PermisosAccesoDigital_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade
                    );
                }
            );

            // =====================================================
            // ÍNDICE ÚNICO POR USUARIO
            // =====================================================
            // Evita que un colaborador tenga más de un registro
            // de acceso permanente al reloj checador digital.

            migrationBuilder.CreateIndex(
                name: "UX_RC_PermisosAccesoDigital_UserId",
                schema: "dbo",
                table: "RC_PermisosAccesoDigital",
                column: "UserId",
                unique: true
            );
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // =====================================================
            // REVERTIR EXCLUSIVAMENTE LOS PERMISOS PERMANENTES
            // =====================================================

            migrationBuilder.DropTable(
                name: "RC_PermisosAccesoDigital",
                schema: "dbo"
            );
        }
    }
}