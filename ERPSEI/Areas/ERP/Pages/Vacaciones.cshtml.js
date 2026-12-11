var table;
var tableSolicitudesAutorizar;
var tableVacacionesEquipo;
var historialVacacionesEquipo = [];
var paginaHistorialVacacionesEquipo = 1;
const registrosHistorialVacacionesEquipo = 10;
var buttonRemove;
var selections = [];
var dlg = null;
var dlgModal = null;

const NUEVO = 0;
const EDITAR = 1;
const VER = 2;
let diasDisponiblesActuales = 0;

const postOptions = { headers: { "RequestVerificationToken": $('input[name="__RequestVerificationToken"]').val() } }

document.addEventListener("DOMContentLoaded", function(event) {
    table = $("#table");
    tableSolicitudesAutorizar = $("#tableSolicitudesAutorizar");
    tableVacacionesEquipo = $("#tableVacacionesEquipo");
    buttonRemove = $("#remove");

    dlg = document.getElementById('dlgVacaciones');

    if (dlg) {
        dlgModal = new bootstrap.Modal(dlg, null);

        dlg.addEventListener('hidden.bs.modal', function(event) {
            onCerrarClick();
        });
    } else {
        console.error("No se encontró el modal con id #dlgVacaciones");
    }

    initTable();

    if (tableSolicitudesAutorizar.length) {
        initTableSolicitudesAutorizar();
    }

    if (tableVacacionesEquipo.length) {
        initTableVacacionesEquipo();
    }

    obtenerDiasDisponibles();
    cargarResumenVacaciones();
    cargarVacacionesAcumuladas();
    cargarVacacionesTomadas();
    cargarAvisoVacacionesPorVencer();

    const modalSaldosVacaciones = document.getElementById("modalVacacionesEmpleadosInfo");
    if (modalSaldosVacaciones) {
        modalSaldosVacaciones.addEventListener("hide.bs.modal", function(event) {
            if (guardandoAjusteVacaciones || confirmandoAjusteVacaciones) event.preventDefault();
        });
        modalSaldosVacaciones.addEventListener("hidden.bs.modal", function() {
            cerrarEdicionSaldoVacaciones();
        });
    }

    // Eventos para calcular días
    const inpFechaInicio = document.getElementById("inpFechaInicio");
    const inpFechaFin = document.getElementById("inpFechaFin");

    if (inpFechaInicio) inpFechaInicio.addEventListener("change", calcularDiasSolicitados);
    if (inpFechaFin) inpFechaFin.addEventListener("change", calcularDiasSolicitados);

    // Evento para vacaciones anticipadas
    $("#chkVacacionesAnticipadas").on("change", function() {
        toggleVacacionesAnticipadasAviso();
        calcularDiasSolicitados();
    });

    $("#chkVacacionesSiguientePeriodo").on("change", function() {
        toggleVacacionesSiguientePeriodoAviso();
        calcularDiasSolicitados();
    });

    // Abrir detalle desde correo
    const params = new URLSearchParams(window.location.search);
    const solicitudId = params.get("solicitudId");
    const accionCorreo = params.get("accionCorreo");

    if (solicitudId) {
        setTimeout(() => {
            verDetalleVacacion(parseInt(solicitudId));

            if (accionCorreo === "aprobarJefe") {
                console.log("Abrir desde correo para aprobación jefe");
            }

            if (accionCorreo === "rechazarJefe") {
                console.log("Abrir desde correo para rechazo jefe");
            }
        }, 700);
    }
});

function getIdSelections() {
    return $.map(table.bootstrapTable('getSelections'), function(row) {
        return row.id
    })
}

function responseHandler(res) {
    $.each(res, function(i, row) {
        row.state = $.inArray(row.id, selections) !== -1
    })

    return res
}

function estadoFormatter(value) {
    if (value === "Pendiente jefe directo") {
        return `<span class="badge bg-warning-subtle text-warning border border-warning-subtle">${value}</span>`;
    }

    if (value === "Pendiente TH") {
        return `<span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle">${value}</span>`;
    }

    if (value === "Aprobado") {
        return `<span class="badge bg-success-subtle text-success border border-success-subtle">✔ ${value}</span>`;
    }

    if ((value || "").includes("Rechazado")) {
        return `<span class="badge bg-danger-subtle text-danger border border-danger-subtle">${value}</span>`;
    }

    return `<span class="badge bg-secondary">${value || ""}</span>`;
}

function accionesFormatter(value, row) {
    let html = `<div class="d-flex justify-content-center gap-2 flex-wrap">`;

    html += `<a href="javascript:void(0)" class="accion-ver" title="Ver"><i class="bi bi-search text-primary"></i></a>`;

    if (row.puedeEditar) {
        html += `<a href="javascript:void(0)" class="accion-editar" title="Editar"><i class="bi bi-pencil text-primary"></i></a>`;
    }

    if (row.puedeAprobarJefe) {
        html += `<a href="javascript:void(0)" class="accion-aprobar-jefe" title="Aprobar jefe directo"><i class="bi bi-check-circle text-secondary"></i></a>`;
        html += `<a href="javascript:void(0)" class="accion-rechazar-jefe" title="Rechazar jefe directo"><i class="bi bi-x-circle text-danger"></i></a>`;
    }

    if (row.puedeAprobarTH) {
        html += `<a href="javascript:void(0)" class="accion-aprobar-th" title="Aprobar TH"><i class="bi bi-check-circle text-success"></i></a>`;
        html += `<a href="javascript:void(0)" class="accion-rechazar-th" title="Rechazar TH"><i class="bi bi-x-circle text-danger"></i></a>`;
    }

    html += `</div>`;

    return html;
}

window.accionesEventsVacaciones = {
    'click .accion-ver': function(e, value, row) {
        verDetalleVacacion(row.id);
    },

    'click .accion-editar': function(e, value, row) {
        abrirEditarVacacion(row);
    },

    'click .accion-aprobar-jefe': function(e, value, row) {
        aprobarJefeDirectoVacacion(row.id);
    },

    'click .accion-rechazar-jefe': function(e, value, row) {
        rechazarJefeDirectoVacacion(row.id);
    },

    'click .accion-aprobar-th': function(e, value, row) {
        aprobarTHVacacion(row.id);
    },

    'click .accion-rechazar-th': function(e, value, row) {
        rechazarTHVacacion(row.id);
    }
};

function operateFormatter(value, row, index) {
    let icons = [];

    //Icono Ver
    icons.push(`<li><a class="dropdown-item see" href="#" title="${btnVerTitle}"><i class="bi bi-search"></i> ${btnVerTitle}</a></li>`);

    //Icono Editar
    icons.push(`<li><a class="dropdown-item edit" href="#" title="${btnEditarTitle}"><i class="bi bi-pencil-fill"></i> ${btnEditarTitle}</a></li>`);

    return `<div class="dropdown">
              <button class="btn" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                <i class="bi bi-three-dots-vertical success"></i>
              </button>
              <ul class="dropdown-menu">${icons.join("")}</ul>
            </div>`;
}

window.operateEvents = {
    'click .see': function(e, value, row, index) {
        initSolicitudVacacionesDialog(VER, row);
    },

    'click .edit': function(e, value, row, index) {
        initSolicitudVacacionesDialog(EDITAR, row);

        //table.bootstrapTable('remove', {
        //    field: 'id',
        //    values: [row.id]
        //})
    }
}

function onAgregarClick() {
    initSolicitudVacacionesDialog(
        NUEVO,
        {
            id: "Nuevo",
            nombre: ""
        }
    );
}

function initTable() {
    table.bootstrapTable('destroy').bootstrapTable({
        locale: cultureName,

        pagination: true,
        pageSize: 10,
        pageList: [10, 20, 30, 50, 100],
        paginationLoop: false,
        paginationParts: ['pageInfo', 'pageList'],

        exportDataType: 'all',
        exportTypes: ['excel'],

        columns: [
            {
                title: "Id",
                field: "id",
                align: "center",
                valign: "middle",
                sortable: true,
                width: "80px"
            },
            {
                title: "Empleado",
                field: "empleado",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Fecha Solicitud",
                field: "fechaSolicitud",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Fecha Inicio",
                field: "fechaInicio",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Fecha Fin",
                field: "fechaFin",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Días Solicitados",
                field: "diasSolicitados",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Estatus",
                field: "estado",
                align: "center",
                valign: "middle",
                sortable: true,
                formatter: estadoFormatter
            },
            {
                title: "Autorizador",
                field: "autorizador",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Comentario Empleado",
                field: "comentarioEmpleado",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Acciones",
                field: "acciones",
                align: "center",
                clickToSelect: false,
                events: window.accionesEventsVacaciones,
                formatter: accionesFormatter
            }
        ]
    });
}

function initTableSolicitudesAutorizar() {
    tableSolicitudesAutorizar.bootstrapTable('destroy').bootstrapTable({
        locale: cultureName,

        pagination: false,

        columns: [
            {
                title: "Id",
                field: "id",
                align: "center",
                valign: "middle",
                sortable: true,
                width: "80px"
            },
            {
                title: "Empleado",
                field: "empleado",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Fecha Solicitud",
                field: "fechaSolicitud",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Fecha Inicio",
                field: "fechaInicio",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Fecha Fin",
                field: "fechaFin",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Días Solicitados",
                field: "diasSolicitados",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Estatus",
                field: "estado",
                align: "center",
                valign: "middle",
                sortable: true,
                formatter: estadoFormatter
            },
            {
                title: "Autorizador",
                field: "autorizador",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Comentario Empleado",
                field: "comentarioEmpleado",
                align: "center",
                valign: "middle",
                sortable: true
            },
            {
                title: "Acciones",
                field: "acciones",
                align: "center",
                clickToSelect: false,
                events: window.accionesEventsVacaciones,
                formatter: accionesFormatter
            }
        ]
    });
}

function accionesVacacionesEquipoFormatter(
    value,
    row,
    index
) {
    return `
        <button type="button"
                class="btn btn-sm btn-outline-primary btn-ver-vacaciones-equipo"
                title="Ver detalle de vacaciones">

            <i class="bi bi-eye"></i>
            Ver

        </button>
    `;
}


window.accionesVacacionesEquipoEvents = {

    "click .btn-ver-vacaciones-equipo":
        function(
            e,
            value,
            row,
            index
        ) {

            e.preventDefault();
            e.stopPropagation();

            abrirDetalleVacacionesEquipo(
                row.empleadoId
            );
        }
};

async function abrirDetalleVacacionesEquipo(
    empleadoId
) {

    try {

        const response =
            await fetch(
                `/ERP/Vacaciones?handler=DetalleVacacionesEquipo&empleadoId=${encodeURIComponent(empleadoId)}`
            );

        const data =
            await response.json();


        if (
            !response.ok ||
            data.tieneError
        ) {
            showError(
                "Vacaciones",
                data.mensaje ||
                "No fue posible cargar el detalle del colaborador."
            );

            return;
        }


        $("#lblEquipoEmpleadoNombre")
            .text(
                data.empleado || "-"
            );

        $("#lblEquipoEmpleadoEmail")
            .text(
                data.email || ""
            );

        $("#tdEquipoAcumuladas")
            .text(
                `${Number(data.acumuladas || 0).toFixed(2)} días`
            );

        $("#tdEquipoTomadas")
            .text(
                `${Number(data.tomadas || 0).toFixed(2)} días (reservados: ${Number(data.reservadas || 0).toFixed(2)})`
            );

        $("#tdEquipoVencidas")
            .text(
                `${Number(data.vencidas || 0).toFixed(2)} días`
            );

        $("#tdEquipoFuturas")
            .text(
                `${Number(data.futuras || 0).toFixed(2)} días`
            );

        $("#tdEquipoSaldo")
            .text(
                `${Number(data.saldo || 0).toFixed(2)} días`
            );


        // =====================================================
        // AQUÍ VA EL PUNTO 2
        // =====================================================

        historialVacacionesEquipo =
            Array.isArray(data.historial)
                ? data.historial
                : [];


        paginaHistorialVacacionesEquipo =
            1;


        renderHistorialVacacionesEquipo();


        const modalElement =
            document.getElementById(
                "modalDetalleVacacionesEquipo"
            );


        const modal =
            bootstrap.Modal.getOrCreateInstance(
                modalElement
            );


        modal.show();

    }
    catch (error) {

        console.error(
            "Error al cargar detalle de vacaciones del equipo:",
            error
        );

        showError(
            "Vacaciones",
            "No fue posible cargar el detalle del colaborador."
        );
    }
}

