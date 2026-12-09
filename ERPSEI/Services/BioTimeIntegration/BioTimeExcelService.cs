using ClosedXML.Excel;
using ERPSEI.Data;
using ERPSEI.Data.Entities.Empleados;
using Microsoft.EntityFrameworkCore;

namespace ERPSEI.Services.BioTimeIntegration;

public sealed class BioTimeExcelService
{
    private readonly ApplicationDbContext _db;

    private const int MaxFilas = 50_000;

    public BioTimeExcelService(
        ApplicationDbContext db)
    {
        _db = db;
    }

    public async Task<byte[]> GenerarReporteAsync(
        DateTime desde,
        DateTime hasta,
        string? empleado,
        string? departamento,
        string tipo,
        CancellationToken ct)
    {
        if (desde.Date > hasta.Date ||
            (hasta.Date - desde.Date).Days >= 365)
        {
            throw new ArgumentException(
                "Periodo inválido.");
        }

        if (tipo != "checadas" &&
            tipo != "resumen")
        {
            throw new ArgumentException(
                "Tipo inválido.");
        }

        var fin = hasta.Date.AddDays(1);

        var q =
            from c in _db.BioTimeChecadas.AsNoTracking()

            join e in _db.BioTimeEmpleados.AsNoTracking()
                on c.EmpCode equals e.EmpCode into g

            from e in g.DefaultIfEmpty()

            join o in _db.Set<Oficina>().AsNoTracking()
                on c.OficinaId equals (int?)o.Id into go

            from o in go.DefaultIfEmpty()

            where c.FechaHora >= desde.Date &&
                  c.FechaHora < fin

            select new
            {
                c.Id,

                Codigo = c.EmpCode,

                c.FechaHora,

                Nombre = e == null
                    ? ""
                    : (e.Nombre ?? "") + " " +
                      (e.Apellidos ?? ""),

                Departamento = e == null
                    ? ""
                    : e.Departamento ?? "",

                Estado = c.PunchState,

                Dispositivo = c.TerminalSn,

                c.TerminalAlias,

                c.AreaAlias,

                Oficina =
                    o != null
                        ? o.Nombre
                        : c.TerminalAlias
                            ?? "Oficina no identificada"
            };

        if (!string.IsNullOrWhiteSpace(empleado))
        {
            q = q.Where(
                x => x.Codigo == empleado);
        }

        if (!string.IsNullOrWhiteSpace(departamento))
        {
            q = q.Where(
                x => x.Departamento == departamento);
        }

        var registros = await q
            .OrderBy(x => x.FechaHora)
            .ThenBy(x => x.Id)
            .Take(MaxFilas + 1)
            .ToListAsync(ct);

        if (registros.Count > MaxFilas)
        {
            throw new InvalidOperationException(
                "Límite de exportación excedido. " +
                "Selecciona un periodo menor.");
        }

        using var libro = new XLWorkbook();

        var hoja = libro.AddWorksheet(
            tipo == "checadas"
                ? "Checadas"
                : "Resumen diario");

        var headers = tipo == "checadas"

            ? new[]
            {
                "ID BioTime",
                "Código",
                "Colaborador",
                "Departamento",
                "Fecha y hora",
                "Estado original",
                "Dispositivo",
                "Terminal",
                "Área BioTime",
                "Oficina"
            }

            : new[]
            {
                "Fecha",
                "Código",
                "Colaborador",
                "Departamento",
                "Checadas",
                "Primera",
                "Última",
                "Minutos entre extremos",
                "Oficinas"
            };

        for (var j = 0; j < headers.Length; j++)
        {
            hoja.Cell(1, j + 1).Value =
                headers[j];
        }

        var fila = 2;

        if (tipo == "checadas")
        {
            foreach (var c in registros)
            {
                ct.ThrowIfCancellationRequested();

                hoja.Cell(fila, 1).Value = c.Id;

                Texto(hoja.Cell(fila, 2), c.Codigo);

                Texto(hoja.Cell(fila, 3), c.Nombre);

                Texto(hoja.Cell(fila, 4), c.Departamento);

                hoja.Cell(fila, 5).Value = c.FechaHora;

                Texto(hoja.Cell(fila, 6), c.Estado);

                Texto(hoja.Cell(fila, 7), c.Dispositivo);

                Texto(hoja.Cell(fila, 8), c.TerminalAlias);

                Texto(hoja.Cell(fila, 9), c.AreaAlias);

                Texto(hoja.Cell(fila, 10), c.Oficina);

                fila++;
            }

            if (fila > 2)
            {
                hoja.Range(2, 5, fila - 1, 5)
                    .Style.DateFormat.Format =
                    "dd/mm/yyyy hh:mm:ss";
            }
        }
        else
        {
            var agrupado = registros

                .GroupBy(x => new
                {
                    Fecha = x.FechaHora.Date,
                    x.Codigo,
                    x.Nombre,
                    x.Departamento
                })

                .OrderBy(g => g.Key.Fecha)
                .ThenBy(g => g.Key.Codigo);

            foreach (var g in agrupado)
            {
                ct.ThrowIfCancellationRequested();

                var primera =
                    g.Min(x => x.FechaHora);

                var ultima =
                    g.Max(x => x.FechaHora);

                var oficinas = string.Join(
                    " | ",
                    g.Select(x => x.Oficina)
                        .Where(x =>
                            !string.IsNullOrWhiteSpace(x))
                        .Distinct(
                            StringComparer.OrdinalIgnoreCase)
                        .OrderBy(x => x));

                hoja.Cell(fila, 1).Value =
                    g.Key.Fecha;

                Texto(
                    hoja.Cell(fila, 2),
                    g.Key.Codigo);

                Texto(
                    hoja.Cell(fila, 3),
                    g.Key.Nombre);

                Texto(
                    hoja.Cell(fila, 4),
                    g.Key.Departamento);

                hoja.Cell(fila, 5).Value =
                    g.Count();

                hoja.Cell(fila, 6).Value =
                    primera;

                hoja.Cell(fila, 7).Value =
                    ultima;

                hoja.Cell(fila, 8).Value =
                    (int)(ultima - primera).TotalMinutes;

                Texto(
                    hoja.Cell(fila, 9),
                    oficinas);

                fila++;
            }

            if (fila > 2)
            {
                hoja.Range(2, 1, fila - 1, 1)
                    .Style.DateFormat.Format =
                    "dd/mm/yyyy";

                hoja.Range(2, 6, fila - 1, 7)
                    .Style.DateFormat.Format =
                    "dd/mm/yyyy hh:mm:ss";
            }
        }

        var encabezado = hoja.Range(
            1, 1, 1, headers.Length);

        encabezado.Style.Font.Bold = true;

        encabezado.Style.Fill.BackgroundColor =
            XLColor.FromHtml("#21166b");

        encabezado.Style.Font.FontColor =
            XLColor.White;

        hoja.SheetView.FreezeRows(1);

        if (fila > 2)
        {
            hoja.Range(
                1, 1, fila - 1, headers.Length)
                .SetAutoFilter();
        }

        hoja.Columns().AdjustToContents(10, 50);

        hoja.Column(headers.Length).Width = 35;

        hoja.Column(headers.Length)
            .Style.Alignment.WrapText = true;

        using var ms = new MemoryStream();

        libro.SaveAs(ms);

        return ms.ToArray();
    }

    // Evitar la ejecución de fórmulas originadas
    // por valores importados desde BioTime.

    internal static void Texto(
        IXLCell celda,
        string? valor)
    {
        var texto = valor ?? "";

        if (texto.Length > 32000)
        {
            texto = texto[..32000];
        }

        if (texto.Length > 0 &&
            "=+-@\t\r\n".Contains(texto[0]))
        {
            texto = "'" + texto;
        }

        celda.SetValue(texto);

        celda.Style.NumberFormat.Format = "@";
    }
}