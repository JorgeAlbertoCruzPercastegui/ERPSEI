(() => {

    "use strict";

    // =====================================================
    // INTRANET - DASHBOARD CONSOLIDADO DE ASISTENCIA
    // =====================================================

    const $ = id => document.getElementById(id);

    const estado = {
        pagina: 1,
        totalPaginas: 0,
        registros: [],
        reporte: [],
        paginaReporte: 1,
        filtros: null,
        cargando: false,
        version: 0,
        controlador: null
    };

    let graficaActividadAsistencia = null;

    // =====================================================
    // FUNCIONES GENERALES
    // =====================================================

    function endpoint(handler) {

        const url = new URL(window.location.href);

        url.searchParams.set("handler", handler);

        return url;
    }

    function escapar(valor) {

        return String(valor ?? "")

            .replaceAll("&", "&amp;")

            .replaceAll("<", "&lt;")

            .replaceAll(">", "&gt;")

            .replaceAll('"', "&quot;")

            .replaceAll("'", "&#39;");
    }

    function fechaMexicoHoy() {

        const partes = new Intl.DateTimeFormat(
            "en-US",
            {
                timeZone: "America/Mexico_City",
                year: "numeric",
                month: "2-digit",
                day: "2-digit"
            }
        ).formatToParts(new Date());

        const parte = tipo =>
            partes.find(x => x.type === tipo)?.value || "";

        return `${parte("year")}-${parte("month")}-${parte("day")}`;
    }

    function sumarDias(fecha, dias) {

        const d = new Date(`${fecha}T12:00:00Z`);

        d.setUTCDate(d.getUTCDate() + dias);

        return d.toISOString().slice(0, 10);
    }

    function fechaTexto(valor) {

        return String(valor || "").slice(0, 10);
    }

    function horaTexto(valor) {

        return valor || "—";
    }

    function siNo(valor) {

        if (valor === true) return "Sí";

        if (valor === false) return "No";

        return "Sin determinar";
    }

    function numero(valor) {

        return valor === null ||
            valor === undefined

            ? "No evaluable"

            : String(valor);
    }

    function informar(texto, tipo = "info") {

        const el = $("rcAdMensaje");

        if (!el) return;

        el.className =
            `alert alert-${tipo} small`;

        el.textContent = texto;
    }

    // =====================================================
    // FILTROS
    // =====================================================

    function filtrosActuales() {

        return {
            fechaInicio: $("bioInicio").value,
            fechaFin: $("bioFin").value,
            empleado: $("bioEmpleado").value,
            departamento: $("bioDept").value,
            empleadoId: "",
            buscar: $("rcAdBuscar")?.value.trim() ?? ""
        };
    }

    function validarFiltros(f) {

        if (
            !/^\d{4}-\d{2}-\d{2}$/.test(f.fechaInicio) ||

            !/^\d{4}-\d{2}-\d{2}$/.test(f.fechaFin)
        ) {

            return "Selecciona ambas fechas.";
        }

        if (f.fechaFin < f.fechaInicio) {

            return "La fecha final debe ser igual o posterior a la inicial.";
        }

        if (f.fechaFin > fechaMexicoHoy()) {

            return "No se permiten fechas futuras.";
        }

        if (f.fechaFin > sumarDias(f.fechaInicio, 6)) {

            return "Selecciona un máximo de siete días.";
        }

        if (
            f.empleadoId &&

            (
                !/^\d+$/.test(f.empleadoId) ||

                !Number.isSafeInteger(Number(f.empleadoId)) ||

                Number(f.empleadoId) <= 0 ||

                Number(f.empleadoId) > 2147483647
            )
        ) {

            return "El ID del empleado no es válido.";
        }

        if (f.buscar.length > 100) {

            return "La búsqueda permite máximo 100 caracteres.";
        }

        return null;
    }

    function urlConFiltros(handler, f, pagina) {

        const url = endpoint(handler);

        url.searchParams.set(
            "fechaInicio",
            f.fechaInicio
        );

        url.searchParams.set(
            "fechaFin",
            f.fechaFin
        );

        url.searchParams.set(
            "pagina",
            String(pagina)
        );

        if (f.empleadoId) {

            url.searchParams.set(
                "empleadoId",
                f.empleadoId
            );

        } else {

            url.searchParams.delete("empleadoId");
        }

        if (f.buscar) {

            url.searchParams.set(
                "buscar",
                f.buscar
            );

        } else {

            url.searchParams.delete("buscar");
        }

        if (f.empleado) url.searchParams.set("empleado", f.empleado);
        else url.searchParams.delete("empleado");
        if (f.departamento) url.searchParams.set("departamento", f.departamento);
        else url.searchParams.delete("departamento");
        return url;
    }

    // =====================================================
    // ETIQUETAS DE ESTADO
    // =====================================================

    function badge(
        texto,
        clase = "text-bg-secondary"
    ) {

        return `
            <span class="badge ${clase}">
                ${escapar(texto)}
            </span>`;
    }

    function estadoBadge(valor) {

        const textos = {

            JornadaIncompleta:
                "Incompleta",

            PropuestaPreliminar:
                "Propuesta preliminar",

            CompletaParaRevision:
                "Completa preliminar",

            ConflictoMovimientos:
                "Conflicto",

            SecuenciaInvalida:
                "Secuencia inválida",

            SinConfiguracion:
                "Sin evaluar",

            SinVinculacion:
                "Sin vinculación",

            PorRevisar:
                "Por revisar",

            NoLaborable:
                "No laborable",

            SinMovimientos:
                "Sin checadas"
        };

        let clase = "text-bg-secondary";

        if (valor === "CompletaParaRevision") {

            clase = "text-bg-success";

        } else if (
            valor === "ConflictoMovimientos" ||
            valor === "SecuenciaInvalida"
        ) {

            clase = "text-bg-danger";

        } else if (
            valor === "JornadaIncompleta" ||
            valor === "PropuestaPreliminar" ||
            valor === "PorRevisar" ||
            valor === "SinMovimientos"
        ) {

            clase = "text-bg-warning";
        }

        return badge(

            textos[valor] ||
            valor ||
            "Sin evaluar",

            clase
        );
    }

    function integridadBadge(valor) {

        const textos = {

            Completa:
                "Completa",

            Incompleta:
                "Incompleta",

            SinMovimientos:
                "Sin confirmadas",

            SecuenciaInconsistente:
                "Inconsistente",

            RequiereConciliacion:
                "Conciliación",

            NoEvaluable:
                "No evaluable"
        };

        const clase =

            valor === "Completa"

                ? "text-bg-success"

                : valor === "RequiereConciliacion" ||
                  valor === "SecuenciaInconsistente"

                    ? "text-bg-danger"

                    : "text-bg-secondary";

        return badge(

            textos[valor] ||
            valor ||
            "No evaluable",

            clase
        );
    }

    function cumplimientoBadge(valor) {

        const textos = {

            SinDesviacionesDetectadas:
                "Sin desviaciones detectadas",

            DesviacionesPotenciales:
                "Desviaciones potenciales",

            NoConcluyente:
                "No concluyente",

            NoEvaluable:
                "No evaluable",

            RequiereRevisionHorario:
                "Revisar horario"
        };

        const clase =

            valor === "SinDesviacionesDetectadas"

                ? "text-bg-success"

                : valor === "DesviacionesPotenciales"

                    ? "text-bg-warning"

                    : "text-bg-secondary";

        return badge(

            textos[valor] ||
            valor ||
            "No evaluable",

            clase
        );
    }

    // =====================================================
    // GRÁFICA DE ACTIVIDAD DE ASISTENCIA
    // =====================================================

    function pintarGraficaActividad(datos) {
        const registros = Array.isArray(datos) ? datos : [];
        const series = [
            ["completas", "Completas sin desviaciones", "#198754"],
            ["desviaciones", "Desviaciones potenciales", "#e0a800"],
            ["incompletas", "Checadas incompletas", "#fd7e14"],
            ["sinChecadas", "Sin checadas (revisión)", "#dc3545"],
            ["justificadas", "Ausencias justificadas", "#0d6efd"],
            ["descansos", "Descansos y festivos", "#adb5bd"],
            ["revision", "Pendientes / no evaluables", "#6f42c1"],
            ["enCurso", "En curso", "#20a4a5"]
        ];
        const sumar = key => registros.reduce((a, x) => a + (Number(x[key]) || 0), 0);
        const completas = sumar("completas");
        const sin = sumar("sinChecadas");
        const evaluables = completas + sumar("desviaciones") + sumar("incompletas") + sin;
        $("rcAdConChecadas").textContent = completas.toLocaleString("es-MX");
        $("rcAdSinChecadas").textContent = sin.toLocaleString("es-MX");
        const resumen = $("rcAdResumenGlobal");
        if (resumen) resumen.textContent = registros.length
            ? `Cumplimiento preliminar entre jornadas clasificadas: ${evaluables ? (100 * completas / evaluables).toFixed(1) + "%" : "No evaluable"} (${completas}/${evaluables}). Pendientes: ${sumar("revision")}. HO autorizado: ${sumar("homeOffice")} colaborador-días (modalidad, no se suma a la gráfica).`
            : "";
        if (graficaActividadAsistencia) {
            graficaActividadAsistencia.destroy();
            graficaActividadAsistencia = null;
        }
        const canvas = $("rcAdChart");
        if (!canvas || typeof Chart === "undefined") return;
        canvas.setAttribute("aria-label", series.map(([key, label]) => `${label}: ${sumar(key)}`).join("; "));
        graficaActividadAsistencia = new Chart(canvas, {
            type: "bar",
            data: {
                labels: registros.map(x => fechaTexto(x.fecha)),
                datasets: series.map(([key, label, color]) => ({
                    label, data: registros.map(x => Number(x[key]) || 0),
                    backgroundColor: color, maxBarThickness: 65
                }))
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                interaction: { mode: "index", intersect: false },
                plugins: { legend: { position: "bottom" } },
                scales: { x: { stacked: true }, y: { stacked: true, beginAtZero: true, ticks: { precision: 0 } } }
            }
        });
    }

    function clasificacionTexto(valor) {
        const nombres = {
            CompletaPreliminar: "Completa preliminar",
            CompletaSinDesviaciones: "Completa sin desviaciones detectadas",
            DesviacionesPotenciales: "Desviaciones potenciales",
            ChecadasIncompletas: "Checadas incompletas",
            SinChecadas: "Sin checadas (revisión)",
            AusenciaJustificada: "Ausencia justificada",
            Descanso: "Descanso / festivo",
            ActividadDiaNoLaborable: "Actividad en día no laborable",
            PendienteRevision: "Pendiente de revisión",
            SinConfiguracion: "Sin configuración",
            ViernesCortoPorValidar: "Viernes corto por validar",
            EnCurso: "En curso", FechaFutura: "Fecha futura"
        };
        return nombres[valor] || "Pendiente de revisión";
    }

    // =====================================================
    // TABLA DE RESULTADOS
    // =====================================================

    function renderizarReporte() {
        const filas = estado.reporte;
        const total = Math.ceil(filas.length / 10);
        const p = Math.max(1, Math.min(estado.paginaReporte, total || 1));
        estado.paginaReporte = p;
        const inicio = (p - 1) * 10;
        const hora = v => v ? String(v).split(".")[0] : "—";
        const duracion = v => {
            if (v == null) return "—";
            const m = Math.round(v * 1440);
            return Math.floor(m / 60) + ":" + String(m % 60).padStart(2, "0");
        };
        $("rcAdReporteTabla").innerHTML = filas.slice(inicio, inicio + 10).map(r => {
            const valores = [r.colaborador, r.identidad, r.area, fechaTexto(r.fecha),
                hora(r.entrada), hora(r.salidaComer), hora(r.regresoComer), hora(r.salida),
                duracion(r.horasDias), r.puntualidad, r.origen, r.observaciones, r.oficina];
            return "<tr>" + valores.map((v, i) => {
                const clase = i === 9 ? (v === "Retardo" ? "text-danger fw-semibold" :
                    v === "A tiempo" ? "text-success fw-semibold" : "") : "";
                return '<td class="' + clase + '">' + escapar(v || "—") + "</td>";
            }).join("") + "</tr>";
        }).join("") || '<tr><td colspan="13" class="text-center text-muted py-4">Sin jornadas con checadas.</td></tr>';
        $("rcAdReporteInfo").textContent = filas.length ? 
            "Mostrando " + (inicio + 1) + "–" + Math.min(inicio + 10, filas.length) + " de " + filas.length : "0 jornadas";
        $("rcAdReporteAnterior").disabled = estado.cargando || p <= 1;
        $("rcAdReporteSiguiente").disabled = estado.cargando || p >= total;
        $("rcAdExportarReporte").disabled = estado.cargando || !estado.filtros || !filas.length;
    }

    function renderizar() {
        renderizarReporte();

        const tbody = $("rcAdTabla");

        if (!tbody) return;

        $("rcAdExportar").disabled =

            estado.cargando ||

            !estado.filtros ||

            estado.registros.length === 0;

        $("rcAdAnterior").disabled =

            estado.cargando ||

            estado.pagina <= 1;

        $("rcAdSiguiente").disabled =

            estado.cargando ||

            estado.totalPaginas === 0 ||

            estado.pagina >= estado.totalPaginas;

        $("rcAdPagina").textContent =

            `${estado.totalPaginas === 0 ? 0 : estado.pagina}` +

            ` / ${estado.totalPaginas}`;

        if (!estado.registros.length) {

            tbody.innerHTML = `

                <tr>

                    <td colspan="15"
                        class="text-center text-muted py-4">

                        No hay jornadas disponibles
                        para los filtros seleccionados.

                    </td>

                </tr>`;

            return;
        }

        tbody.innerHTML = estado.registros.map((r, i) => `

            <tr>

                <td class="text-nowrap">

                    ${escapar(fechaTexto(r.fecha))}

                </td>

                <td>

                    <strong>
                        ${escapar(r.colaborador)}
                    </strong>

                    <div class="small text-muted">

                        ${r.empleadoId == null

                            ? "BioTime " +
                                escapar(r.codigoBioTime)

                            : "ID " +
                                escapar(r.empleadoId)}

                    </div>

                </td>

                <td>

                    ${escapar(r.horario)}

                </td>

                <td>

                    ${estadoBadge(r.estado)}

                    ${r.horasPropuestas &&
                      r.estado !== "PropuestaPreliminar"

                        ? '<div class="small text-muted mt-1">Horas propuestas</div>'

                        : ""}

                </td>

                <td>

                    ${integridadBadge(
                        r.integridadChecadas
                    )}

                </td>

                <td>

                    ${cumplimientoBadge(
                        r.cumplimientoHorario
                    )}
                    <div class="small mt-1">${escapar(clasificacionTexto(r.clasificacionAsistencia))}</div>

                </td>

                <td class="${

                    r.entradaPuntual === true

                        ? "bio-cumple"

                        : r.entradaPuntual === false

                            ? "bio-retardo"

                            : ""

                }">

                    ${escapar(horaTexto(r.entrada))}

                </td>

                <td>

                    ${escapar(horaTexto(r.salidaComer))}

                </td>

                <td class="${

                    r.regresoComidaPuntual === true

                        ? "bio-cumple"

                        : r.regresoComidaPuntual === false

                            ? "bio-retardo"

                            : ""

                }">

                    ${escapar(horaTexto(r.regresoComer))}

                </td>

                <td class="${

                    r.salidaEnHorario === true

                        ? "bio-cumple"

                        : r.salidaEnHorario === false

                            ? "bio-retardo"

                            : ""

                }">

                    ${escapar(horaTexto(r.salida))}

                </td>

                <td>

                    ${escapar(r.movimientosBioTime ?? 0)}

                </td>

                <td>

                    ${escapar(r.movimientosIntranet ?? 0)}

                </td>

                <td>

                    ${escapar(r.pendientes ?? 0)}

                </td>

                <td>

                    ${r.homeOfficeAutorizado

                        ? badge(
                            "HO autorizado",
                            "text-bg-info"
                        )

                        : ""}

                    ${r.tieneAusencias

                        ? badge(
                            "Solicitud de ausencia"
                        )

                        : ""}

                    ${!r.homeOfficeAutorizado &&
                      !r.tieneAusencias

                        ? "—"

                        : ""}

                </td>

                <td>

                    <button type="button"
                            class="btn btn-sm btn-outline-primary"
                            data-rc-ad-detalle="${i}">

                        <i class="bi bi-eye me-1"></i>
                        Ver

                    </button>

                </td>

            </tr>

        `).join("");
    }

    // =====================================================
    // CATÁLOGO INTEGRAL
    // =====================================================

    function mostrarCatalogo(c) {

        const ancla = $("rcAdTotal");

        if (!ancla) return;

        let panel = $("rcAdCatalogoIntegral");

        if (!panel) {

            const contenedor =

                ancla.closest(".row") ||

                ancla.parentElement;

            if (!contenedor) return;

            panel = document.createElement("div");

            panel.id = "rcAdCatalogoIntegral";

            panel.className =
                "alert alert-info small mb-3";

            contenedor.before(panel);
        }

        panel.hidden = !c;

        if (!c) {

            panel.textContent = "";

            return;
        }

        panel.textContent =

            `Catálogo global al cierre del periodo: ` +

            `BioTime ${c.bioTime ?? 0} | ` +

            `INTRANET activos ${c.intranetActivos ?? 0} | ` +

            `BioTime homologados ${c.homologados ?? 0} | ` +

            `Sin homologar ${c.sinHomologar ?? 0} | ` +

            `Identidades operativas ${c.identidades ?? 0} | ` +

            `BioTime sin historial local ${c.bioTimeSinHistorial ?? 0}. ` +

            `El catálogo no equivale al personal obligado a checar.`;
    }

    // =====================================================
    // INDICADORES
    // =====================================================

    function actualizarIndicadores(r) {

        mostrarCatalogo(r.catalogo);

        pintarGraficaActividad(
            r.actividadPorDia || []
        );

        $("rcAdTotal").textContent =

            r.totalJornadas ?? 0;

        $("rcAdCompletas").textContent =

            (r.actividadPorDia || []).reduce((a, x) => a + (Number(x.completas) || 0), 0);

        $("rcAdRevision").textContent =

            (r.actividadPorDia || []).reduce((a, x) => a + (Number(x.revision) || 0), 0);

        $("rcAdPendientes").textContent =

            r.movimientosPendientesPagina ?? 0;

        const inicio =

            (r.pagina - 1) * r.tamano + 1;

        const fin = Math.min(

            r.pagina * r.tamano,

            r.totalJornadas
        );

        $("rcAdInfoPagina").textContent =

            r.totalJornadas > 0

                ? `Mostrando ${inicio}–${fin} de ${r.totalJornadas} jornadas`

                : "0 jornadas";
    }

    // =====================================================
    // LIMPIAR RESULTADOS
    // =====================================================

    function limpiarResultados() {

        estado.version++;

        estado.controlador?.abort();

        estado.controlador = null;

        estado.cargando = false;

        estado.registros = [];
        estado.reporte = [];
        estado.paginaReporte = 1;

        estado.totalPaginas = 0;

        estado.pagina = 1;

        estado.filtros = null;

        $("rcAdConsultar").disabled = false;

        mostrarCatalogo(null);

        pintarGraficaActividad([]);

        $("rcAdTotal").textContent = "0";

        $("rcAdCompletas").textContent = "0";

        $("rcAdRevision").textContent = "0";

        $("rcAdPendientes").textContent = "0";

        $("rcAdInfoPagina").textContent =
            "Sin resultados";

        renderizar();
    }

    // =====================================================
    // CONSULTAR ASISTENCIA
    // =====================================================

    async function consultar(pagina = 1) {

        if (estado.cargando) return;

        const filtros = filtrosActuales();

        const error = validarFiltros(filtros);

        if (error) {

            limpiarResultados();

            informar(error, "warning");

            return;
        }

        estado.cargando = true;

        estado.controlador =
            new AbortController();

        $("rcAdConsultar").disabled = true;

        const version = ++estado.version;

        informar(
            "Consultando asistencia consolidada..."
        );

        renderizar();

        try {

            const url = urlConFiltros(

                "AsistenciaDashboard",

                filtros,

                pagina
            );

            const respuesta = await fetch(

                url,

                {
                    credentials: "same-origin",

                    cache: "no-store",

                    signal:
                        estado.controlador.signal,

                    headers: {

                        "Accept":
                            "application/json"
                    }
                }
            );

            const json = await respuesta.json();

            if (version !== estado.version) return;
            if (JSON.stringify(filtros) !== JSON.stringify(filtrosActuales())) { limpiarResultados(); informar("Los filtros cambiaron. Evalúa nuevamente.", "info"); return; }

            if (!respuesta.ok || !json.success) {

                throw new Error(

                    json.message ||

                    `Error HTTP ${respuesta.status}`
                );
            }

            const resultado = json.resultado;

            if (!resultado) {

                throw new Error(
                    "No se recibió información de asistencia."
                );
            }

            estado.reporte = Array.isArray(json.reporte) ? json.reporte : [];
            if (pagina === 1) estado.paginaReporte = 1;
            estado.registros =

                Array.isArray(resultado.registros)

                    ? resultado.registros

                    : [];

            estado.pagina =
                resultado.pagina;

            estado.totalPaginas =
                resultado.totalPaginas;

            estado.filtros = { ...filtros };

            actualizarIndicadores(resultado);

            renderizar();

            informar(

                "Asistencia consultada correctamente. " +

                "Los resultados requieren revisión de Talento Humano.",

                "success"
            );

        } catch (error) {

            if (
                version !== estado.version ||

                error.name === "AbortError"
            ) {

                return;
            }

            limpiarResultados();

            informar(

                error.message ||

                "No fue posible consultar la asistencia.",

                "danger"
            );

        } finally {

            if (version === estado.version) {

                estado.cargando = false;

                estado.controlador = null;

                $("rcAdConsultar").disabled = false;

                renderizar();
            }
        }
    }

    // =====================================================
    // DETALLE DE JORNADA
    // =====================================================

    function mostrarDetalle(indice) {

        const r = estado.registros[indice];

        if (!r) return;

        $("rcAdModalTitulo").textContent =

            `Asistencia · ${r.colaborador}`;

        const campo = (titulo, valor) => `

            <div class="col-md-6">

                <div class="rc-ad-detail-item">

                    <div class="small text-muted">

                        ${escapar(titulo)}

                    </div>

                    <strong>

                        ${escapar(valor ?? "—")}

                    </strong>

                </div>

            </div>`;

        $("rcAdModalContenido").innerHTML = `

            <h6 class="mb-3">

                Evaluación técnica

            </h6>

            <div class="row g-3 mb-4">

                ${campo(
                    "Empleado / código",
                    r.empleadoId ?? r.codigoBioTime
                )}

                ${campo(
                    "Fecha",
                    fechaTexto(r.fecha)
                )}

                ${campo(
                    "Horario",
                    r.horario
                )}

                ${campo(
                    "Estado técnico",
                    r.estado
                )}

                ${campo(
                    "Integridad de checadas",
                    r.integridadChecadas
                )}

                ${campo(
                    "Cumplimiento preliminar",
                    r.cumplimientoHorario
                )}
                ${campo("Clasificación de asistencia", clasificacionTexto(r.clasificacionAsistencia))}

            </div>

            <h6 class="mb-3">

                Movimientos registrados o propuestos

            </h6>

            <div class="row g-3 mb-4">

                ${campo(
                    "Entrada",
                    r.entrada
                )}

                ${campo(
                    "Salida a comer",
                    r.salidaComer
                )}

                ${campo(
                    "Regreso de comer",
                    r.regresoComer
                )}

                ${campo(
                    "Salida final",
                    r.salida
                )}

                ${campo(
                    "BioTime",
                    r.movimientosBioTime
                )}

                ${campo(
                    "INTRANET",
                    r.movimientosIntranet
                )}

                ${campo(
                    "Confirmados",
                    r.confirmados
                )}

                ${campo(
                    "Pendientes",
                    r.pendientes
                )}

                ${campo(
                    "Todas las marcas originales",
                    r.marcasOriginales
                )}

            </div>

            <h6 class="mb-3">

                Indicadores preliminares TH

            </h6>

            <div class="row g-3 mb-4">

                ${campo(
                    "Entrada puntual",
                    siNo(r.entradaPuntual)
                )}

                ${campo(
                    "Regreso de comida",
                    siNo(r.regresoComidaPuntual)
                )}

                ${campo(
                    "Salida en horario",
                    siNo(r.salidaEnHorario)
                )}

                ${campo(
                    "Minutos efectivos registrados",
                    numero(r.minutosEfectivos)
                )}

                ${campo(
                    "Minutos de retardo",
                    numero(r.minutosRetardoPotencial)
                )}

                ${campo(
                    "Minutos de salida anticipada potencial",
                    numero(r.minutosSalidaAnticipadaPotencial)
                )}

                ${campo(
                    "Home Office autorizado",
                    siNo(r.homeOfficeAutorizado)
                )}

                ${campo(
                    "Existen solicitudes de ausencia",
                    siNo(r.tieneAusencias)
                )}

                ${campo(
                    "Requiere revisión TH",
                    siNo(r.requiereRevision)
                )}

            </div>

            <div class="alert alert-warning small">

                <strong>

                    Observaciones para Talento Humano

                </strong>

                <p class="mb-0 mt-2">

                    ${escapar(

                        r.observaciones ||

                        "Sin observaciones adicionales."
                    )}

                </p>

            </div>

            <div class="small text-muted">

                Resultado informativo.

                Las desviaciones potenciales y la ausencia
                de checadas no constituyen automáticamente
                faltas ni sanciones laborales.

                Las solicitudes y autorizaciones deben
                revisarse conforme a las reglas aprobadas
                por Talento Humano.

            </div>
        `;

        bootstrap.Modal

            .getOrCreateInstance(
                $("rcAdModal")
            )

            .show();
    }

    // =====================================================
    // EXPORTAR CSV
    // =====================================================

    function exportar() {

        if (

            estado.cargando ||

            !estado.filtros ||

            !estado.registros.length

        ) {

            return;
        }

        const error =
            validarFiltros(estado.filtros);

        if (error) {

            informar(error, "warning");

            return;
        }

        const url = urlConFiltros(

            "ExportarAsistenciaDashboard",

            estado.filtros,

            estado.pagina
        );

        window.location.assign(
            url.toString()
        );
    }

    // =====================================================
    // INICIALIZACIÓN
    // =====================================================

    function iniciar() {

        if (!$("rcAsistenciaDashboard")) return;

        $("rcAdReporteAnterior").addEventListener("click", () => { estado.paginaReporte--; renderizarReporte(); });
        $("rcAdReporteSiguiente").addEventListener("click", () => { estado.paginaReporte++; renderizarReporte(); });
        $("rcAdExportarReporte").addEventListener("click", () => {
            if (!estado.filtros || estado.cargando ||
                JSON.stringify(estado.filtros) !== JSON.stringify(filtrosActuales())) return;
            window.location.assign(urlConFiltros("ExportarAsistenciaConsolidada", estado.filtros, 1));
        });
        let temporizadorBusqueda = null;

        $("rcAdBuscar").addEventListener("input", () => {
            clearTimeout(temporizadorBusqueda);
            limpiarResultados();
            informar("Buscando colaboradores...", "info");
            temporizadorBusqueda = setTimeout(() => {
                temporizadorBusqueda = null;
                consultar(1);
            }, 450);
        });

        $("rcAdConsultar").addEventListener("click", () => {
            clearTimeout(temporizadorBusqueda);
            temporizadorBusqueda = null;
            consultar(1);
        });

        $("rcAdAnterior").addEventListener(

            "click",

            () => {

                if (estado.pagina > 1) {

                    consultar(
                        estado.pagina - 1
                    );
                }
            }
        );

        $("rcAdSiguiente").addEventListener(

            "click",

            () => {

                if (
                    estado.pagina <
                    estado.totalPaginas
                ) {

                    consultar(
                        estado.pagina + 1
                    );
                }
            }
        );

        $("rcAdExportar").addEventListener(

            "click",

            exportar
        );

        $("rcAdTabla").addEventListener(

            "click",

            event => {

                const boton = event.target.closest(

                    "[data-rc-ad-detalle]"
                );

                if (!boton) return;

                mostrarDetalle(

                    Number(
                        boton.dataset.rcAdDetalle
                    )
                );
            }
        );

        for (const id of ["bioInicio", "bioFin", "bioDept", "bioEmpleado"]) {
            $(id).addEventListener("change", () => {
                clearTimeout(temporizadorBusqueda);
                temporizadorBusqueda = null;
                limpiarResultados();
                informar("Filtros actualizados. Evalúa la asistencia después de que finalice la sincronización.", "info");
            });
        }

        // Ajustar la gráfica cuando se expande
        // el apartado de jornadas consolidadas.

        const grupo = $("bioGrupoJornadas");

        if (grupo) {

            grupo.addEventListener(

                "toggle",

                () => {

                    if (grupo.open) {

                        graficaActividadAsistencia?.resize();
                    }
                }
            );
        }

        pintarGraficaActividad([]);

        renderizar();
    }

    if (document.readyState === "loading") {

        document.addEventListener(

            "DOMContentLoaded",

            iniciar
        );

    } else {

        iniciar();
    }

})();