function badgeEstadoVacacionesEquipo(
    estado
) {

    const texto =
        estado || "-";

    const normalizado =
        texto
            .toLowerCase()
            .trim();


    let clase =
        "vac-equipo-status-neutral";


    if (
        normalizado.includes(
            "aprobado"
        )
    ) {
        clase =
            "vac-equipo-status-approved";
    }
    else if (
        normalizado.includes(
            "rechazado"
        )
    ) {
        clase =
            "vac-equipo-status-rejected";
    }
    else if (
        normalizado.includes(
            "pendiente"
        )
    ) {
        clase =
            "vac-equipo-status-pending";
    }


    return `
        <span class="vac-equipo-status ${clase}">
            ${texto}
        </span>
    `;
}

function renderHistorialVacacionesEquipo() {

    const tbody =
        document.getElementById(
            "tbodyHistorialVacacionesEquipo"
        );

    const lblTotalHistorial =
        document.getElementById(
            "lblTotalHistorialVacacionesEquipo"
        );

    const totalRegistros =
        historialVacacionesEquipo.length;

    if (lblTotalHistorial) {

        lblTotalHistorial.textContent =
            totalRegistros === 1
                ? "1 solicitud registrada"
                : `${totalRegistros} solicitudes registradas`;
    }


    if (!tbody) {
        return;
    }


    tbody.innerHTML =
        "";


    if (
        !Array.isArray(
            historialVacacionesEquipo
        ) ||
        historialVacacionesEquipo.length === 0
    ) {

        tbody.innerHTML = `
            <tr>
                <td colspan="10"
                    class="text-center text-muted">
                    El colaborador no tiene solicitudes de vacaciones registradas.
                </td>
            </tr>
        `;


        actualizarPaginadorHistorialVacacionesEquipo();

        return;
    }


    const inicio =
        (
            paginaHistorialVacacionesEquipo - 1
        ) *
        registrosHistorialVacacionesEquipo;


    const fin =
        inicio +
        registrosHistorialVacacionesEquipo;


    const registrosPagina =
        historialVacacionesEquipo.slice(
            inicio,
            fin
        );


    registrosPagina.forEach(
        function(item) {

            const tr =
                document.createElement(
                    "tr"
                );


            tr.innerHTML = `
                <td>${item.fechaSolicitud || "-"}</td>

                <td>${item.fechaInicio || "-"}</td>

                <td>${item.fechaFin || "-"}</td>

                <td>
                    ${Number(item.dias || 0).toFixed(1)}
                </td>

                <td>
                    ${item.tipo || "-"}
                </td>

                <td>
                    ${badgeEstadoVacacionesEquipo(
                item.estado
            )}
                </td>

                <td>
                    ${badgeEstadoVacacionesEquipo(
                item.estadoJefe
            )}
                </td>

                <td>
                    ${badgeEstadoVacacionesEquipo(
                item.estadoTH
            )}
                </td>

                <td>
                    ${item.autorizador || "-"}
                </td>

                <td>
                    ${item.comentario || "-"}
                </td>
            `;


            tbody.appendChild(
                tr
            );
        }
    );


    actualizarPaginadorHistorialVacacionesEquipo();
}

function actualizarPaginadorHistorialVacacionesEquipo() {

    const totalRegistros =
        historialVacacionesEquipo.length;


    const totalPaginas =
        totalRegistros > 0
            ? Math.ceil(
                totalRegistros /
                registrosHistorialVacacionesEquipo
            )
            : 1;


    const lblPagina =
        document.getElementById(
            "historialEquipoPaginaActual"
        );


    const lblTotalPaginas =
        document.getElementById(
            "historialEquipoTotalPaginas"
        );


    const btnAnterior =
        document.getElementById(
            "btnHistorialEquipoAnterior"
        );


    const btnSiguiente =
        document.getElementById(
            "btnHistorialEquipoSiguiente"
        );


    if (lblPagina) {

        lblPagina.textContent =
            paginaHistorialVacacionesEquipo;
    }


    if (lblTotalPaginas) {

        lblTotalPaginas.textContent =
            totalPaginas;
    }


    if (btnAnterior) {

        btnAnterior.disabled =
            paginaHistorialVacacionesEquipo <= 1;
    }


    if (btnSiguiente) {

        btnSiguiente.disabled =
            paginaHistorialVacacionesEquipo >=
            totalPaginas;
    }
}

function cambiarPaginaHistorialVacacionesEquipo(
    direccion
) {

    const totalPaginas =
        Math.ceil(
            historialVacacionesEquipo.length /
            registrosHistorialVacacionesEquipo
        );


    const nuevaPagina =
        paginaHistorialVacacionesEquipo +
        direccion;


    if (
        nuevaPagina < 1 ||
        nuevaPagina > totalPaginas
    ) {
        return;
    }


    paginaHistorialVacacionesEquipo =
        nuevaPagina;


    renderHistorialVacacionesEquipo();
}

function initTableVacacionesEquipo() {

    tableVacacionesEquipo
        .bootstrapTable("destroy")
        .bootstrapTable({

            locale:
                cultureName,

            pagination:
                true,

            pageSize:
                10,

            pageList:
                [10, 20, 30, 50],

            paginationLoop:
                false,

            paginationParts:
                [
                    "pageInfo",
                    "pageList"
                ],

            search:
                true,

            columns: [
                {
                    title:
                        "Empleado",

                    field:
                        "empleado",

                    align:
                        "left",

                    valign:
                        "middle",

                    sortable:
                        true
                },
                {
                    title:
                        "Acumuladas",

                    field:
                        "acumuladas",

                    align:
                        "center",

                    valign:
                        "middle",

                    sortable:
                        true,

                    formatter:
                        diasVacacionesEquipoFormatter
                },
                {
                    title:
                        "Tomadas y reservadas",

                    field:
                        "tomadas",

                    align:
                        "center",

                    valign:
                        "middle",

                    sortable:
                        true,

                    formatter:
                        diasVacacionesEquipoFormatter
                },
                {
                    title:
                        "Vencidas",

                    field:
                        "vencidas",

                    align:
                        "center",

                    valign:
                        "middle",

                    sortable:
                        true,

                    formatter:
                        diasVacacionesEquipoFormatter
                },
                {
                    title: "Tomadas a futuro",
                    field: "futuras",
                    align: "center",
                    valign: "middle",
                    sortable: true,
                    formatter: diasVacacionesEquipoFormatter
                },
                {
                    title:
                        "Saldo actual",

                    field:
                        "saldo",

                    align:
                        "center",

                    valign:
                        "middle",

                    sortable:
                        true,

                    formatter:
                        saldoVacacionesEquipoFormatter
                },
                {
                    title: "Acciones",
                    field: "acciones",
                    align: "center",
                    valign: "middle",
                    clickToSelect: false,
                    formatter: accionesVacacionesEquipoFormatter,
                    events: window.accionesVacacionesEquipoEvents
                }
            ]
        });
}

function diasVacacionesEquipoFormatter(
    value
) {

    const dias =
        Number(
            value ?? 0
        );

    return `
            <span>
                ${dias.toFixed(2)} días
            </span>
        `;
}


function saldoVacacionesEquipoFormatter(
    value
) {

    const dias =
        Number(
            value ?? 0
        );

    return `
            <span class="fw-bold">
                ${dias.toFixed(2)} días
            </span>
        `;
}

function refrescarTablasVacaciones() {
    if (table && table.length) {
        table.bootstrapTable('refresh');
    }

    if (tableSolicitudesAutorizar && tableSolicitudesAutorizar.length) {
        tableSolicitudesAutorizar.bootstrapTable('refresh');
    }
}

function aprobarJefeDirectoVacacion(idSolicitud) {
    $.ajax({
        url: `/ERP/Vacaciones?handler=AprobarJefeDirecto&idSolicitud=${idSolicitud}`,
        type: "POST",

        headers: {
            "RequestVerificationToken":
                $('input[name="__RequestVerificationToken"]').val()
        },

        success: function(resp) {
            if (resp.tieneError) {
                showError(
                    "Vacaciones",
                    resp.mensaje
                );

                return;
            }

            showSuccess(
                "Vacaciones",
                resp.mensaje
            );

            refrescarTablasVacaciones();
            cargarVacacionesTomadas();
            cargarResumenVacaciones();
            cargarAvisoVacacionesPorVencer();
        },

        error: function() {
            showError(
                "Vacaciones",
                "No se pudo aprobar la solicitud."
            );
        }
    });
}

function abrirEditarVacacion(row) {
    const modal =
        new bootstrap.Modal(
            document.getElementById(
                "dlgEditarVacacion"
            )
        );

    $("#editValidationSummary").html("");

    $("#editSolicitudId").val(
        row.id || ""
    );

    if (
        row.fechaInicio &&
        row.fechaInicio.includes("/")
    ) {
        const [dia, mes, anio] =
            row.fechaInicio.split("/");

        $("#editFechaInicio").val(
            `${anio}-${mes.padStart(2, "0")}-${dia.padStart(2, "0")}`
        );
    } else {
        $("#editFechaInicio").val("");
    }

    if (
        row.fechaFin &&
        row.fechaFin.includes("/")
    ) {
        const [dia, mes, anio] =
            row.fechaFin.split("/");

        $("#editFechaFin").val(
            `${anio}-${mes.padStart(2, "0")}-${dia.padStart(2, "0")}`
        );
    } else {
        $("#editFechaFin").val("");
    }

    $("#editComentarioEmpleado").val(
        row.comentarioEmpleado || ""
    );

    calcularDiasEditarVacacion();

    modal.show();
}

function calcularDiasEditarVacacion() {
    const inicioInput =
        $("#editFechaInicio").val();

    const finInput =
        $("#editFechaFin").val();

    const inicio =
        crearFechaLocal(inicioInput);

    const fin =
        crearFechaLocal(finInput);

    if (
        !inicio ||
        !fin ||
        isNaN(inicio.getTime()) ||
        isNaN(fin.getTime()) ||
        fin < inicio
    ) {
        $("#editDiasSolicitadosTexto").text("0");

        return;
    }

    let totalDias = 0;

    const fecha =
        new Date(inicio);

    while (fecha <= fin) {
        const diaSemana =
            fecha.getDay();

        if (
            diaSemana !== 0 &&
            diaSemana !== 6
        ) {
            totalDias++;
        }

        fecha.setDate(
            fecha.getDate() + 1
        );
    }

    $("#editDiasSolicitadosTexto").text(
        totalDias
    );
}

function guardarEdicionVacacion() {
    $.ajax({
        url:
            "/ERP/Vacaciones?handler=EditarSolicitud",

        type:
            "POST",

        headers: {
            "RequestVerificationToken":
                $('input[name="__RequestVerificationToken"]').val()
        },

        data: {
            "InputEditarSolicitud.Id":
                $("#editSolicitudId").val(),

            "InputEditarSolicitud.FechaInicio":
                $("#editFechaInicio").val(),

            "InputEditarSolicitud.FechaFin":
                $("#editFechaFin").val(),

            "InputEditarSolicitud.ComentarioEmpleado":
                $("#editComentarioEmpleado").val()
        },

        success: function(resp) {
            if (resp.tieneError) {
                showError(
                    "Editar Vacación",
                    resp.mensaje
                );

                return;
            }

            bootstrap.Modal
                .getInstance(
                    document.getElementById(
                        "dlgEditarVacacion"
                    )
                )
                ?.hide();

            showSuccess(
                "Editar Vacación",
                resp.mensaje
            );

            refrescarTablasVacaciones();
            cargarVacacionesTomadas();
            cargarResumenVacaciones();
            cargarAvisoVacacionesPorVencer();
        },

        error: function() {
            showError(
                "Editar Vacación",
                "No se pudo guardar la edición."
            );
        }
    });
}

