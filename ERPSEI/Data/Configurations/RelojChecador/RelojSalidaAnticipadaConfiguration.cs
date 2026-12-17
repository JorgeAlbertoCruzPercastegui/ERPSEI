using ERPSEI.Data.Entities.RelojChecador;
using ERPSEI.Data.Entities.Usuarios;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace ERPSEI.Data.Configurations.RelojChecador;

public sealed class RelojSalidaAnticipadaConfiguration : IEntityTypeConfiguration<RC_SolicitudSalidaAnticipada>
{
    public void Configure(EntityTypeBuilder<RC_SolicitudSalidaAnticipada> e)
    {
        e.ToTable("RC_SolicitudesSalidaAnticipada", "dbo", t =>
        {
            t.HasCheckConstraint("CK_RC_Salida_Estado",
                "[Estado] IN ('Pendiente','Aprobada','Rechazada','Cancelada','Ejecutada','EmergenciaPendiente','EmergenciaJustificada','EmergenciaNoJustificada')");
            t.HasCheckConstraint("CK_RC_Salida_Minutos", "[MinutosEfectivosSolicitud] >= 0 AND ([MinutosEfectivosSalida] IS NULL OR [MinutosEfectivosSalida] >= 0)");
            t.HasCheckConstraint("CK_RC_Salida_Fechas", "[HoraPrevistaUtc] >= [CreadoUtc] AND ([SalidaRealUtc] IS NULL OR [SalidaRealUtc] >= [CreadoUtc])");
        });
        e.HasKey(x => x.Id);
        e.Property(x => x.UserId).HasMaxLength(450).IsRequired();
        e.Property(x => x.ResueltoPorUserId).HasMaxLength(450);
        e.Property(x => x.Estado).HasMaxLength(30).IsRequired();
        e.Property(x => x.Motivo).HasMaxLength(180).IsRequired();
        e.Property(x => x.ComentarioResolucion).HasMaxLength(500);
        e.HasOne<RC_Jornada>().WithMany().HasForeignKey(x => x.JornadaId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne<AppUser>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne<AppUser>().WithMany().HasForeignKey(x => x.ResueltoPorUserId).OnDelete(DeleteBehavior.Restrict);
        e.HasIndex(x => x.JornadaId).IsUnique().HasFilter("[Estado] IN ('Pendiente','Aprobada')")
            .HasDatabaseName("UX_RC_Salida_Jornada_Activa");
        e.HasIndex(x => new { x.UserId, x.CreadoUtc });
        e.HasIndex(x => new { x.Estado, x.CreadoUtc });
    }
}
