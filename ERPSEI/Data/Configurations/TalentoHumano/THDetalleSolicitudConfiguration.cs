
using ERPSEI.Data.Entities.TalentoHumano;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace ERPSEI.Data.Configurations.TalentoHumano
{
    public sealed class THDetalleSolicitudConfiguration
        : IEntityTypeConfiguration<THDetalleSolicitud>
    {
        public void Configure(
            EntityTypeBuilder<THDetalleSolicitud> builder)
        {
            builder.ToTable("TH_DetallesSolicitudes");

            builder.HasKey(x => x.Id);

            builder.Property(x => x.Id)
                .ValueGeneratedOnAdd();

            builder.Property(x => x.SolicitudId)
                .IsRequired();

            builder.HasIndex(x => x.SolicitudId)
                .IsUnique()
                .HasDatabaseName(
                    "UX_TH_DetallesSolicitudes_SolicitudId");

            builder.HasOne(x => x.Solicitud)
                .WithMany()
                .HasForeignKey(x => x.SolicitudId)
                .OnDelete(DeleteBehavior.Restrict);

            builder.Property(x => x.Proposito)
                .HasMaxLength(300);

            builder.Property(x => x.TipoConsulta)
                .HasMaxLength(60);

            builder.Property(x => x.Observaciones)
                .HasMaxLength(1000);

            builder.Property(x => x.MontoSolicitado)
                .HasPrecision(18, 2);

            builder.Property(x => x.Motivo)
                .HasMaxLength(500);

            builder.Property(x => x.TipoGestion)
                .HasMaxLength(100);

            builder.Property(x => x.Descripcion)
                .HasMaxLength(1000);

            builder.Property(x => x.FechaRegistroUtc)
                .HasColumnType("datetime2")
                .HasDefaultValueSql("SYSUTCDATETIME()")
                .ValueGeneratedOnAdd();
        }
    }
}