function verDetalleVacacion(id) {
    $.get(
        `/ERP/Vacaciones?handler=DetalleVacacion&id=${id}`,

        function(resp) {
            if (resp.tieneError) {
                showError(
                    "Vacaciones",
                    resp.mensaje
                );

                return;
            }

            $("#detVacEmpleado").text(
                resp.empleado || ""
            );

            $("#detVacEstado").text(
                resp.estado || ""
            );

            $("#detVacFechaSolicitud").text(
                resp.fechaSolicitud || ""
            );

            $("#detVacAutorizador").text(
                resp.autorizador || ""
            );

            $("#detVacFechaInicio").text(
                resp.fechaInicio || ""
            );

            $("#detVacFechaFin").text(
                resp.fechaFin || ""
            );

            $("#detVacDias").text(
                resp.diasSolicitados || ""
            );

            $("#detVacComentario").text(
                resp.comentario || ""
            );

            const contenedor =
                $("#detalleAccionesVacacion");

            contenedor.empty();

            if (resp.puedeAprobarJefe) {
                contenedor.append(`
                    <button type="button"
                            class="btn btn-secondary"
                            onclick="aprobarJefeDirectoVacacion(${resp.id})">
                        Aprobar jefe directo
                    </button>

                    <button type="button"
                            class="btn btn-outline-danger"
                            onclick="rechazarJefeDirectoVacacion(${resp.id})">
                        Rechazar jefe directo
                    </button>
                `);
            }

            if (resp.puedeAprobarTH) {
                contenedor.append(`
                    <button type="button"
                            class="btn btn-success"
                            onclick="aprobarTHVacacion(${resp.id})">
                        Aprobar TH
                    </button>

                    <button type="button"
                            class="btn btn-outline-danger"
                            onclick="rechazarTHVacacion(${resp.id})">
                        Rechazar TH
                    </button>
                `);
            }

            new bootstrap.Modal(
                document.getElementById(
                    "modalDetalleVacacion"
                )
            ).show();
        }
    );
}

function rechazarJefeDirectoVacacion(idSolicitud) {
    $.ajax({
        url:
            `/ERP/Vacaciones?handler=RechazarJefeDirecto&idSolicitud=${idSolicitud}`,

        type:
            "POST",

        headers: {
            "RequestVerificationToken":
                $('input[name="__RequestVerificationToken"]').val()
        },

        success: function(resp) {
            if (resp.tieneError) {
                showError(
                    "Vacaciones",
                    resp.mensaje
                );

                return;
            }

            showSuccess(
                "Vacaciones",
                resp.mensaje
            );

            refrescarTablasVacaciones();
            cargarVacacionesTomadas();
            cargarResumenVacaciones();
            cargarAvisoVacacionesPorVencer();
        },

        error: function() {
            showError(
                "Vacaciones",
                "No se pudo rechazar la solicitud."
            );
        }
    });
}

function aprobarTHVacacion(idSolicitud) {
    $.ajax({
        url:
            `/ERP/Vacaciones?handler=AprobarTH&idSolicitud=${idSolicitud}`,

        type:
            "POST",

        headers: {
            "RequestVerificationToken":
                $('input[name="__RequestVerificationToken"]').val()
        },

        success: function(resp) {
            if (resp.tieneError) {
                showError(
                    "Vacaciones",
                    resp.mensaje
                );

                return;
            }

            showSuccess(
                "Vacaciones",
                resp.mensaje
            );

            refrescarTablasVacaciones();
            cargarVacacionesTomadas();
            cargarResumenVacaciones();
            cargarAvisoVacacionesPorVencer();
        },

        error: function() {
            showError(
                "Vacaciones",
                "No se pudo aprobar la solicitud en TH."
            );
        }
    });
}

function rechazarTHVacacion(idSolicitud) {
    $.ajax({
        url:
            `/ERP/Vacaciones?handler=RechazarTH&idSolicitud=${idSolicitud}`,

        type:
            "POST",

        headers: {
            "RequestVerificationToken":
                $('input[name="__RequestVerificationToken"]').val()
        },

        success: function(resp) {
            if (resp.tieneError) {
                showError(
                    "Vacaciones",
                    resp.mensaje
                );

                return;
            }

            showSuccess(
                "Vacaciones",
                resp.mensaje
            );

            refrescarTablasVacaciones();
            cargarVacacionesTomadas();
            cargarResumenVacaciones();
            cargarAvisoVacacionesPorVencer();
        },

        error: function() {
            showError(
                "Vacaciones",
                "No se pudo rechazar la solicitud en TH."
            );
        }
    });
}

function initSolicitudVacacionesDialog(action, row) {
    let fechaInicioField =
        document.getElementById(
            "inpFechaInicio"
        );

    let fechaFinField =
        document.getElementById(
            "inpFechaFin"
        );

    let comentarioField =
        document.getElementById(
            "inpComentarioEmpleado"
        );

    let empleadoIdField =
        document.getElementById(
            "inpEmpleadoId"
        );

    let btnGuardar =
        document.getElementById(
            "dlgSolicitudVacacionesBtnGuardar"
        );

    let dlgTitle =
        document.getElementById(
            "dlgSolicitudVacacionesTitle"
        );

    let summaryContainer =
        document.getElementById(
            "saveValidationSummary"
        );

    let diasSolicitadosTexto =
        document.getElementById(
            "diasSolicitadosTexto"
        );


    // =====================================================
    // BORRADOR AUTOMÁTICO
    // =====================================================

    const formSolicitud =
        document.getElementById(
            "theFormS"
        );


    // Si IntranetDrafts restauró información de una solicitud nueva,
    // conservamos los valores recuperados al abrir nuevamente el modal.
    const conservarBorrador =
        action === NUEVO &&
        formSolicitud &&
        formSolicitud.dataset.draftRestored === "true";


    summaryContainer.innerHTML = "";


    // =====================================================
    // LIMPIEZA NORMAL
    // =====================================================

    if (!conservarBorrador) {

        fechaInicioField.value = "";
        fechaFinField.value = "";
        comentarioField.value = "";

        diasSolicitadosTexto.innerText =
            "0";

        summaryContainer.innerHTML =
            "";


        // Vacaciones anticipadas
        $("#chkVacacionesAnticipadas")
            .prop(
                "checked",
                false
            );

        $("#rowAvisoVacacionesAnticipadas")
            .addClass(
                "d-none"
            );


        // Vacaciones siguiente periodo
        $("#chkVacacionesSiguientePeriodo")
            .prop(
                "checked",
                false
            );

        $("#rowAvisoVacacionesSiguientePeriodo")
            .addClass(
                "d-none"
            );

    } else {

        // El motor de borradores ya restauró los campos.
        // Solo reconstruimos el estado visual.

        toggleVacacionesAnticipadasAviso();

        toggleVacacionesSiguientePeriodoAviso();

        calcularDiasSolicitados();
    }


    // =====================================================
    // RESUMEN
    // =====================================================

    diasDisponiblesActuales =
        0;

    cargarResumenVacaciones();

    obtenerDiasDisponibles();


    // =====================================================
    // MODO MODAL
    // =====================================================

    switch (action) {

        case NUEVO:

            dlgTitle.innerHTML =
                "Nueva Solicitud de Vacaciones";

            fechaInicioField
                .removeAttribute(
                    "disabled"
                );

            fechaFinField
                .removeAttribute(
                    "disabled"
                );

            comentarioField
                .removeAttribute(
                    "disabled"
                );

            btnGuardar
                .removeAttribute(
                    "disabled"
                );

            break;


        case EDITAR:

            dlgTitle.innerHTML =
                "Editar Solicitud de Vacaciones";

            fechaInicioField
                .removeAttribute(
                    "disabled"
                );

            fechaFinField
                .removeAttribute(
                    "disabled"
                );

            comentarioField
                .removeAttribute(
                    "disabled"
                );

            btnGuardar
                .removeAttribute(
                    "disabled"
                );

            break;


        default:

            dlgTitle.innerHTML =
                "Ver Solicitud de Vacaciones";

            fechaInicioField
                .setAttribute(
                    "disabled",
                    true
                );

            fechaFinField
                .setAttribute(
                    "disabled",
                    true
                );

            comentarioField
                .setAttribute(
                    "disabled",
                    true
                );

            btnGuardar
                .setAttribute(
                    "disabled",
                    true
                );

            break;
    }


    // =====================================================
    // ASIGNAR DATOS DEL REGISTRO
    // =====================================================
    //
    // IMPORTANTE:
    // Si existe un borrador restaurado de una solicitud NUEVA,
    // no sobrescribimos esos datos.
    // =====================================================

    if (
        row &&
        !conservarBorrador
    ) {

        if (row.fechaInicio) {

            try {

                if (
                    row.fechaInicio
                        .includes("/")
                ) {

                    const [
                        dia,
                        mes,
                        anio
                    ] =
                        row.fechaInicio
                            .split("/");

                    fechaInicioField.value =
                        `${anio}-${mes.padStart(2, "0")}-${dia.padStart(2, "0")}`;

                } else {

                    const fecha =
                        new Date(
                            row.fechaInicio
                        );

                    fechaInicioField.value =
                        fecha
                            .toISOString()
                            .split("T")[0];
                }

            } catch {

                fechaInicioField.value =
                    "";
            }
        }


        if (row.fechaFin) {

            try {

                if (
                    row.fechaFin
                        .includes("/")
                ) {

                    const [
                        dia,
                        mes,
                        anio
                    ] =
                        row.fechaFin
                            .split("/");

                    fechaFinField.value =
                        `${anio}-${mes.padStart(2, "0")}-${dia.padStart(2, "0")}`;

                } else {

                    const fecha =
                        new Date(
                            row.fechaFin
                        );

                    fechaFinField.value =
                        fecha
                            .toISOString()
                            .split("T")[0];
                }

            } catch {

                fechaFinField.value =
                    "";
            }
        }


        comentarioField.value =
            row.comentario ||
            "";

        empleadoIdField.value =
            row.empleadoId ||
            "0";


        calcularDiasSolicitados();

        cargarResumenVacaciones();
    }


    // =====================================================
    // EVENTOS
    // =====================================================

    fechaInicioField.addEventListener(
        "change",
        calcularDiasSolicitados
    );

    fechaFinField.addEventListener(
        "change",
        calcularDiasSolicitados
    );


    // Mostrar modal
    dlgModal.toggle();
}

/*
function calcularDiasSolicitados() {
    const inicioInput = document.getElementById("inpFechaInicio").value;
    const finInput = document.getElementById("inpFechaFin").value;
    const output = document.getElementById("diasSolicitadosTexto");

    const inicio = new Date(inicioInput);
    const fin = new Date(finInput);

    if (!isNaN(inicio) && !isNaN(fin) && fin >= inicio) {
        let diasLaborales = 0;
        let temp = new Date(inicio);

        while (temp <= fin) {
            const dia = temp.getDay();

            if (dia !== 0 && dia !== 6) {
                diasLaborales++;
            }

            temp.setDate(temp.getDate() + 1);
        }

        output.innerText = diasLaborales;

    } else {

        output.innerText = "0";
    }
}
*/

function crearFechaLocal(valor) {
    if (!valor)
        return null;

    const partes =
        valor.split("-");

    if (partes.length !== 3)
        return null;

    const anio =
        parseInt(
            partes[0],
            10
        );

    const mes =
        parseInt(
            partes[1],
            10
        ) - 1;

    const dia =
        parseInt(
            partes[2],
            10
        );

    return new Date(
        anio,
        mes,
        dia
    );
}

function calcularDiasSolicitados() {
    const inicioInput =
        document
            .getElementById(
                "inpFechaInicio"
            )
            .value;

    const finInput =
        document
            .getElementById(
                "inpFechaFin"
            )
            .value;

    const inicio =
        crearFechaLocal(
            inicioInput
        );

    const fin =
        crearFechaLocal(
            finInput
        );

    const output =
        document.getElementById(
            "diasSolicitadosTexto"
        );

    const tdSaldo =
        document.getElementById(
            "tdSaldoTotal"
        );

    const lblDisponibles =
        document.getElementById(
            "lblDiasDisponibles"
        );


    if (
        inicio &&
        fin &&
        !isNaN(
            inicio.getTime()
        ) &&
        !isNaN(
            fin.getTime()
        ) &&
        fin >= inicio
    ) {

        let totalDias =
            0;

        const fecha =
            new Date(
                inicio
            );

        while (fecha <= fin) {

            const diaSemana =
                fecha.getDay();

            // 0 = Domingo
            // 6 = Sábado
            if (
                diaSemana !== 0 &&
                diaSemana !== 6
            ) {
                totalDias++;
            }

            fecha.setDate(
                fecha.getDate() + 1
            );
        }


        const restante =
            Math.max(
                diasDisponiblesActuales -
                totalDias,
                0
            );


        const esAnticipada =
            $("#chkVacacionesAnticipadas")
                .length > 0 &&
            $("#chkVacacionesAnticipadas")
                .is(":checked");


        const esSiguientePeriodo =
            $("#chkVacacionesSiguientePeriodo")
                .length > 0 &&
            $("#chkVacacionesSiguientePeriodo")
                .is(":checked");


        if (
            totalDias >
            diasDisponiblesActuales &&
            !esAnticipada &&
            !esSiguientePeriodo
        ) {

            output.innerHTML =
                `<span class="text-danger">` +
                `${totalDias} días ` +
                `(excede saldo disponible de ${diasDisponiblesActuales.toFixed(2)} días)` +
                `</span>`;

        } else if (
            esAnticipada
        ) {

            output.innerHTML =
                `<span class="text-warning fw-bold">` +
                `${totalDias} días (vacaciones anticipadas)` +
                `</span>`;

        } else if (
            esSiguientePeriodo
        ) {

            const diasFuturos =
                Math.max(
                    totalDias -
                    diasDisponiblesActuales,
                    0
                );


            if (
                diasFuturos > 0
            ) {

                output.innerHTML =
                    `<span class="text-warning fw-bold">` +
                    `${totalDias} días ` +
                    `(${diasFuturos.toFixed(2)} día(s) a cuenta del siguiente periodo)` +
                    `</span>`;

            } else {

                output.innerHTML =
                    `<span class="text-success fw-bold">` +
                    `${totalDias} días - tu saldo actual es suficiente` +
                    `</span>`;
            }

        } else {

            output.innerText =
                `${totalDias}`;
        }


        lblDisponibles.innerText =
            restante.toFixed(2);

        tdSaldo.innerText =
            `${restante.toFixed(2)} días`;

    } else {

        output.innerText =
            "0";

        lblDisponibles.innerText =
            diasDisponiblesActuales
                .toFixed(2);

        tdSaldo.innerText =
            `${diasDisponiblesActuales.toFixed(2)} días`;
    }
}

