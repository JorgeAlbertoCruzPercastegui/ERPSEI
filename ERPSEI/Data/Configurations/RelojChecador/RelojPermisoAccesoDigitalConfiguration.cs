using ERPSEI.Data.Entities.RelojChecador;
using ERPSEI.Data.Entities.Usuarios;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace ERPSEI.Data.Configurations.RelojChecador;

public sealed class RelojPermisoAccesoDigitalConfiguration : IEntityTypeConfiguration<RC_PermisoAccesoDigital>
{
    public void Configure(EntityTypeBuilder<RC_PermisoAccesoDigital> e)
    {
        e.ToTable("RC_PermisosAccesoDigital", "dbo");
        e.HasKey(x => x.Id);
        e.Property(x => x.UserId).HasMaxLength(450).IsRequired();
        e.Property(x => x.CreadoPorUserId).HasMaxLength(450).IsRequired();
        e.Property(x => x.ActualizadoPorUserId).HasMaxLength(450);
        e.Property(x => x.CreadoUtc).HasColumnType("datetime2").IsRequired();
        e.Property(x => x.ActualizadoUtc).HasColumnType("datetime2");
        e.Property(x => x.Activo).IsRequired();
        e.HasIndex(x => x.UserId).IsUnique().HasDatabaseName("UX_RC_PermisosAccesoDigital_UserId");
        // Esta tabla contiene la concesión actual, no el historial.
        // La eliminación ordinaria de una cuenta no adquiere una nueva FK restrictiva.
        // La historia de cambios se conserva por separado en RC_Auditoria.
        e.HasOne<AppUser>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        // Los identificadores de administradores son datos de auditoría, no FK.
    }
}
