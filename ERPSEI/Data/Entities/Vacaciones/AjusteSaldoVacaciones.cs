using ERPSEI.Data.Entities.Empleados;
using System.ComponentModel.DataAnnotations;

namespace ERPSEI.Data.Entities.Vacaciones
{
    public class AjusteSaldoVacaciones
    {
        public int Id { get; set; }

        public int EmpleadoId { get; set; }

        public Empleado Empleado { get; set; } = null!;

        public decimal SaldoAnterior { get; set; }

        public decimal SaldoNuevo { get; set; }

        public decimal DiasAjuste { get; set; }

        [Required]
        [MaxLength(500)]
        public string Motivo { get; set; } = string.Empty;

        [Required]
        [MaxLength(450)]
        public string UsuarioId { get; set; } = string.Empty;

        [Required]
        [MaxLength(256)]
        public string UsuarioEjecutor { get; set; } = string.Empty;

        public DateTime FechaCreacion { get; set; }
            = DateTime.UtcNow;
    }
}