function toggleVacacionesAnticipadasAviso() {
    const checked =
        $("#chkVacacionesAnticipadas")
            .is(":checked");

    if (checked) {

        $("#rowAvisoVacacionesAnticipadas")
            .removeClass(
                "d-none"
            );

    } else {

        $("#rowAvisoVacacionesAnticipadas")
            .addClass(
                "d-none"
            );
    }
}

function toggleVacacionesSiguientePeriodoAviso() {
    const checked =
        $("#chkVacacionesSiguientePeriodo")
            .length > 0 &&
        $("#chkVacacionesSiguientePeriodo")
            .is(":checked");

    if (checked) {

        $("#rowAvisoVacacionesSiguientePeriodo")
            .removeClass(
                "d-none"
            );

    } else {

        $("#rowAvisoVacacionesSiguientePeriodo")
            .addClass(
                "d-none"
            );
    }
}

async function obtenerDiasDisponibles() {
    try {
        const response =
            await fetch(
                "/ERP/Vacaciones?handler=ObtenerDiasDisponibles",
                { cache: "no-store", credentials: "same-origin" }
            );

        if (!response.ok) throw new Error("No se pudo consultar el saldo.");
        const dias = await response.json();
        if (typeof dias !== "number" || !Number.isFinite(dias)) throw new Error("Saldo inválido.");
        const perfil = document.getElementById("saldoVacacionesPerfil");
        if (perfil) perfil.textContent = `${dias.toFixed(2)} día(s)`;

        diasDisponiblesActuales =
            dias;

        const lblDisponible = document.getElementById("lblDiasDisponibles");
        if (lblDisponible) lblDisponible.textContent = dias.toFixed(2);

    } catch (error) {

        console.error(
            "Error al obtener días disponibles:",
            error
        );
    }
}

function cargarResumenVacaciones() {
    doAjax(
        "/ERP/Vacaciones?handler=ResumenVacaciones",

        null,

        function(resp) {
            if (resp.error) {

                showError(
                    "Resumen",
                    resp.error
                );

                return;
            }


            document
                .getElementById(
                    "tdAcumuladas"
                )
                .innerText =
                `${resp.acumuladas.toFixed(2)} días`;


            document
                .getElementById(
                    "tdTomadas"
                )
                .innerText =
                `${resp.tomadas.toFixed(2)} días (reservados: ${Number(resp.reservadas || 0).toFixed(2)})`;


            document
                .getElementById(
                    "tdVencidas"
                )
                .innerText =
                `${(resp.vencidas || 0).toFixed(2)} días`;


            document
                .getElementById(
                    "tdFuturas"
                )
                .innerText =
                `${(resp.futuras || 0).toFixed(2)} días`;


            document
                .getElementById(
                    "tdSaldoTotal"
                )
                .innerText =
                `${resp.saldo.toFixed(2)} días`;


            document
                .getElementById(
                    "lblDiasDisponibles"
                )
                .innerText =
                `${resp.saldo.toFixed(2)}`;


            diasDisponiblesActuales =
                resp.saldo;
        },

        function(error) {
            console.error(
                "Error al cargar resumen:",
                error
            );
        },

        {
            type: "GET"
        }
    );
}

function onBuscarClick() {
    let btnBuscar =
        document.getElementById(
            "btnBuscar"
        );

    let selEmpleado =
        document.getElementById(
            "inpFiltroEmpleado"
        );

    let selAutorizador =
        document.getElementById(
            "inpFiltroAutorizador"
        );

    let selEstado =
        document.getElementById(
            "inpFiltroEstado"
        );

    let inpFechaInicio =
        document.getElementById(
            "inpFiltroFechaInicio"
        );

    let inpFechaFin =
        document.getElementById(
            "inpFiltroFechaFin"
        );


    let oParams = {

        empleado:
            selEmpleado.value
                .trim() ||
            null,

        autorizador:
            selAutorizador.value
                .trim() ||
            null,

        estado:
            selEstado.value === ""
                ? null
                : parseInt(
                    selEstado.value
                ),

        fechaInicioDesde:
            inpFechaInicio.value ||
            null,

        fechaFinHasta:
            inpFechaFin.value ||
            null
    };


    doAjax(
        "/ERP/Vacaciones/FiltrarVacaciones",

        oParams,

        function(resp) {

            if (resp.tieneError) {

                if (
                    Array.isArray(
                        resp.errores
                    ) &&
                    resp.errores.length > 0
                ) {

                    let summary =
                        resp.errores
                            .map(
                                error =>
                                    `<li>${error}</li>`
                            )
                            .join("");

                    saveValidationSummary.innerHTML =
                        `<ul>${summary}</ul>`;
                }

                showError(
                    btnBuscar.innerHTML,
                    resp.mensaje
                );

                return;
            }

            table.bootstrapTable(
                'load',
                responseHandler(
                    resp.datos
                )
            );
        },

        function(error) {
            showError(
                "Error",
                error
            );
        },

        postOptions
    );


    // limpia filtros tras buscar
    document
        .querySelectorAll(
            "#filtros .form-control, #filtros .form-select"
        )
        .forEach(
            function(e) {
                e.value =
                    "";
            }
        );
}

$(document).ready(
    function() {

        autoCompletar(
            "#inpFiltroEmpleado"
        );

        autoCompletar(
            "#inpFiltroAutorizador"
        );
    }
);

function onGuardarClick() {
    $("#theFormS")
        .validate();

    let valid =
        $("#theFormS")
            .valid();

    if (!valid) {
        return;
    }


    let btnClose =
        document.getElementById(
            "dlgSolicitudVacacionesBtnCancelar"
        );


    let fechaInicio =
        document.getElementById(
            "inpFechaInicio"
        ).value;


    let fechaFin =
        document.getElementById(
            "inpFechaFin"
        ).value;


    let comentario =
        document.getElementById(
            "inpComentarioEmpleado"
        ).value;


    let empleadoId =
        document.getElementById(
            "inpEmpleadoId"
        ).value;


    let dlgTitle =
        document.getElementById(
            "dlgSolicitudVacacionesTitle"
        );


    let summaryContainer =
        document.getElementById(
            "saveValidationSummary"
        );


    summaryContainer.innerHTML =
        "";


    let oParams = {

        InputSolicitud: {

            FechaInicio:
                fechaInicio,

            FechaFin:
                fechaFin,

            ComentarioEmpleado:
                comentario,

            EmpleadoId:
                parseInt(
                    empleadoId
                ),


            EsVacacionAnticipada:
                $("#chkVacacionesAnticipadas")
                    .length > 0 &&
                $("#chkVacacionesAnticipadas")
                    .is(":checked"),


            EsVacacionSiguientePeriodo:
                $("#chkVacacionesSiguientePeriodo")
                    .length > 0 &&
                $("#chkVacacionesSiguientePeriodo")
                    .is(":checked")
        }
    };


    doAjax(
        "/ERP/Vacaciones/GuardarSolicitud",

        oParams,

        function(resp) {

            if (resp.tieneError) {

                if (
                    Array.isArray(
                        resp.errores
                    ) &&
                    resp.errores.length >= 1
                ) {

                    let summary =
                        ``;

                    resp.errores.forEach(
                        function(error) {

                            summary +=
                                `<li>${error}</li>`;
                        }
                    );


                    summaryContainer.innerHTML +=
                        `<ul>${summary}</ul>`;
                }


                showError(
                    dlgTitle.innerHTML,
                    resp.mensaje
                );

                return;
            }


            // =====================================================
            // BORRAR BORRADOR DESPUÉS DEL GUARDADO EXITOSO
            // =====================================================

            if (
                window.IntranetDrafts &&
                typeof window.IntranetDrafts.clearById ===
                "function"
            ) {

                window.IntranetDrafts
                    .clearById(
                        "theFormS"
                    );
            }


            // =====================================================
            // CERRAR MODAL
            // =====================================================

            let modalElement =
                document.getElementById(
                    'dlgVacacionesSolicitud'
                );

            let modalInstance =
                bootstrap.Modal
                    .getInstance(
                        modalElement
                    );

            if (modalInstance) {
                modalInstance.hide();
            }


            // =====================================================
            // LIMPIAR CAMPOS
            // =====================================================

            document
                .getElementById(
                    "inpFechaInicio"
                )
                .value =
                "";

            document
                .getElementById(
                    "inpFechaFin"
                )
                .value =
                "";

            document
                .getElementById(
                    "inpComentarioEmpleado"
                )
                .value =
                "";

            document
                .getElementById(
                    "diasSolicitadosTexto"
                )
                .innerText =
                "0";


            $("#chkVacacionesAnticipadas")
                .prop(
                    "checked",
                    false
                );

            $("#rowAvisoVacacionesAnticipadas")
                .addClass(
                    "d-none"
                );


            $("#chkVacacionesSiguientePeriodo")
                .prop(
                    "checked",
                    false
                );

            $("#rowAvisoVacacionesSiguientePeriodo")
                .addClass(
                    "d-none"
                );


            // =====================================================
            // REFRESCAR TABLA
            // =====================================================

            document
                .querySelector(
                    "[name='refresh']"
                )
                .click();


            // =====================================================
            // MENSAJE
            // =====================================================

            showSuccess(
                dlgTitle.innerHTML,
                resp.mensaje
            );


            // =====================================================
            // REFRESCAR RESUMEN
            // =====================================================

            setTimeout(
                () => {

                    obtenerDiasDisponibles();

                    cargarResumenVacaciones();

                    cargarVacacionesTomadas();

                    cargarAvisoVacacionesPorVencer();

                },
                300
            );
        },

        function(error) {

            showError(
                "Error",
                error
            );
        },

        postOptions
    );
}

async function cargarPoliticaVacaciones(
    tipoVacacion = "Legales"
) {
    try {

        const response =
            await fetch(
                `/ERP/Vacaciones?handler=PoliticaVacaciones&tipoVacacion=${encodeURIComponent(tipoVacacion)}`
            );


        const data =
            await response.json();


        const tbody =
            document.getElementById(
                "tbodyPoliticasVacaciones"
            );


        const lblNombrePolitica =
            document.getElementById(
                "lblNombrePolitica"
            );


        if (
            !tbody ||
            !lblNombrePolitica
        ) {
            return;
        }


        tbody.innerHTML =
            "";


        if (data.error) {

            lblNombrePolitica.innerText =
                "Sin política";


            tbody.innerHTML =
                `<tr>
                    <td colspan="4"
                        class="text-center text-danger">
                        ${data.mensaje}
                    </td>
                </tr>`;


            return;
        }


        lblNombrePolitica.innerText =
            data.nombre;


        if (
            !data.detalles ||
            data.detalles.length === 0
        ) {

            tbody.innerHTML =
                `<tr>
                    <td colspan="4"
                        class="text-center text-muted">
                        No hay renglones configurados para esta política.
                    </td>
                </tr>`;

            return;
        }


        data.detalles.forEach(
            item => {

                const row =
                    document.createElement(
                        "tr"
                    );


                row.innerHTML = `
                    <td>
                        ${parseFloat(item.aniosAntiguedad).toFixed(1)}
                    </td>

                    <td>
                        ${parseFloat(item.diasVacaciones).toFixed(1).replace('.0', '')}
                    </td>

                    <td>
                        ${parseFloat(item.primaVacacional).toFixed(2)}
                    </td>

                    <td>
                        ${parseFloat(item.diasAguinaldo).toFixed(1).replace('.0', '')}
                    </td>
                `;


                tbody.appendChild(
                    row
                );
            }
        );


    } catch (error) {

        console.error(
            "Error al cargar política de vacaciones:",
            error
        );


        const tbody =
            document.getElementById(
                "tbodyPoliticasVacaciones"
            );


        const lblNombrePolitica =
            document.getElementById(
                "lblNombrePolitica"
            );


        if (tbody) {

            tbody.innerHTML =
                `<tr>
                    <td colspan="4"
                        class="text-center text-danger">
                        Error al cargar la política.
                    </td>
                </tr>`;
        }


        if (lblNombrePolitica) {

            lblNombrePolitica.innerText =
                "Error";
        }
    }
}

document.addEventListener(
    "DOMContentLoaded",

    function() {

        const selTipoPolitica =
            document.getElementById(
                "selTipoPolitica"
            );


        const modalVerPoliticas =
            document.getElementById(
                "modalVerPoliticas"
            );


        if (modalVerPoliticas) {

            modalVerPoliticas
                .addEventListener(
                    "shown.bs.modal",

                    function() {

                        const tipo =
                            selTipoPolitica
                                ? selTipoPolitica.value
                                : "Legales";


                        cargarPoliticaVacaciones(
                            tipo
                        );
                    }
                );
        }


        if (selTipoPolitica) {

            selTipoPolitica
                .addEventListener(
                    "change",

                    function() {

                        cargarPoliticaVacaciones(
                            this.value
                        );
                    }
                );
        }
    }
);

function cargarVacacionesAcumuladas() {
    fetch(
        "/ERP/Vacaciones/VacacionesAcumuladas"
    )
        .then(
            resp =>
                resp.json()
        )
        .then(
            data => {

                const tbody =
                    document.getElementById(
                        "tbodyVacAcumuladas"
                    );


                tbody.innerHTML =
                    "";


                if (data.error) {

                    tbody.innerHTML =
                        `<tr>
                            <td colspan="6"
                                class="text-center text-danger">
                                ${data.error}
                            </td>
                        </tr>`;

                    return;
                }


                const lista =
                    Array.isArray(
                        data
                    )
                        ? data
                        : (
                            data.datos ||
                            data.data ||
                            data.lista ||
                            []
                        );


                if (
                    !lista ||
                    lista.length === 0
                ) {

                    tbody.innerHTML =
                        `<tr>
                            <td colspan="6"
                                class="text-center text-muted">
                                No hay vacaciones acumuladas
                            </td>
                        </tr>`;

                    return;
                }


                lista.forEach(
                    item => {

                        const row =
                            document.createElement(
                                "tr"
                            );


                        row.innerHTML = `
                            <td>
                                ${item.fecha
                                ? new Date(item.fecha).toLocaleDateString()
                                : ""}
                            </td>

                            <td>
                                ${Number(item.numeroDias || 0).toFixed(2)} días
                            </td>

                            <td>
                                ${item.tipo || ""}
                            </td>

                            <td>
                                ${item.vencimiento
                                ? new Date(item.vencimiento).toLocaleDateString()
                                : ""}
                            </td>

                            <td>
                                ${item.periodo || ""}
                            </td>

                            <td>-</td>
                        `;


                        tbody.appendChild(
                            row
                        );
                    }
                );
            }
        )
        .catch(
            err => {

                console.error(
                    "Error al cargar vacaciones acumuladas:",
                    err
                );


                document
                    .getElementById(
                        "tbodyVacAcumuladas"
                    )
                    .innerHTML =
                    `<tr>
                        <td colspan="6"
                            class="text-center text-danger">
                            Error al cargar los datos
                        </td>
                    </tr>`;
            }
        );
}

function cargarVacacionesTomadas() {
    fetch(
        "/ERP/Vacaciones?handler=VacacionesTomadas"
    )
        .then(
            resp =>
                resp.json()
        )
        .then(
            data => {

                const tbody =
                    document.getElementById(
                        "tbodyVacacionesTomadas"
                    );


                tbody.innerHTML =
                    "";


                if (data.error) {

                    tbody.innerHTML =
                        `<tr>
                            <td colspan="6"
                                class="text-center text-danger">
                                ${data.error}
                            </td>
                        </tr>`;

                    return;
                }


                if (
                    data.length === 0
                ) {

                    tbody.innerHTML =
                        `<tr>
                            <td colspan="6"
                                class="text-center text-muted">
                                No hay vacaciones tomadas.
                            </td>
                        </tr>`;

                    return;
                }


                data.forEach(
                    vac => {

                        const row =
                            document.createElement(
                                "tr"
                            );


                        row.innerHTML = `
                            <td>${vac.inicio}</td>
                            <td>${vac.fin}</td>
                            <td>${vac.dias} días</td>
                            <td>${vac.tipo}</td>
                            <td>${vac.estado}</td>
                            <td>-</td>
                        `;


                        tbody.appendChild(
                            row
                        );
                    }
                );
            }
        )
        .catch(
            err => {

                console.error(
                    "Error al cargar vacaciones tomadas:",
                    err
                );


                document
                    .getElementById(
                        "tbodyVacacionesTomadas"
                    )
                    .innerHTML =
                    `<tr>
                        <td colspan="6"
                            class="text-center text-danger">
                            Error al cargar los datos
                        </td>
                    </tr>`;
            }
        );
}

/*
function onAutorizarVacacionesClick() {
    var selectedRow = $("input[type='checkbox']:checked").closest("tr");

    if (selectedRow.length === 0) {
        var modal = new bootstrap.Modal(document.getElementById("modalAlerta"));
        modal.show();
        return;
    }

    var solicitudId = selectedRow.find("td").eq(1).text().trim();

    $("#modalSolicitudId").val(solicitudId);

    var modal = new bootstrap.Modal(document.getElementById("modalAutorizar"));

    modal.show();
}
*/

/*
function onAutorizarVacacionesClick() {
    var selectedRow = $("input[type='checkbox']:checked").closest("tr");

    if (selectedRow.length === 0) {
        var modal = new bootstrap.Modal(document.getElementById("modalAlerta"));
        modal.show();
        return;
    }

    var estado = selectedRow.find("td").eq(7).text().trim();

    if (estado !== "Pendiente") {
        showError(
            "Acción no permitida",
            "No puedes modificar una solicitud que ya ha sido procesada."
        );

        selectedRow
            .find("input[type='checkbox']")
            .prop("checked", false);

        return;
    }

    var solicitudId =
        selectedRow
            .find("td")
            .eq(1)
            .text()
            .trim();

    $("#modalSolicitudId")
        .val(
            solicitudId
        );

    var modal =
        new bootstrap.Modal(
            document.getElementById(
                "modalAutorizar"
            )
        );

    modal.show();
}
*/

async function cargarAsignacionVacacionesActual() {
    try {

        const response =
            await fetch(
                "/ERP/Vacaciones?handler=ObtenerAsignacionVacaciones"
            );


        const data =
            await response.json();


        if (data.error) {

            showError(
                "Asignación",
                data.mensaje
            );

            return;
        }


        const sel =
            document.getElementById(
                "selTipoAsignacionVacaciones"
            );


        if (sel) {

            sel.value =
                data.tipoAsignacion ||
                "LegalesProporcionales";
        }

    } catch (error) {

        console.error(
            "Error al cargar asignación de vacaciones:",
            error
        );
    }
}

function guardarAsignacionVacaciones() {
    const sel =
        document.getElementById(
            "selTipoAsignacionVacaciones"
        );


    const tipoAsignacion =
        sel
            ? sel.value
            : "LegalesProporcionales";


    doAjax(
        "/ERP/Vacaciones?handler=GuardarAsignacionVacaciones",

        {
            tipoAsignacion:
                tipoAsignacion
        },

        function(resp) {

            if (resp.tieneError) {

                showError(
                    "Asignación de vacaciones",
                    resp.mensaje
                );

                return;
            }


            const modalElement =
                document.getElementById(
                    "modalAsignacionVacaciones"
                );


            const modalInstance =
                bootstrap.Modal
                    .getInstance(
                        modalElement
                    );


            if (modalInstance) {

                modalInstance.hide();
            }


            cargarResumenVacaciones();

            obtenerDiasDisponibles();

            cargarVacacionesAcumuladas();

            cargarAvisoVacacionesPorVencer();


            showSuccess(
                "Asignación de vacaciones",
                resp.mensaje
            );
        },

        function(error) {

            showError(
                "Error",
                error
            );
        },

        postOptions
    );
}

$(document).ready(
    function() {

        $('#tableVacaciones tbody tr')
            .each(
                function() {

                    var estado =
                        $(this)
                            .find("td")
                            .eq(7)
                            .text()
                            .trim();


                    if (
                        estado ===
                        "Aprobado" ||
                        estado ===
                        "Rechazado"
                    ) {

                        $(this)
                            .find(
                                'input[type="checkbox"]'
                            )
                            .prop(
                                "disabled",
                                true
                            );


                        $(this)
                            .addClass(
                                'table-secondary'
                            );
                    }
                }
            );
    }
);

/*
function enviarAccionSolicitud(estado) {
    var id = $("#modalSolicitudId").val();
    var autorizar = estado === "Aprobado";

    doAjax(
        "/ERP/Vacaciones?handler=AutorizarSolicitud",
        {
            idSolicitud: parseInt(id),
            autorizar: autorizar
        },

        function (resp) {

            $("#modalAutorizar")
                .modal("hide");

            mostrarConfirmacion(
                autorizar
                    ? "La solicitud fue autorizada exitosamente."
                    : "La solicitud fue rechazada correctamente."
            );
        },

        function (error) {

            console.error(
                "Error al procesar:",
                error
            );

            showError(
                "Error",
                "No se pudo procesar la solicitud."
            );
        },

        postOptions
    );
}
*/

function mostrarConfirmacion(mensaje) {
    $("#modalConfirmacion")
        .remove();


    var modalHtml = `
        <div class="modal fade"
             id="modalConfirmacion"
             tabindex="-1"
             aria-hidden="true">

            <div class="modal-dialog modal-dialog-centered">

                <div class="modal-content">

                    <div class="modal-header bg-success text-white">

                        <h5 class="modal-title">
                            Confirmación
                        </h5>

                        <button type="button"
                                class="btn-close"
                                data-bs-dismiss="modal">
                        </button>

                    </div>

                    <div class="modal-body">

                        <p>${mensaje}</p>

                    </div>

                    <div class="modal-footer">

                        <button class="btn btn-primary"
                                data-bs-dismiss="modal"
                                onclick="location.reload()">
                            Aceptar
                        </button>

                    </div>

                </div>

            </div>

        </div>`;


    $("body")
        .append(
            modalHtml
        );


    var confirmModal =
        new bootstrap.Modal(
            document.getElementById(
                "modalConfirmacion"
            )
        );


    confirmModal.show();
}

$(document).ready(
    function() {

        $('#tableVacaciones')
            .on(
                'post-body.bs.table',

                function() {

                    $('#tableVacaciones tbody tr')
                        .each(
                            function() {

                                var estado =
                                    $(this)
                                        .find("td")
                                        .eq(7)
                                        .text()
                                        .trim();


                                if (
                                    estado ===
                                    "Aprobado" ||
                                    estado ===
                                    "Rechazado"
                                ) {

                                    $(this)
                                        .find(
                                            'input[type="checkbox"]'
                                        )
                                        .prop(
                                            "disabled",
                                            true
                                        );


                                    $(this)
                                        .addClass(
                                            'table-secondary'
                                        );
                                }
                            }
                        );
                }
            );
    }
);

document.addEventListener(
    "DOMContentLoaded",

    function() {

        const selTipoPolitica =
            document.getElementById(
                "selTipoPolitica"
            );


        if (selTipoPolitica) {

            selTipoPolitica
                .addEventListener(
                    "change",

                    function() {

                        const tipo =
                            this.value;


                        const titulo =
                            document.querySelector(
                                "#modalVerPoliticas h5.mb-3.text-primary"
                            );


                        if (titulo) {

                            titulo.textContent =
                                tipo ===
                                    "Anuales"
                                    ? "Política Anual"
                                    : "Legal 2023";
                        }
                    }
                );
        }
    }
);

document.addEventListener(
    "DOMContentLoaded",

    function() {

        const editFechaInicio =
            document.getElementById(
                "editFechaInicio"
            );


        const editFechaFin =
            document.getElementById(
                "editFechaFin"
            );


        if (editFechaInicio) {

            editFechaInicio
                .addEventListener(
                    "change",
                    calcularDiasEditarVacacion
                );
        }


        if (editFechaFin) {

            editFechaFin
                .addEventListener(
                    "change",
                    calcularDiasEditarVacacion
                );
        }
    }
);

function exportarDetalleVacaciones() {
    window.location.href =
        "/ERP/Vacaciones?handler=ExportarDetalleVacaciones";
}

function exportarHistorialVacacionesUsuarios() {
    window.location.href =
        "/ERP/Vacaciones?handler=ExportarHistorialVacacionesUsuarios";
}

// Solo mostrar avisos explícitamente autorizados por el servidor.
let versionAvisoVacacionesPorVencer = 0;

function cargarAvisoVacacionesPorVencer() {
    const version = ++versionAvisoVacacionesPorVencer;
    const fila = $("#rowAvisoVacacionesPorVencer");
    const alerta = fila.find(".alert");

    fila.addClass("d-none");
    alerta.empty();

    return $.ajax({
        url: "/ERP/Vacaciones?handler=AvisoVacacionesPorVencer",
        method: "GET",
        cache: false,
        dataType: "json"
    }).done(function(resp) {
        if (version !== versionAvisoVacacionesPorVencer) return;

        if (!resp || resp.mostrar !== true ||
            !Number.isFinite(Number(resp.dias)) || Number(resp.dias) <= 0 ||
            typeof resp.mensaje !== "string" || !resp.mensaje.trim()) {
            return;
        }

        alerta.append($("<i>").addClass("bi bi-exclamation-triangle-fill me-2"));
        alerta.append(document.createTextNode(resp.mensaje));
        fila.removeClass("d-none");
    }).fail(function() {
        if (version !== versionAvisoVacacionesPorVencer) return;
        fila.addClass("d-none");
        alerta.empty();
    });
}

function onCerrarClick() {
    // Removes validation from input-fields
    $('.input-validation-error')
        .addClass(
            'input-validation-valid'
        );

    $('.input-validation-error')
        .removeClass(
            'input-validation-error'
        );


    // Removes validation message after input-fields
    $('.field-validation-error')
        .addClass(
            'field-validation-valid'
        );

    $('.field-validation-error')
        .removeClass(
            'field-validation-error'
        );


    // Removes validation summary
    $('.validation-summary-errors')
        .addClass(
            'validation-summary-valid'
        );

    $('.validation-summary-errors')
        .removeClass(
            'validation-summary-errors'
        );


    // Removes danger text from fields
    $(".text-danger")
        .children()
        .remove();
}

document
    .getElementById(
        "inpFechaInicio"
    )
    .addEventListener(
        "change",
        calcularDiasSolicitados
    );


document
    .getElementById(
        "inpFechaFin"
    )
    .addEventListener(
        "change",
        calcularDiasSolicitados
    );


function descargarLayoutVacaciones() {
    window.location.href =
        "/ERP/Vacaciones?handler=DescargarLayoutImportacionVacaciones";
}

let tokenImportacionVacaciones = null;
let importacionVacacionesEnCurso = false;

function importarVacaciones() {
    if (importacionVacacionesEnCurso) return;
    tokenImportacionVacaciones = null;
    const botonConfirmar = document.getElementById("btnGuardarImportacionVacaciones");
    if (botonConfirmar) botonConfirmar.disabled = true;
    const input =
        document.getElementById(
            "archivoImportarVacaciones"
        );


    if (
        !input ||
        !input.files ||
        input.files.length === 0
    ) {

        showError(
            "Importar vacaciones",
            "Debes seleccionar un archivo Excel."
        );

        return;
    }


    const formData =
        new FormData();


    formData.append(
        "archivoExcel",
        input.files[0]
    );


    importacionVacacionesEnCurso = true;
    input.disabled = true;
    fetch(
        "/ERP/Vacaciones?handler=ImportarVacaciones",

        {
            method:
                "POST",

            headers: {
                "RequestVerificationToken":
                    $('input[name="__RequestVerificationToken"]').val()
            },

            body:
                formData
        }
    )
        .then(
            resp =>
                resp.json()
        )

        .then(
            resp => {

                if (
                    resp.tieneError
                ) {

                    showError(
                        "Importar vacaciones",
                        resp.mensaje
                    );

                    return;
                }


                pintarResultadoImportacionVacaciones(
                    resp
                );


                const btnGuardar =
                    document.getElementById(
                        "btnGuardarImportacionVacaciones"
                    );


                tokenImportacionVacaciones = resp.datos?.tokenImportacion || null;
                if (btnGuardar) btnGuardar.disabled = !tokenImportacionVacaciones;


                if (tokenImportacionVacaciones) showSuccess("Importar vacaciones", resp.mensaje);
            }
        )

        .catch(
            () => {

                showError(
                    "Importar vacaciones",
                    "Ocurrió un error al leer el archivo."
                );
            }
        ).finally(() => { importacionVacacionesEnCurso = false; input.disabled = false; });
}

function guardarImportacionVacaciones() {
    if (importacionVacacionesEnCurso || !tokenImportacionVacaciones) return;
    const token = tokenImportacionVacaciones;
    tokenImportacionVacaciones = null;
    importacionVacacionesEnCurso = true;
    const confirmar = document.getElementById("btnGuardarImportacionVacaciones");
    if (confirmar) confirmar.disabled = true;
    fetch(
        "/ERP/Vacaciones?handler=GuardarImportacionVacaciones&tokenImportacion=" + encodeURIComponent(token),

        {
            method:
                "POST",

            headers: {
                "RequestVerificationToken":
                    $('input[name="__RequestVerificationToken"]').val()
            }
        }
    )
        .then(
            resp =>
                resp.json()
        )

        .then(
            resp => {

                if (
                    resp.tieneError
                ) {

                    showError(
                        "Guardar importación",
                        resp.mensaje
                    );

                    return;
                }


                showSuccess(
                    "Guardar importación",
                    resp.mensaje
                );


                const modalImportar =
                    document.getElementById(
                        "modalImportarVacaciones"
                    );


                const modalInstance =
                    bootstrap.Modal
                        .getInstance(
                            modalImportar
                        );


                if (modalInstance) {

                    modalInstance.hide();
                }


                const btnGuardar =
                    document.getElementById(
                        "btnGuardarImportacionVacaciones"
                    );


                if (btnGuardar) {

                    btnGuardar.disabled =
                        true;
                }


                obtenerDiasDisponibles();

                cargarResumenVacaciones();

                cargarVacacionesAcumuladas();

                cargarVacacionesTomadas();

                cargarAvisoVacacionesPorVencer();

                //abrirModalVacacionesEmpleados();
            }
        )

        .catch(
            () => {

                showError(
                    "Guardar importación",
                    "Ocurrió un error al guardar la importación."
                );
            }
        ).finally(() => { importacionVacacionesEnCurso = false; });
}

// =========================================================
// VARIABLES - SALDOS ACTUALES DE VACACIONES
// =========================================================

let vacacionesEmpleadosData = [];

let vacacionesEmpleadosFiltrados = [];

let paginaActualVacaciones = 1;

const registrosPorPaginaVacaciones = 10;

// Edición individual de saldos

let empleadoSaldoSeleccionado = null;

let guardandoAjusteVacaciones = false;
let confirmandoAjusteVacaciones = false;


// =========================================================
// ABRIR MODAL SALDOS ACTUALES DE VACACIONES
// =========================================================

async function abrirModalVacacionesEmpleados() {

    try {

        await cargarSaldosVacacionesEmpleados(false);

        cerrarEdicionSaldoVacaciones();

        const modalImportacion =
            document.getElementById(
                "modalImportarVacaciones"
            );

        const modalElement =
            document.getElementById(
                "modalVacacionesEmpleadosInfo"
            );

        if (!modalElement) {
            return;
        }

        const modal =
            bootstrap.Modal.getOrCreateInstance(
                modalElement
            );

        // Evitar ventanas modales superpuestas

        if (
            modalImportacion &&
            modalImportacion.classList.contains("show")
        ) {

            modalImportacion.addEventListener(
                "hidden.bs.modal",
                function() {
                    modal.show();
                },
                { once: true }
            );

            bootstrap.Modal
                .getOrCreateInstance(modalImportacion)
                .hide();

        } else {

            modal.show();
        }

    } catch (error) {

        console.error(
            "Error al consultar saldos de vacaciones:",
            error
        );

        showError(
            "Saldos vacaciones",
            error.message ||
            "No se pudo consultar la información."
        );
    }
}

// =========================================================
// CARGAR Y ACTUALIZAR SALDOS DE VACACIONES
// =========================================================

async function cargarSaldosVacacionesEmpleados(
    conservarBusqueda = true
) {

    const response = await fetch(
        "/ERP/Vacaciones?handler=VacacionesEmpleadosInfo",
        {
            method: "GET",
            cache: "no-store",
            credentials: "same-origin"
        }
    );

    const data = await response.json();

    if (!response.ok || !Array.isArray(data)) {

        throw new Error(
            data?.mensaje ||
            "No fue posible recuperar los saldos."
        );
    }

    vacacionesEmpleadosData = data;

    const inputBuscar =
        document.getElementById(
            "txtBuscarVacacionesEmpleado"
        );

    const paginaAnterior =
        paginaActualVacaciones;

    if (inputBuscar) {

        inputBuscar.oninput =
            filtrarVacacionesEmpleados;

        if (!conservarBusqueda) {

            inputBuscar.value = "";
        }
    }

    const texto = (inputBuscar?.value || "").trim().toLowerCase();
    vacacionesEmpleadosFiltrados = texto.length < 3
        ? [...vacacionesEmpleadosData]
        : vacacionesEmpleadosData.filter(x =>
            (x.empleado || "").toLowerCase().includes(texto) ||
            (x.email || "").toLowerCase().includes(texto));
    paginaActualVacaciones = conservarBusqueda ? paginaAnterior : 1;
    renderizarTablaVacacionesEmpleados();
}


// =========================================================
// FILTRAR POR NOMBRE O CORREO
// BUSCA A PARTIR DEL TERCER CARÁCTER
// =========================================================

function filtrarVacacionesEmpleados() {

    const input =
        document.getElementById(
            "txtBuscarVacacionesEmpleado"
        );


    if (!input)
        return;


    const texto =
        input.value
            .trim()
            .toLowerCase();


    paginaActualVacaciones =
        1;


    // =====================================================
    // VACÍO O MENOS DE 3 CARACTERES
    // =====================================================

    if (
        texto.length === 0 ||
        texto.length < 3
    ) {

        vacacionesEmpleadosFiltrados =
            [...vacacionesEmpleadosData];


        renderizarTablaVacacionesEmpleados();

        return;
    }


    // =====================================================
    // FILTRO EN TIEMPO REAL
    // =====================================================

    vacacionesEmpleadosFiltrados =
        vacacionesEmpleadosData.filter(
            x => {

                const empleado =
                    (
                        x.empleado ||
                        ""
                    )
                        .toLowerCase();


                const email =
                    (
                        x.email ||
                        ""
                    )
                        .toLowerCase();


                return (
                    empleado.includes(
                        texto
                    )
                    ||
                    email.includes(
                        texto
                    )
                );
            }
        );


    renderizarTablaVacacionesEmpleados();
}


// =========================================================
// RENDERIZAR TABLA
// =========================================================

// =========================================================
// RENDERIZAR TABLA DE SALDOS ACTUALES
// =========================================================

function renderizarTablaVacacionesEmpleados() {

    const tbody =
        document.getElementById(
            "tbodyVacacionesEmpleadosInfo"
        );

    if (!tbody) {
        return;
    }

    tbody.replaceChildren();

    const puedeEditar =
        tbody.closest("table").querySelector("thead [data-columna-acciones-vacaciones]") !== null;

    const totalRegistros =
        vacacionesEmpleadosFiltrados.length;

    const totalPaginas =
        Math.ceil(
            totalRegistros /
            registrosPorPaginaVacaciones
        );

    paginaActualVacaciones =
        Math.max(
            1,
            Math.min(
                paginaActualVacaciones,
                totalPaginas || 1
            )
        );

    const inicio =
        (paginaActualVacaciones - 1) *
        registrosPorPaginaVacaciones;

    const fin =
        inicio +
        registrosPorPaginaVacaciones;

    const registrosPagina =
        vacacionesEmpleadosFiltrados.slice(
            inicio,
            fin
        );

    // =====================================================
    // SIN RESULTADOS
    // =====================================================

    if (registrosPagina.length === 0) {

        const tr =
            document.createElement("tr");

        const td =
            document.createElement("td");

        td.colSpan =
            puedeEditar ? 7 : 6;

        td.className =
            "text-center text-muted py-3";

        td.textContent =
            "No se encontraron registros.";

        tr.appendChild(td);

        tbody.appendChild(tr);
    }

    // =====================================================
    // RESULTADOS
    // =====================================================

    registrosPagina.forEach(x => {

        const tr =
            document.createElement("tr");

        function agregarCelda(
            valor,
            clase = ""
        ) {

            const td =
                document.createElement("td");

            td.textContent =
                valor ?? "";

            if (clase) {
                td.className = clase;
            }

            tr.appendChild(td);

            return td;
        }

        // Empleado

        agregarCelda(
            x.empleado || ""
        );

        // Correo electrónico

        agregarCelda(
            x.email || ""
        );

        // Saldo disponible actual

        agregarCelda(
            Number(
                x.saldoActual || 0
            ).toFixed(2),
            "fw-bold text-primary text-center"
        );

        // Saldo base importado

        agregarCelda(
            x.saldoImportado == null ? "Sin importar" : Number(x.saldoImportado).toFixed(2),
            "text-center"
        );

        // Ajustes individuales

        const ajustes =
            Number(
                x.ajustesIndividuales || 0
            );

        let claseAjuste =
            "text-center";

        if (ajustes > 0) {

            claseAjuste +=
                " text-success fw-bold";

        } else if (ajustes < 0) {

            claseAjuste +=
                " text-danger fw-bold";

        } else {

            claseAjuste +=
                " text-muted";
        }

        agregarCelda(
            `${ajustes > 0 ? "+" : ""}${ajustes.toFixed(2)}`,
            claseAjuste
        );

        // Fecha importación

        agregarCelda(
            x.fechaImportacion || "-"
        );

        // =================================================
        // ACCIONES ADMINISTRATIVAS
        // =================================================

        if (puedeEditar) {

            const tdAcciones =
                document.createElement("td");

            tdAcciones.className =
                "text-center";

            if (x.puedeEditar === true) {

                const btnEditar =
                    document.createElement("button");

                btnEditar.type =
                    "button";

                btnEditar.className =
                    "btn btn-sm btn-outline-primary";

                btnEditar.title =
                    "Editar saldo de vacaciones";

                btnEditar.setAttribute(
                    "aria-label",
                    `Editar saldo de ${x.empleado || "colaborador"}`
                );

                btnEditar.innerHTML =
                    '<i class="bi bi-pencil-square"></i>';

                btnEditar.addEventListener(
                    "click",
                    function() {

                        abrirEdicionSaldoVacaciones(
                            x.empleadoId
                        );
                    }
                );

                tdAcciones.appendChild(
                    btnEditar
                );

            } else {

                tdAcciones.textContent = "-";
            }

            tr.appendChild(
                tdAcciones
            );
        }

        tbody.appendChild(tr);
    });

    // =====================================================
    // PAGINADOR
    // =====================================================

    renderizarPaginadorVacacionesEmpleados(
        totalPaginas
    );

    actualizarInfoPaginacionVacacionesEmpleados(
        inicio,
        registrosPagina.length,
        totalRegistros
    );
}

// =========================================================
// ABRIR EDICIÓN INDIVIDUAL
// =========================================================

function abrirEdicionSaldoVacaciones(
    empleadoId
) {

    if (guardandoAjusteVacaciones) {
        return;
    }

    const empleado =
        vacacionesEmpleadosData.find(
            x =>
                Number(x.empleadoId) ===
                Number(empleadoId)
        );

    if (!empleado ||
        empleado.puedeEditar !== true) {

        showError(
            "Editar saldo",
            "No tienes permisos para realizar este ajuste."
        );

        return;
    }

    const panel =
        document.getElementById(
            "panelEditarSaldoVacaciones"
        );

    if (!panel) {
        return;
    }

    empleadoSaldoSeleccionado =
    { ...empleado };

    $("#hdnEditarSaldoEmpleadoId")
        .val(empleado.empleadoId);

    $("#txtEditarSaldoEmpleado")
        .val(empleado.empleado || "");

    $("#txtEditarSaldoEmail")
        .val(empleado.email || "");

    $("#txtEditarSaldoAnterior")
        .val(
            Number(
                empleado.saldoActual || 0
            ).toFixed(2)
        );

    $("#txtEditarNuevoSaldo")
        .val(
            Number(
                empleado.saldoActual || 0
            ).toFixed(2)
        );

    $("#txtMotivoAjusteVacaciones")
        .val("");

    ocultarErrorAjusteVacaciones();

    actualizarContadorMotivoVacaciones();

    calcularDiferenciaSaldoVacaciones();

    panel.classList.remove("d-none");

    panel.scrollIntoView({
        behavior: "smooth",
        block: "nearest"
    });

    const nuevoSaldo =
        document.getElementById(
            "txtEditarNuevoSaldo"
        );

    nuevoSaldo.focus();

    nuevoSaldo.select();
}

// =========================================================
// CERRAR EDICIÓN INDIVIDUAL
// =========================================================

function cerrarEdicionSaldoVacaciones() {

    if (guardandoAjusteVacaciones) {
        return;
    }

    empleadoSaldoSeleccionado = null;

    $("#panelEditarSaldoVacaciones")
        .addClass("d-none");

    $("#hdnEditarSaldoEmpleadoId")
        .val("");

    $("#txtEditarSaldoEmpleado")
        .val("");

    $("#txtEditarSaldoEmail")
        .val("");

    $("#txtEditarSaldoAnterior")
        .val("");

    $("#txtEditarNuevoSaldo")
        .val("");

    $("#txtDiferenciaSaldoVacaciones")
        .val("")
        .removeClass(
            "text-success text-danger text-muted"
        );

    $("#txtMotivoAjusteVacaciones")
        .val("");

    actualizarContadorMotivoVacaciones();

    ocultarErrorAjusteVacaciones();
}

// =========================================================
// CALCULAR DIFERENCIA DE SALDO
// =========================================================

function calcularDiferenciaSaldoVacaciones() {

    const valorNuevo =
        $("#txtEditarNuevoSaldo").val();

    const inputDiferencia =
        $("#txtDiferenciaSaldoVacaciones");

    inputDiferencia.removeClass(
        "text-success text-danger text-muted"
    );

    if (
        valorNuevo === "" ||
        !empleadoSaldoSeleccionado
    ) {

        inputDiferencia.val("");

        return;
    }

    const saldoAnterior =
        Number(
            empleadoSaldoSeleccionado.saldoActual || 0
        );

    const nuevoSaldo =
        Number(valorNuevo);

    if (
        !Number.isFinite(nuevoSaldo) ||
        nuevoSaldo < 0
    ) {

        inputDiferencia.val("");

        return;
    }

    const diferencia =
        Math.round(
            (nuevoSaldo - saldoAnterior) * 100
        ) / 100;

    inputDiferencia.val(
        `${diferencia > 0 ? "+" : ""}${diferencia.toFixed(2)}`
    );

    if (diferencia > 0) {

        inputDiferencia.addClass(
            "text-success"
        );

    } else if (diferencia < 0) {

        inputDiferencia.addClass(
            "text-danger"
        );

    } else {

        inputDiferencia.addClass(
            "text-muted"
        );
    }
}

// =========================================================
// CONTADOR DE CARACTERES DEL MOTIVO
// =========================================================

function actualizarContadorMotivoVacaciones() {

    const motivo =
        $("#txtMotivoAjusteVacaciones")
            .val() || "";

    $("#lblContadorMotivoVacaciones")
        .text(
            `${motivo.length} / 500 caracteres`
        );
}

// =========================================================
// MENSAJES DE VALIDACIÓN
// =========================================================

function mostrarErrorAjusteVacaciones(
    mensaje
) {

    $("#lblErrorAjusteVacaciones")
        .text(mensaje)
        .removeClass("d-none");
}

function ocultarErrorAjusteVacaciones() {

    $("#lblErrorAjusteVacaciones")
        .text("")
        .addClass("d-none");
}

// =========================================================
// GUARDAR AJUSTE INDIVIDUAL DE VACACIONES
// =========================================================

async function guardarAjusteSaldoVacaciones() {

    if (
        guardandoAjusteVacaciones ||
        !empleadoSaldoSeleccionado
    ) {

        return;
    }

    ocultarErrorAjusteVacaciones();

    // =====================================================
    // RECUPERAR DATOS
    // =====================================================

    const empleadoId =
        Number(
            empleadoSaldoSeleccionado.empleadoId
        );

    const saldoAnterior =
        Number(
            empleadoSaldoSeleccionado.saldoActual
        );

    const valorNuevo =
        $("#txtEditarNuevoSaldo").val();

    const nuevoSaldo =
        Number(valorNuevo);

    const motivo =
        (
            $("#txtMotivoAjusteVacaciones")
                .val() || ""
        ).trim();

    // =====================================================
    // VALIDACIONES
    // =====================================================

    if (
        !Number.isInteger(empleadoId) ||
        empleadoId <= 0
    ) {

        mostrarErrorAjusteVacaciones(
            "El colaborador seleccionado no es válido."
        );

        return;
    }

    if (
        valorNuevo === "" ||
        !Number.isFinite(nuevoSaldo) ||
        nuevoSaldo < 0 ||
        nuevoSaldo > 999999
    ) {

        mostrarErrorAjusteVacaciones(
            "Debes ingresar un saldo válido mayor o igual a cero."
        );

        return;
    }

    if (
        Math.abs(
            nuevoSaldo * 100 -
            Math.round(nuevoSaldo * 100)
        ) > 0.000001
    ) {

        mostrarErrorAjusteVacaciones(
            "El saldo únicamente puede tener hasta dos decimales."
        );

        return;
    }

    if (
        nuevoSaldo === saldoAnterior
    ) {

        mostrarErrorAjusteVacaciones(
            "El nuevo saldo es igual al saldo actual."
        );

        return;
    }

    if (
        motivo.length < 5 ||
        motivo.length > 500
    ) {

        mostrarErrorAjusteVacaciones(
            "Debes indicar un motivo de entre 5 y 500 caracteres."
        );

        return;
    }

    // =====================================================
    // TOKEN ANTIFALSIFICACIÓN
    // =====================================================

    const token =
        $('input[name="__RequestVerificationToken"]')
            .first()
            .val();

    if (!token) {

        mostrarErrorAjusteVacaciones(
            "No fue posible validar la sesión. Recarga la página."
        );

        return;
    }

    // =====================================================
    // CONFIRMACIÓN
    // =====================================================

    if (confirmandoAjusteVacaciones) return;
    confirmandoAjusteVacaciones = true;
    let confirmado = false;
    try {
        confirmado = await confirmarAjusteVacacionesModal(
            empleadoSaldoSeleccionado.empleado, saldoAnterior, nuevoSaldo);
    } catch (error) {
        mostrarErrorAjusteVacaciones("No fue posible abrir la confirmación.");
        return;
    } finally {
        confirmandoAjusteVacaciones = false;
    }
    if (!confirmado) return;

    // =====================================================
    // BLOQUEAR DOBLE ENVÍO
    // =====================================================

    const btnGuardar =
        $("#btnGuardarAjusteVacaciones");

    const htmlOriginal =
        btnGuardar.html();

    guardandoAjusteVacaciones = true;

    btnGuardar
        .prop("disabled", true)
        .html(
            '<span class="spinner-border spinner-border-sm me-2"></span>' +
            'Guardando...'
        );

    $("#txtEditarNuevoSaldo")
        .prop("disabled", true);

    $("#txtMotivoAjusteVacaciones")
        .prop("disabled", true);

    // =====================================================
    // ENVIAR PETICIÓN AL BACKEND
    // =====================================================

    let ajusteGuardado = false;

    let conflictoSaldo = false;

    let mensajeResultado = "";

    let resultadoAjuste = null;

    try {

        const response =
            await fetch(
                "/ERP/Vacaciones?handler=AjustarSaldoVacaciones",
                {
                    method: "POST",

                    credentials: "same-origin",

                    headers: {

                        "Content-Type":
                            "application/json",

                        "RequestVerificationToken":
                            token
                    },

                    body: JSON.stringify({

                        empleadoId:
                            empleadoId,

                        saldoAnteriorEsperado:
                            saldoAnterior,

                        nuevoSaldo:
                            nuevoSaldo,

                        motivo:
                            motivo
                    })
                }
            );

        let data = null;

        try {

            data = await response.json();

        } catch {

            throw new Error(
                "No fue posible interpretar la respuesta del servidor. " +
                "Consulta el saldo antes de volver a guardar."
            );
        }

        // ================================================
        // CONFLICTOS DE CONCURRENCIA
        // ================================================

        if (response.status === 409) {

            conflictoSaldo = true;

            mensajeResultado =
                data?.mensaje ||
                "El saldo cambió recientemente.";

        } else if (
            !response.ok ||
            data?.tieneError !== false
        ) {

            throw new Error(
                data?.mensaje ||
                "No fue posible actualizar el saldo."
            );

        } else {

            ajusteGuardado = true;

            resultadoAjuste = data;

            mensajeResultado =
                data.mensaje ||
                "El saldo de vacaciones se actualizó correctamente.";
        }

    } catch (error) {

        console.error(
            "Error al guardar ajuste de vacaciones:",
            error
        );

        mostrarErrorAjusteVacaciones(
            error.message ||
            "Ocurrió un error al guardar el ajuste. " +
            "Verifica el saldo antes de intentarlo nuevamente."
        );

    } finally {

        guardandoAjusteVacaciones = false;

        btnGuardar
            .prop("disabled", false)
            .html(htmlOriginal);

        $("#txtEditarNuevoSaldo")
            .prop("disabled", false);

        $("#txtMotivoAjusteVacaciones")
            .prop("disabled", false);
    }

    // =====================================================
    // ACTUALIZAR INFORMACIÓN DESPUÉS DEL GUARDADO
    // =====================================================

    // =====================================================
    // ACTUALIZACIÓN INMEDIATA DESPUÉS DEL GUARDADO
    // =====================================================

    if (ajusteGuardado) {

        const idEmpleado =
            Number(resultadoAjuste.empleadoId);

        const saldoActualizado =
            Number(resultadoAjuste.nuevoSaldo);

        const diasAjustados =
            Number(resultadoAjuste.diasAjuste);

        // =================================================
        // ACTUALIZAR ÚNICAMENTE AL COLABORADOR MODIFICADO
        // =================================================

        vacacionesEmpleadosData =
            vacacionesEmpleadosData.map(x => {

                if (
                    Number(x.empleadoId) !== idEmpleado
                ) {
                    return x;
                }

                return {
                    ...x,

                    saldoActual:
                        saldoActualizado,

                    ajustesIndividuales:
                        Math.round(
                            (
                                Number(x.ajustesIndividuales || 0) +
                                diasAjustados
                            ) * 100
                        ) / 100
                };
            });

        // =================================================
        // CONSERVAR LOS REGISTROS FILTRADOS
        // =================================================

        vacacionesEmpleadosFiltrados =
            vacacionesEmpleadosFiltrados.map(x => {

                if (
                    Number(x.empleadoId) !== idEmpleado
                ) {
                    return x;
                }

                return vacacionesEmpleadosData.find(
                    e =>
                        Number(e.empleadoId) === idEmpleado
                ) || x;
            });

        // =================================================
        // CERRAR FORMULARIO Y ACTUALIZAR TABLA
        // =================================================

        cerrarEdicionSaldoVacaciones();

        renderizarTablaVacacionesEmpleados();

        // =================================================
        // MOSTRAR CONFIRMACIÓN INMEDIATAMENTE
        // =================================================

        showSuccess(
            "Vacaciones",
            mensajeResultado
        );

        // =================================================
        // ACTUALIZIZAR INFORMACIÓN COMPLEMENTARIA
        // SIN BLOQUEAR EL MENSAJE DE CONFIRMACIÓN
        // =================================================

        setTimeout(() => {

            obtenerDiasDisponibles();

            cargarResumenVacaciones();

            cargarVacacionesAcumuladas();

            cargarVacacionesTomadas();

            cargarAvisoVacacionesPorVencer();

            window.dispatchEvent(
                new Event(
                    "intranet:saldo-vacaciones-actualizado"
                )
            );

            if (
                tableVacacionesEquipo &&
                tableVacacionesEquipo.length
            ) {

                tableVacacionesEquipo.bootstrapTable(
                    "refresh"
                );
            }

        }, 0);

        return;
    }

    // =====================================================
    // RECARGAR INFORMACIÓN SI EXISTE UN CONFLICTO
    // =====================================================

    if (conflictoSaldo) {

        cerrarEdicionSaldoVacaciones();

        try {

            await cargarSaldosVacacionesEmpleados(
                true
            );

        } catch (error) {

            console.error(error);
        }

        showError(
            "Saldo actualizado",
            mensajeResultado +
            " Selecciona nuevamente al colaborador."
        );
    }
}


// =========================================================
// RENDERIZAR PAGINADOR
// =========================================================

function renderizarPaginadorVacacionesEmpleados(
    totalPaginas
) {

    const paginador =
        document.getElementById(
            "paginadorVacacionesEmpleados"
        );


    if (!paginador)
        return;


    paginador.innerHTML =
        "";


    if (
        totalPaginas <= 1
    ) {
        return;
    }


    // =====================================================
    // BOTÓN ANTERIOR
    // =====================================================

    paginador.innerHTML += `
        <li class="page-item
            ${paginaActualVacaciones === 1
            ? "disabled"
            : ""}">

            <button class="page-link"
                    type="button"
                    onclick="cambiarPaginaVacaciones(
                        ${paginaActualVacaciones - 1}
                    )">

                Anterior

            </button>

        </li>
    `;


    // =====================================================
    // NÚMEROS DE PÁGINA
    // =====================================================

    for (
        let pagina = 1;
        pagina <= totalPaginas;
        pagina++
    ) {

        paginador.innerHTML += `
            <li class="page-item
                ${pagina === paginaActualVacaciones
                ? "active"
                : ""}">

                <button class="page-link"
                        type="button"
                        onclick="cambiarPaginaVacaciones(
                            ${pagina}
                        )">

                    ${pagina}

                </button>

            </li>
        `;
    }


    // =====================================================
    // BOTÓN SIGUIENTE
    // =====================================================

    paginador.innerHTML += `
        <li class="page-item
            ${paginaActualVacaciones === totalPaginas
            ? "disabled"
            : ""}">

            <button class="page-link"
                    type="button"
                    onclick="cambiarPaginaVacaciones(
                        ${paginaActualVacaciones + 1}
                    )">

                Siguiente

            </button>

        </li>
    `;
}


// =========================================================
// CAMBIAR PÁGINA
// =========================================================

function cambiarPaginaVacaciones(
    pagina
) {

    const totalPaginas =
        Math.ceil(
            vacacionesEmpleadosFiltrados.length /
            registrosPorPaginaVacaciones
        );


    if (
        pagina < 1 ||
        pagina > totalPaginas
    ) {
        return;
    }


    paginaActualVacaciones =
        pagina;


    renderizarTablaVacacionesEmpleados();
}


// =========================================================
// MOSTRAR INFORMACIÓN DEL PAGINADOR
// =========================================================

function actualizarInfoPaginacionVacacionesEmpleados(
    inicio,
    cantidad,
    total
) {

    const info =
        document.getElementById(
            "infoPaginacionVacacionesEmpleados"
        );


    if (!info)
        return;


    if (
        total === 0
    ) {

        info.textContent =
            "Mostrando 0 registros";

        return;
    }


    const desde =
        inicio + 1;


    const hasta =
        inicio + cantidad;


    info.textContent =
        `Mostrando ${desde} - ${hasta} de ${total} registros`;
}


// =========================================================
// DESCARGAR EXCEL
// =========================================================

function descargarVacacionesEmpleadosInfo() {

    window.location.href =
        "/ERP/Vacaciones?handler=ExportarVacacionesEmpleadosInfo";
}

function pintarResultadoImportacionVacaciones(resp) {
    const escapar = valor => {
        const nodo = document.createElement("span");
        nodo.textContent = String(valor ?? "");
        return nodo.innerHTML;
    };
    const resumen =
        document.getElementById(
            "resumenImportacionVacaciones"
        );


    const tbodyOk =
        document.getElementById(
            "tbodyImportacionVacacionesOk"
        );


    const tbodyErrores =
        document.getElementById(
            "tbodyImportacionVacacionesErrores"
        );


    const datos =
        resp.datos ||
        {};


    const preview =
        datos.preview ||
        [];


    const errores =
        datos.errores ||
        [];


    resumen.innerHTML = `
        <div class="alert alert-warning">

            <strong>
                Previsualización generada.
            </strong>

            <br>

            Registros listos para guardar:
            <strong>
                ${preview.length}
            </strong>

            |

            Errores:
            <strong>
                ${errores.length}
            </strong>

            <br>

            Una celda vacía no modifica el saldo; 0 sí lo actualiza. Corrige todos los errores antes de guardar. Revisa la información y presiona
            <strong>
                Guardar importación
            </strong>
            para actualizar la base de datos.

        </div>
    `;


    tbodyOk.innerHTML =
        "";


    if (
        preview.length === 0
    ) {

        tbodyOk.innerHTML = `
            <tr>
                <td colspan="5"
                    class="text-center text-muted">
                    No hay registros válidos para actualizar.
                </td>
            </tr>
        `;

    } else {

        preview.forEach(
            x => {

                tbodyOk.innerHTML += `
                    <tr>

                        <td>
                            ${x.fila}
                        </td>

                        <td>
                            ${escapar(x.empleado)}
                        </td>

                        <td>
                            ${escapar(x.email)}
                        </td>

                        <td>
                            ${x.saldoAnterior == null ? "Sin importar" : Number(x.saldoAnterior).toFixed(2)}
                        </td>

                        <td class="fw-bold text-success">
                            ${Number(x.nuevoSaldo || 0).toFixed(2)}
                        </td>

                    </tr>
                `;
            }
        );
    }


    tbodyErrores.innerHTML =
        "";


    if (
        errores.length === 0
    ) {

        tbodyErrores.innerHTML = `
            <tr>
                <td colspan="5"
                    class="text-center text-muted">
                    Sin errores.
                </td>
            </tr>
        `;

    } else {

        errores.forEach(
            x => {

                tbodyErrores.innerHTML += `
                    <tr>

                        <td>
                            ${x.fila}
                        </td>

                        <td>
                            ${escapar(x.empleado)}
                        </td>

                        <td>
                            ${escapar(x.email)}
                        </td>

                        <td>
                            ${escapar(x.saldo)}
                        </td>

                        <td class="text-danger">
                            ${escapar(x.motivo)}
                        </td>

                    </tr>
                `;
            }
        );
    }
}


// =========================================================
// BORRADOR AUTOMÁTICO - RECUPERACIÓN DE SOLICITUD
// =========================================================

document.addEventListener(
    "erpsei:draft-restored",

    function(event) {

        if (
            event.detail?.form?.id !==
            "theFormS"
        ) {
            return;
        }


        // Recalcular los elementos
        // que dependen de los campos restaurados.

        toggleVacacionesAnticipadasAviso();

        toggleVacacionesSiguientePeriodoAviso();

        calcularDiasSolicitados();


        showSuccess(
            "Borrador recuperado",
            "Se restauró la información que estabas capturando antes de que finalizara tu sesión."
        );
    }
);

// Confirmación centrada: diálogo nativo en la capa superior, sin otro backdrop Bootstrap.
function confirmarAjusteVacacionesModal(nombre, anterior, nuevo) {
    const dialogo = document.getElementById("dlgConfirmarAjusteVacaciones");
    if (!dialogo || typeof dialogo.showModal !== "function") {
        return Promise.reject(new Error("Diálogo de confirmación no disponible"));
    }
    document.getElementById("lblConfirmarAjusteEmpleado").textContent = nombre || "-";
    document.getElementById("lblConfirmarAjusteAnterior").textContent = `${anterior.toFixed(2)} días`;
    document.getElementById("lblConfirmarAjusteNuevo").textContent = `${nuevo.toFixed(2)} días`;
    return new Promise((resolve, reject) => {
        const aceptar = document.getElementById("btnAceptarConfirmarAjuste");
        const cancelar = document.getElementById("btnCancelarConfirmarAjuste");
        const cerrar = document.getElementById("btnCerrarConfirmarAjuste");
        let confirmado = false;
        const controlador = new AbortController();
        const opciones = { signal: controlador.signal };
        aceptar.addEventListener("click", () => { confirmado = true; dialogo.close(); }, opciones);
        cancelar.addEventListener("click", () => dialogo.close(), opciones);
        cerrar.addEventListener("click", () => dialogo.close(), opciones);
        dialogo.addEventListener("close", () => {
            controlador.abort();
            resolve(confirmado);
        }, { ...opciones, once: true });
        try { dialogo.showModal(); } catch (error) { controlador.abort(); reject(error); }
    });
}


// La confirmación pertenece exclusivamente al archivo previsualizado.
document.getElementById("archivoImportarVacaciones")?.addEventListener("change", () => {
    tokenImportacionVacaciones = null;
    const btn = document.getElementById("btnGuardarImportacionVacaciones");
    if (btn) btn.disabled = true;
});
