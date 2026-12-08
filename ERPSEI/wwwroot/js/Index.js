console.log("ADQUISICIONES JS CARGADO");

document.addEventListener(
    "DOMContentLoaded",
    function() {

        // =========================================================
        // PERMISOS ABAC
        // =========================================================

        const permisosAbacAdq =
            window.adqAbac
            ??
            {
                esAdministradorSistema: false,
                puedeVisualizar: false,
                puedeCrear: false,
                puedeEditar: false,
                puedeEliminar: false,
                puedeDescargar: false,
                puedeTodo: false
            };


        const esAdministradorSistemaAdq =
            Boolean(
                permisosAbacAdq
                    .esAdministradorSistema
            );

        // =========================================================
        // MENSAJES DE PERMISOS ABAC
        // =========================================================

        const mensajesPermisosAbacAdq = {

            puedeVisualizar:
                "Opción bloqueada. No cuentas con el permiso de Visualizar correspondiente.",

            puedeCrear:
                "Opción bloqueada. No cuentas con el permiso de Crear correspondiente.",

            puedeEditar:
                "Opción bloqueada. No cuentas con el permiso de Editar correspondiente.",

            puedeEliminar:
                "Opción bloqueada. No cuentas con el permiso de Eliminar correspondiente.",

            puedeDescargar:
                "Opción bloqueada. No cuentas con el permiso de Descargar correspondiente."
        };


        function tienePermisoAbacAdq(
            permiso
        ) {

            if (
                permisosAbacAdq.puedeTodo
            ) {
                return true;
            }


            return Boolean(
                permisosAbacAdq[
                permiso
                ]
            );
        }

        // =========================================================
        // APLICAR BLOQUEO VISUAL POR PERMISO
        // =========================================================

        function aplicarBloqueoPermisoAdq(
            boton,
            permiso,
            mensajePersonalizado = null
        ) {

            if (
                !(boton instanceof HTMLElement)
            ) {
                return;
            }


            const tienePermiso =
                tienePermisoAbacAdq(
                    permiso
                );


            /*
             * IMPORTANTE:
             * Si tiene permiso, NO habilitamos el botón.
             *
             * El botón podría estar deshabilitado por una regla
             * de negocio independiente:
             *
             * - estado de la solicitud,
             * - ninguna cotización seleccionada,
             * - múltiples selecciones,
             * - flujo presupuestal,
             * etc.
             */
            if (tienePermiso) {
                return;
            }


            boton.disabled =
                true;


            const mensaje =
                mensajePersonalizado
                ??
                mensajesPermisosAbacAdq[
                permiso
                ]
                ??
                "Opción bloqueada. No cuentas con el permiso correspondiente.";


            let contenedor =
                boton.closest(
                    ".adq-permiso-tooltip"
                );


            if (!contenedor) {

                contenedor =
                    document.createElement(
                        "span"
                    );


                contenedor.className =
                    "adq-permiso-tooltip d-inline-block";


                boton.parentNode?.insertBefore(
                    contenedor,
                    boton
                );


                contenedor.appendChild(
                    boton
                );
            }


            contenedor.setAttribute(
                "tabindex",
                "0"
            );


            contenedor.setAttribute(
                "data-bs-toggle",
                "tooltip"
            );


            contenedor.setAttribute(
                "data-bs-placement",
                "top"
            );


            contenedor.setAttribute(
                "title",
                mensaje
            );


            boton.style.pointerEvents =
                "none";


            bootstrap.Tooltip
                .getOrCreateInstance(
                    contenedor
                );
        }

        // =========================================================
        // PERMISO PARA GESTIONAR SOLICITUD DE PAGO
        // =========================================================

        function puedeGestionarSolicitudPagoAdq() {

            return (
                tienePermisoAbacAdq(
                    "puedeCrear"
                )
                ||
                tienePermisoAbacAdq(
                    "puedeEditar"
                )
            );
        }

        // =========================================================
        // DECISIÓN DEL GERENTE
        // =========================================================

        const modalDecisionGerenteElement =
            document.getElementById(
                "modalDecisionGerenteAdq"
            );

        const inputSolicitudDecision =
            document.getElementById(
                "SolicitudDecisionId"
            );

        const inputComentarioDecision =
            document.getElementById(
                "ComentarioDecision"
            );

        const tituloDecisionGerente =
            document.getElementById(
                "tituloDecisionGerenteAdq"
            );

        const folioDecisionGerente =
            document.getElementById(
                "folioDecisionGerenteAdq"
            );

        const mensajeDecisionGerente =
            document.getElementById(
                "mensajeDecisionGerenteAdq"
            );

        const labelComentarioDecision =
            document.getElementById(
                "labelComentarioDecisionAdq"
            );

        const ayudaComentarioDecision =
            document.getElementById(
                "ayudaComentarioDecisionAdq"
            );

        const btnConfirmarAprobacion =
            document.getElementById(
                "btnConfirmarAprobacionAdq"
            );

        const btnConfirmarRechazo =
            document.getElementById(
                "btnConfirmarRechazoAdq"
            );

        const btnEditarDesdeDetalle =
            document.getElementById(
                "btnEditarDesdeDetalleAdq"
            );


        const btnCancelarDesdeDetalle =
            document.getElementById(
                "btnCancelarDesdeDetalleAdq"
            );


        const btnEnviarDesdeDetalle =
            document.getElementById(
                "btnEnviarDesdeDetalleAdq"
            );

        const btnGenerarSolicitudPagoDesdeDetalle =
            document.getElementById(
                "btnGenerarSolicitudPagoAdq"
            );

        let solicitudDetalleActualAdq =
            null;

        const badgeMensajesPendientesAdq =
            document.getElementById(
                "badgeMensajesPendientesAdq"
            );

        let intervaloSeguimientoAdq =
            null;

        // =========================================================
        // CHAT / HISTORIAL
        // =========================================================

        const itemTabSeguimientoAdq =
            document.getElementById(
                "itemTabSeguimientoAdq"
            );


        const itemTabHistorialAdq =
            document.getElementById(
                "itemTabHistorialAdq"
            );


        const listaComentariosAdq =
            document.getElementById(
                "listaComentariosAdq"
            );


        const listaHistorialAdq =
            document.getElementById(
                "listaHistorialAdq"
            );


        const inputSolicitudComentarioAdq =
            document.getElementById(
                "SolicitudComentarioId"
            );


        const inputNuevoComentarioAdq =
            document.getElementById(
                "NuevoComentarioAdq"
            );


        const btnEnviarComentarioAdq =
            document.getElementById(
                "btnEnviarComentarioAdq"
            );


        const seguimientoEstatusAdq =
            document.getElementById(
                "seguimientoEstatusAdq"
            );


        const formComentarioAdq =
            document.getElementById(
                "formComentarioAdq"
            );

        // =========================================================
        // ARCHIVOS DEL CHAT
        // =========================================================

        const btnSeleccionarAdjuntoComentarioAdq =
            document.getElementById(
                "btnSeleccionarAdjuntoComentarioAdq"
            );


        const inputArchivoComentarioAdq =
            document.getElementById(
                "archivoComentarioAdq"
            );


        const listaAdjuntosComentarioAdq =
            document.getElementById(
                "listaAdjuntosComentarioAdq"
            );

        let archivosComentarioSeleccionadosAdq =
            [];

        // =========================================================
        // COTIZACIONES
        // =========================================================

        const modalCotizacionElement =
            document.getElementById(
                "modalCotizacionAdq"
            );


        const formCotizacionAdq =
            document.getElementById(
                "formCotizacionAdq"
            );


        const cotizacionSolicitudIdAdq =
            document.getElementById(
                "cotizacionSolicitudIdAdq"
            );


        const folioCotizacionAdq =
            document.getElementById(
                "folioCotizacionAdq"
            );


        const contenedorDetallesCotizacionAdq =
            document.getElementById(
                "contenedorDetallesCotizacionAdq"
            );


        const cotizacionAplicaIvaAdq =
            document.getElementById(
                "cotizacionAplicaIvaAdq"
            );


        const cotizacionPorcentajeIvaAdq =
            document.getElementById(
                "cotizacionPorcentajeIvaAdq"
            );


        const cotizacionSubtotalAdq =
            document.getElementById(
                "cotizacionSubtotalAdq"
            );


        const cotizacionIvaAdq =
            document.getElementById(
                "cotizacionIvaAdq"
            );


        const cotizacionTotalAdq =
            document.getElementById(
                "cotizacionTotalAdq"
            );


        const cotizacionIvaLabelAdq =
            document.getElementById(
                "cotizacionIvaLabelAdq"
            );

        const seccionCotizacionesRegistradasAdq =
            document.getElementById(
                "seccionCotizacionesRegistradasAdq"
            );


        const listaCotizacionesRegistradasAdq =
            document.getElementById(
                "listaCotizacionesRegistradasAdq"
            );


        const contadorCotizacionesAdq =
            document.getElementById(
                "contadorCotizacionesAdq"
            );

        const accionesSeleccionCotizacionesAdq =
            document.getElementById(
                "accionesSeleccionCotizacionesAdq"
            );


        const contadorSeleccionCotizacionesAdq =
            document.getElementById(
                "contadorSeleccionCotizacionesAdq"
            );


        const btnEditarCotizacionSeleccionadaAdq =
            document.getElementById(
                "btnEditarCotizacionSeleccionadaAdq"
            );


        const btnEliminarCotizacionesSeleccionadasAdq =
            document.getElementById(
                "btnEliminarCotizacionesSeleccionadasAdq"
            );


        const cotizacionEditarIdAdq =
            document.getElementById(
                "cotizacionEditarIdAdq"
            );


        const tituloCapturaCotizacionAdq =
            document.getElementById(
                "tituloCapturaCotizacionAdq"
            );


        const subtituloCapturaCotizacionAdq =
            document.getElementById(
                "subtituloCapturaCotizacionAdq"
            );


        const badgeEdicionCotizacionAdq =
            document.getElementById(
                "badgeEdicionCotizacionAdq"
            );


        const btnCancelarEdicionCotizacionAdq =
            document.getElementById(
                "btnCancelarEdicionCotizacionAdq"
            );


        const textoGuardarCotizacionAdq =
            document.getElementById(
                "textoGuardarCotizacionAdq"
            );


        const btnAgregarProveedorAlternativoAdq =
            document.getElementById(
                "btnAgregarProveedorAlternativoAdq"
            );

        const btnFinalizarCotizacionAdq =
            document.getElementById(
                "btnFinalizarCotizacionAdq"
            );

            const btnIniciarCotizacionHu8Adq =
        document.getElementById(
            "btnIniciarCotizacionHu8Adq"
        );


        const seccionCapturaProveedorAdq =
            document.getElementById(
                "seccionCapturaProveedorAdq"
            );


        let solicitudCotizacionActualAdq =
            null;

        let cotizacionesRegistradasActualesAdq =
            [];


        let cotizacionEditandoActualAdq =
            null;

        let modoCapturaProveedorAdq =
            false;

        const archivosCotizacionAdq =
            document.getElementById(
                "ArchivosCotizacionAdq"
            );


        const listaArchivosCotizacionAdq =
            document.getElementById(
                "listaArchivosCotizacionAdq"
            );


        const contadorArchivosCotizacionAdq =
            document.getElementById(
                "contadorArchivosCotizacionAdq"
            );


        let archivosCotizacionSeleccionadosAdq =
            [];

        let archivosCotizacionEliminadosAdq =
            new Set();

        let reabrirAprobacionDespuesDetalleAdq =
            false;


        const archivosCotizacionEliminarInputsAdq =
            document.getElementById(
                "archivosCotizacionEliminarInputsAdq"
            );

        const modalConfirmacionDecisionPresupuestalElementAdq =
            document.getElementById(
                "modalConfirmacionDecisionPresupuestalAdq"
            );

        const modalResultadoDecisionPresupuestalElementAdq =
            document.getElementById(
                "modalResultadoDecisionPresupuestalAdq"
            );

        const modalFirmaDecisionPresupuestalElementAdq =
            document.getElementById(
                "modalFirmaDecisionPresupuestalAdq"
            );


        const folioFirmaDecisionPresupuestalAdq =
            document.getElementById(
                "folioFirmaDecisionPresupuestalAdq"
            );


        const etapaFirmaDecisionPresupuestalAdq =
            document.getElementById(
                "etapaFirmaDecisionPresupuestalAdq"
            );


        const decisionFirmaDecisionPresupuestalAdq =
            document.getElementById(
                "decisionFirmaDecisionPresupuestalAdq"
            );


        const cargandoFirmasDecisionPresupuestalAdq =
            document.getElementById(
                "cargandoFirmasDecisionPresupuestalAdq"
            );


        const sinFirmasDecisionPresupuestalAdq =
            document.getElementById(
                "sinFirmasDecisionPresupuestalAdq"
            );


        const firmasDecisionPresupuestalAdq =
            document.getElementById(
                "firmasDecisionPresupuestalAdq"
            );


        const firmaSeleccionadaDecisionPresupuestalAdq =
            document.getElementById(
                "firmaSeleccionadaDecisionPresupuestalAdq"
            );


        const pinDecisionPresupuestalAdq =
            document.getElementById(
                "pinDecisionPresupuestalAdq"
            );


        const btnVerPinDecisionPresupuestalAdq =
            document.getElementById(
                "btnVerPinDecisionPresupuestalAdq"
            );


        const btnFirmarDecisionPresupuestalAdq =
            document.getElementById(
                "btnFirmarDecisionPresupuestalAdq"
            );


        const textoBtnFirmarDecisionPresupuestalAdq =
            document.getElementById(
                "textoBtnFirmarDecisionPresupuestalAdq"
            );


        const mensajeErrorFirmaDecisionPresupuestalAdq =
            document.getElementById(
                "mensajeErrorFirmaDecisionPresupuestalAdq"
            );

        const tituloConfirmacionDecisionPresupuestalAdq =
            document.getElementById(
                "tituloConfirmacionDecisionPresupuestalAdq"
            );

        const folioConfirmacionDecisionPresupuestalAdq =
            document.getElementById(
                "folioConfirmacionDecisionPresupuestalAdq"
            );

        const mensajeConfirmacionDecisionPresupuestalAdq =
            document.getElementById(
                "mensajeConfirmacionDecisionPresupuestalAdq"
            );

        const etapaConfirmacionDecisionPresupuestalAdq =
            document.getElementById(
                "etapaConfirmacionDecisionPresupuestalAdq"
            );

        const btnConfirmarDecisionPresupuestalAdq =
            document.getElementById(
                "btnConfirmarDecisionPresupuestalAdq"
            );

        const tituloResultadoDecisionPresupuestalAdq =
            document.getElementById(
                "tituloResultadoDecisionPresupuestalAdq"
            );

        const mensajeResultadoDecisionPresupuestalAdq =
            document.getElementById(
                "mensajeResultadoDecisionPresupuestalAdq"
            );

        const btnGenerarSolicitudPagoAdq =
            document.getElementById(
                "btnGenerarSolicitudPagoAdq"
            );


        const modalSolicitudPagoElementAdq =
            document.getElementById(
                "modalSolicitudPagoAdq"
            );


        const solicitudPagoSolicitudIdAdq =
            document.getElementById(
                "solicitudPagoSolicitudIdAdq"
            );


        const folioSolicitudPagoAdq =
            document.getElementById(
                "folioSolicitudPagoAdq"
            );


        const areaSolicitudPagoAdq =
            document.getElementById(
                "areaSolicitudPagoAdq"
            );


        const proveedorSolicitudPagoAdq =
            document.getElementById(
                "proveedorSolicitudPagoAdq"
            );


        const subtotalSolicitudPagoAdq =
            document.getElementById(
                "subtotalSolicitudPagoAdq"
            );


        const ivaSolicitudPagoAdq =
            document.getElementById(
                "ivaSolicitudPagoAdq"
            );


        const totalSolicitudPagoAdq =
            document.getElementById(
                "totalSolicitudPagoAdq"
            );


        const companiaSolicitudPagoAdq =
            document.getElementById(
                "companiaSolicitudPagoAdq"
            );


        const conceptoSolicitudPagoAdq =
            document.getElementById(
                "conceptoSolicitudPagoAdq"
            );


        const bancoSolicitudPagoAdq =
            document.getElementById(
                "bancoSolicitudPagoAdq"
            );


        const cuentaSolicitudPagoAdq =
            document.getElementById(
                "cuentaSolicitudPagoAdq"
            );


        const clabeSolicitudPagoAdq =
            document.getElementById(
                "clabeSolicitudPagoAdq"
            );


        const comprobanteAdjuntoSolicitudPagoAdq =
            document.getElementById(
                "comprobanteAdjuntoSolicitudPagoAdq"
            );


        const retencionIvaSolicitudPagoAdq =
            document.getElementById(
                "retencionIvaSolicitudPagoAdq"
            );


        const retencionIsrSolicitudPagoAdq =
            document.getElementById(
                "retencionIsrSolicitudPagoAdq"
            );


        const otrosImpuestosSolicitudPagoAdq =
            document.getElementById(
                "otrosImpuestosSolicitudPagoAdq"
            );


        const otrosServiciosSolicitudPagoAdq =
            document.getElementById(
                "otrosServiciosSolicitudPagoAdq"
            );


        const tipoDocumentoSolicitudPagoAdq =
            document.getElementById(
                "tipoDocumentoSolicitudPagoAdq"
            );


        const mensajeSolicitudPagoAdq =
            document.getElementById(
                "mensajeSolicitudPagoAdq"
            );


        // =========================================================
        // HU#1 - PLAN DE PAGOS Y PARCIALIDADES
        // =========================================================

        const tablaParcialidadesAdq =
            document.getElementById("adqTablaParcialidades");

        const contenedorParcialidadesAdq =
            document.getElementById("adqContenedorParcialidades");

        const btnAgregarParcialidadAdq =
            document.getElementById("adqBtnAgregarParcialidad");

        const totalParcialidadesAdq =
            document.getElementById("adqParcialidadesTotal");

        const porcentajeParcialidadesAdq =
            document.getElementById("adqParcialidadesPorcentaje");

        const pendienteParcialidadesAdq =
            document.getElementById("adqParcialidadesPendiente");

        const barraParcialidadesAdq =
            document.getElementById("adqBarraParcialidades");

        const mensajeParcialidadesAdq =
            document.getElementById("adqMensajeParcialidades");

        let basePagoParcialidadesAdq = {
            subtotal: 0,
            iva: 0
        };

        let porcentajesParcialidadesAdq = [100];

        function modalidadPagoActualAdq() {
            return document.querySelector(
                'input[name="modalidadPagoAdq"]:checked'
            )?.value ?? "Unico";
        }

        function numeroPagoAdq(elemento) {
            const valor = Number(elemento?.value ?? 0);
            return Number.isFinite(valor) ? valor : NaN;
        }

        function redondearPagoAdq(valor) {
            return Math.round((valor + Number.EPSILON) * 100) / 100;
        }

        function totalFinalParcialidadesAdq() {
            return redondearPagoAdq(
                basePagoParcialidadesAdq.subtotal
                + basePagoParcialidadesAdq.iva
                - numeroPagoAdq(retencionIvaSolicitudPagoAdq)
                - numeroPagoAdq(retencionIsrSolicitudPagoAdq)
                + numeroPagoAdq(otrosImpuestosSolicitudPagoAdq)
                + numeroPagoAdq(otrosServiciosSolicitudPagoAdq)
            );
        }

        function importesParcialidadesAdq(total) {
            const porcentajes = modalidadPagoActualAdq() === "Unico"
                ? [100]
                : porcentajesParcialidadesAdq;

            const importes = [];
            let acumulado = 0;

            porcentajes.forEach((porcentaje, indice) => {
                const importe = indice === porcentajes.length - 1
                    ? redondearPagoAdq(total - acumulado)
                    : redondearPagoAdq(total * porcentaje / 100);

                importes.push(importe);
                acumulado = redondearPagoAdq(acumulado + importe);
            });

            return importes;
        }

        function renderizarParcialidadesAdq() {
            if (!tablaParcialidadesAdq) return;

            const esParcial = modalidadPagoActualAdq() === "Parcialidades";
            const total = totalFinalParcialidadesAdq();

            contenedorParcialidadesAdq.classList.toggle(
                "d-none", !esParcial
            );

            const porcentajes = esParcial
                ? porcentajesParcialidadesAdq
                : [100];

            const suma = porcentajes.reduce((a, b) => a + b, 0);
            const importes = importesParcialidadesAdq(total);

            tablaParcialidadesAdq.replaceChildren();

            if (esParcial) {
                porcentajes.forEach((porcentaje, indice) => {
                    const fila = document.createElement("tr");

                    const numero = document.createElement("td");
                    numero.textContent = `Pago ${indice + 1}`;

                    const celdaPorcentaje = document.createElement("td");
                    const input = document.createElement("input");

                    input.type = "number";
                    input.className = "form-control form-control-sm";
                    input.min = "0.0001";
                    input.max = "100";
                    input.step = "0.0001";
                    input.value = porcentaje;
                    input.dataset.indice = indice;
                    input.setAttribute(
                        "aria-label",
                        `Porcentaje de parcialidad ${indice + 1}`
                    );

                    celdaPorcentaje.appendChild(input);

                    const importe = document.createElement("td");
                    importe.className = "text-end fw-semibold";
                    importe.textContent = Number.isFinite(total)
                        ? formatearMonedaAdq(importes[indice])
                        : "—";

                    const accion = document.createElement("td");
                    accion.className = "text-center";

                    const eliminar = document.createElement("button");
                    eliminar.type = "button";
                    eliminar.className = "btn btn-sm btn-outline-danger";
                    eliminar.dataset.eliminarIndice = indice;
                    eliminar.disabled = porcentajes.length <= 2;
                    eliminar.setAttribute(
                        "aria-label",
                        `Eliminar parcialidad ${indice + 1}`
                    );
                    eliminar.innerHTML = '<i class="bi bi-trash"></i>';

                    accion.appendChild(eliminar);
                    fila.append(numero, celdaPorcentaje, importe, accion);
                    tablaParcialidadesAdq.appendChild(fila);
                });
            }

            totalParcialidadesAdq.textContent = Number.isFinite(total)
                ? formatearMonedaAdq(total)
                : "—";

            porcentajeParcialidadesAdq.textContent =
                `${suma.toFixed(4).replace(/\.?0+$/, "")}%`;

            const pendienteDistribuir = Number.isFinite(total)
                ? redondearPagoAdq(total * Math.max(0, 100 - suma) / 100)
                : NaN;

            pendienteParcialidadesAdq.textContent =
                Number.isFinite(pendienteDistribuir)
                    ? formatearMonedaAdq(pendienteDistribuir)
                    : "—";

            barraParcialidadesAdq.style.width =
                `${Math.max(0, Math.min(100, suma))}%`;

            barraParcialidadesAdq.setAttribute(
                "aria-valuenow",
                String(Math.max(0, Math.min(100, suma)))
            );

            const valido = Number.isFinite(total)
                && total > 0
                && porcentajes.every(p =>
                    Number.isFinite(p) && p > 0
                    && p <= 100
                    && Math.round(p * 10000) === p * 10000
                )
                && Math.abs(suma - 100) < 0.000001
                && (!esParcial || porcentajes.length >= 2)
                && importes.every(i => i > 0);

            mensajeParcialidadesAdq.textContent = !Number.isFinite(total)
                || total <= 0
                ? "El total del pago debe ser mayor que cero."
                : suma > 100
                    ? "La distribución excede el 100%."
                    : valido
                        ? "Distribución completa al 100%."
                        : `Revisa los porcentajes e importes. Distribuido: ${suma.toFixed(4)}%.`;

            mensajeParcialidadesAdq.classList.toggle(
                "text-danger", !valido
            );
            mensajeParcialidadesAdq.classList.toggle(
                "text-success", valido
            );

            barraParcialidadesAdq.classList.toggle(
                "bg-danger", suma > 100
            );

            if (btnAgregarParcialidadAdq) {
                btnAgregarParcialidadAdq.disabled =
                    porcentajesParcialidadesAdq.length >= 100;
            }

            return valido;
        }

        document.querySelectorAll(
            'input[name="modalidadPagoAdq"]'
        ).forEach(radio => radio.addEventListener("change", () => {
            if (modalidadPagoActualAdq() === "Parcialidades") {
                porcentajesParcialidadesAdq = [50, 50];
            } else {
                porcentajesParcialidadesAdq = [100];
            }

            renderizarParcialidadesAdq();
        }));

        btnAgregarParcialidadAdq?.addEventListener("click", () => {
            if (porcentajesParcialidadesAdq.length >= 100) return;

            const ultimo = porcentajesParcialidadesAdq.length - 1;
            const restante = porcentajesParcialidadesAdq[ultimo];

            if (restante > 0.0001) {
                const primeraParte =
                    Math.round(restante * 5000) / 10000;

                const segundaParte =
                    Math.round((restante - primeraParte) * 10000) / 10000;

                if (primeraParte > 0 && segundaParte > 0) {
                    porcentajesParcialidadesAdq[ultimo] = primeraParte;
                    porcentajesParcialidadesAdq.push(segundaParte);
                } else {
                    porcentajesParcialidadesAdq.push(0);
                }
            } else {
                porcentajesParcialidadesAdq.push(0);
            }

            renderizarParcialidadesAdq();
        });

        tablaParcialidadesAdq?.addEventListener("change", event => {
            const input = event.target.closest("input[data-indice]");
            if (!input) return;

            const indice = Number(input.dataset.indice);
            porcentajesParcialidadesAdq[indice] =
                input.value === "" ? 0 : Number(input.value);

            renderizarParcialidadesAdq();

            const nuevoInput = tablaParcialidadesAdq.querySelector(
                `input[data-indice="${indice}"]`
            );

            nuevoInput?.focus();
        });

        tablaParcialidadesAdq?.addEventListener("click", event => {
            const boton = event.target.closest(
                "button[data-eliminar-indice]"
            );
            if (!boton || porcentajesParcialidadesAdq.length <= 2) return;

            const indice = Number(boton.dataset.eliminarIndice);
            porcentajesParcialidadesAdq.splice(indice, 1);
            renderizarParcialidadesAdq();
        });

        [
            retencionIvaSolicitudPagoAdq,
            retencionIsrSolicitudPagoAdq,
            otrosImpuestosSolicitudPagoAdq,
            otrosServiciosSolicitudPagoAdq
        ].forEach(elemento => {
            elemento?.addEventListener(
                "input", renderizarParcialidadesAdq
            );
        });

        function obtenerParcialidadesValidasAdq() {
            if (!renderizarParcialidadesAdq()) {
                throw new Error(
                    "El plan de pagos debe sumar 100%, tener importes positivos y contener al menos dos parcialidades cuando corresponda."
                );
            }

            const porcentajes = modalidadPagoActualAdq() === "Unico"
                ? [100]
                : porcentajesParcialidadesAdq;

            return porcentajes.map(porcentaje => ({
                porcentaje
            }));
        }


        // =========================================================
        // DATOS DE PAGO - APROBACIÓN PRESUPUESTAL
        // =========================================================

        const btnConfirmarGenerarSolicitudPagoAdq =
            document.getElementById(
                "btnConfirmarGenerarSolicitudPagoAdq"
            );

        // =========================================================
        // DATOS DE PAGO - DETALLE DEL CREADOR
        // =========================================================

        const seccionDatosPagoDetalleAdq =
            document.getElementById(
                "seccionDatosPagoDetalleAdq"
            );


        const cargandoDatosPagoDetalleAdq =
            document.getElementById(
                "cargandoDatosPagoDetalleAdq"
            );


        const errorDatosPagoDetalleAdq =
            document.getElementById(
                "errorDatosPagoDetalleAdq"
            );


        const sinDatosPagoDetalleAdq =
            document.getElementById(
                "sinDatosPagoDetalleAdq"
            );


        const contenidoDatosPagoDetalleAdq =
            document.getElementById(
                "contenidoDatosPagoDetalleAdq"
            );


        const companiaDatosPagoDetalleAdq =
            document.getElementById(
                "companiaDatosPagoDetalleAdq"
            );


        const areaDatosPagoDetalleAdq =
            document.getElementById(
                "areaDatosPagoDetalleAdq"
            );


        const proveedorDatosPagoDetalleAdq =
            document.getElementById(
                "proveedorDatosPagoDetalleAdq"
            );


        const conceptoDatosPagoDetalleAdq =
            document.getElementById(
                "conceptoDatosPagoDetalleAdq"
            );


        const monedaDatosPagoDetalleAdq =
            document.getElementById(
                "monedaDatosPagoDetalleAdq"
            );


        const formaPagoDatosPagoDetalleAdq =
            document.getElementById(
                "formaPagoDatosPagoDetalleAdq"
            );


        const comprobanteDatosPagoDetalleAdq =
            document.getElementById(
                "comprobanteDatosPagoDetalleAdq"
            );


        const bancoDatosPagoDetalleAdq =
            document.getElementById(
                "bancoDatosPagoDetalleAdq"
            );


        const cuentaDatosPagoDetalleAdq =
            document.getElementById(
                "cuentaDatosPagoDetalleAdq"
            );


        const clabeDatosPagoDetalleAdq =
            document.getElementById(
                "clabeDatosPagoDetalleAdq"
            );


        const subtotalDatosPagoDetalleAdq =
            document.getElementById(
                "subtotalDatosPagoDetalleAdq"
            );


        const ivaDatosPagoDetalleAdq =
            document.getElementById(
                "ivaDatosPagoDetalleAdq"
            );


        const retencionIvaDatosPagoDetalleAdq =
            document.getElementById(
                "retencionIvaDatosPagoDetalleAdq"
            );


        const retencionIsrDatosPagoDetalleAdq =
            document.getElementById(
                "retencionIsrDatosPagoDetalleAdq"
            );


        const otrosImpuestosDatosPagoDetalleAdq =
            document.getElementById(
                "otrosImpuestosDatosPagoDetalleAdq"
            );


        const otrosServiciosDatosPagoDetalleAdq =
            document.getElementById(
                "otrosServiciosDatosPagoDetalleAdq"
            );


        const totalDatosPagoDetalleAdq =
            document.getElementById(
                "totalDatosPagoDetalleAdq"
            );


        const pagoCompaniaDetalleAdq =
            document.getElementById(
                "pagoCompaniaDetalleAdq"
            );


        const pagoMonedaDetalleAdq =
            document.getElementById(
                "pagoMonedaDetalleAdq"
            );


        const pagoFormaPagoDetalleAdq =
            document.getElementById(
                "pagoFormaPagoDetalleAdq"
            );


        const pagoConceptoDetalleAdq =
            document.getElementById(
                "pagoConceptoDetalleAdq"
            );


        const pagoBancoDetalleAdq =
            document.getElementById(
                "pagoBancoDetalleAdq"
            );


        const pagoCuentaDetalleAdq =
            document.getElementById(
                "pagoCuentaDetalleAdq"
            );


        const pagoClabeDetalleAdq =
            document.getElementById(
                "pagoClabeDetalleAdq"
            );


        const pagoSubtotalDetalleAdq =
            document.getElementById(
                "pagoSubtotalDetalleAdq"
            );


        const pagoIvaDetalleAdq =
            document.getElementById(
                "pagoIvaDetalleAdq"
            );


        const pagoRetencionesDetalleAdq =
            document.getElementById(
                "pagoRetencionesDetalleAdq"
            );


        const pagoTotalDetalleAdq =
            document.getElementById(
                "pagoTotalDetalleAdq"
            );


        const pagoComprobanteDetalleAdq =
            document.getElementById(
                "pagoComprobanteDetalleAdq"
            );

        const seccionHistorialPresupuestalDetalleAdq =
            document.getElementById(
                "seccionHistorialPresupuestalDetalleAdq"
            );

        const historialPresupuestalDetalleAdq =
            document.getElementById(
                "historialPresupuestalDetalleAdq"
            );

        const cargandoHistorialPresupuestalDetalleAdq =
            document.getElementById(
                "cargandoHistorialPresupuestalDetalleAdq"
            );

        const errorHistorialPresupuestalDetalleAdq =
            document.getElementById(
                "errorHistorialPresupuestalDetalleAdq"
            );

        const sinHistorialPresupuestalDetalleAdq =
            document.getElementById(
                "sinHistorialPresupuestalDetalleAdq"
            );

        const badgeHistorialPresupuestalDetalleAdq =
            document.getElementById(
                "badgeHistorialPresupuestalDetalleAdq"
            );


        let decisionPresupuestalPendienteAdq =
            null;

        let temporizadorResultadoPresupuestalAdq =
            null;


        // =========================================================
        // RESTAURAR COTIZACIÓN AL CERRAR SOLICITUD DE PAGO
        // =========================================================

        modalSolicitudPagoElementAdq
            ?.addEventListener(
                "hidden.bs.modal",
                function() {

                    // =====================================================
                    // RECALCULAR BOTONES DE COTIZACIONES
                    // =====================================================

                    renderizarCotizacionesRegistradasAdq(
                        cotizacionesRegistradasActualesAdq
                    );


                    // =====================================================
                    // RESTAURAR EL MODAL DE COTIZACIÓN
                    // =====================================================

                    const modalCotizacion =
                        bootstrap.Modal.getInstance(
                            modalCotizacionElement
                        );


                    if (
                        modalCotizacionElement
                        &&
                        modalCotizacionElement.classList.contains(
                            "show"
                        )
                    ) {

                        /*
                         * Bootstrap elimina modal-open al cerrar el modal
                         * superior. Como el de cotización sigue abierto,
                         * restauramos el estado correctamente.
                         */
                        document.body.classList.add(
                            "modal-open"
                        );
                    }
                }
            );

        function actualizarModoCapturaCotizacionAdq() {

            const cotizacionEditarId =
                Number(
                    cotizacionEditarIdAdq
                        ?.value
                    ??
                    0
                );


            const totalCotizaciones =
                Array.isArray(
                    cotizacionesRegistradasActualesAdq
                )
                    ? cotizacionesRegistradasActualesAdq.length
                    : 0;


            const estaEditando =
                cotizacionEditarId >
                0;


            const esPrimeraCotizacion =
                totalCotizaciones ===
                0;


            const debeCapturarProveedor =
                estaEditando
                ||
                esPrimeraCotizacion
                ||
                modoCapturaProveedorAdq;


            // =====================================================
            // PROVEEDOR
            // =====================================================

            const proveedor =
                document.getElementById(
                    "cotizacionNombreProveedorAdq"
                );


            if (
                proveedor
            ) {

                proveedor.required =
                    debeCapturarProveedor;
            }


            // =====================================================
            // PRECIOS
            // =====================================================

            document
                .querySelectorAll(
                    ".cotizacion-precio-unitario-adq"
                )
                .forEach(
                    function(
                        input
                    ) {

                        input.required =
                            debeCapturarProveedor;
                    }
                );


            // =====================================================
            // EVIDENCIAS
            // =====================================================

            document
                .querySelectorAll(
                    ".cotizacion-evidencia-adq"
                )
                .forEach(
                    function(
                        input
                    ) {

                        /*
                         * Al editar NO obligamos a volver a subir
                         * una evidencia que ya existe.
                         */
                        input.required =
                            !estaEditando
                            &&
                            debeCapturarProveedor;
                    }
                );


            // =====================================================
            // TEXTO DEL BOTÓN
            // =====================================================

            if (
                textoGuardarCotizacionAdq
            ) {

                if (
                    estaEditando
                ) {

                    textoGuardarCotizacionAdq.textContent =
                        "Guardar cambios";
                }
                else if (
                    debeCapturarProveedor
                ) {

                    textoGuardarCotizacionAdq.textContent =
                        "Guardar cotización";
                }
                else {

                    textoGuardarCotizacionAdq.textContent =
                        "Listo";
                }
            }
        }

        function abrirConfirmacionDecisionPresupuestalAdq(
            datos
        ) {

            if (
                !datos
                ||
                !datos.detalleId
                ||
                !datos.decision
            ) {
                return;
            }


            decisionPresupuestalPendienteAdq =
                datos;


            const esAprobacion =
                datos.decision ===
                "APROBAR";


            if (
                tituloConfirmacionDecisionPresupuestalAdq
            ) {

                tituloConfirmacionDecisionPresupuestalAdq.textContent =
                    esAprobacion
                        ? "Confirmar aprobación"
                        : "Confirmar declinación";
            }


            if (
                folioConfirmacionDecisionPresupuestalAdq
            ) {

                folioConfirmacionDecisionPresupuestalAdq.textContent =
                    datos.folio
                    ??
                    "";
            }


            if (
                mensajeConfirmacionDecisionPresupuestalAdq
            ) {

                mensajeConfirmacionDecisionPresupuestalAdq.textContent =
                    esAprobacion
                        ? "¿Estás seguro de que deseas aprobar esta solicitud presupuestal?"
                        : "¿Estás seguro de que deseas declinar esta solicitud presupuestal?";
            }


            if (
                etapaConfirmacionDecisionPresupuestalAdq
            ) {

                etapaConfirmacionDecisionPresupuestalAdq.textContent =
                    datos.etapa
                        ? `Etapa: ${datos.etapa}`
                        : "";
            }


            if (
                btnConfirmarDecisionPresupuestalAdq
            ) {

                btnConfirmarDecisionPresupuestalAdq.className =
                    esAprobacion
                        ? "btn btn-success"
                        : "btn btn-danger";


                btnConfirmarDecisionPresupuestalAdq.innerHTML =
                    esAprobacion
                        ? `<i class="bi bi-check-circle me-1"></i> Sí, aprobar`
                        : `<i class="bi bi-x-circle me-1"></i> Sí, declinar`;
            }


            bootstrap.Modal
                .getOrCreateInstance(
                    modalConfirmacionDecisionPresupuestalElementAdq
                )
                .show();
        }

        function actualizarEstadoBotonFirmaDecisionAdq() {

            if (
                !btnFirmarDecisionPresupuestalAdq
            ) {
                return;
            }


            const firmaId =
                Number(
                    firmaSeleccionadaDecisionPresupuestalAdq
                        ?.value
                    ??
                    0
                );


            const pin =
                pinDecisionPresupuestalAdq
                    ?.value
                    ?.trim()
                ??
                "";


            btnFirmarDecisionPresupuestalAdq.disabled =
                firmaId <= 0
                ||
                pin.length < 4;
        }


        function seleccionarFirmaDecisionAdq(
            firmaId
        ) {

            if (
                !firmaSeleccionadaDecisionPresupuestalAdq
            ) {
                return;
            }


            firmaSeleccionadaDecisionPresupuestalAdq.value =
                String(
                    firmaId
                );


            firmasDecisionPresupuestalAdq
                ?.querySelectorAll(
                    ".adq-signature-approval-option"
                )
                .forEach(
                    function(
                        elemento
                    ) {

                        elemento.classList.toggle(
                            "is-selected",
                            Number(
                                elemento.dataset.firmaId
                            ) ===
                            Number(
                                firmaId
                            )
                        );
                    }
                );


            actualizarEstadoBotonFirmaDecisionAdq();
        }


        function renderizarFirmasDecisionAdq(
            firmas
        ) {

            if (
                !firmasDecisionPresupuestalAdq
            ) {
                return;
            }


            firmasDecisionPresupuestalAdq.innerHTML =
                "";


            if (
                !Array.isArray(
                    firmas
                )
                ||
                firmas.length ===
                0
            ) {

                firmasDecisionPresupuestalAdq.classList.add(
                    "d-none"
                );

                sinFirmasDecisionPresupuestalAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );

                return;
            }


            sinFirmasDecisionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            firmasDecisionPresupuestalAdq.classList.remove(
                "d-none"
            );


            firmas.forEach(
                function(
                    firma
                ) {

                    const tarjeta =
                        document.createElement(
                            "div"
                        );


                    tarjeta.className =
                        "adq-signature-approval-option";


                    tarjeta.dataset.firmaId =
                        String(
                            firma.id
                        );


                    tarjeta.innerHTML = `
                <div class="adq-signature-approval-image">
                    <img src="${firma.rutaArchivo}"
                         alt="Firma ${firma.nombreFirma}">
                </div>

                <div class="adq-signature-approval-name">
                    ${firma.nombreFirma}
                </div>

                <div class="adq-signature-approval-meta">
                    ${firma.tipoFirma}
                    ${firma.esPredeterminada ? " · Predeterminada" : ""}
                </div>
            `;


                    tarjeta.addEventListener(
                        "click",
                        function() {

                            seleccionarFirmaDecisionAdq(
                                firma.id
                            );
                        }
                    );


                    firmasDecisionPresupuestalAdq.appendChild(
                        tarjeta
                    );
                }
            );


            const predeterminada =
                firmas.find(
                    function(
                        firma
                    ) {

                        return firma.esPredeterminada;
                    }
                );


            if (
                predeterminada
            ) {

                seleccionarFirmaDecisionAdq(
                    predeterminada.id
                );
            }
            else if (
                firmas.length >
                0
            ) {

                seleccionarFirmaDecisionAdq(
                    firmas[0].id
                );
            }
        }


        async function cargarFirmasDecisionAdq() {

            cargandoFirmasDecisionPresupuestalAdq
                ?.classList
                .remove(
                    "d-none"
                );


            firmasDecisionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            sinFirmasDecisionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            try {

                const response =
                    await fetch(
                        "?handler=MisFirmas",
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cargar tus firmas."
                    );
                }


                if (
                    !resultado.tienePin
                ) {

                    throw new Error(
                        "Debes configurar tu PIN desde Mis firmas antes de autorizar una aprobación."
                    );
                }


                const firmas =
                    Array.isArray(
                        resultado.ultimasFirmas
                    )
                        &&
                        resultado.ultimasFirmas.length >
                        0

                        ? resultado.ultimasFirmas

                        : resultado.firmas;


                renderizarFirmasDecisionAdq(
                    firmas
                );

            }
            catch (
            error
            ) {

                if (
                    mensajeErrorFirmaDecisionPresupuestalAdq
                ) {

                    mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                        error.message
                        ??
                        "No fue posible cargar tus firmas.";


                    mensajeErrorFirmaDecisionPresupuestalAdq.classList.remove(
                        "d-none"
                    );
                }
            }
            finally {

                cargandoFirmasDecisionPresupuestalAdq
                    ?.classList
                    .add(
                        "d-none"
                    );
            }
        }


        async function abrirFirmaDecisionPresupuestalAdq() {

            const datos =
                decisionPresupuestalPendienteAdq;


            if (
                !datos
                ||
                Number(
                    datos.detalleId
                ) <= 0
            ) {
                return;
            }


            if (
                firmaSeleccionadaDecisionPresupuestalAdq
            ) {

                firmaSeleccionadaDecisionPresupuestalAdq.value =
                    "";
            }


            if (
                pinDecisionPresupuestalAdq
            ) {

                pinDecisionPresupuestalAdq.value =
                    "";

                pinDecisionPresupuestalAdq.type =
                    "password";
            }


            if (
                mensajeErrorFirmaDecisionPresupuestalAdq
            ) {

                mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                    "";

                mensajeErrorFirmaDecisionPresupuestalAdq.classList.add(
                    "d-none"
                );
            }


            if (
                folioFirmaDecisionPresupuestalAdq
            ) {

                folioFirmaDecisionPresupuestalAdq.textContent =
                    datos.folio
                    ??
                    "—";
            }


            if (
                etapaFirmaDecisionPresupuestalAdq
            ) {

                etapaFirmaDecisionPresupuestalAdq.textContent =
                    datos.etapa
                    ??
                    "—";
            }


            const esAprobacion =
                datos.decision ===
                "APROBAR";


            if (
                decisionFirmaDecisionPresupuestalAdq
            ) {

                decisionFirmaDecisionPresupuestalAdq.textContent =
                    esAprobacion
                        ? "APROBAR"
                        : "DECLINAR";


                decisionFirmaDecisionPresupuestalAdq.className =
                    esAprobacion
                        ? "badge rounded-pill text-bg-success"
                        : "badge rounded-pill text-bg-danger";
            }


            if (
                textoBtnFirmarDecisionPresupuestalAdq
            ) {

                textoBtnFirmarDecisionPresupuestalAdq.textContent =
                    esAprobacion
                        ? "Firmar y aprobar"
                        : "Firmar y declinar";
            }


            if (
                btnFirmarDecisionPresupuestalAdq
            ) {

                btnFirmarDecisionPresupuestalAdq.className =
                    esAprobacion
                        ? "btn btn-success"
                        : "btn btn-danger";

                btnFirmarDecisionPresupuestalAdq.disabled =
                    true;
            }


            bootstrap.Modal
                .getInstance(
                    modalConfirmacionDecisionPresupuestalElementAdq
                )
                ?.hide();


            bootstrap.Modal
                .getOrCreateInstance(
                    modalFirmaDecisionPresupuestalElementAdq
                )
                .show();


            await cargarFirmasDecisionAdq();


            actualizarEstadoBotonFirmaDecisionAdq();
        }

        // =========================================================
        // CONFIGURACIÓN DE APROBADORES PRESUPUESTALES
        // =========================================================

        const btnConfigurarAprobadoresAdq =
            document.getElementById(
                "btnConfigurarAprobadoresAdq"
            );


        const modalConfigurarAprobadoresElementAdq =
            document.getElementById(
                "modalConfigurarAprobadoresAdq"
            );


        const tablaConfiguracionAprobadoresAdqBody =
            document.getElementById(
                "tablaConfiguracionAprobadoresAdqBody"
            );


        const btnGuardarConfiguracionAprobadoresAdq =
            document.getElementById(
                "btnGuardarConfiguracionAprobadoresAdq"
            );


        let modalConfigurarAprobadoresAdq =
            null;


        let usuariosResponsablesConfiguracionAdq =
            [];


        let usuariosAsistentesConfiguracionAdq =
            [];


        let etapasConfiguracionAprobadoresAdq =
            [];

        // =========================================================
        // DEFINIR HANDLER AL GUARDAR COTIZACIÓN
        // =========================================================

        formCotizacionAdq
            ?.addEventListener(
                "submit",
                function(
                    event
                ) {

                    const cotizacionEditarId =
                        Number(
                            cotizacionEditarIdAdq
                                ?.value
                            ??
                            0
                        );


                    const totalCotizacionesRegistradas =
                        Array.isArray(
                            cotizacionesRegistradasActualesAdq
                        )
                            ? cotizacionesRegistradasActualesAdq.length
                            : 0;


                    // =====================================================
                    // 1. MODO EDICIÓN
                    // =====================================================

                    if (
                        cotizacionEditarId >
                        0
                    ) {

                        formCotizacionAdq.action =
                            `${window.location.pathname}?handler=EditarCotizacion`;

                        return;
                    }


                    // =====================================================
                    // 2. PRIMERA COTIZACIÓN
                    // =====================================================
                    //
                    // Si todavía no existe ningún proveedor registrado,
                    // permitimos guardar normalmente.
                    // =====================================================

                    if (
                        totalCotizacionesRegistradas ===
                        0
                    ) {

                        formCotizacionAdq.action =
                            `${window.location.pathname}?handler=GuardarCotizacion`;

                        return;
                    }


                    // =====================================================
                    // 3. NUEVO PROVEEDOR ALTERNATIVO
                    // =====================================================
                    //
                    // Solamente guardamos otra cotización cuando el usuario
                    // presionó explícitamente "Agregar proveedor alternativo".
                    // =====================================================

                    if (
                        modoCapturaProveedorAdq
                    ) {

                        formCotizacionAdq.action =
                            `${window.location.pathname}?handler=GuardarCotizacion`;

                        return;
                    }


                    // =====================================================
                    // 4. YA EXISTEN COTIZACIONES Y NO HAY NUEVA CAPTURA
                    // =====================================================
                    //
                    // No enviamos el formulario para evitar crear
                    // un proveedor vacío/adicional.
                    // =====================================================

                    event.preventDefault();


                    bootstrap.Modal
                        .getInstance(
                            modalCotizacionElement
                        )
                        ?.hide();
                }
            );

        const modalPresupuestoElementAdq =
            document.getElementById(
                "modalPresupuestoAdq"
            );

        const presupuestoSolicitudIdAdq =
            document.getElementById(
                "presupuestoSolicitudIdAdq"
            );

        const folioPresupuestoAdq =
            document.getElementById(
                "folioPresupuestoAdq"
            );

        const proveedorPresupuestoAdq =
            document.getElementById(
                "proveedorPresupuestoAdq"
            );

        const subtotalPresupuestoAdq =
            document.getElementById(
                "subtotalPresupuestoAdq"
            );

        const ivaPresupuestoAdq =
            document.getElementById(
                "ivaPresupuestoAdq"
            );

        const totalPresupuestoAdq =
            document.getElementById(
                "totalPresupuestoAdq"
            );

        const comentarioPresupuestoAdq =
            document.getElementById(
                "comentarioPresupuestoAdq"
            );

        const btnConfirmarPresupuestoAdq =
            document.getElementById(
                "btnConfirmarPresupuestoAdq"
            );

        let solicitudPresupuestoActualAdq = null;

        // =========================================================
        // APROBACIÓN PRESUPUESTAL
        // =========================================================

        const modalAprobacionPresupuestalElementAdq =
            document.getElementById(
                "modalAprobacionPresupuestalAdq"
            );


        const detalleAprobacionPresupuestalIdAdq =
            document.getElementById(
                "detalleAprobacionPresupuestalIdAdq"
            );


        const solicitudAprobacionPresupuestalIdAdq =
            document.getElementById(
                "solicitudAprobacionPresupuestalIdAdq"
            );

        const seccionHistorialAprobacionPresupuestalAdq =
            document.getElementById(
                "seccionHistorialAprobacionPresupuestalAdq"
            );


        const historialAprobacionPresupuestalAdq =
            document.getElementById(
                "historialAprobacionPresupuestalAdq"
            );


        const cargandoHistorialAprobacionPresupuestalAdq =
            document.getElementById(
                "cargandoHistorialAprobacionPresupuestalAdq"
            );


        const errorHistorialAprobacionPresupuestalAdq =
            document.getElementById(
                "errorHistorialAprobacionPresupuestalAdq"
            );


        const sinHistorialAprobacionPresupuestalAdq =
            document.getElementById(
                "sinHistorialAprobacionPresupuestalAdq"
            );


        const badgeEstatusFlujoPresupuestalAdq =
            document.getElementById(
                "badgeEstatusFlujoPresupuestalAdq"
            );


        const folioAprobacionPresupuestalAdq =
            document.getElementById(
                "folioAprobacionPresupuestalAdq"
            );


        const tituloAprobacionPresupuestalAdq =
            document.getElementById(
                "tituloAprobacionPresupuestalAdq"
            );


        const etapaAprobacionPresupuestalAdq =
            document.getElementById(
                "etapaAprobacionPresupuestalAdq"
            );


        const montoAprobacionPresupuestalAdq =
            document.getElementById(
                "montoAprobacionPresupuestalAdq"
            );


        const solicitanteAprobacionPresupuestalAdq =
            document.getElementById(
                "solicitanteAprobacionPresupuestalAdq"
            );


        const areaAprobacionPresupuestalAdq =
            document.getElementById(
                "areaAprobacionPresupuestalAdq"
            );


        const proveedorAprobacionPresupuestalAdq =
            document.getElementById(
                "proveedorAprobacionPresupuestalAdq"
            );


        const comentarioSolicitudPresupuestalAdq =
            document.getElementById(
                "comentarioSolicitudPresupuestalAdq"
            );

        // =========================================================
        // DATOS DE SOLICITUD DE PAGO - APROBACIÓN
        // =========================================================

        const cargandoDatosPagoAprobacionAdq =
            document.getElementById(
                "cargandoDatosPagoAprobacionAdq"
            );


        const errorDatosPagoAprobacionAdq =
            document.getElementById(
                "errorDatosPagoAprobacionAdq"
            );


        const contenidoDatosPagoAprobacionAdq =
            document.getElementById(
                "contenidoDatosPagoAprobacionAdq"
            );


        const companiaDatosPagoAprobacionAdq =
            document.getElementById(
                "companiaDatosPagoAprobacionAdq"
            );


        const areaDatosPagoAprobacionAdq =
            document.getElementById(
                "areaDatosPagoAprobacionAdq"
            );


        const proveedorDatosPagoAprobacionAdq =
            document.getElementById(
                "proveedorDatosPagoAprobacionAdq"
            );


        const conceptoDatosPagoAprobacionAdq =
            document.getElementById(
                "conceptoDatosPagoAprobacionAdq"
            );


        const monedaDatosPagoAprobacionAdq =
            document.getElementById(
                "monedaDatosPagoAprobacionAdq"
            );


        const formaPagoDatosPagoAprobacionAdq =
            document.getElementById(
                "formaPagoDatosPagoAprobacionAdq"
            );


        const comprobanteDatosPagoAprobacionAdq =
            document.getElementById(
                "comprobanteDatosPagoAprobacionAdq"
            );


        const bancoDatosPagoAprobacionAdq =
            document.getElementById(
                "bancoDatosPagoAprobacionAdq"
            );


        const cuentaDatosPagoAprobacionAdq =
            document.getElementById(
                "cuentaDatosPagoAprobacionAdq"
            );


        const clabeDatosPagoAprobacionAdq =
            document.getElementById(
                "clabeDatosPagoAprobacionAdq"
            );


        const subtotalDatosPagoAprobacionAdq =
            document.getElementById(
                "subtotalDatosPagoAprobacionAdq"
            );


        const ivaDatosPagoAprobacionAdq =
            document.getElementById(
                "ivaDatosPagoAprobacionAdq"
            );


        const retencionIvaDatosPagoAprobacionAdq =
            document.getElementById(
                "retencionIvaDatosPagoAprobacionAdq"
            );


        const retencionIsrDatosPagoAprobacionAdq =
            document.getElementById(
                "retencionIsrDatosPagoAprobacionAdq"
            );


        const otrosImpuestosDatosPagoAprobacionAdq =
            document.getElementById(
                "otrosImpuestosDatosPagoAprobacionAdq"
            );


        const otrosServiciosDatosPagoAprobacionAdq =
            document.getElementById(
                "otrosServiciosDatosPagoAprobacionAdq"
            );


        const totalDatosPagoAprobacionAdq =
            document.getElementById(
                "totalDatosPagoAprobacionAdq"
            );


        const comentarioDecisionPresupuestalAdq =
            document.getElementById(
                "comentarioDecisionPresupuestalAdq"
            );


        const btnVerSolicitudDesdeAprobacionAdq =
            document.getElementById(
                "btnVerSolicitudDesdeAprobacionAdq"
            );


        const btnVerChatDesdeAprobacionAdq =
            document.getElementById(
                "btnVerChatDesdeAprobacionAdq"
            );


        const btnAprobarAprobacionPresupuestalAdq =
            document.getElementById(
                "btnAprobarAprobacionPresupuestalAdq"
            );


        const btnDeclinarAprobacionPresupuestalAdq =
            document.getElementById(
                "btnDeclinarAprobacionPresupuestalAdq"
            );


        let modalAprobacionPresupuestalAdq =
            null;

        const modalResultadoSolicitudPagoElementAdq =
            document.getElementById(
                "modalResultadoSolicitudPagoAdq"
            );


        const folioResultadoSolicitudPagoAdq =
            document.getElementById(
                "folioResultadoSolicitudPagoAdq"
            );


        const nombreArchivoSolicitudPagoAdq =
            document.getElementById(
                "nombreArchivoSolicitudPagoAdq"
            );


        const btnDescargarSolicitudPagoAdq =
            document.getElementById(
                "btnDescargarSolicitudPagoAdq"
            );


        function formatearFechaHistorialPresupuestalAdq(
            valor
        ) {

            if (
                !valor
            ) {
                return "";
            }


            const fecha =
                new Date(
                    valor
                );


            if (
                Number.isNaN(
                    fecha.getTime()
                )
            ) {
                return "";
            }


            return fecha.toLocaleString(
                "es-MX",
                {
                    dateStyle:
                        "medium",

                    timeStyle:
                        "short"
                }
            );
        }


        function obtenerConfiguracionEstatusEtapaAdq(
            etapa
        ) {

            const estatus =
                (
                    etapa?.estatus
                    ??
                    ""
                )
                    .toLowerCase();


            if (
                estatus ===
                "aprobada"
            ) {

                return {
                    clase:
                        "is-approved",

                    icono:
                        "bi-check-lg",

                    texto:
                        "Aprobada y firmada"
                };
            }


            if (
                estatus ===
                "declinada"
            ) {

                return {
                    clase:
                        "is-declined",

                    icono:
                        "bi-x-lg",

                    texto:
                        "Declinada"
                };
            }


            if (
                etapa?.esActual
                ||
                estatus ===
                "pendiente"
            ) {

                return {
                    clase:
                        "is-current",

                    icono:
                        "bi-hourglass-split",

                    texto:
                        "Pendiente de autorización"
                };
            }


            return {
                clase:
                    "is-waiting",

                icono:
                    "bi-clock",

                texto:
                    "En espera"
            };
        }


        function abreviarHashPresupuestalAdq(
            hash
        ) {

            const valor =
                String(
                    hash
                    ??
                    ""
                );


            if (
                valor.length <=
                18
            ) {
                return valor;
            }


            return `${valor.substring(
                0,
                10
            )}…${valor.substring(
                valor.length -
                8
            )}`;
        }


        function renderizarHistorialAprobacionPresupuestalAdq(
            resultado
        ) {

            if (
                !historialAprobacionPresupuestalAdq
            ) {
                return;
            }


            historialAprobacionPresupuestalAdq.innerHTML =
                "";


            if (
                badgeEstatusFlujoPresupuestalAdq
            ) {

                const estatusFlujo =
                    resultado?.estatusFlujo
                    ??
                    "Sin flujo";


                badgeEstatusFlujoPresupuestalAdq.textContent =
                    estatusFlujo;


                badgeEstatusFlujoPresupuestalAdq.className =
                    estatusFlujo
                        .toLowerCase() ===
                        "aprobada"

                        ? "badge rounded-pill text-bg-success"

                        : estatusFlujo
                            .toLowerCase() ===
                            "declinada"

                            ? "badge rounded-pill text-bg-danger"

                            : "badge rounded-pill text-bg-light border";
            }


            if (
                !resultado?.tieneFlujo
            ) {

                sinHistorialAprobacionPresupuestalAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );


                historialAprobacionPresupuestalAdq.classList.add(
                    "d-none"
                );


                return;
            }


            const etapas =
                Array.isArray(
                    resultado.etapas
                )
                    ? resultado.etapas
                    : [];


            if (
                etapas.length ===
                0
            ) {

                sinHistorialAprobacionPresupuestalAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );


                historialAprobacionPresupuestalAdq.classList.add(
                    "d-none"
                );


                return;
            }


            sinHistorialAprobacionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            historialAprobacionPresupuestalAdq.classList.remove(
                "d-none"
            );


            etapas.forEach(
                function(
                    etapa,
                    indice
                ) {

                    const configuracion =
                        obtenerConfiguracionEstatusEtapaAdq(
                            etapa
                        );


                    const fecha =
                        formatearFechaHistorialPresupuestalAdq(
                            etapa.fechaFirma
                            ??
                            etapa.fechaDecision
                        );


                    const tieneFirma =
                        Boolean(
                            etapa.tieneFirma
                            &&
                            etapa.rutaFirma
                        );


                    const esUltima =
                        indice ===
                        etapas.length -
                        1;


                    const elemento =
                        document.createElement(
                            "div"
                        );


                    elemento.className =
                        `adq-budget-timeline-item ${configuracion.clase}`;


                    elemento.innerHTML = `

                <div class="adq-budget-timeline-rail">

                    <div class="adq-budget-timeline-dot">

                        <i class="bi ${configuracion.icono}"></i>

                    </div>

                    ${!esUltima
                            ? `<div class="adq-budget-timeline-line"></div>`
                            : ""
                        }

                </div>


                <div class="adq-budget-timeline-content">

                    <div class="adq-budget-timeline-header">

                        <div>

                            <div class="adq-budget-level">

                                Nivel ${Number(
                            etapa.orden
                            ??
                            indice +
                            1
                        )}

                            </div>

                            <div class="adq-budget-stage-name">

                                ${escapeHtmlAdq(
                            etapa.nombreEtapa
                            ??
                            "Etapa presupuestal"
                        )}

                            </div>

                        </div>


                        <span class="adq-budget-status">

                            ${escapeHtmlAdq(
                            configuracion.texto
                        )}

                        </span>

                    </div>


                    <div class="adq-budget-approver">

                        <i class="bi bi-person-circle"></i>

                        <div>

                            <span>
                                Responsable
                            </span>

                            <strong>
                                ${escapeHtmlAdq(
                            etapa.aprobador
                            ??
                            "Sin responsable"
                        )}
                            </strong>

                        </div>

                    </div>


                    ${fecha
                            ? `
                                <div class="adq-budget-date">

                                    <i class="bi bi-calendar-check"></i>

                                    ${escapeHtmlAdq(
                                fecha
                            )}

                                </div>
                            `
                            : ""
                        }


                    ${etapa.comentario
                            ? `
                                <div class="adq-budget-comment">

                                    <i class="bi bi-chat-left-text"></i>

                                    <div>

                                        <span>
                                            Comentario
                                        </span>

                                        <p>
                                            ${escapeHtmlAdq(
                                etapa.comentario
                            )}
                                        </p>

                                    </div>

                                </div>
                            `
                            : ""
                        }


                    ${tieneFirma
                            ? `
                                <div class="adq-budget-signature">

                                    <div class="adq-budget-signature-preview">

                                        <img src="${escapeHtmlAdq(
                                etapa.rutaFirma
                            )}"
                                             alt="Firma de ${escapeHtmlAdq(
                                etapa.nombreFirmante
                                ??
                                etapa.aprobador
                                ??
                                "aprobador"
                            )}"
                                             loading="lazy" />

                                    </div>


                                    <div class="adq-budget-signature-info">

                                        <div class="adq-budget-signature-title">

                                            <i class="bi bi-patch-check-fill"></i>

                                            Evidencia de firma

                                        </div>


                                        <div>

                                            <strong>
                                                ${escapeHtmlAdq(
                                etapa.nombreFirmante
                                ??
                                etapa.aprobador
                                ??
                                "Firmante"
                            )}
                                            </strong>

                                        </div>


                                        ${etapa.emailFirmante
                                ? `
                                                    <div class="small text-muted">

                                                        ${escapeHtmlAdq(
                                    etapa.emailFirmante
                                )}

                                                    </div>
                                                `
                                : ""
                            }


                                        <div class="adq-budget-signature-meta">

                                            <span>
                                                ${escapeHtmlAdq(
                                etapa.tipoFirma
                                ??
                                "Firma"
                            )}
                                            </span>

                                            <span>
                                                ${escapeHtmlAdq(
                                etapa.decisionFirma
                                ??
                                ""
                            )}
                                            </span>

                                        </div>


                                        ${etapa.direccionIp
                                ? `
                                                    <div class="adq-budget-evidence-line">

                                                        <span>
                                                            IP
                                                        </span>

                                                        <code>
                                                            ${escapeHtmlAdq(
                                    etapa.direccionIp
                                )}
                                                        </code>

                                                    </div>
                                                `
                                : ""
                            }


                                        ${etapa.hashFirma
                                ? `
                                                    <div class="adq-budget-evidence-line">

                                                        <span>
                                                            SHA-256
                                                        </span>

                                                        <code title="${escapeHtmlAdq(
                                    etapa.hashFirma
                                )}">
                                                            ${escapeHtmlAdq(
                                    abreviarHashPresupuestalAdq(
                                        etapa.hashFirma
                                    )
                                )}
                                                        </code>

                                                    </div>
                                                `
                                : ""
                            }

                                    </div>

                                </div>
                            `
                            : `
                                <div class="adq-budget-signature-pending">

                                    <i class="bi bi-pen"></i>

                                    <span>
                                        Sin evidencia de firma todavía.
                                    </span>

                                </div>
                            `
                        }

                </div>
            `;


                    historialAprobacionPresupuestalAdq.appendChild(
                        elemento
                    );
                }
            );
        }

        function renderizarHistorialPresupuestalDetalleAdq(
            resultado
        ) {

            if (
                !historialPresupuestalDetalleAdq
            ) {
                return;
            }


            historialPresupuestalDetalleAdq.innerHTML =
                "";


            const estatusFlujo =
                resultado?.estatusFlujo
                ??
                "Sin flujo";


            if (
                badgeHistorialPresupuestalDetalleAdq
            ) {

                badgeHistorialPresupuestalDetalleAdq.textContent =
                    estatusFlujo;


                badgeHistorialPresupuestalDetalleAdq.className =
                    estatusFlujo
                        .toLowerCase() ===
                        "aprobada"

                        ? "badge rounded-pill text-bg-success"

                        : estatusFlujo
                            .toLowerCase() ===
                            "declinada"

                            ? "badge rounded-pill text-bg-danger"

                            : "badge rounded-pill text-bg-light border";
            }


            if (
                !resultado?.tieneFlujo
            ) {

                sinHistorialPresupuestalDetalleAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );

                return;
            }


            const etapas =
                Array.isArray(
                    resultado.etapas
                )
                    ? resultado.etapas
                    : [];


            if (
                etapas.length ===
                0
            ) {

                sinHistorialPresupuestalDetalleAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );

                return;
            }


            sinHistorialPresupuestalDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            etapas.forEach(
                function(
                    etapa,
                    indice
                ) {

                    const configuracion =
                        obtenerConfiguracionEstatusEtapaAdq(
                            etapa
                        );


                    const fecha =
                        formatearFechaHistorialPresupuestalAdq(
                            etapa.fechaFirma
                            ??
                            etapa.fechaDecision
                        );


                    const tieneFirma =
                        Boolean(
                            etapa.tieneFirma
                            &&
                            etapa.rutaFirma
                        );


                    const esUltima =
                        indice ===
                        etapas.length -
                        1;


                    const elemento =
                        document.createElement(
                            "div"
                        );


                    elemento.className =
                        `adq-budget-timeline-item ${configuracion.clase}`;


                    elemento.innerHTML = `

                <div class="adq-budget-timeline-rail">

                    <div class="adq-budget-timeline-dot">
                        <i class="bi ${configuracion.icono}"></i>
                    </div>

                    ${!esUltima
                            ? `<div class="adq-budget-timeline-line"></div>`
                            : ""
                        }

                </div>


                <div class="adq-budget-timeline-content">

                    <div class="adq-budget-timeline-header">

                        <div>

                            <div class="adq-budget-level">
                                Nivel ${Number(
                            etapa.orden
                            ??
                            indice + 1
                        )}
                            </div>

                            <div class="adq-budget-stage-name">
                                ${escapeHtmlAdq(
                            etapa.nombreEtapa
                            ??
                            "Etapa presupuestal"
                        )}
                            </div>

                        </div>


                        <span class="adq-budget-status">

                            ${escapeHtmlAdq(
                            configuracion.texto
                        )}

                        </span>

                    </div>


                    <div class="adq-budget-approver">

                        <i class="bi bi-person-circle"></i>

                        <div>

                            <span>
                                Responsable
                            </span>

                            <strong>
                                ${escapeHtmlAdq(
                            etapa.aprobador
                            ??
                            "Sin responsable"
                        )}
                            </strong>

                        </div>

                    </div>


                    ${fecha
                            ? `
                            <div class="adq-budget-date">

                                <i class="bi bi-calendar-check"></i>

                                ${escapeHtmlAdq(
                                fecha
                            )}

                            </div>
                        `
                            : ""
                        }


                    ${etapa.comentario
                            ? `
                            <div class="adq-budget-comment">

                                <i class="bi bi-chat-left-text"></i>

                                <div>

                                    <span>
                                        Comentario
                                    </span>

                                    <p>
                                        ${escapeHtmlAdq(
                                etapa.comentario
                            )}
                                    </p>

                                </div>

                            </div>
                        `
                            : ""
                        }


                    ${tieneFirma
                            ? `
                            <div class="adq-budget-signature">

                                <div class="adq-budget-signature-preview">

                                    <img
                                        src="${escapeHtmlAdq(
                                etapa.rutaFirma
                            )}"
                                        alt="Firma"
                                        loading="lazy" />

                                </div>


                                <div class="adq-budget-signature-info">

                                    <div class="adq-budget-signature-title">

                                        <i class="bi bi-patch-check-fill"></i>

                                        Evidencia de firma

                                    </div>


                                    <div>

                                        <strong>
                                            ${escapeHtmlAdq(
                                etapa.nombreFirmante
                                ??
                                etapa.aprobador
                                ??
                                "Firmante"
                            )}
                                        </strong>

                                    </div>


                                    ${etapa.emailFirmante
                                ? `
                                            <div class="small text-muted">

                                                ${escapeHtmlAdq(
                                    etapa.emailFirmante
                                )}

                                            </div>
                                        `
                                : ""
                            }


                                    ${etapa.hashFirma
                                ? `
                                            <div class="adq-budget-evidence-line">

                                                <span>
                                                    SHA-256
                                                </span>

                                                <code
                                                    title="${escapeHtmlAdq(
                                    etapa.hashFirma
                                )}">

                                                    ${escapeHtmlAdq(
                                    abreviarHashPresupuestalAdq(
                                        etapa.hashFirma
                                    )
                                )}

                                                </code>

                                            </div>
                                        `
                                : ""
                            }

                                </div>

                            </div>
                        `
                            : `
                            <div class="adq-budget-signature-pending">

                                <i class="bi bi-pen"></i>

                                <span>
                                    Sin evidencia de firma todavía.
                                </span>

                            </div>
                        `
                        }

                </div>
            `;


                    historialPresupuestalDetalleAdq.appendChild(
                        elemento
                    );
                }
            );
        }

        async function cargarDatosPagoDetalleAdq(
            solicitudId
        ) {

            if (
                Number(
                    solicitudId
                ) <=
                0
            ) {
                return;
            }


            cargandoDatosPagoDetalleAdq
                ?.classList
                .remove(
                    "d-none"
                );


            errorDatosPagoDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            contenidoDatosPagoDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            try {

                const response =
                    await fetch(
                        `${window.location.pathname}?handler=DatosPagoAprobacion&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cargar la información de pago."
                    );
                }


                pagoCompaniaDetalleAdq.textContent =
                    resultado.compania
                    ||
                    "-";


                pagoMonedaDetalleAdq.textContent =
                    resultado.moneda
                    ||
                    "-";


                pagoFormaPagoDetalleAdq.textContent =
                    resultado.formaPago
                    ||
                    "-";


                pagoConceptoDetalleAdq.textContent =
                    resultado.conceptoPago
                    ||
                    "-";


                pagoBancoDetalleAdq.textContent =
                    resultado.banco
                    ||
                    "No capturado";


                pagoCuentaDetalleAdq.textContent =
                    resultado.cuenta
                    ||
                    "No capturada";


                pagoClabeDetalleAdq.textContent =
                    resultado.clabeInterbancaria
                    ||
                    "No capturada";


                pagoSubtotalDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.subtotal
                            ??
                            0
                        )
                    );


                pagoIvaDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.iva
                            ??
                            0
                        )
                    );


                const totalRetenciones =
                    Number(
                        resultado.retencionIva
                        ??
                        0
                    )
                    +
                    Number(
                        resultado.retencionIsr
                        ??
                        0
                    );


                pagoRetencionesDetalleAdq.textContent =
                    formatearMonedaAdq(
                        totalRetenciones
                    );


                pagoTotalDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.total
                            ??
                            0
                        )
                    );


                pagoComprobanteDetalleAdq.textContent =
                    resultado.comprobanteAdjunto
                        ? "Sí"
                        : "No";


                contenidoDatosPagoDetalleAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );

            }
            catch (
            error
            ) {

                console.error(
                    "Error al cargar datos de pago del detalle:",
                    error
                );


                if (
                    errorDatosPagoDetalleAdq
                ) {

                    errorDatosPagoDetalleAdq.textContent =
                        error?.message
                        ??
                        "No fue posible cargar la información de pago.";


                    errorDatosPagoDetalleAdq.classList.remove(
                        "d-none"
                    );
                }

            }
            finally {

                cargandoDatosPagoDetalleAdq
                    ?.classList
                    .add(
                        "d-none"
                    );
            }
        }

        async function cargarHistorialPresupuestalDetalleAdq(
            solicitudId
        ) {

            if (
                solicitudId <=
                0
            ) {
                return;
            }


            cargandoHistorialPresupuestalDetalleAdq
                ?.classList
                .remove(
                    "d-none"
                );


            errorHistorialPresupuestalDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            sinHistorialPresupuestalDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            if (
                historialPresupuestalDetalleAdq
            ) {

                historialPresupuestalDetalleAdq.innerHTML =
                    "";
            }


            try {

                const response =
                    await fetch(
                        `${window.location.pathname}?handler=HistorialAprobacionPresupuestal&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible consultar el historial presupuestal."
                    );
                }


                renderizarHistorialPresupuestalDetalleAdq(
                    resultado
                );

            }
            catch (
            error
            ) {

                console.error(
                    "Error al cargar historial presupuestal del detalle:",
                    error
                );


                if (
                    errorHistorialPresupuestalDetalleAdq
                ) {

                    errorHistorialPresupuestalDetalleAdq.textContent =
                        error?.message
                        ??
                        "No fue posible cargar el historial.";


                    errorHistorialPresupuestalDetalleAdq.classList.remove(
                        "d-none"
                    );
                }

            }
            finally {

                cargandoHistorialPresupuestalDetalleAdq
                    ?.classList
                    .add(
                        "d-none"
                    );
            }
        }


        async function cargarHistorialAprobacionPresupuestalAdq(
            solicitudId
        ) {

            if (
                solicitudId <=
                0
            ) {
                return;
            }


            cargandoHistorialAprobacionPresupuestalAdq
                ?.classList
                .remove(
                    "d-none"
                );


            historialAprobacionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            errorHistorialAprobacionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            sinHistorialAprobacionPresupuestalAdq
                ?.classList
                .add(
                    "d-none"
                );


            try {

                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=HistorialAprobacionPresupuestal&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible consultar el historial presupuestal."
                    );
                }


                renderizarHistorialAprobacionPresupuestalAdq(
                    resultado
                );

            }
            catch (
            error
            ) {

                console.error(
                    "Error al cargar historial presupuestal:",
                    error
                );


                if (
                    errorHistorialAprobacionPresupuestalAdq
                ) {

                    errorHistorialAprobacionPresupuestalAdq.textContent =
                        error?.message
                        ??
                        "No fue posible cargar el historial de aprobación.";


                    errorHistorialAprobacionPresupuestalAdq.classList.remove(
                        "d-none"
                    );
                }

            }
            finally {

                cargandoHistorialAprobacionPresupuestalAdq
                    ?.classList
                    .add(
                        "d-none"
                    );
            }
        }

        async function cargarDatosPagoDetalleAdq(
            solicitudId
        ) {

            if (
                Number(
                    solicitudId
                ) <=
                0
            ) {
                return;
            }


            cargandoDatosPagoDetalleAdq
                ?.classList
                .remove(
                    "d-none"
                );


            errorDatosPagoDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            sinDatosPagoDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            contenidoDatosPagoDetalleAdq
                ?.classList
                .add(
                    "d-none"
                );


            try {

                const response =
                    await fetch(
                        `${window.location.pathname}?handler=DatosPagoAprobacion&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    response.status ===
                    404
                ) {

                    sinDatosPagoDetalleAdq
                        ?.classList
                        .remove(
                            "d-none"
                        );


                    return;
                }


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cargar la información de pago."
                    );
                }


                companiaDatosPagoDetalleAdq.textContent =
                    resultado.compania
                    ||
                    "-";


                areaDatosPagoDetalleAdq.textContent =
                    resultado.area
                    ||
                    "-";


                proveedorDatosPagoDetalleAdq.textContent =
                    resultado.proveedor
                    ||
                    "-";


                conceptoDatosPagoDetalleAdq.textContent =
                    resultado.conceptoPago
                    ||
                    "-";


                monedaDatosPagoDetalleAdq.textContent =
                    resultado.moneda
                    ||
                    "-";


                formaPagoDatosPagoDetalleAdq.textContent =
                    resultado.formaPago
                    ||
                    "-";


                comprobanteDatosPagoDetalleAdq.textContent =
                    resultado.comprobanteAdjunto
                        ? "Sí"
                        : "No";


                bancoDatosPagoDetalleAdq.textContent =
                    resultado.banco
                    ||
                    "-";


                cuentaDatosPagoDetalleAdq.textContent =
                    resultado.cuenta
                    ||
                    "-";


                clabeDatosPagoDetalleAdq.textContent =
                    resultado.clabeInterbancaria
                    ||
                    "-";


                subtotalDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.subtotal
                            ??
                            0
                        )
                    );


                ivaDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.iva
                            ??
                            0
                        )
                    );


                retencionIvaDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.retencionIva
                            ??
                            0
                        )
                    );


                retencionIsrDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.retencionIsr
                            ??
                            0
                        )
                    );


                otrosImpuestosDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.otrosImpuestos
                            ??
                            0
                        )
                    );


                otrosServiciosDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.otrosServicios
                            ??
                            0
                        )
                    );


                totalDatosPagoDetalleAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.total
                            ??
                            0
                        )
                    );


                contenidoDatosPagoDetalleAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );

            }
            catch (
            error
            ) {

                console.error(
                    "Error al cargar información de pago del detalle:",
                    error
                );


                if (
                    errorDatosPagoDetalleAdq
                ) {

                    errorDatosPagoDetalleAdq.textContent =
                        error?.message
                        ??
                        "No fue posible consultar la información de pago.";


                    errorDatosPagoDetalleAdq
                        .classList
                        .remove(
                            "d-none"
                        );
                }

            }
            finally {

                cargandoDatosPagoDetalleAdq
                    ?.classList
                    .add(
                        "d-none"
                    );
            }
        }

        async function cargarDatosPagoAprobacionAdq(
            solicitudId
        ) {

            if (
                Number(
                    solicitudId
                ) <=
                0
            ) {
                return;
            }


            cargandoDatosPagoAprobacionAdq
                ?.classList
                .remove(
                    "d-none"
                );


            errorDatosPagoAprobacionAdq
                ?.classList
                .add(
                    "d-none"
                );


            contenidoDatosPagoAprobacionAdq
                ?.classList
                .add(
                    "d-none"
                );


            try {

                const response =
                    await fetch(
                        `${window.location.pathname}?handler=DatosPagoAprobacion&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible consultar la información de pago."
                    );
                }


                const colocarTexto =
                    function(
                        elemento,
                        valor
                    ) {

                        if (
                            !elemento
                        ) {
                            return;
                        }


                        const texto =
                            String(
                                valor
                                ??
                                ""
                            )
                                .trim();


                        elemento.textContent =
                            texto
                                ? texto
                                : "No especificado";
                    };


                colocarTexto(
                    companiaDatosPagoAprobacionAdq,
                    resultado.compania
                );


                colocarTexto(
                    areaDatosPagoAprobacionAdq,
                    resultado.area
                );


                colocarTexto(
                    proveedorDatosPagoAprobacionAdq,
                    resultado.proveedor
                );


                colocarTexto(
                    conceptoDatosPagoAprobacionAdq,
                    resultado.conceptoPago
                );


                colocarTexto(
                    monedaDatosPagoAprobacionAdq,
                    resultado.moneda
                );


                colocarTexto(
                    formaPagoDatosPagoAprobacionAdq,
                    resultado.formaPago
                );


                colocarTexto(
                    bancoDatosPagoAprobacionAdq,
                    resultado.banco
                );


                colocarTexto(
                    cuentaDatosPagoAprobacionAdq,
                    resultado.cuenta
                );


                colocarTexto(
                    clabeDatosPagoAprobacionAdq,
                    resultado.clabeInterbancaria
                );


                if (
                    comprobanteDatosPagoAprobacionAdq
                ) {

                    comprobanteDatosPagoAprobacionAdq.textContent =
                        resultado.comprobanteAdjunto
                            ? "Sí"
                            : "No";
                }


                if (
                    subtotalDatosPagoAprobacionAdq
                ) {

                    subtotalDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.subtotal
                                ??
                                0
                            )
                        );
                }


                if (
                    ivaDatosPagoAprobacionAdq
                ) {

                    ivaDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.iva
                                ??
                                0
                            )
                        );
                }


                if (
                    retencionIvaDatosPagoAprobacionAdq
                ) {

                    retencionIvaDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.retencionIva
                                ??
                                0
                            )
                        );
                }


                if (
                    retencionIsrDatosPagoAprobacionAdq
                ) {

                    retencionIsrDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.retencionIsr
                                ??
                                0
                            )
                        );
                }


                if (
                    otrosImpuestosDatosPagoAprobacionAdq
                ) {

                    otrosImpuestosDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.otrosImpuestos
                                ??
                                0
                            )
                        );
                }


                if (
                    otrosServiciosDatosPagoAprobacionAdq
                ) {

                    otrosServiciosDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.otrosServicios
                                ??
                                0
                            )
                        );
                }


                if (
                    totalDatosPagoAprobacionAdq
                ) {

                    totalDatosPagoAprobacionAdq.textContent =
                        formatearMonedaAdq(
                            Number(
                                resultado.total
                                ??
                                0
                            )
                        );
                }


                contenidoDatosPagoAprobacionAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );

            }
            catch (
            error
            ) {

                console.error(
                    "Error al cargar datos de pago:",
                    error
                );


                if (
                    errorDatosPagoAprobacionAdq
                ) {

                    errorDatosPagoAprobacionAdq.textContent =
                        error?.message
                        ??
                        "No fue posible consultar la información de pago.";


                    errorDatosPagoAprobacionAdq
                        .classList
                        .remove(
                            "d-none"
                        );
                }

            }
            finally {

                cargandoDatosPagoAprobacionAdq
                    ?.classList
                    .add(
                        "d-none"
                    );
            }
        }

        function abrirModalAprobacionPresupuestalAdq(
            boton
        ) {

            if (
                !modalAprobacionPresupuestalElementAdq
            ) {
                return;
            }


            const solicitudId =
                Number(
                    boton.dataset.solicitudId
                    ??
                    0
                );


            const detalleId =
                Number(
                    boton.dataset.detalleId
                    ??
                    0
                );


            if (
                solicitudId <= 0
                ||
                detalleId <= 0
            ) {
                return;
            }


            if (
                detalleAprobacionPresupuestalIdAdq
            ) {
                detalleAprobacionPresupuestalIdAdq.value =
                    String(
                        detalleId
                    );
            }


            if (
                solicitudAprobacionPresupuestalIdAdq
            ) {
                solicitudAprobacionPresupuestalIdAdq.value =
                    String(
                        solicitudId
                    );
            }


            if (
                folioAprobacionPresupuestalAdq
            ) {
                folioAprobacionPresupuestalAdq.textContent =
                    boton.dataset.folio
                    ??
                    "-";
            }


            if (
                tituloAprobacionPresupuestalAdq
            ) {
                tituloAprobacionPresupuestalAdq.textContent =
                    boton.dataset.titulo
                    ??
                    "-";
            }


            if (
                etapaAprobacionPresupuestalAdq
            ) {

                const orden =
                    boton.dataset.orden
                    ??
                    "";


                const etapa =
                    boton.dataset.etapa
                    ??
                    "-";


                etapaAprobacionPresupuestalAdq.textContent =
                    orden
                        ? `Nivel ${orden} · ${etapa}`
                        : etapa;
            }


            if (
                montoAprobacionPresupuestalAdq
            ) {

                montoAprobacionPresupuestalAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            boton.dataset.monto
                            ??
                            0
                        )
                    );
            }


            if (
                solicitanteAprobacionPresupuestalAdq
            ) {
                solicitanteAprobacionPresupuestalAdq.textContent =
                    boton.dataset.solicitante
                    ??
                    "-";
            }


            if (
                areaAprobacionPresupuestalAdq
            ) {
                areaAprobacionPresupuestalAdq.textContent =
                    boton.dataset.area
                    ??
                    "-";
            }


            if (
                proveedorAprobacionPresupuestalAdq
            ) {
                proveedorAprobacionPresupuestalAdq.textContent =
                    boton.dataset.proveedor
                    ??
                    "-";
            }


            if (
                comentarioSolicitudPresupuestalAdq
            ) {

                comentarioSolicitudPresupuestalAdq.textContent =
                    boton.dataset.comentario
                    ??
                    "Sin comentarios.";
            }


            if (
                comentarioDecisionPresupuestalAdq
            ) {
                comentarioDecisionPresupuestalAdq.value =
                    "";
            }

            cargarDatosPagoAprobacionAdq(
                solicitudId
            );

            cargarHistorialAprobacionPresupuestalAdq(
                solicitudId
            );


            modalAprobacionPresupuestalAdq =
                bootstrap.Modal.getOrCreateInstance(
                    modalAprobacionPresupuestalElementAdq
                );


            modalAprobacionPresupuestalAdq.show();
        }

        document.addEventListener(
            "click",
            function(
                event
            ) {

                // =====================================================
                // OJO - VER INFORMACIÓN
                // =====================================================

                const botonVer =
                    event.target.closest(
                        ".btnVerAprobacionPresupuestalAdq"
                    );


                if (
                    botonVer
                ) {

                    abrirModalAprobacionPresupuestalAdq(
                        botonVer
                    );


                    return;
                }


                // =====================================================
                // APROBAR
                // =====================================================

                const botonAprobar =
                    event.target.closest(
                        ".btnAprobarPresupuestoAdq"
                    );


                if (
                    botonAprobar
                ) {

                    abrirConfirmacionDecisionPresupuestalAdq(
                        {
                            detalleId:
                                Number(
                                    botonAprobar.dataset.detalleId
                                    ??
                                    0
                                ),

                            solicitudId:
                                Number(
                                    botonAprobar.dataset.solicitudId
                                    ??
                                    0
                                ),

                            folio:
                                botonAprobar.dataset.folio
                                ??
                                "",

                            etapa:
                                botonAprobar.dataset.etapa
                                ??
                                "",

                            decision:
                                "APROBAR"
                        }
                    );


                    return;
                }


                // =====================================================
                // DECLINAR
                // =====================================================

                const botonDeclinar =
                    event.target.closest(
                        ".btnDeclinarPresupuestoAdq"
                    );


                if (
                    botonDeclinar
                ) {

                    abrirConfirmacionDecisionPresupuestalAdq(
                        {
                            detalleId:
                                Number(
                                    botonDeclinar.dataset.detalleId
                                    ??
                                    0
                                ),

                            solicitudId:
                                Number(
                                    botonDeclinar.dataset.solicitudId
                                    ??
                                    0
                                ),

                            folio:
                                botonDeclinar.dataset.folio
                                ??
                                "",

                            etapa:
                                botonDeclinar.dataset.etapa
                                ??
                                "",

                            decision:
                                "DECLINAR"
                        }
                    );


                    return;
                }
            }
        );

        btnVerSolicitudDesdeAprobacionAdq
            ?.addEventListener(
                "click",
                function() {

                    const solicitudId =
                        Number(
                            solicitudAprobacionPresupuestalIdAdq
                                ?.value
                            ??
                            0
                        );


                    if (
                        solicitudId <= 0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud."
                        );

                        return;
                    }


                    reabrirAprobacionDespuesDetalleAdq =
                        true;


                    modalAprobacionPresupuestalElementAdq
                        ?.addEventListener(
                            "hidden.bs.modal",
                            function() {

                                const botonTemporal =
                                    document.createElement(
                                        "button"
                                    );


                                botonTemporal.type =
                                    "button";

                                botonTemporal.className =
                                    "btnVerSolicitudAdq d-none";

                                botonTemporal.dataset.id =
                                    String(
                                        solicitudId
                                    );


                                document.body.appendChild(
                                    botonTemporal
                                );


                                botonTemporal.click();


                                botonTemporal.remove();

                            },
                            {
                                once:
                                    true
                            }
                        );


                    modalAprobacionPresupuestalAdq
                        ?.hide();
                }
            );


        btnVerChatDesdeAprobacionAdq
            ?.addEventListener(
                "click",
                function() {

                    const solicitudId =
                        Number(
                            solicitudAprobacionPresupuestalIdAdq
                                ?.value
                            ??
                            0
                        );


                    if (
                        solicitudId <= 0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud."
                        );

                        return;
                    }


                    const modalVerSolicitudElementAdq =
                        document.getElementById(
                            "modalVerSolicitudAdq"
                        );


                    reabrirAprobacionDespuesDetalleAdq =
                        true;


                    modalAprobacionPresupuestalElementAdq
                        ?.addEventListener(
                            "hidden.bs.modal",
                            function() {

                                if (
                                    modalVerSolicitudElementAdq
                                ) {

                                    modalVerSolicitudElementAdq
                                        .addEventListener(
                                            "shown.bs.modal",
                                            function() {

                                                const tabSeguimiento =
                                                    document.getElementById(
                                                        "tabSeguimientoAdq"
                                                    );


                                                if (
                                                    tabSeguimiento
                                                ) {

                                                    bootstrap.Tab
                                                        .getOrCreateInstance(
                                                            tabSeguimiento
                                                        )
                                                        .show();
                                                }

                                            },
                                            {
                                                once:
                                                    true
                                            }
                                        );
                                }


                                const botonTemporal =
                                    document.createElement(
                                        "button"
                                    );


                                botonTemporal.type =
                                    "button";

                                botonTemporal.className =
                                    "btnVerSolicitudAdq d-none";

                                botonTemporal.dataset.id =
                                    String(
                                        solicitudId
                                    );


                                document.body.appendChild(
                                    botonTemporal
                                );


                                botonTemporal.click();


                                botonTemporal.remove();

                            },
                            {
                                once:
                                    true
                            }
                        );


                    modalAprobacionPresupuestalAdq
                        ?.hide();
                }
            );

        const modalVerSolicitudElementDesdePresupuestoAdq =
            document.getElementById(
                "modalVerSolicitudAdq"
            );


        modalVerSolicitudElementDesdePresupuestoAdq
            ?.addEventListener(
                "hidden.bs.modal",
                function() {

                    if (
                        !reabrirAprobacionDespuesDetalleAdq
                    ) {
                        return;
                    }


                    reabrirAprobacionDespuesDetalleAdq =
                        false;


                    if (
                        !modalAprobacionPresupuestalElementAdq
                    ) {
                        return;
                    }


                    modalAprobacionPresupuestalAdq =
                        bootstrap.Modal.getOrCreateInstance(
                            modalAprobacionPresupuestalElementAdq
                        );


                    modalAprobacionPresupuestalAdq.show();
                }
            );

        // =========================================================
        // ENVIAR DECISIÓN PRESUPUESTAL
        // =========================================================

        async function enviarDecisionPresupuestalAdq(
            decision
        ) {

            const detalleId =
                Number(
                    detalleAprobacionPresupuestalIdAdq
                        ?.value
                    ??
                    0
                );


            if (
                detalleId <= 0
            ) {

                mostrarAdvertenciaAdq(
                    "Aprobación no válida",
                    "No fue posible identificar la aprobación presupuestal."
                );


                return;
            }


            const comentario =
                comentarioDecisionPresupuestalAdq
                    ?.value
                    ?.trim()
                ??
                "";


            if (
                comentario.length >
                3000
            ) {

                mostrarAdvertenciaAdq(
                    "Comentario demasiado largo",
                    "El comentario no puede superar los 3000 caracteres."
                );


                comentarioDecisionPresupuestalAdq
                    ?.focus();


                return;
            }


            const esAprobacion =
                decision ===
                "APROBAR";


            const confirmado =
                await confirmarAccionAdq(
                    {
                        titulo:
                            esAprobacion
                                ? "Aprobar presupuesto"
                                : "Declinar presupuesto",

                        mensaje:
                            esAprobacion
                                ? `
                            <p class="mb-0">
                                ¿Confirmas la aprobación de esta etapa presupuestal?
                            </p>
                          `
                                : `
                            <p class="mb-0">
                                ¿Confirmas que deseas declinar esta etapa presupuestal?
                            </p>
                          `,

                        textoConfirmar:
                            esAprobacion
                                ? "Aprobar"
                                : "Declinar",

                        textoCancelar:
                            "Cancelar",

                        tipo:
                            esAprobacion
                                ? "success"
                                : "danger",

                        icono:
                            esAprobacion
                                ? "bi-check-circle"
                                : "bi-x-circle"
                    }
                );


            if (
                !confirmado
            ) {
                return;
            }


            const boton =
                esAprobacion
                    ? btnAprobarAprobacionPresupuestalAdq
                    : btnDeclinarAprobacionPresupuestalAdq;


            const htmlOriginal =
                boton?.innerHTML;


            if (
                boton
            ) {

                boton.disabled =
                    true;


                boton.innerHTML =
                    `
                <span class="spinner-border spinner-border-sm me-1"></span>
                Procesando...
            `;
            }


            if (
                btnAprobarAprobacionPresupuestalAdq
            ) {
                btnAprobarAprobacionPresupuestalAdq.disabled =
                    true;
            }


            if (
                btnDeclinarAprobacionPresupuestalAdq
            ) {
                btnDeclinarAprobacionPresupuestalAdq.disabled =
                    true;
            }


            try {

                const token =
                    document.querySelector(
                        'input[name="__RequestVerificationToken"]'
                    )
                        ?.value
                    ??
                    "";


                const formData =
                    new FormData();


                formData.append(
                    "__RequestVerificationToken",
                    token
                );


                formData.append(
                    "detalleId",
                    String(
                        detalleId
                    )
                );


                formData.append(
                    "decision",
                    decision
                );


                formData.append(
                    "comentario",
                    comentario
                );


                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=DecisionPresupuestal`,
                        {
                            method:
                                "POST",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            },

                            body:
                                formData
                        }
                    );


                let resultado =
                    null;


                try {

                    resultado =
                        await respuesta.json();

                }
                catch {

                    resultado =
                    {
                        success:
                            false,

                        message:
                            "El servidor devolvió una respuesta no válida."
                    };
                }


                if (
                    !respuesta.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible procesar la aprobación presupuestal."
                    );
                }


                modalAprobacionPresupuestalAdq
                    ?.hide();


                mostrarAdvertenciaAdq(
                    esAprobacion
                        ? "Aprobación registrada"
                        : "Aprobación declinada",

                    resultado.message
                    ??
                    (
                        esAprobacion
                            ? "La etapa presupuestal fue aprobada correctamente."
                            : "La etapa presupuestal fue declinada."
                    )
                );


                setTimeout(
                    function() {

                        window.location.reload();

                    },
                    900
                );
            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarAdvertenciaAdq(
                    "No fue posible procesar la aprobación",
                    error.message
                    ??
                    "Ocurrió un error al procesar la decisión."
                );
            }
            finally {

                if (
                    boton
                    &&
                    htmlOriginal
                ) {

                    boton.innerHTML =
                        htmlOriginal;
                }


                if (
                    btnAprobarAprobacionPresupuestalAdq
                ) {

                    btnAprobarAprobacionPresupuestalAdq.disabled =
                        false;
                }


                if (
                    btnDeclinarAprobacionPresupuestalAdq
                ) {

                    btnDeclinarAprobacionPresupuestalAdq.disabled =
                        false;
                }
            }
        }

        btnAprobarAprobacionPresupuestalAdq
            ?.addEventListener(
                "click",
                function() {

                    abrirConfirmacionDecisionPresupuestalAdq(
                        {
                            detalleId:
                                Number(
                                    detalleAprobacionPresupuestalIdAdq
                                        ?.value
                                    ??
                                    0
                                ),

                            solicitudId:
                                Number(
                                    solicitudAprobacionPresupuestalIdAdq
                                        ?.value
                                    ??
                                    0
                                ),

                            folio:
                                folioAprobacionPresupuestalAdq
                                    ?.textContent
                                    ?.trim()
                                ??
                                "",

                            etapa:
                                etapaAprobacionPresupuestalAdq
                                    ?.textContent
                                    ?.trim()
                                ??
                                "",

                            decision:
                                "APROBAR"
                        }
                    );
                }
            );


        btnDeclinarAprobacionPresupuestalAdq
            ?.addEventListener(
                "click",
                function() {

                    abrirConfirmacionDecisionPresupuestalAdq(
                        {
                            detalleId:
                                Number(
                                    detalleAprobacionPresupuestalIdAdq
                                        ?.value
                                    ??
                                    0
                                ),

                            solicitudId:
                                Number(
                                    solicitudAprobacionPresupuestalIdAdq
                                        ?.value
                                    ??
                                    0
                                ),

                            folio:
                                folioAprobacionPresupuestalAdq
                                    ?.textContent
                                    ?.trim()
                                ??
                                "",

                            etapa:
                                etapaAprobacionPresupuestalAdq
                                    ?.textContent
                                    ?.trim()
                                ??
                                "",

                            decision:
                                "DECLINAR"
                        }
                    );
                }
            );

        btnConfirmarDecisionPresupuestalAdq
            ?.addEventListener(
                "click",
                async function() {

                    await abrirFirmaDecisionPresupuestalAdq();

                }
            );

        pinDecisionPresupuestalAdq
            ?.addEventListener(
                "input",
                actualizarEstadoBotonFirmaDecisionAdq
            );

        btnVerPinDecisionPresupuestalAdq
            ?.addEventListener(
                "click",
                function() {

                    if (
                        !pinDecisionPresupuestalAdq
                    ) {
                        return;
                    }


                    const mostrando =
                        pinDecisionPresupuestalAdq.type ===
                        "text";


                    pinDecisionPresupuestalAdq.type =
                        mostrando
                            ? "password"
                            : "text";


                    btnVerPinDecisionPresupuestalAdq.innerHTML =
                        mostrando
                            ? `<i class="bi bi-eye"></i>`
                            : `<i class="bi bi-eye-slash"></i>`;
                }
            );

        // =========================================================
        // FIRMAR Y REGISTRAR DECISIÓN PRESUPUESTAL
        // =========================================================

        btnFirmarDecisionPresupuestalAdq
            ?.addEventListener(
                "click",
                async function() {

                    const datos =
                        decisionPresupuestalPendienteAdq;


                    if (
                        !datos
                        ||
                        Number(
                            datos.detalleId
                        ) <= 0
                    ) {

                        return;
                    }


                    const firmaId =
                        Number(
                            firmaSeleccionadaDecisionPresupuestalAdq
                                ?.value
                            ??
                            0
                        );


                    const pin =
                        pinDecisionPresupuestalAdq
                            ?.value
                            ?.trim()
                        ??
                        "";


                    const comentario =
                        document.getElementById(
                            "comentarioDecisionPresupuestalAdq"
                        )
                            ?.value
                            ?.trim()
                        ??
                        "";


                    // =====================================================
                    // VALIDACIONES FRONTEND
                    // =====================================================

                    if (
                        firmaId <= 0
                    ) {

                        if (
                            mensajeErrorFirmaDecisionPresupuestalAdq
                        ) {

                            mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                                "Debes seleccionar una firma para continuar.";

                            mensajeErrorFirmaDecisionPresupuestalAdq.classList.remove(
                                "d-none"
                            );
                        }


                        return;
                    }


                    if (
                        pin.length < 4
                    ) {

                        if (
                            mensajeErrorFirmaDecisionPresupuestalAdq
                        ) {

                            mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                                "Ingresa tu PIN de autorización.";

                            mensajeErrorFirmaDecisionPresupuestalAdq.classList.remove(
                                "d-none"
                            );
                        }


                        pinDecisionPresupuestalAdq
                            ?.focus();


                        return;
                    }


                    if (
                        datos.decision ===
                        "DECLINAR"
                        &&
                        !comentario
                    ) {

                        if (
                            mensajeErrorFirmaDecisionPresupuestalAdq
                        ) {

                            mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                                "Debes indicar el motivo de la declinación.";

                            mensajeErrorFirmaDecisionPresupuestalAdq.classList.remove(
                                "d-none"
                            );
                        }


                        return;
                    }


                    // =====================================================
                    // LIMPIAR MENSAJE ANTERIOR
                    // =====================================================

                    if (
                        mensajeErrorFirmaDecisionPresupuestalAdq
                    ) {

                        mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                            "";

                        mensajeErrorFirmaDecisionPresupuestalAdq.classList.add(
                            "d-none"
                        );
                    }


                    const textoOriginalBoton =
                        btnFirmarDecisionPresupuestalAdq.innerHTML;


                    try {

                        // =================================================
                        // BLOQUEAR BOTÓN
                        // =================================================

                        btnFirmarDecisionPresupuestalAdq.disabled =
                            true;


                        btnFirmarDecisionPresupuestalAdq.innerHTML = `
                    <span class="spinner-border spinner-border-sm me-2"
                          role="status"
                          aria-hidden="true">
                    </span>
                    Procesando autorización...
                `;


                        // =================================================
                        // PREPARAR FORM DATA
                        // =================================================

                        const formData =
                            new FormData();


                        formData.append(
                            "detalleId",
                            String(
                                datos.detalleId
                            )
                        );


                        formData.append(
                            "decision",
                            datos.decision
                        );


                        formData.append(
                            "comentario",
                            comentario
                        );


                        formData.append(
                            "firmaId",
                            String(
                                firmaId
                            )
                        );


                        formData.append(
                            "pin",
                            pin
                        );


                        // =================================================
                        // ANTIFORGERY TOKEN
                        // =================================================

                        const token =
                            document.querySelector(
                                'input[name="__RequestVerificationToken"]'
                            )
                                ?.value
                            ??
                            "";


                        // =================================================
                        // ENVIAR DECISIÓN
                        // =================================================

                        const response =
                            await fetch(
                                "?handler=DecisionPresupuestal",
                                {
                                    method:
                                        "POST",

                                    headers:
                                    {
                                        "RequestVerificationToken":
                                            token,

                                        "X-Requested-With":
                                            "XMLHttpRequest"
                                    },

                                    body:
                                        formData
                                }
                            );


                        let resultado =
                            null;


                        try {

                            resultado =
                                await response.json();

                        }
                        catch {

                            resultado =
                                null;
                        }


                        // =================================================
                        // ERROR DEL BACKEND
                        // =================================================

                        if (
                            !response.ok
                            ||
                            !resultado?.success
                        ) {

                            const mensaje =
                                resultado?.message
                                ??
                                "No fue posible registrar la autorización.";


                            if (
                                mensajeErrorFirmaDecisionPresupuestalAdq
                            ) {

                                mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                                    mensaje;

                                mensajeErrorFirmaDecisionPresupuestalAdq.classList.remove(
                                    "d-none"
                                );
                            }


                            /*
                             * Nunca conservamos el PIN después de
                             * un intento fallido.
                             */
                            if (
                                pinDecisionPresupuestalAdq
                            ) {

                                pinDecisionPresupuestalAdq.value =
                                    "";

                                pinDecisionPresupuestalAdq.type =
                                    "password";

                                pinDecisionPresupuestalAdq.focus();
                            }


                            if (
                                btnVerPinDecisionPresupuestalAdq
                            ) {

                                btnVerPinDecisionPresupuestalAdq.innerHTML =
                                    `<i class="bi bi-eye"></i>`;
                            }


                            actualizarEstadoBotonFirmaDecisionAdq();


                            return;
                        }


                        // =================================================
                        // AUTORIZACIÓN EXITOSA
                        // =================================================

                        bootstrap.Modal
                            .getInstance(
                                modalFirmaDecisionPresupuestalElementAdq
                            )
                            ?.hide();


                        // Limpiar PIN inmediatamente.

                        if (
                            pinDecisionPresupuestalAdq
                        ) {

                            pinDecisionPresupuestalAdq.value =
                                "";

                            pinDecisionPresupuestalAdq.type =
                                "password";
                        }


                        if (
                            tituloResultadoDecisionPresupuestalAdq
                        ) {

                            if (
                                datos.decision ===
                                "APROBAR"
                            ) {

                                tituloResultadoDecisionPresupuestalAdq.textContent =
                                    resultado.finalizada
                                        ? "Presupuesto aprobado"
                                        : "Etapa aprobada";

                            }
                            else {

                                tituloResultadoDecisionPresupuestalAdq.textContent =
                                    "Solicitud declinada";
                            }
                        }


                        if (
                            mensajeResultadoDecisionPresupuestalAdq
                        ) {

                            mensajeResultadoDecisionPresupuestalAdq.textContent =
                                resultado.message
                                ??
                                (
                                    datos.decision ===
                                        "APROBAR"
                                        ? "La autorización fue registrada correctamente."
                                        : "La declinación fue registrada correctamente."
                                );
                        }


                        // =================================================
                        // MOSTRAR RESULTADO
                        // =================================================

                        bootstrap.Modal
                            .getOrCreateInstance(
                                modalResultadoDecisionPresupuestalElementAdq
                            )
                            .show();


                        // =================================================
                        // TEMPORIZADOR
                        // =================================================

                        if (
                            temporizadorResultadoPresupuestalAdq
                        ) {

                            clearTimeout(
                                temporizadorResultadoPresupuestalAdq
                            );
                        }


                        temporizadorResultadoPresupuestalAdq =
                            setTimeout(
                                function() {

                                    bootstrap.Modal
                                        .getInstance(
                                            modalResultadoDecisionPresupuestalElementAdq
                                        )
                                        ?.hide();

                                },
                                5000
                            );

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            error
                        );


                        if (
                            mensajeErrorFirmaDecisionPresupuestalAdq
                        ) {

                            mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                                error?.message
                                ??
                                "Ocurrió un error al registrar la autorización.";

                            mensajeErrorFirmaDecisionPresupuestalAdq.classList.remove(
                                "d-none"
                            );
                        }


                        if (
                            pinDecisionPresupuestalAdq
                        ) {

                            pinDecisionPresupuestalAdq.value =
                                "";

                            pinDecisionPresupuestalAdq.focus();
                        }

                    }
                    finally {

                        btnFirmarDecisionPresupuestalAdq.innerHTML =
                            textoOriginalBoton;


                        actualizarEstadoBotonFirmaDecisionAdq();

                    }

                }
            );

        modalFirmaDecisionPresupuestalElementAdq
            ?.addEventListener(
                "hidden.bs.modal",
                function() {

                    if (
                        pinDecisionPresupuestalAdq
                    ) {

                        pinDecisionPresupuestalAdq.value =
                            "";

                        pinDecisionPresupuestalAdq.type =
                            "password";
                    }


                    if (
                        btnVerPinDecisionPresupuestalAdq
                    ) {

                        btnVerPinDecisionPresupuestalAdq.innerHTML =
                            `<i class="bi bi-eye"></i>`;
                    }


                    if (
                        firmaSeleccionadaDecisionPresupuestalAdq
                    ) {

                        firmaSeleccionadaDecisionPresupuestalAdq.value =
                            "";
                    }


                    firmasDecisionPresupuestalAdq
                        ?.querySelectorAll(
                            ".adq-signature-approval-option"
                        )
                        .forEach(
                            function(
                                elemento
                            ) {

                                elemento.classList.remove(
                                    "is-selected"
                                );

                            }
                        );


                    if (
                        mensajeErrorFirmaDecisionPresupuestalAdq
                    ) {

                        mensajeErrorFirmaDecisionPresupuestalAdq.textContent =
                            "";

                        mensajeErrorFirmaDecisionPresupuestalAdq.classList.add(
                            "d-none"
                        );
                    }


                    actualizarEstadoBotonFirmaDecisionAdq();

                }
            );

        modalResultadoDecisionPresupuestalElementAdq
            ?.addEventListener(
                "hidden.bs.modal",
                function() {

                    if (
                        temporizadorResultadoPresupuestalAdq
                    ) {

                        clearTimeout(
                            temporizadorResultadoPresupuestalAdq
                        );

                        temporizadorResultadoPresupuestalAdq =
                            null;
                    }


                    window.location.reload();
                }
            );

        // =========================================================
        // PERMISOS DE ADQUISICIONES
        // =========================================================

        const btnPermisosAdquisicionesAdq =
            document.getElementById(
                "btnPermisosAdquisicionesAdq"
            );


        const modalPermisosAdquisicionesElementAdq =
            document.getElementById(
                "modalPermisosAdquisicionesAdq"
            );


        const tablaPermisosAdquisicionesAdqBody =
            document.getElementById(
                "tablaPermisosAdquisicionesAdqBody"
            );


        const cargandoPermisosAdquisicionesAdq =
            document.getElementById(
                "cargandoPermisosAdquisicionesAdq"
            );


        const contenedorPermisosAdquisicionesAdq =
            document.getElementById(
                "contenedorPermisosAdquisicionesAdq"
            );


        const sinPermisosAdquisicionesAdq =
            document.getElementById(
                "sinPermisosAdquisicionesAdq"
            );


        const mensajePermisosAdquisicionesAdq =
            document.getElementById(
                "mensajePermisosAdquisicionesAdq"
            );


        const buscarPermisoAdquisicionesAdq =
            document.getElementById(
                "buscarPermisoAdquisicionesAdq"
            );


        const btnLimpiarBusquedaPermisosAdq =
            document.getElementById(
                "btnLimpiarBusquedaPermisosAdq"
            );


        const btnGuardarPermisosAdquisicionesAdq =
            document.getElementById(
                "btnGuardarPermisosAdquisicionesAdq"
            );


        const totalUsuariosPermisosAdq =
            document.getElementById(
                "totalUsuariosPermisosAdq"
            );


        let modalPermisosAdquisicionesAdq =
            null;


        let usuariosPermisosAdquisicionesAdq =
            [];


        const usuariosPermisosModificadosAdq =
            new Set();

        // =========================================================
        // MOSTRAR MENSAJE DE PERMISOS
        // =========================================================

        function mostrarMensajePermisosAdq(
            mensaje,
            tipo = "danger"
        ) {

            if (
                !mensajePermisosAdquisicionesAdq
            ) {
                return;
            }


            mensajePermisosAdquisicionesAdq.className =
                `alert alert-${tipo}`;


            mensajePermisosAdquisicionesAdq.textContent =
                mensaje;


            mensajePermisosAdquisicionesAdq.classList.remove(
                "d-none"
            );
        }


        // =========================================================
        // OCULTAR MENSAJE DE PERMISOS
        // =========================================================

        function ocultarMensajePermisosAdq() {

            mensajePermisosAdquisicionesAdq
                ?.classList.add(
                    "d-none"
                );
        }

        // =========================================================
        // OPCIONES DE RESPONSABLES
        // =========================================================

        function crearOpcionesResponsablesAdq(
            usuarioSeleccionadoId
        ) {

            let html =
                `
        <option value="">
            Selecciona un aprobador...
        </option>
    `;


            for (
                const usuario
                of usuariosResponsablesConfiguracionAdq
            ) {

                const seleccionado =
                    String(
                        usuario.id
                    ) ===
                    String(
                        usuarioSeleccionadoId
                        ??
                        ""
                    );


                const texto =
                    usuario.nombre
                    +
                    (
                        usuario.email
                            &&
                            usuario.email !==
                            usuario.nombre
                            ? ` (${usuario.email})`
                            : ""
                    );


                html +=
                    `
            <option
                value="${escapeHtmlAdq(usuario.id)}"
                ${seleccionado ? "selected" : ""}>

                ${escapeHtmlAdq(texto)}

            </option>
        `;
            }


            return html;
        }


        // =========================================================
        // OPCIONES DE ASISTENTES
        // =========================================================

        function crearOpcionesAsistentesAdq(
            usuarioSeleccionadoId
        ) {

            let html =
                `
        <option value="">
            Selecciona un asistente...
        </option>
    `;


            for (
                const usuario
                of usuariosAsistentesConfiguracionAdq
            ) {

                const seleccionado =
                    String(
                        usuario.id
                    ) ===
                    String(
                        usuarioSeleccionadoId
                        ??
                        ""
                    );


                const texto =
                    usuario.nombre
                    +
                    (
                        usuario.email
                            &&
                            usuario.email !==
                            usuario.nombre
                            ? ` (${usuario.email})`
                            : ""
                    );


                html +=
                    `
            <option
                value="${escapeHtmlAdq(usuario.id)}"
                ${seleccionado ? "selected" : ""}>

                ${escapeHtmlAdq(texto)}

            </option>
        `;
            }


            return html;
        }

        function crearOpcionesCopiaDesdeAdq(
            ordenSeleccionado
        ) {

            const opciones =
                [
                    {
                        orden: 1,
                        texto: "Después de Gerencia de Adquisiciones"
                    },
                    {
                        orden: 2,
                        texto: "Después de Planeación Financiera"
                    },
                    {
                        orden: 3,
                        texto: "Después de Dirección de Operaciones Internas"
                    },
                    {
                        orden: 4,
                        texto: "Después de Dirección General / Socios"
                    }
                ];


            let html =
                `
            <option value="">
                Selecciona una etapa...
            </option>
        `;


            for (
                const opcion
                of opciones
            ) {

                html +=
                    `
                <option
                    value="${opcion.orden}"
                    ${Number(
                        ordenSeleccionado
                    ) ===
                        opcion.orden
                        ? "selected"
                        : ""
                    }>

                    ${opcion.texto}

                </option>
            `;
            }


            return html;
        }

        function renderizarConfiguracionAprobadoresAdq() {

            if (
                !tablaConfiguracionAprobadoresAdqBody
            ) {
                return;
            }


            tablaConfiguracionAprobadoresAdqBody.innerHTML =
                "";


            for (
                const etapa
                of etapasConfiguracionAprobadoresAdq
            ) {

                const fila =
                    document.createElement(
                        "tr"
                    );


                fila.dataset.orden =
                    String(
                        etapa.orden
                    );


                fila.innerHTML =
                    `
                <td>

                    <div class="fw-semibold">
                        Nivel ${etapa.orden}
                    </div>

                    <div class="small text-muted">
                        ${escapeHtmlAdq(etapa.nombreEtapa)}
                    </div>

                </td>


                <td class="text-center">
                    <div class="form-check form-switch d-inline-flex align-items-center gap-2">
                        <input type="checkbox" class="form-check-input adq-config-activo" role="switch"
                               aria-label="Requerir nivel ${etapa.orden}" ${etapa.activo === true ? "checked" : ""}>
                        <span class="small adq-config-estado"></span>
                    </div>
                </td>
                <td>

                    <select
                        class="form-select form-select-sm adq-config-responsable"
                        data-orden="${etapa.orden}">

                        ${crearOpcionesResponsablesAdq(
                        etapa.usuarioResponsableId
                    )}

                    </select>

                </td>


                <td>

                    <select
                        class="form-select form-select-sm adq-config-asistente"
                        data-orden="${etapa.orden}">

                        ${crearOpcionesAsistentesAdq(
                        etapa.usuarioAsistenteId
                    )}

                    </select>

                </td>


                <td class="text-center">

                    <input
                        type="checkbox"
                        class="form-check-input adq-config-copia"
                        data-orden="${etapa.orden}"
                        ${etapa.asistenteRecibeCopia
                        ? "checked"
                        : ""
                    } />

                </td>


                <td>

                    <select
                        class="form-select form-select-sm adq-config-copia-desde"
                        data-orden="${etapa.orden}"
                        ${etapa.asistenteRecibeCopia
                        ? ""
                        : "disabled"
                    }>

                        ${crearOpcionesCopiaDesdeAdq(
                        etapa.recibirCopiaDesdeOrden
                    )}

                    </select>

                </td>
            `;


                tablaConfiguracionAprobadoresAdqBody
                    .appendChild(
                        fila
                    );
            }
            actualizarNivelesRequeridosAdq();
        }

        const selectorAreaConfiguracionHu6 = document.getElementById("areaConfiguracionAprobadoresAdq");
        let areaConfiguracionCargadaHu6 = 0;
        let versionConfiguracionHu6 = 0;
        selectorAreaConfiguracionHu6?.addEventListener("change", cargarConfiguracionAprobadoresAdq);

        async function cargarConfiguracionAprobadoresAdq() {

            if (
                !tablaConfiguracionAprobadoresAdqBody
            ) {
                return;
            }


            const areaIdHu6 = Number(selectorAreaConfiguracionHu6?.value || 0);
            const versionHu6 = ++versionConfiguracionHu6;
            areaConfiguracionCargadaHu6 = 0;
            etapasConfiguracionAprobadoresAdq = [];
            if (btnGuardarConfiguracionAprobadoresAdq) btnGuardarConfiguracionAprobadoresAdq.disabled = true;
            if (!areaIdHu6) {
                tablaConfiguracionAprobadoresAdqBody.innerHTML = '<tr><td colspan="6" class="text-center text-muted">Selecciona un área.</td></tr>';
                return;
            }

            tablaConfiguracionAprobadoresAdqBody.innerHTML =
                `
            <tr>

                <td colspan="6"
                    class="text-center py-5">

                    <span class="spinner-border spinner-border-sm me-2"></span>

                    Cargando configuración...

                </td>

            </tr>
        `;


            try {

                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=ConfiguracionAprobacionPresupuestal&areaId=${areaIdHu6}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cargar la configuración."
                    );
                }


                if (versionHu6 !== versionConfiguracionHu6) return;
                usuariosResponsablesConfiguracionAdq =
                    resultado.usuariosAprobadores
                    ??
                    [];


                usuariosAsistentesConfiguracionAdq =
                    resultado.usuariosAsistentes
                    ??
                    [];


                etapasConfiguracionAprobadoresAdq =
                    resultado.etapas
                    ??
                    [];


                renderizarConfiguracionAprobadoresAdq();
                areaConfiguracionCargadaHu6 = areaIdHu6;
                if (btnGuardarConfiguracionAprobadoresAdq) btnGuardarConfiguracionAprobadoresAdq.disabled = false;

            }
            catch (
            error
            ) {

                if (versionHu6 !== versionConfiguracionHu6) return;
                console.error(
                    error
                );


                tablaConfiguracionAprobadoresAdqBody.innerHTML =
                    `
                <tr>

                    <td colspan="6"
                        class="text-center py-5 text-danger">

                        <i class="bi bi-exclamation-triangle me-2"></i>

                        No fue posible cargar la configuración.

                    </td>

                </tr>
            `;


                mostrarAdvertenciaAdq(
                    "Configuración no disponible",
                    error.message
                );
            }
        }

        btnConfigurarAprobadoresAdq
            ?.addEventListener(
                "click",
                async function() {

                    if (
                        !modalConfigurarAprobadoresElementAdq
                    ) {
                        return;
                    }


                    modalConfigurarAprobadoresAdq =
                        bootstrap.Modal.getOrCreateInstance(
                            modalConfigurarAprobadoresElementAdq
                        );


                    modalConfigurarAprobadoresAdq.show();


                    await cargarConfiguracionAprobadoresAdq();
                }
            );

        // HU7: habilitar controles y limitar las copias a niveles participantes.
        function actualizarNivelesRequeridosAdq() {
            const filas = Array.from(tablaConfiguracionAprobadoresAdqBody?.querySelectorAll("tr[data-orden]") ?? []);
            const activos = new Set(filas.filter(f => f.querySelector(".adq-config-activo")?.checked).map(f => Number(f.dataset.orden)));
            for (const fila of filas) {
                const activo = activos.has(Number(fila.dataset.orden));
                const copia = fila.querySelector(".adq-config-copia");
                const desde = fila.querySelector(".adq-config-copia-desde");
                fila.querySelector(".adq-config-estado").textContent = activo ? "Sí" : "Omitido";
                fila.classList.toggle("table-secondary", !activo);
                fila.querySelector(".adq-config-responsable").disabled = !activo;
                fila.querySelector(".adq-config-asistente").disabled = !activo;
                copia.disabled = !activo;
                desde.disabled = !activo || !copia.checked;
                for (const opcion of desde.options) {
                    opcion.disabled = !!opcion.value && !activos.has(Number(opcion.value));
                }
                if (desde.value && !activos.has(Number(desde.value))) desde.value = "";
                if (!copia.checked) desde.value = "";
            }
        }

        tablaConfiguracionAprobadoresAdqBody?.addEventListener("change", event => {
            if (event.target.matches(".adq-config-activo, .adq-config-copia")) actualizarNivelesRequeridosAdq();
        });

        function obtenerConfiguracionAprobadoresFormularioAdq() {

            const resultado =
                [];


            const filas =
                tablaConfiguracionAprobadoresAdqBody
                    ?.querySelectorAll(
                        "tr[data-orden]"
                    )
                ??
                [];


            for (
                const fila
                of filas
            ) {

                const orden =
                    Number(
                        fila.dataset.orden
                    );


                const responsable =
                    fila.querySelector(
                        ".adq-config-responsable"
                    );


                const asistente =
                    fila.querySelector(
                        ".adq-config-asistente"
                    );


                const copia =
                    fila.querySelector(
                        ".adq-config-copia"
                    );


                const copiaDesde =
                    fila.querySelector(
                        ".adq-config-copia-desde"
                    );


                const activo = fila.querySelector(".adq-config-activo")?.checked === true;

                resultado.push(
                    {
                        orden,
                        activo,

                        usuarioResponsableId:
                            activo ? (responsable?.value || null) : null,

                        usuarioAsistenteId:
                            activo ? (asistente?.value || null) : null,

                        asistenteRecibeCopia:
                            activo && copia?.checked === true,

                        recibirCopiaDesdeOrden:
                            activo && copia?.checked
                                &&
                                copiaDesde?.value
                                ? Number(
                                    copiaDesde.value
                                )
                                : null
                    }
                );
            }


            return resultado;
        }

        btnGuardarConfiguracionAprobadoresAdq
            ?.addEventListener(
                "click",
                async function() {

                    const areaGuardarHu6 = Number(selectorAreaConfiguracionHu6?.value || 0);
                    if (!areaGuardarHu6 || areaGuardarHu6 !== areaConfiguracionCargadaHu6) return;
                    const etapas =
                        obtenerConfiguracionAprobadoresFormularioAdq();


                    if (
                        etapas.length !==
                        4
                    ) {

                        mostrarAdvertenciaAdq(
                            "Configuración incompleta",
                            "No fue posible identificar las cuatro etapas."
                        );


                        return;
                    }


                    const activas = etapas.filter(x => x.activo);
                    if (!activas.length) {
                        mostrarAdvertenciaAdq("Nivel requerido", "Habilita al menos un nivel de aprobación.");
                        return;
                    }
                    const responsables = activas.map(x => x.usuarioResponsableId).filter(Boolean);
                    if (new Set(responsables).size !== responsables.length) {
                        mostrarAdvertenciaAdq("Responsables duplicados", "Los responsables de los niveles habilitados deben ser distintos.");
                        return;
                    }

                    for (
                        const etapa
                        of activas
                    ) {

                        if (
                            !etapa.usuarioResponsableId
                        ) {

                            mostrarAdvertenciaAdq(
                                "Responsable requerido",
                                `Debes seleccionar un responsable para el Nivel ${etapa.orden}.`
                            );


                            return;
                        }


                        if (
                            etapa.asistenteRecibeCopia
                            &&
                            !etapa.usuarioAsistenteId
                        ) {

                            mostrarAdvertenciaAdq(
                                "Asistente requerido",
                                `Selecciona un asistente para el Nivel ${etapa.orden}.`
                            );


                            return;
                        }


                        if (
                            etapa.asistenteRecibeCopia
                            &&
                            !etapa.recibirCopiaDesdeOrden
                        ) {

                            mostrarAdvertenciaAdq(
                                "Etapa requerida",
                                `Selecciona desde qué etapa recibirá copia el asistente del Nivel ${etapa.orden}.`
                            );


                            return;
                        }
                    }


                    const confirmado =
                        await confirmarAccionAdq(
                            {
                                titulo:
                                    "Guardar configuración",

                                mensaje:
                                    `
                                <p class="mb-0">
                                    ¿Confirmas la configuración de responsables
                                    y asistentes del flujo presupuestal?
                                </p>
                            `,

                                textoConfirmar:
                                    "Guardar",

                                textoCancelar:
                                    "Cancelar",

                                tipo:
                                    "primary",

                                icono:
                                    "bi-floppy"
                            }
                        );


                    if (
                        !confirmado
                    ) {
                        return;
                    }


                    if (areaGuardarHu6 !== Number(selectorAreaConfiguracionHu6?.value || 0) || areaGuardarHu6 !== areaConfiguracionCargadaHu6) return;
                    if (selectorAreaConfiguracionHu6) selectorAreaConfiguracionHu6.disabled = true;
                    const htmlOriginal =
                        btnGuardarConfiguracionAprobadoresAdq
                            .innerHTML;


                    btnGuardarConfiguracionAprobadoresAdq.disabled =
                        true;


                    btnGuardarConfiguracionAprobadoresAdq.innerHTML =
                        `
                    <span class="spinner-border spinner-border-sm me-1"></span>
                    Guardando...
                `;


                    try {

                        const token =
                            document.querySelector(
                                'input[name="__RequestVerificationToken"]'
                            )
                                ?.value
                            ??
                            "";


                        const respuesta =
                            await fetch(
                                `${window.location.pathname}?handler=GuardarConfiguracionAprobacionPresupuestal`,
                                {
                                    method:
                                        "POST",

                                    headers:
                                    {
                                        "Content-Type":
                                            "application/json",

                                        "RequestVerificationToken":
                                            token,

                                        "X-Requested-With":
                                            "XMLHttpRequest"
                                    },

                                    body:
                                        JSON.stringify(
                                            {
                                                areaId: areaGuardarHu6,
                                                etapas
                                            }
                                        )
                                }
                            );


                        const resultado =
                            await respuesta.json();


                        if (
                            !respuesta.ok
                            ||
                            !resultado?.success
                        ) {

                            throw new Error(
                                resultado?.message
                                ??
                                "No fue posible guardar la configuración."
                            );
                        }


                        modalConfigurarAprobadoresAdq
                            ?.hide();


                        mostrarAdvertenciaAdq(
                            "Configuración guardada",
                            resultado.message
                            ??
                            "La configuración fue guardada correctamente."
                        );

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible guardar",
                            error.message
                            ??
                            "Ocurrió un error al guardar la configuración."
                        );

                    }
                    finally {

                        if (selectorAreaConfiguracionHu6) selectorAreaConfiguracionHu6.disabled = false;
                        btnGuardarConfiguracionAprobadoresAdq.disabled =
                            false;


                        btnGuardarConfiguracionAprobadoresAdq.innerHTML =
                            htmlOriginal;
                    }
                }
            );

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const botonVer =
                    event.target.closest(
                        ".btnVerSeguimientoPresupuestalAdq"
                    );


                if (
                    botonVer
                ) {

                    const solicitudId =
                        Number(
                            botonVer.dataset.solicitudId
                            ??
                            0
                        );


                    if (
                        solicitudId <= 0
                    ) {
                        return;
                    }


                    const botonSolicitud =
                        document.querySelector(
                            `.btnVerSolicitudAdq[data-id="${solicitudId}"]`
                        );


                    botonSolicitud?.click();


                    return;
                }


                const botonChat =
                    event.target.closest(
                        ".btnChatSeguimientoPresupuestalAdq"
                    );


                if (
                    botonChat
                ) {

                    const solicitudId =
                        Number(
                            botonChat.dataset.solicitudId
                            ??
                            0
                        );


                    if (
                        solicitudId <= 0
                    ) {
                        return;
                    }


                    const botonSolicitud =
                        document.querySelector(
                            `.btnVerSolicitudAdq[data-id="${solicitudId}"]`
                        );


                    if (
                        !botonSolicitud
                    ) {
                        return;
                    }


                    botonSolicitud.click();


                    setTimeout(
                        function() {

                            const tabSeguimiento =
                                document.querySelector(
                                    "#tabSeguimientoAdq"
                                );


                            tabSeguimiento?.click();

                        },
                        350
                    );
                }
            }
        );


        // =========================================================
        // CHECKBOX DE PERMISO
        // =========================================================

        function crearCheckboxPermisoAdq(
            usuarioId,
            permiso,
            valor
        ) {

            return `
        <div class="form-check d-flex justify-content-center">

            <input type="checkbox"
                   class="form-check-input adq-permiso-checkbox"
                   data-usuario-id="${escapeAttributeAdq(
                usuarioId
            )}"
                   data-permiso="${escapeAttributeAdq(
                permiso
            )}"
                   ${valor ? "checked" : ""} />

        </div>
    `;
        }


        // =========================================================
        // RENDERIZAR PERMISOS
        // =========================================================

        function renderizarPermisosAdquisicionesAdq(
            usuarios
        ) {

            if (
                !tablaPermisosAdquisicionesAdqBody
            ) {
                return;
            }


            tablaPermisosAdquisicionesAdqBody.innerHTML =
                "";


            if (
                !Array.isArray(
                    usuarios
                )
                ||
                usuarios.length ===
                0
            ) {

                contenedorPermisosAdquisicionesAdq
                    ?.classList.add(
                        "d-none"
                    );


                sinPermisosAdquisicionesAdq
                    ?.classList.remove(
                        "d-none"
                    );


                if (
                    totalUsuariosPermisosAdq
                ) {

                    totalUsuariosPermisosAdq.textContent =
                        "0 usuarios";
                }


                return;
            }


            contenedorPermisosAdquisicionesAdq
                ?.classList.remove(
                    "d-none"
                );


            sinPermisosAdquisicionesAdq
                ?.classList.add(
                    "d-none"
                );


            usuarios.forEach(
                function(
                    usuario
                ) {

                    const fila =
                        document.createElement(
                            "tr"
                        );


                    fila.dataset.usuarioId =
                        usuario.id;


                    fila.dataset.busqueda =
                        (
                            `${usuario.nombre ?? ""} ` +
                            `${usuario.correo ?? ""}`
                        )
                            .toLowerCase();


                    const todosActivos =
                        Boolean(
                            usuario.puedeTodo
                            ||
                            (
                                usuario.puedeVisualizar
                                &&
                                usuario.puedeCrear
                                &&
                                usuario.puedeEditar
                                &&
                                usuario.puedeEliminar
                                &&
                                usuario.puedeDescargar
                            )
                        );


                    fila.innerHTML = `

                <td>

                    <div class="fw-semibold">
                        ${escapeHtmlAdq(
                        usuario.nombre
                        ??
                        "Usuario"
                    )}
                    </div>

                    <div class="small text-muted">
                        ${escapeHtmlAdq(
                        usuario.correo
                        ??
                        ""
                    )}
                    </div>

                </td>


                <td class="text-center">

                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeVisualizar",
                        usuario.puedeVisualizar
                    )}

                </td>


                <td class="text-center">

                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeCrear",
                        usuario.puedeCrear
                    )}

                </td>


                <td class="text-center">

                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeEditar",
                        usuario.puedeEditar
                    )}

                </td>


                <td class="text-center">

                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeEliminar",
                        usuario.puedeEliminar
                    )}

                </td>


                <td class="text-center">

                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeDescargar",
                        usuario.puedeDescargar
                    )}

                </td>


                <td class="text-center">
                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeAutoAutorizarSolicitud",
                        usuario.puedeAutoAutorizarSolicitud
                    )}
                </td>

                <td class="text-center">

                    ${crearCheckboxPermisoAdq(
                        usuario.id,
                        "puedeTodo",
                        todosActivos
                    )}

                </td>
            `;


                    tablaPermisosAdquisicionesAdqBody
                        .appendChild(
                            fila
                        );
                }
            );


            actualizarTotalPermisosAdq();
        }

        // =========================================================
        // MARCAR USUARIO COMO MODIFICADO
        // =========================================================

        function marcarPermisoUsuarioModificadoAdq(
            usuarioId
        ) {

            usuariosPermisosModificadosAdq.add(
                String(
                    usuarioId
                )
            );


            if (
                btnGuardarPermisosAdquisicionesAdq
            ) {

                btnGuardarPermisosAdquisicionesAdq.disabled =
                    usuariosPermisosModificadosAdq.size ===
                    0;
            }
        }

        // =========================================================
        // PERMISOS OPERATIVOS DE UNA FILA
        // =========================================================

        function obtenerCheckboxesOperativosAdq(
            fila
        ) {

            return [
                fila.querySelector(
                    '.adq-permiso-checkbox[data-permiso="puedeVisualizar"]'
                ),

                fila.querySelector(
                    '.adq-permiso-checkbox[data-permiso="puedeCrear"]'
                ),

                fila.querySelector(
                    '.adq-permiso-checkbox[data-permiso="puedeEditar"]'
                ),

                fila.querySelector(
                    '.adq-permiso-checkbox[data-permiso="puedeEliminar"]'
                ),

                fila.querySelector(
                    '.adq-permiso-checkbox[data-permiso="puedeDescargar"]'
                )
            ]
                .filter(
                    elemento =>
                        elemento instanceof HTMLInputElement
                );
        }


        // =========================================================
        // SINCRONIZAR CHECKBOX TODOS
        // =========================================================

        function sincronizarPermisoTodosAdq(
            fila
        ) {

            if (!fila) {
                return;
            }


            const checkboxTodos =
                fila.querySelector(
                    '.adq-permiso-checkbox[data-permiso="puedeTodo"]'
                );


            if (
                !(checkboxTodos instanceof HTMLInputElement)
            ) {
                return;
            }


            const permisosOperativos =
                obtenerCheckboxesOperativosAdq(
                    fila
                );


            checkboxTodos.checked =
                permisosOperativos.length ===
                5
                &&
                permisosOperativos.every(
                    checkbox =>
                        checkbox.checked
                );
        }


        // =========================================================
        // CAMBIO EN CHECKBOX
        // =========================================================

        // =========================================================
        // CAMBIO EN CHECKBOX
        // =========================================================

        tablaPermisosAdquisicionesAdqBody
            ?.addEventListener(
                "change",
                function(
                    event
                ) {

                    const elemento =
                        event.target;


                    if (
                        !(elemento instanceof HTMLInputElement)
                        ||
                        !elemento.classList.contains(
                            "adq-permiso-checkbox"
                        )
                    ) {
                        return;
                    }


                    const usuarioId =
                        elemento.dataset.usuarioId;


                    const permiso =
                        elemento.dataset.permiso;


                    if (
                        !usuarioId
                        ||
                        !permiso
                    ) {
                        return;
                    }


                    const fila =
                        elemento.closest(
                            "tr"
                        );


                    if (!fila) {
                        return;
                    }


                    // =====================================================
                    // CHECKBOX TODOS
                    // =====================================================

                    if (
                        permiso ===
                        "puedeTodo"
                    ) {

                        const permisosOperativos =
                            obtenerCheckboxesOperativosAdq(
                                fila
                            );


                        permisosOperativos.forEach(
                            function(
                                checkbox
                            ) {

                                checkbox.checked =
                                    elemento.checked;
                            }
                        );
                    }

                    // =====================================================
                    // CHECKBOX INDIVIDUAL
                    // =====================================================

                    else {

                        sincronizarPermisoTodosAdq(
                            fila
                        );
                    }


                    marcarPermisoUsuarioModificadoAdq(
                        usuarioId
                    );
                }
            );

        // =========================================================
        // CARGAR PERMISOS DESDE BACKEND
        // =========================================================

        async function cargarPermisosAdquisicionesAdq() {

            ocultarMensajePermisosAdq();


            usuariosPermisosModificadosAdq.clear();


            if (
                btnGuardarPermisosAdquisicionesAdq
            ) {

                btnGuardarPermisosAdquisicionesAdq.disabled =
                    true;
            }


            cargandoPermisosAdquisicionesAdq
                ?.classList.remove(
                    "d-none"
                );


            contenedorPermisosAdquisicionesAdq
                ?.classList.add(
                    "d-none"
                );


            sinPermisosAdquisicionesAdq
                ?.classList.add(
                    "d-none"
                );


            try {

                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=PermisosUsuariosAdquisiciones`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado.success
                ) {

                    throw new Error(
                        resultado.message
                        ??
                        "No fue posible cargar los permisos."
                    );
                }


                usuariosPermisosAdquisicionesAdq =
                    Array.isArray(
                        resultado.data
                    )
                        ? resultado.data
                        : [];


                renderizarPermisosAdquisicionesAdq(
                    usuariosPermisosAdquisicionesAdq
                );
            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarMensajePermisosAdq(
                    error.message
                    ??
                    "Ocurrió un error al cargar los permisos."
                );
            }
            finally {

                cargandoPermisosAdquisicionesAdq
                    ?.classList.add(
                        "d-none"
                    );
            }
        }

        btnPermisosAdquisicionesAdq
            ?.addEventListener(
                "click",
                async function() {

                    if (
                        !modalPermisosAdquisicionesElementAdq
                    ) {
                        return;
                    }


                    modalPermisosAdquisicionesAdq =
                        bootstrap.Modal.getOrCreateInstance(
                            modalPermisosAdquisicionesElementAdq
                        );


                    modalPermisosAdquisicionesAdq.show();


                    await cargarPermisosAdquisicionesAdq();
                }
            );

        function actualizarTotalPermisosAdq() {

            const filasVisibles =
                tablaPermisosAdquisicionesAdqBody
                    ?.querySelectorAll(
                        "tr:not(.d-none)"
                    )
                ??
                [];


            if (
                totalUsuariosPermisosAdq
            ) {

                const total =
                    filasVisibles.length;


                totalUsuariosPermisosAdq.textContent =
                    `${total} usuario${total === 1 ? "" : "s"}`;
            }
        }


        function filtrarPermisosAdquisicionesAdq() {

            const texto =
                (
                    buscarPermisoAdquisicionesAdq
                        ?.value
                    ??
                    ""
                )
                    .trim()
                    .toLowerCase();


            const filas =
                tablaPermisosAdquisicionesAdqBody
                    ?.querySelectorAll(
                        "tr"
                    )
                ??
                [];


            filas.forEach(
                function(
                    fila
                ) {

                    const busqueda =
                        fila.dataset.busqueda
                        ??
                        "";


                    const visible =
                        !texto
                        ||
                        busqueda.includes(
                            texto
                        );


                    fila.classList.toggle(
                        "d-none",
                        !visible
                    );
                }
            );


            actualizarTotalPermisosAdq();
        }


        buscarPermisoAdquisicionesAdq
            ?.addEventListener(
                "input",
                filtrarPermisosAdquisicionesAdq
            );


        btnLimpiarBusquedaPermisosAdq
            ?.addEventListener(
                "click",
                function() {

                    if (
                        buscarPermisoAdquisicionesAdq
                    ) {

                        buscarPermisoAdquisicionesAdq.value =
                            "";
                    }


                    filtrarPermisosAdquisicionesAdq();


                    buscarPermisoAdquisicionesAdq
                        ?.focus();
                }
            );

        // =========================================================
        // OBTENER VALOR DE CHECKBOX DE PERMISO
        // =========================================================

        function obtenerCheckboxPermisoAdq(
            fila,
            permiso
        ) {

            const checkbox =
                fila.querySelector(
                    `.adq-permiso-checkbox[data-permiso="${permiso}"]`
                );


            return checkbox
                ? checkbox.checked
                : false;
        }


        // =========================================================
        // OBTENER PERMISOS MODIFICADOS
        // =========================================================

        function obtenerPermisosAdquisicionesFormularioAdq() {

            const resultado =
                [];


            usuariosPermisosModificadosAdq.forEach(
                function(
                    usuarioId
                ) {

                    const fila =
                        tablaPermisosAdquisicionesAdqBody
                            ?.querySelector(
                                `tr[data-usuario-id="${CSS.escape(usuarioId)}"]`
                            );


                    if (
                        !fila
                    ) {
                        return;
                    }


                    const puedeVisualizar =
                        obtenerCheckboxPermisoAdq(
                            fila,
                            "puedeVisualizar"
                        );


                    const puedeCrear =
                        obtenerCheckboxPermisoAdq(
                            fila,
                            "puedeCrear"
                        );


                    const puedeEditar =
                        obtenerCheckboxPermisoAdq(
                            fila,
                            "puedeEditar"
                        );


                    const puedeEliminar =
                        obtenerCheckboxPermisoAdq(
                            fila,
                            "puedeEliminar"
                        );


                    const puedeDescargar =
                        obtenerCheckboxPermisoAdq(
                            fila,
                            "puedeDescargar"
                        );


                    /*
                     * PuedeTodo se calcula también aquí.
                     * No confiamos únicamente en el checkbox maestro.
                     */
                    const puedeTodo =
                        puedeVisualizar
                        &&
                        puedeCrear
                        &&
                        puedeEditar
                        &&
                        puedeEliminar
                        &&
                        puedeDescargar;


                    resultado.push(
                        {
                            usuarioId:
                                usuarioId,

                            puedeVisualizar:
                                puedeVisualizar,

                            puedeCrear:
                                puedeCrear,

                            puedeEditar:
                                puedeEditar,

                            puedeEliminar:
                                puedeEliminar,

                            puedeDescargar:
                                puedeDescargar,

                            puedeAutoAutorizarSolicitud: obtenerCheckboxPermisoAdq(fila, "puedeAutoAutorizarSolicitud"),

                            puedeTodo:
                                puedeTodo
                        }
                    );
                }
            );


            return resultado;
        }

        // =========================================================
        // GUARDAR PERMISOS DE ADQUISICIONES
        // =========================================================

        async function guardarPermisosAdquisicionesAdq() {

            if (
                !btnGuardarPermisosAdquisicionesAdq
            ) {
                return;
            }


            const permisos =
                obtenerPermisosAdquisicionesFormularioAdq();


            if (
                permisos.length ===
                0
            ) {

                mostrarAdvertenciaAdq(
                    "Sin cambios",
                    "No se detectaron cambios en los permisos."
                );


                return;
            }


            const confirmado =
                await confirmarAccionAdq(
                    {
                        titulo:
                            "Guardar permisos",

                        mensaje:
                            "Se actualizarán los permisos seleccionados del módulo de Adquisiciones.",

                        textoConfirmar:
                            "Guardar",

                        textoCancelar:
                            "Cancelar",

                        tipo:
                            "primary",

                        icono:
                            "bi-shield-check"
                    }
                );


            if (
                !confirmado
            ) {
                return;
            }


            const htmlOriginal =
                btnGuardarPermisosAdquisicionesAdq.innerHTML;


            btnGuardarPermisosAdquisicionesAdq.disabled =
                true;


            btnGuardarPermisosAdquisicionesAdq.innerHTML =
                `
            <span class="spinner-border spinner-border-sm me-1"></span>
            Guardando...
        `;


            ocultarMensajePermisosAdq();


            try {

                const token =
                    document.querySelector(
                        'input[name="__RequestVerificationToken"]'
                    )
                        ?.value;


                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=GuardarPermisosUsuariosAdquisiciones`,
                        {
                            method:
                                "POST",

                            headers:
                            {
                                "Content-Type":
                                    "application/json",

                                "X-Requested-With":
                                    "XMLHttpRequest",

                                "RequestVerificationToken":
                                    token
                                    ??
                                    ""
                            },

                            body:
                                JSON.stringify(
                                    {
                                        permisos:
                                            permisos
                                    }
                                )
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado.success
                ) {

                    throw new Error(
                        resultado.message
                        ??
                        "No fue posible guardar los permisos."
                    );
                }


                usuariosPermisosModificadosAdq.clear();


                mostrarMensajePermisosAdq(
                    resultado.message
                    ??
                    "Los permisos se guardaron correctamente.",
                    "success"
                );


                await cargarPermisosAdquisicionesAdq();
            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarMensajePermisosAdq(
                    error.message
                    ??
                    "Ocurrió un error al guardar los permisos."
                );
            }
            finally {

                btnGuardarPermisosAdquisicionesAdq.innerHTML =
                    htmlOriginal;


                btnGuardarPermisosAdquisicionesAdq.disabled =
                    usuariosPermisosModificadosAdq.size ===
                    0;
            }
        }

        btnGuardarPermisosAdquisicionesAdq
            ?.addEventListener(
                "click",
                guardarPermisosAdquisicionesAdq
            );

        // =========================================================
        // MODAL DE CONFIRMACIÓN REUTILIZABLE
        // =========================================================

        function confirmarAccionAdq({
            titulo = "Confirmar acción",
            mensaje = "",
            textoConfirmar = "Confirmar",
            textoCancelar = "Cancelar",
            tipo = "primary",
            icono = "bi-question-circle"
        } = {}) {

            return new Promise(
                function(resolve) {

                    let overlay =
                        document.getElementById(
                            "adqConfirmacionOverlay"
                        );


                    if (overlay) {
                        overlay.remove();
                    }


                    overlay =
                        document.createElement(
                            "div"
                        );


                    overlay.id =
                        "adqConfirmacionOverlay";


                    overlay.className =
                        "adq-confirm-overlay";


                    const clasesBoton =
                    {
                        primary:
                            "btn-primary",

                        success:
                            "btn-success",

                        warning:
                            "btn-warning",

                        danger:
                            "btn-danger"
                    };


                    const claseBoton =
                        clasesBoton[tipo]
                        ??
                        "btn-primary";


                    overlay.innerHTML = `
                <div class="adq-confirm-dialog"
                     role="dialog"
                     aria-modal="true"
                     aria-labelledby="adqConfirmacionTitulo">

                    <div class="adq-confirm-body">

                        <div class="adq-confirm-icon adq-confirm-icon-${tipo}">
                            <i class="bi ${icono}"></i>
                        </div>

                        <div class="adq-confirm-content">

                            <h5 id="adqConfirmacionTitulo"
                                class="adq-confirm-title">
                                ${escapeHtmlAdq(
                        titulo
                    )}
                            </h5>

                            <div class="adq-confirm-message">
                                ${mensaje}
                            </div>

                        </div>

                    </div>


                    <div class="adq-confirm-footer">

                        <button type="button"
                                class="btn btn-light"
                                data-adq-confirmar="cancelar">
                            ${escapeHtmlAdq(
                        textoCancelar
                    )}
                        </button>

                        <button type="button"
                                class="btn ${claseBoton}"
                                data-adq-confirmar="aceptar">

                            <i class="bi bi-check2-circle me-1"></i>

                            ${escapeHtmlAdq(
                        textoConfirmar
                    )}

                        </button>

                    </div>

                </div>
            `;


                    document.body.appendChild(
                        overlay
                    );


                    const btnAceptar =
                        overlay.querySelector(
                            '[data-adq-confirmar="aceptar"]'
                        );


                    const btnCancelar =
                        overlay.querySelector(
                            '[data-adq-confirmar="cancelar"]'
                        );


                    let terminado =
                        false;


                    function cerrar(
                        resultado
                    ) {

                        if (terminado) {
                            return;
                        }


                        terminado =
                            true;


                        overlay.classList.remove(
                            "adq-confirm-overlay-visible"
                        );


                        setTimeout(
                            function() {

                                overlay.remove();

                            },
                            150
                        );


                        document.removeEventListener(
                            "keydown",
                            manejarEscape
                        );


                        resolve(
                            resultado
                        );
                    }


                    function manejarEscape(
                        event
                    ) {

                        if (
                            event.key ===
                            "Escape"
                        ) {

                            cerrar(
                                false
                            );
                        }
                    }


                    btnAceptar
                        ?.addEventListener(
                            "click",
                            function() {

                                cerrar(
                                    true
                                );
                            }
                        );


                    btnCancelar
                        ?.addEventListener(
                            "click",
                            function() {

                                cerrar(
                                    false
                                );
                            }
                        );


                    overlay.addEventListener(
                        "click",
                        function(
                            event
                        ) {

                            if (
                                event.target ===
                                overlay
                            ) {

                                cerrar(
                                    false
                                );
                            }
                        }
                    );


                    document.addEventListener(
                        "keydown",
                        manejarEscape
                    );


                    requestAnimationFrame(
                        function() {

                            overlay.classList.add(
                                "adq-confirm-overlay-visible"
                            );


                            btnCancelar
                                ?.focus();
                        }
                    );
                }
            );
        }

        // =========================================================
        // SINCRONIZAR ARCHIVOS ADICIONALES DE COTIZACIÓN
        // =========================================================

        function sincronizarArchivosCotizacionAdq() {

            if (
                !archivosCotizacionAdq
            ) {
                return;
            }


            const transferencia =
                new DataTransfer();


            archivosCotizacionSeleccionadosAdq
                .forEach(
                    function(
                        archivo
                    ) {

                        transferencia.items.add(
                            archivo
                        );
                    }
                );


            archivosCotizacionAdq.files =
                transferencia.files;
        }

        // =========================================================
        // SINCRONIZAR ARCHIVOS EXISTENTES MARCADOS PARA ELIMINAR
        // =========================================================

        function sincronizarArchivosCotizacionEliminarAdq() {

            if (
                !archivosCotizacionEliminarInputsAdq
            ) {
                return;
            }


            archivosCotizacionEliminarInputsAdq.innerHTML =
                "";


            archivosCotizacionEliminadosAdq
                .forEach(
                    function(
                        archivoId
                    ) {

                        const input =
                            document.createElement(
                                "input"
                            );


                        input.type =
                            "hidden";


                        input.name =
                            "ArchivosCotizacionEliminarIds";


                        input.value =
                            String(
                                archivoId
                            );


                        archivosCotizacionEliminarInputsAdq
                            .appendChild(
                                input
                            );
                    }
                );
        }

        // =========================================================
        // RENDERIZAR ARCHIVOS ADICIONALES DE COTIZACIÓN
        // =========================================================

        function renderizarArchivosCotizacionSeleccionadosAdq() {

            if (
                !listaArchivosCotizacionAdq
            ) {
                return;
            }


            listaArchivosCotizacionAdq.innerHTML =
                "";


            const archivosExistentesTodos =
                cotizacionEditandoActualAdq
                    &&
                    Array.isArray(
                        cotizacionEditandoActualAdq.archivosAdicionales
                    )
                    ? cotizacionEditandoActualAdq.archivosAdicionales
                    : [];


            const archivosExistentes =
                archivosExistentesTodos
                    .filter(
                        function(
                            archivo
                        ) {

                            return !archivosCotizacionEliminadosAdq.has(
                                Number(
                                    archivo.id
                                    ??
                                    0
                                )
                            );
                        }
                    );


            const totalExistentes =
                archivosExistentes.length;


            const totalNuevos =
                archivosCotizacionSeleccionadosAdq.length;


            // =====================================================
            // SIN ARCHIVOS
            // =====================================================

            if (
                totalExistentes === 0
                &&
                totalNuevos === 0
            ) {

                listaArchivosCotizacionAdq.innerHTML = `
            <div class="adq-files-empty">

                <i class="bi bi-paperclip"></i>

                <span>
                    No hay archivos adicionales.
                </span>

            </div>
        `;


                if (
                    contadorArchivosCotizacionAdq
                ) {

                    contadorArchivosCotizacionAdq.textContent =
                        cotizacionEditandoActualAdq
                            ? "Sin archivos adicionales. Este apartado es opcional."
                            : "0 archivos seleccionados.";
                }


                return;
            }


            // =====================================================
            // ARCHIVOS EXISTENTES
            // =====================================================

            if (
                totalExistentes > 0
            ) {

                const tituloExistentes =
                    document.createElement(
                        "div"
                    );


                tituloExistentes.className =
                    "small fw-semibold text-muted mb-2";


                tituloExistentes.innerHTML = `
            <i class="bi bi-folder-check me-1"></i>
            Archivos actuales
        `;


                listaArchivosCotizacionAdq
                    .appendChild(
                        tituloExistentes
                    );


                archivosExistentes.forEach(
                    function(
                        archivo
                    ) {

                        const archivoId =
                            Number(
                                archivo.id
                                ??
                                0
                            );


                        const item =
                            document.createElement(
                                "div"
                            );


                        item.className =
                            "adq-file-item mb-2";


                        item.innerHTML = `
                    <div class="adq-file-item-main">

                        <div class="adq-file-item-icon">
                            <i class="bi bi-file-earmark-check"></i>
                        </div>


                        <div class="adq-file-item-info">

                            <strong title="${escapeAttributeAdq(
                            archivo.nombreOriginal
                            ??
                            "Archivo"
                        )}">

                                ${escapeHtmlAdq(
                            archivo.nombreOriginal
                            ??
                            "Archivo"
                        )}

                            </strong>

                            <span>
                                Archivo existente
                            </span>

                        </div>

                    </div>


                    <div class="d-flex align-items-center gap-2">

                        <a href="${escapeAttributeAdq(
                            archivo.rutaArchivo
                            ??
                            "#"
                        )}"
                           target="_blank"
                           rel="noopener noreferrer"
                           class="btn btn-sm btn-outline-primary"
                           title="Ver archivo">

                            <i class="bi bi-eye"></i>

                        </a>


                        <button type="button"
                                class="btn btn-sm btn-outline-danger btnEliminarArchivoExistenteCotizacionAdq"
                                data-archivo-id="${archivoId}"
                                title="Eliminar archivo">

                            <i class="bi bi-trash"></i>

                        </button>

                    </div>
                `;


                        listaArchivosCotizacionAdq
                            .appendChild(
                                item
                            );
                    }
                );
            }


            // =====================================================
            // ARCHIVOS NUEVOS
            // =====================================================

            if (
                totalNuevos > 0
            ) {

                const tituloNuevos =
                    document.createElement(
                        "div"
                    );


                tituloNuevos.className =
                    totalExistentes > 0
                        ? "small fw-semibold text-muted mt-3 mb-2"
                        : "small fw-semibold text-muted mb-2";


                tituloNuevos.innerHTML = `
            <i class="bi bi-cloud-arrow-up me-1"></i>

            ${cotizacionEditandoActualAdq
                        ? "Nuevos archivos"
                        : "Archivos seleccionados"
                    }
        `;


                listaArchivosCotizacionAdq
                    .appendChild(
                        tituloNuevos
                    );


                archivosCotizacionSeleccionadosAdq.forEach(
                    function(
                        archivo,
                        index
                    ) {

                        const item =
                            document.createElement(
                                "div"
                            );


                        item.className =
                            "adq-file-item mb-2";


                        item.innerHTML = `
                    <div class="adq-file-item-main">

                        <div class="adq-file-item-icon">
                            <i class="bi bi-file-earmark"></i>
                        </div>


                        <div class="adq-file-item-info">

                            <strong title="${escapeAttributeAdq(
                            archivo.name
                        )}">

                                ${escapeHtmlAdq(
                            archivo.name
                        )}

                            </strong>

                            <span>
                                ${formatearTamanoAdq(
                            archivo.size
                        )}
                            </span>

                        </div>

                    </div>


                    <button type="button"
                            class="btn btn-sm btn-outline-danger btnEliminarArchivoCotizacionAdq"
                            data-index="${index}"
                            title="Quitar archivo nuevo">

                        <i class="bi bi-trash"></i>

                    </button>
                `;


                        listaArchivosCotizacionAdq
                            .appendChild(
                                item
                            );
                    }
                );
            }


            // =====================================================
            // CONTADOR
            // =====================================================

            if (
                contadorArchivosCotizacionAdq
            ) {

                if (
                    cotizacionEditandoActualAdq
                ) {

                    contadorArchivosCotizacionAdq.textContent =
                        `${totalExistentes} existentes · ${totalNuevos} nuevos · Opcional al editar.`;
                }
                else {

                    contadorArchivosCotizacionAdq.textContent =
                        totalNuevos === 1
                            ? "1 archivo seleccionado."
                            : `${totalNuevos} archivos seleccionados.`;
                }
            }
        }



        // =========================================================
        // CLAVE ÚNICA DE ARCHIVO
        // =========================================================

        function obtenerClaveArchivoCotizacionAdq(
            archivo
        ) {

            return [
                archivo.name,
                archivo.size,
                archivo.lastModified
            ].join(
                "|"
            );
        }

        // =========================================================
        // AGREGAR ARCHIVOS ADICIONALES
        // =========================================================

        archivosCotizacionAdq
            ?.addEventListener(
                "change",
                function() {

                    const nuevosArchivos =
                        Array.from(
                            archivosCotizacionAdq.files
                            ??
                            []
                        );


                    const clavesExistentes =
                        new Set(
                            archivosCotizacionSeleccionadosAdq
                                .map(
                                    obtenerClaveArchivoCotizacionAdq
                                )
                        );


                    nuevosArchivos.forEach(
                        function(
                            archivo
                        ) {

                            const extension =
                                obtenerExtensionAdq(
                                    archivo.name
                                );


                            if (
                                !extensionesPermitidasAdq.includes(
                                    extension
                                )
                            ) {

                                mostrarAdvertenciaAdq(
                                    "Formato no permitido",
                                    `El archivo ${archivo.name} no tiene un formato permitido.`
                                );

                                return;
                            }


                            if (
                                archivo.size >
                                tamanoMaximoArchivoAdq
                            ) {

                                mostrarAdvertenciaAdq(
                                    "Archivo demasiado grande",
                                    `El archivo ${archivo.name} supera el límite de 15 MB.`
                                );

                                return;
                            }


                            const clave =
                                obtenerClaveArchivoCotizacionAdq(
                                    archivo
                                );


                            if (
                                clavesExistentes.has(
                                    clave
                                )
                            ) {
                                return;
                            }


                            archivosCotizacionSeleccionadosAdq
                                .push(
                                    archivo
                                );


                            clavesExistentes.add(
                                clave
                            );
                        }
                    );


                    sincronizarArchivosCotizacionAdq();

                    renderizarArchivosCotizacionSeleccionadosAdq();
                }
            );

        // =========================================================
        // ELIMINAR ARCHIVO ADICIONAL
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnEliminarArchivoCotizacionAdq"
                    );


                if (!boton) {
                    return;
                }


                const index =
                    Number(
                        boton.dataset.index
                        ??
                        -1
                    );


                if (
                    index <
                    0
                    ||
                    index >=
                    archivosCotizacionSeleccionadosAdq.length
                ) {
                    return;
                }


                archivosCotizacionSeleccionadosAdq.splice(
                    index,
                    1
                );


                sincronizarArchivosCotizacionAdq();

                renderizarArchivosCotizacionSeleccionadosAdq();
            }
        );

        // =========================================================
        // MARCAR ARCHIVO EXISTENTE PARA ELIMINAR
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnEliminarArchivoExistenteCotizacionAdq"
                    );


                if (!boton) {
                    return;
                }


                const archivoId =
                    Number(
                        boton.dataset.archivoId
                        ??
                        0
                    );


                if (
                    archivoId <= 0
                ) {
                    return;
                }


                const confirmado =
                    await confirmarAccionAdq(
                        {
                            titulo:
                                "Eliminar archivo",

                            mensaje:
                                `
                        <p class="mb-0">
                            El archivo dejará de formar parte de esta cotización
                            cuando guardes los cambios.
                        </p>
                        `,

                            textoConfirmar:
                                "Eliminar",

                            textoCancelar:
                                "Cancelar",

                            tipo:
                                "danger",

                            icono:
                                "bi-trash"
                        }
                    );


                if (!confirmado) {
                    return;
                }


                archivosCotizacionEliminadosAdq.add(
                    archivoId
                );


                sincronizarArchivosCotizacionEliminarAdq();


                renderizarArchivosCotizacionSeleccionadosAdq();
            }
        );

            // =========================================================
            // HU8 - PERMISOS ESPECÍFICOS POR SOLICITUD Y COTIZACIÓN
            // =========================================================

            const permisosCotizacionesHu8Adq = new Map();

            function obtenerPermisosCotizacionesHu8Adq(
                solicitudId
            ) {
                return permisosCotizacionesHu8Adq.get(
                    Number(solicitudId)
                ) ?? null;
            }

            function obtenerPermisosCotizacionActualHu8Adq() {

                const solicitudId = Number(
                    solicitudCotizacionActualAdq?.id ?? 0
                );

                return obtenerPermisosCotizacionesHu8Adq(
                    solicitudId
                );
            }

            function puedeAdministrarCotizacionesHu8Adq(
                operacion
            ) {
                const datos =
                    obtenerPermisosCotizacionActualHu8Adq();

                if (!datos) {
                    return false;
                }

                // Conservar interfaz anterior para V0.
                if (datos.versionFlujo === 0) {

                    return tienePermisoAbacAdq(
                        "puedeEditar"
                    );
                }

                if (datos.versionFlujo !== 8) {
                    return false;
                }

                return datos.permisos?.[operacion] === true;
            }

            function puedeModificarCotizacionHu8Adq(
                cotizacionId,
                operacion
            ) {
                const datos =
                    obtenerPermisosCotizacionActualHu8Adq();

                if (!datos) {
                    return false;
                }

                if (datos.versionFlujo === 0) {

                    return tienePermisoAbacAdq(
                        operacion
                    );
                }

                if (datos.versionFlujo !== 8) {
                    return false;
                }

                const permisos =
                    datos.permisosCotizaciones?.[
                    String(cotizacionId)
                    ];

                return permisos?.[operacion] === true;
            }

    // =========================================================
    // HU8 - INICIAR PROCESO DE COTIZACIÓN
    // =========================================================

    btnIniciarCotizacionHu8Adq?.addEventListener(
        "click",
        async function() {

            const solicitudId = Number(
                solicitudCotizacionActualAdq?.id ?? 0
            );

            const permisos =
                obtenerPermisosCotizacionActualHu8Adq();

            if (
                solicitudId <= 0 ||
                permisos?.versionFlujo !== 8 ||
                permisos?.estatusId !== 8 ||
                permisos?.permisos?.puedeIniciarCotizacion !== true
            ) {
                return;
            }

            const token =
                document.querySelector(
                    'input[name="__RequestVerificationToken"]'
                )?.value;

            if (!token) {

                console.error(
                    "No se encontró el token de seguridad."
                );

                return;
            }

            const confirmado =
                window.confirm(
                    "¿Deseas iniciar el proceso utilizando las cotizaciones existentes?"
                );

            if (!confirmado) {
                return;
            }

            btnIniciarCotizacionHu8Adq.disabled =
                true;

            const contenidoOriginal =
                btnIniciarCotizacionHu8Adq.innerHTML;

            btnIniciarCotizacionHu8Adq.innerHTML =
                '<span class="spinner-border spinner-border-sm me-1"></span> Iniciando...';

            let operacionCompletada = false;

            try {

                const datos =
                    new FormData();

                datos.append(
                    "__RequestVerificationToken",
                    token
                );

                datos.append(
                    "solicitudId",
                    String(solicitudId)
                );

                const respuesta =
                    await fetch(
                        "?handler=IniciarCotizacionHu8",
                        {
                            method: "POST",

                            body: datos,

                            headers: {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );

                const resultado =
                    await respuesta.json();

                if (
                    !respuesta.ok ||
                    resultado.success !== true
                ) {

                    throw new Error(
                        resultado.message ??
                        "No fue posible iniciar la cotización."
                    );
                }

                operacionCompletada = true;

                // Invalidar permisos anteriores.

                permisosCotizacionesHu8Adq.delete(
                    solicitudId
                );

                // Recargar la pantalla para sincronizar
                // estado, bandejas y permisos.

                const url =
                    new URL(window.location.href);

                url.searchParams.delete(
                    "handler"
                );

                url.searchParams.delete(
                    "openId"
                );

                url.searchParams.set(
                    "openCotizacionId",
                    String(solicitudId)
                );

                window.location.href =
                    url.toString();

            }
            catch (error) {

                console.error(
                    "HU8 - Error al iniciar cotización:",
                    error
                );

                window.alert(
                    error.message ??
                    "No fue posible iniciar la cotización."
                );

            }
            finally {

                btnIniciarCotizacionHu8Adq.innerHTML =
                    contenidoOriginal;

                if (!operacionCompletada) {

                    btnIniciarCotizacionHu8Adq.disabled =
                        false;
                }
            }
        }
    );

async function obtenerCotizacionesSolicitudAdq(
    solicitudId
) {
            const id =
                Number(solicitudId);

            // Invalidar permisos anteriores antes de consultar.

            permisosCotizacionesHu8Adq.delete(id);

            const response =
                await fetch(
                    `?handler=CotizacionesSolicitud&id=${encodeURIComponent(id)}`,
                    {
                        method: "GET",

                        cache: "no-store",

                        headers:
                        {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        }
                    }
                );

            if (!response.ok) {

                throw new Error(
                    "No fue posible consultar las cotizaciones registradas."
                );
            }

            const resultado =
                await response.json();

            // =====================================================
            // HU8 - REGISTRAR PERMISOS DEVUELTOS POR EL BACKEND
            // =====================================================

            permisosCotizacionesHu8Adq.set(
                id,
                {
                    versionFlujo:
                        Number(
                            resultado.versionFlujo ?? -1
                        ),

                    estatusId:
                        Number(
                            resultado.estatusId ?? 0
                        ),

                    permisos:
                        resultado.permisos ?? {},

                    permisosCotizaciones:
                        resultado.permisosCotizaciones ?? {}
                }
            );

            // Conservar el contrato original de la función.

            return Array.isArray(
                resultado.cotizaciones
            )
                ? resultado.cotizaciones
                : [];
        }

        function obtenerCotizacionSeleccionadaAdq(
            cotizaciones
        ) {

            if (
                !Array.isArray(
                    cotizaciones
                )
            ) {
                return null;
            }


            return cotizaciones.find(
                function(
                    cotizacion
                ) {

                    return (
                        cotizacion.esPrincipal ===
                        true
                        &&
                        cotizacion.finalizada ===
                        true
                    );
                }
            )
                ?? null;
        }

        async function solicitarPresupuestoAdq(
            solicitudId,
            comentario
        ) {

            const formData =
                new FormData();


            const token =
                document.querySelector(
                    'input[name="__RequestVerificationToken"]'
                )
                    ?.value
                ?? "";


            formData.append(
                "__RequestVerificationToken",
                token
            );


            formData.append(
                "solicitudId",
                String(
                    solicitudId
                )
            );


            formData.append(
                "comentario",
                comentario
                ??
                ""
            );


            const response =
                await fetch(
                    "?handler=SolicitarPresupuesto",
                    {
                        method:
                            "POST",

                        headers:
                        {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        },

                        body:
                            formData
                    }
                );


            let resultado = null;


            try {

                resultado =
                    await response.json();

            }
            catch {

                resultado =
                {
                    success:
                        false,

                    message:
                        "El servidor devolvió una respuesta no válida."
                };
            }


            if (
                !response.ok
                ||
                !resultado?.success
            ) {

                throw new Error(
                    resultado?.message
                    ??
                    "No fue posible solicitar la aprobación presupuestal."
                );
            }


            return resultado;
        }

        // =========================================================
        // ABRIR SOLICITUD DE PRESUPUESTO
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnSolicitarPresupuestoAdq"
                    );


                if (!boton) {
                    return;
                }


                const solicitudId =
                    Number(
                        boton.dataset.id
                        ??
                        0
                    );


                if (
                    solicitudId <=
                    0
                ) {
                    return;
                }


                try {

                    boton.disabled =
                        true;


                    const [
                        solicitud,
                        cotizaciones
                    ] =
                        await Promise.all(
                            [
                                obtenerSolicitudAdq(
                                    solicitudId
                                ),

                                obtenerCotizacionesSolicitudAdq(
                                    solicitudId
                                )
                            ]
                        );


                    if (!solicitud) {

                        throw new Error(
                            "No fue posible obtener la solicitud."
                        );
                    }


                    const cotizacionSeleccionada =
                        obtenerCotizacionSeleccionadaAdq(
                            cotizaciones
                        );


                    if (!cotizacionSeleccionada) {

                        throw new Error(
                            "No existe una cotización seleccionada y finalizada."
                        );
                    }


                    solicitudPresupuestoActualAdq =
                    {
                        solicitud:
                            solicitud,

                        cotizacion:
                            cotizacionSeleccionada
                    };


                    if (
                        presupuestoSolicitudIdAdq
                    ) {

                        presupuestoSolicitudIdAdq.value =
                            String(
                                solicitud.id
                            );
                    }


                    if (
                        folioPresupuestoAdq
                    ) {

                        folioPresupuestoAdq.textContent =
                            `${solicitud.folio ?? ""} · ${solicitud.titulo ?? ""}`;
                    }


                    if (
                        proveedorPresupuestoAdq
                    ) {

                        proveedorPresupuestoAdq.textContent =
                            cotizacionSeleccionada.nombreProveedor
                            ??
                            "Proveedor";
                    }


                    if (
                        subtotalPresupuestoAdq
                    ) {

                        subtotalPresupuestoAdq.textContent =
                            formatearMonedaAdq(
                                cotizacionSeleccionada.subtotal
                                ??
                                0
                            );
                    }


                    if (
                        ivaPresupuestoAdq
                    ) {

                        ivaPresupuestoAdq.textContent =
                            formatearMonedaAdq(
                                cotizacionSeleccionada.importeIva
                                ??
                                0
                            );
                    }


                    if (
                        totalPresupuestoAdq
                    ) {

                        totalPresupuestoAdq.textContent =
                            formatearMonedaAdq(
                                cotizacionSeleccionada.total
                                ??
                                0
                            );
                    }


                    if (
                        comentarioPresupuestoAdq
                    ) {

                        comentarioPresupuestoAdq.value =
                            "";
                    }


                    bootstrap.Modal
                        .getOrCreateInstance(
                            modalPresupuestoElementAdq
                        )
                        .show();

                }
                catch (
                error
                ) {

                    console.error(
                        "Error al preparar aprobación presupuestal:",
                        error
                    );


                    mostrarAdvertenciaAdq(
                        "No fue posible continuar",
                        error.message
                        ??
                        "No fue posible preparar la solicitud presupuestal."
                    );
                }
                finally {

                    boton.disabled =
                        false;
                }
            }
        );

        function formatearMonedaAdq(
            valor
        ) {

            return Number(
                valor
                ??
                0
            ).toLocaleString(
                "es-MX",
                {
                    style:
                        "currency",

                    currency:
                        "MXN"
                }
            );
        }

        // =========================================================
        // CONFIRMAR SOLICITUD DE PRESUPUESTO
        // =========================================================

        btnConfirmarPresupuestoAdq
            ?.addEventListener(
                "click",
                async function() {

                    const solicitudId =
                        Number(
                            presupuestoSolicitudIdAdq
                                ?.value
                            ??
                            0
                        );


                    if (
                        solicitudId <=
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud."
                        );

                        return;
                    }


                    const comentario =
                        comentarioPresupuestoAdq
                            ?.value
                            ?.trim()
                        ??
                        "";


                    const confirmado =
                        await confirmarAccionAdq(
                            {
                                titulo:
                                    "Enviar a aprobación presupuestal",

                                mensaje:
                                    `
                <p class="mb-3">
                    Confirma el envío de esta solicitud para autorización presupuestal.
                </p>

                <div class="adq-confirm-data">

                    <div class="adq-confirm-data-item">

                        <span>
                            Monto solicitado
                        </span>

                        <strong class="text-primary fs-4">
                            ${escapeHtmlAdq(
                                        totalPresupuestoAdq
                                            ?.textContent
                                        ??
                                        "$0.00"
                                    )}
                        </strong>

                    </div>

                </div>

                <div class="small text-muted mt-3">
                    La solicitud avanzará a la etapa
                    <strong>Pendiente de presupuesto</strong>.
                </div>
                `,

                                textoConfirmar:
                                    "Enviar a aprobación",

                                textoCancelar:
                                    "Cancelar",

                                tipo:
                                    "primary",

                                icono:
                                    "bi-cash-stack"
                            }
                        );


                    if (!confirmado) {
                        return;
                    }


                    try {

                        btnConfirmarPresupuestoAdq.disabled =
                            true;


                        btnConfirmarPresupuestoAdq.innerHTML =
                            `
                    <span class="spinner-border spinner-border-sm me-1"
                          role="status"
                          aria-hidden="true">
                    </span>
                    Enviando...
                    `;


                        await solicitarPresupuestoAdq(
                            solicitudId,
                            comentario
                        );


                        bootstrap.Modal
                            .getInstance(
                                modalPresupuestoElementAdq
                            )
                            ?.hide();


                        window.location.reload();

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            "Error al solicitar presupuesto:",
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible enviar la solicitud",
                            error.message
                            ??
                            "Ocurrió un error al solicitar la aprobación presupuestal."
                        );
                    }
                    finally {

                        btnConfirmarPresupuestoAdq.disabled =
                            false;


                        btnConfirmarPresupuestoAdq.innerHTML =
                            `
                    <i class="bi bi-send me-1"></i>
                    Enviar a aprobación
                    `;
                    }
                }
            );

        // =========================================================
        // TOKEN ANTIFORGERY - COTIZACIONES
        // =========================================================

        function obtenerTokenAntiforgeryCotizacionAdq() {

            return formCotizacionAdq
                ?.querySelector(
                    'input[name="__RequestVerificationToken"]'
                )
                ?.value
                ??
                "";
        }

        // =========================================================
        // SELECCIONAR COTIZACIÓN
        // =========================================================

        async function seleccionarCotizacionAdq(
            cotizacionId
        ) {

            const token =
                obtenerTokenAntiforgeryCotizacionAdq();


            const datos =
                new FormData();


            datos.append(
                "__RequestVerificationToken",
                token
            );


            datos.append(
                "cotizacionId",
                String(
                    cotizacionId
                )
            );


            const response =
                await fetch(
                    "?handler=SeleccionarCotizacion",
                    {
                        method:
                            "POST",

                        body:
                            datos,

                        headers:
                        {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        }
                    }
                );


            let resultado =
                null;


            try {

                resultado =
                    await response.json();

            }
            catch {

                resultado =
                    null;
            }


            if (
                !response.ok
                ||
                !resultado?.success
            ) {

                throw new Error(
                    resultado?.message
                    ??
                    "No fue posible seleccionar la cotización."
                );
            }


            return resultado;
        }

        // =========================================================
        // FINALIZAR ETAPA DE COTIZACIÓN
        // =========================================================

        async function finalizarCotizacionAdq(
            solicitudId
        ) {

            const token =
                obtenerTokenAntiforgeryCotizacionAdq();


            const datos =
                new FormData();


            datos.append(
                "__RequestVerificationToken",
                token
            );


            datos.append(
                "solicitudId",
                String(
                    solicitudId
                )
            );


            const response =
                await fetch(
                    "?handler=FinalizarCotizacion",
                    {
                        method:
                            "POST",

                        body:
                            datos,

                        headers:
                        {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        }
                    }
                );


            let resultado =
                null;


            try {

                resultado =
                    await response.json();

            }
            catch {

                resultado =
                    null;
            }


            if (
                !response.ok
                ||
                !resultado?.success
            ) {

                throw new Error(
                    resultado?.message
                    ??
                    "No fue posible finalizar la cotización."
                );
            }


            return resultado;
        }

        // =========================================================
        // REABRIR ETAPA DE COTIZACIÓN
        // =========================================================

        async function reabrirCotizacionAdq(
            solicitudId
        ) {

            const token =
                document.querySelector(
                    'input[name="__RequestVerificationToken"]'
                )
                    ?.value
                ??
                "";


            const datos =
                new FormData();


            datos.append(
                "__RequestVerificationToken",
                token
            );


            datos.append(
                "solicitudId",
                String(
                    solicitudId
                )
            );


            const response =
                await fetch(
                    "?handler=ReabrirCotizacion",
                    {
                        method:
                            "POST",

                        body:
                            datos,

                        headers:
                        {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        }
                    }
                );


            let resultado =
                null;


            try {

                resultado =
                    await response.json();

            }
            catch {

                resultado =
                    null;
            }


            if (
                !response.ok
                ||
                !resultado?.success
            ) {

                throw new Error(
                    resultado?.message
                    ??
                    "No fue posible reabrir la cotización."
                );
            }


            return resultado;
        }

        // =========================================================
        // MODIFICAR / REABRIR COTIZACIONES
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnReabrirCotizacionAdq"
                    );


                if (!boton) {
                    return;
                }

                if (
                    !tienePermisoAbacAdq(
                        "puedeEditar"
                    )
                ) {

                    mostrarAdvertenciaAdq(
                        "Acción no permitida",
                        "No cuentas con el permiso de Editar correspondiente."
                    );

                    return;
                }


                const solicitudId =
                    Number(
                        boton.dataset.id
                        ??
                        0
                    );


                const folio =
                    boton.dataset.folio
                    ??
                    "la solicitud";


                if (
                    solicitudId <=
                    0
                ) {
                    return;
                }


                const confirmado =
                    await confirmarAccionAdq(
                        {
                            titulo:
                                "Modificar cotizaciones",

                            mensaje:
                                `
                        <p class="mb-3">
                            Vas a reabrir la etapa de cotización de
                            <strong>${escapeHtmlAdq(
                                    folio
                                )}</strong>.
                        </p>

                        <div class="alert alert-warning mb-0">

                            <div class="d-flex gap-2">

                                <i class="bi bi-exclamation-triangle-fill"></i>

                                <div>
                                    Podrás agregar nuevas propuestas,
                                    modificar la selección actual y
                                    volver a finalizar la etapa antes
                                    de solicitar presupuesto.
                                </div>

                            </div>

                        </div>
                        `,

                            textoConfirmar:
                                "Modificar cotizaciones",

                            textoCancelar:
                                "Cancelar",

                            tipo:
                                "warning",

                            icono:
                                "bi-pencil-square"
                        }
                    );


                if (!confirmado) {
                    return;
                }


                try {

                    boton.disabled =
                        true;


                    boton.innerHTML = `
                <span class="spinner-border spinner-border-sm me-1"></span>
                Abriendo...
            `;


                    await reabrirCotizacionAdq(
                        solicitudId
                    );


                    window.location.reload();

                }
                catch (
                error
                ) {

                    console.error(
                        "Error al reabrir cotización:",
                        error
                    );


                    mostrarAdvertenciaAdq(
                        "No fue posible modificar las cotizaciones",
                        error.message
                        ??
                        "Ocurrió un error."
                    );


                    boton.disabled =
                        false;


                    boton.innerHTML = `
                <i class="bi bi-pencil-square"></i>

                <span>
                    Modificar cotizaciones
                </span>
            `;
                }
            }
        );

        // =========================================================
        // FORMATEAR TAMAÑO DE ARCHIVO
        // =========================================================

        function formatearTamanoArchivoCotizacionAdq(
            bytes
        ) {

            const tamano =
                Number(
                    bytes ??
                    0
                );


            if (
                tamano <=
                0
            ) {

                return "0 KB";
            }


            if (
                tamano <
                1024 * 1024
            ) {

                return `${(
                    tamano /
                    1024
                ).toFixed(
                    1
                )} KB`;
            }


            return `${(
                tamano /
                (
                    1024 *
                    1024
                )
            ).toFixed(
                1
            )} MB`;
        }

        // =========================================================
        // RENDERIZAR ARCHIVOS DE COTIZACIÓN
        // =========================================================

        function renderizarArchivosCotizacionAdq(
            archivos
        ) {

            if (
                !Array.isArray(
                    archivos
                )
                ||
                archivos.length ===
                0
            ) {

                return `
            <span class="adq-quote-no-files">
                Sin archivos
            </span>
        `;
            }


            return archivos
                .map(
                    function(
                        archivo
                    ) {

                        return `
                    <a href="${escapeHtmlAdq(
                            archivo.rutaArchivo
                            ??
                            "#"
                        )}"
                       target="_blank"
                       rel="noopener noreferrer"
                       class="adq-quote-file-link">

                        <i class="bi bi-paperclip"></i>

                        <span>
                            ${escapeHtmlAdq(
                            archivo.nombreOriginal
                            ??
                            "Archivo"
                        )}
                        </span>

                        <small>
                            ${formatearTamanoArchivoCotizacionAdq(
                            archivo.tamanoBytes
                        )}
                        </small>

                    </a>
                `;
                    }
                )
                .join(
                    ""
                );
        }

        // =========================================================
        // MOSTRAR EVIDENCIAS EXISTENTES DURANTE EDICIÓN
        // =========================================================

        function mostrarEvidenciasExistentesEdicionAdq(
            cotizacion
        ) {

            const detalles =
                Array.isArray(
                    cotizacion?.detalles
                )
                    ? [...cotizacion.detalles]
                    : [];


            detalles.sort(
                function(
                    a,
                    b
                ) {

                    return Number(
                        a.orden
                        ??
                        0
                    )
                        -
                        Number(
                            b.orden
                            ??
                            0
                        );
                }
            );


            const filas =
                Array.from(
                    contenedorDetallesCotizacionAdq
                        ?.querySelectorAll(
                            "tr"
                        )
                    ??
                    []
                );


            filas.forEach(
                function(
                    fila,
                    index
                ) {

                    const detalleCotizacion =
                        detalles[
                        index
                        ];


                    if (
                        !detalleCotizacion
                    ) {
                        return;
                    }


                    const inputEvidencia =
                        fila.querySelector(
                            ".cotizacion-evidencia-adq"
                        );


                    if (
                        !inputEvidencia
                    ) {
                        return;
                    }


                    const evidencias =
                        Array.isArray(
                            detalleCotizacion.evidencias
                        )
                            ? detalleCotizacion.evidencias
                            : [];


                    // =====================================================
                    // EVIDENCIA OBLIGATORIA SÓLO SI NO EXISTE UNA ACTUAL
                    // =====================================================

                    inputEvidencia.required =
                        evidencias.length ===
                        0;


                    const contenedorActual =
                        fila.querySelector(
                            ".adq-evidencia-existente-edicion"
                        );


                    contenedorActual
                        ?.remove();


                    const contenedor =
                        document.createElement(
                            "div"
                        );


                    contenedor.className =
                        "adq-evidencia-existente-edicion mt-2";


                    if (
                        evidencias.length ===
                        0
                    ) {

                        contenedor.innerHTML = `
                        <div class="small text-danger">

                            <i class="bi bi-exclamation-circle me-1"></i>

                            No existe evidencia registrada.
                            Debes seleccionar un archivo antes de guardar.

                        </div>
                    `;
                    }
                    else {

                        const archivosHtml =
                            evidencias
                                .map(
                                    function(
                                        archivo
                                    ) {

                                        return `
                                    <a href="${escapeAttributeAdq(
                                            archivo.rutaArchivo
                                            ??
                                            "#"
                                        )}"
                                       target="_blank"
                                       rel="noopener noreferrer"
                                       class="d-flex align-items-center gap-2 text-decoration-none mb-1">

                                        <i class="bi bi-file-earmark-check text-success"></i>

                                        <span class="text-truncate">
                                            ${escapeHtmlAdq(
                                            archivo.nombreOriginal
                                            ??
                                            "Evidencia"
                                        )}
                                        </span>

                                    </a>
                                `;
                                    }
                                )
                                .join(
                                    ""
                                );


                        contenedor.innerHTML = `
                    <div class="small fw-semibold text-success mb-1">

                        <i class="bi bi-check-circle-fill me-1"></i>

                        Evidencia actual

                    </div>

                    ${archivosHtml}

                    <div class="small text-muted mt-1">

                        El archivo de arriba se conservará.
                        Selecciona uno nuevo únicamente si deseas reemplazarlo.

                    </div>
                `;
                    }


                    inputEvidencia
                        .insertAdjacentElement(
                            "afterend",
                            contenedor
                        );


                    const ayuda =
                        inputEvidencia
                            .parentElement
                            ?.querySelector(
                                "small.text-muted"
                            );


                    if (
                        ayuda
                    ) {

                        ayuda.textContent =
                            evidencias.length >
                                0
                                ? "Opcional al editar · La evidencia actual se conservará si no seleccionas otra."
                                : "Obligatorio · Debes cargar evidencia para este producto. Máximo 15 MB.";
                    }
                }
            );
        }

        // =========================================================
        // DETALLE DE UNA COTIZACIÓN
        // =========================================================

        function renderizarDetalleCotizacionRegistradaAdq(
            cotizacion
        ) {

            const detalles =
                Array.isArray(
                    cotizacion.detalles
                )
                    ? cotizacion.detalles
                    : [];


            const productosHtml =
                detalles.length ===
                    0
                    ? `
                <div class="text-muted small">
                    No existen productos registrados.
                </div>
            `
                    : detalles
                        .map(
                            function(
                                detalle
                            ) {

                                return `
                            <div class="adq-quote-detail-product">

                                <div class="adq-quote-detail-product-main">

                                    <strong>
                                        ${escapeHtmlAdq(
                                    detalle.productoServicio
                                    ??
                                    ""
                                )}
                                    </strong>

                                    ${detalle.descripcion
                                        ? `
                                                <small>
                                                    ${escapeHtmlAdq(
                                            detalle.descripcion
                                        )}
                                                </small>
                                            `
                                        : ""
                                    }

                                </div>


                                <div class="adq-quote-detail-data">

                                    <div>
                                        <span>
                                            Cantidad
                                        </span>

                                        <strong>
                                            ${Number(
                                        detalle.cantidad ??
                                        0
                                    )}
                                            ${escapeHtmlAdq(
                                        detalle.unidad ??
                                        ""
                                    )}
                                        </strong>
                                    </div>


                                    <div>
                                        <span>
                                            Precio unitario
                                        </span>

                                        <strong>
                                            ${formatearMonedaCotizacionAdq(
                                        detalle.precioUnitario
                                    )}
                                        </strong>
                                    </div>


                                    <div>
                                        <span>
                                            Importe
                                        </span>

                                        <strong>
                                            ${formatearMonedaCotizacionAdq(
                                        detalle.importe
                                    )}
                                        </strong>
                                    </div>

                                </div>


                                <div class="adq-quote-detail-files">

                                    <span class="adq-quote-detail-label">
                                        Evidencia
                                    </span>

                                    ${renderizarArchivosCotizacionAdq(
                                        detalle.evidencias
                                    )}

                                </div>

                            </div>
                        `;
                            }
                        )
                        .join(
                            ""
                        );


            const archivosAdicionales =
                renderizarArchivosCotizacionAdq(
                    cotizacion.archivosAdicionales
                );


            return `
        <div class="adq-quote-expanded-detail">

            <div class="adq-quote-expanded-section">

                <div class="adq-quote-expanded-title">
                    Productos y servicios
                </div>

                ${productosHtml}

            </div>


            <div class="adq-quote-expanded-section">

                <div class="adq-quote-expanded-title">
                    Archivos adicionales
                </div>

                <div class="adq-quote-additional-files">
                    ${archivosAdicionales}
                </div>

            </div>


            ${cotizacion.observaciones
                    ? `
                        <div class="adq-quote-expanded-section">

                            <div class="adq-quote-expanded-title">
                                Observaciones
                            </div>

                            <div class="adq-quote-observations">
                                ${escapeHtmlAdq(
                        cotizacion.observaciones
                    )}
                            </div>

                        </div>
                    `
                    : ""
                }

        </div>
    `;
        }

        // =========================================================
        // RENDERIZAR COTIZACIONES REGISTRADAS
        // =========================================================

        function renderizarCotizacionesRegistradasAdq(
            cotizaciones
        ) {

                                // =====================================================
                                // HU8 - INICIAR PROCESO DE COTIZACIÓN
                                // =====================================================

                                if (btnIniciarCotizacionHu8Adq) {

                                    const datosHu8 =
                                        obtenerPermisosCotizacionActualHu8Adq();

                                    const puedeIniciar =
                                        datosHu8?.versionFlujo === 8 &&
                                        datosHu8?.estatusId === 8 &&
                                        datosHu8?.permisos?.puedeIniciarCotizacion === true &&
                                        Array.isArray(cotizaciones) &&
                                        cotizaciones.length > 0;

                                    btnIniciarCotizacionHu8Adq.classList.toggle(
                                        "d-none",
                                        !puedeIniciar
                                    );

                                    btnIniciarCotizacionHu8Adq.disabled =
                                        !puedeIniciar;
                                }

            if (
                !seccionCotizacionesRegistradasAdq
                ||
                !listaCotizacionesRegistradasAdq
            ) {
                return;
            }


            // =====================================================
            // GUARDAR COTIZACIONES EN MEMORIA
            // =====================================================

            cotizacionesRegistradasActualesAdq =
                Array.isArray(
                    cotizaciones
                )
                    ? cotizaciones
                    : [];


            listaCotizacionesRegistradasAdq.innerHTML =
                "";


            // =====================================================
            // SIN COTIZACIONES
            // =====================================================

            if (
                !Array.isArray(
                    cotizaciones
                )
                ||
                cotizaciones.length ===
                0
            ) {

                seccionCotizacionesRegistradasAdq
                    .classList
                    .add(
                        "d-none"
                    );


                if (
                    contadorCotizacionesAdq
                ) {

                    contadorCotizacionesAdq.textContent =
                        "0 cotizaciones";
                }


                btnFinalizarCotizacionAdq
                    ?.classList
                    .add(
                        "d-none"
                    );


                accionesSeleccionCotizacionesAdq
                    ?.classList
                    .add(
                        "d-none"
                    );


                accionesSeleccionCotizacionesAdq
                    ?.classList
                    .remove(
                        "d-flex"
                    );


                actualizarAccionesCotizacionesAdq();


                return;
            }


            // =====================================================
            // MOSTRAR SECCIÓN
            // =====================================================

            seccionCotizacionesRegistradasAdq
                .classList
                .remove(
                    "d-none"
                );


            accionesSeleccionCotizacionesAdq
                ?.classList
                .remove(
                    "d-none"
                );


            accionesSeleccionCotizacionesAdq
                ?.classList
                .add(
                    "d-flex"
                );


            if (
                contadorCotizacionesAdq
            ) {

                contadorCotizacionesAdq.textContent =
                    cotizaciones.length ===
                        1
                        ? "1 cotización"
                        : `${cotizaciones.length} cotizaciones`;
            }


            // =====================================================
            // COMPARATIVO ECONÓMICO
            // =====================================================

            const totales =
                cotizaciones.map(
                    function(
                        cotizacion
                    ) {

                        return Number(
                            cotizacion.total
                            ??
                            0
                        );
                    }
                );


            const totalMenor =
                Math.min(
                    ...totales
                );


            const totalMayor =
                Math.max(
                    ...totales
                );


            const todosIguales =
                cotizaciones.length >
                1
                &&
                totalMenor ===
                totalMayor;


            const existeComparativo =
                cotizaciones.length >
                1
                &&
                !todosIguales;


            // =====================================================
            // COTIZACIONES SELECCIONADAS
            // =====================================================

            const cotizacionesSeleccionadas =
                cotizaciones.filter(
                    function(
                        cotizacion
                    ) {

                        return (
                            cotizacion.esPrincipal ===
                            true
                        );
                    }
                );


            const totalSeleccionadas =
                cotizacionesSeleccionadas.length;



                                // =====================================================
                                // HU8 - CONTROL DE FINALIZACIÓN Y SOLICITUD DE PAGO
                                // =====================================================

                                if (
                                    btnFinalizarCotizacionAdq
                                ) {
                                    const puedeFinalizar =
                                        puedeAdministrarCotizacionesHu8Adq(
                                            "puedeFinalizar"
                                        );

                                    btnFinalizarCotizacionAdq
                                        .classList
                                        .toggle(
                                            "d-none",
                                            !puedeFinalizar
                                        );

                                    btnFinalizarCotizacionAdq.disabled =
                                        !puedeFinalizar ||
                                        totalSeleccionadas !== 1;

                                    btnFinalizarCotizacionAdq
                                        .classList
                                        .toggle(
                                            "disabled",
                                            btnFinalizarCotizacionAdq.disabled
                                        );

                                    if (!puedeFinalizar) {

                                        btnFinalizarCotizacionAdq.title =
                                            "Esta acción requiere autorización administrativa de Adquisiciones.";
                                    }
                                    else if (
                                        totalSeleccionadas === 1
                                    ) {
                                        btnFinalizarCotizacionAdq.title =
                                            "Preparar Solicitud de Pago";
                                    }
                                    else {

                                        btnFinalizarCotizacionAdq.title =
                                            totalSeleccionadas === 0
                                                ? "Selecciona una cotización para continuar."
                                                : "Solo puedes seleccionar una cotización.";
                                    }

                                    aplicarBloqueoPermisoAdq(
                                        btnFinalizarCotizacionAdq,
                                        "puedeEditar",
                                        "Opción bloqueada. No cuentas con el permiso de Editar correspondiente."
                                    );

                                    if (!puedeFinalizar) {

                                        btnFinalizarCotizacionAdq.disabled =
                                            true;
                                    }
                                }


            // =====================================================
            // RENDERIZAR COTIZACIONES
            // =====================================================

            cotizaciones.forEach(
                function(
                    cotizacion,
                    index
                ) {

                    const cotizacionId =
                        Number(
                            cotizacion.id
                            ??
                            0
                        );


                    const total =
                        Number(
                            cotizacion.total
                            ??
                            0
                        );


                    const esSeleccionada =
                        cotizacion.esPrincipal ===
                        true;


                    const esMenor =
                        existeComparativo
                        &&
                        total ===
                        totalMenor;


                    const esMayor =
                        existeComparativo
                        &&
                        total ===
                        totalMayor;


                    const esIntermedia =
                        existeComparativo
                        &&
                        !esMenor
                        &&
                        !esMayor;


                    const esUnica =
                        cotizaciones.length ===
                        1;


                    // =================================================
                    // CREAR TARJETA
                    // =================================================

                    const tarjeta =
                        document.createElement(
                            "article"
                        );


                    tarjeta.className =
                        "adq-quote-history-card";


                    tarjeta.dataset.cotizacionId =
                        String(
                            cotizacionId
                        );


                    // =================================================
                    // CLASIFICACIÓN DE PRECIO
                    // =================================================

                    if (
                        esMenor
                    ) {

                        tarjeta.classList.add(
                            "adq-quote-price-low"
                        );
                    }


                    if (
                        esIntermedia
                    ) {

                        tarjeta.classList.add(
                            "adq-quote-price-medium"
                        );
                    }


                    if (
                        esMayor
                    ) {

                        tarjeta.classList.add(
                            "adq-quote-price-high"
                        );
                    }


                    if (
                        todosIguales
                        ||
                        esUnica
                    ) {

                        tarjeta.classList.add(
                            "adq-quote-price-equal"
                        );
                    }


                    if (
                        esSeleccionada
                    ) {

                        tarjeta.classList.add(
                            "adq-quote-history-card-selected"
                        );
                    }


                    // =================================================
                    // INFORMACIÓN DEL PROVEEDOR
                    // =================================================

                    const rfc =
                        cotizacion.rfcProveedor
                        ??
                        "";


                    const contacto =
                        cotizacion.contactoProveedor
                        ??
                        "";


                    const correo =
                        cotizacion.emailProveedor
                        ??
                        "";


                    const telefono =
                        cotizacion.telefonoProveedor
                        ??
                        "";


                    // =================================================
                    // BADGE DE PRECIO
                    // =================================================

                    let badgePrecio =
                        "";


                    if (
                        esMenor
                    ) {

                        badgePrecio = `
                    <span class="adq-quote-price-badge adq-quote-price-badge-low">

                        <i class="bi bi-arrow-down-circle-fill"></i>

                        Menor precio

                    </span>
                `;
                    }
                    else if (
                        esMayor
                    ) {

                        badgePrecio = `
                    <span class="adq-quote-price-badge adq-quote-price-badge-high">

                        <i class="bi bi-arrow-up-circle-fill"></i>

                        Mayor precio

                    </span>
                `;
                    }
                    else if (
                        esIntermedia
                    ) {

                        badgePrecio = `
                    <span class="adq-quote-price-badge adq-quote-price-badge-medium">

                        <i class="bi bi-dash-circle-fill"></i>

                        Precio intermedio

                    </span>
                `;
                    }
                    else if (
                        todosIguales
                    ) {

                        badgePrecio = `
                    <span class="adq-quote-price-badge adq-quote-price-badge-equal">

                        <i class="bi bi-arrows-expand"></i>

                        Precio equivalente

                    </span>
                `;
                    }
                    else if (
                        esUnica
                    ) {

                        badgePrecio = `
                    <span class="adq-quote-price-badge adq-quote-price-badge-equal">

                        <i class="bi bi-receipt"></i>

                        Única cotización

                    </span>
                `;
                    }


                    // =================================================
                    // BADGE DE COTIZACIÓN SELECCIONADA
                    // =================================================

                    const badgeSeleccionada =
                        esSeleccionada
                            ? `
                        <span class="adq-quote-selected-badge">

                            <i class="bi bi-check-circle-fill"></i>

                            Cotización seleccionada

                        </span>
                    `
                            : "";


                    // =================================================
                    // BOTÓN SELECCIONAR
                    // =================================================

                    const botonSeleccion =
                        !puedeAdministrarCotizacionesHu8Adq(
                            "puedeSeleccionar"
                        )
                            ? ""
                            : esSeleccionada
                                ? `
                        <button type="button"
                                class="btn btn-sm btn-success adq-btn-selected"
                                disabled>

                            <i class="bi bi-check2-circle me-1"></i>

                            Seleccionada

                        </button>
                    `
                            : `
                        <button type="button"
                            class="btn btn-sm btn-outline-success btnSeleccionarCotizacionAdq"
                            data-cotizacion-id="${cotizacionId}"
                            data-proveedor="${escapeAttributeAdq(
                                cotizacion.nombreProveedor
                                ??
                                "Proveedor"
                            )}"
                            data-total="${total}"
                            ${!tienePermisoAbacAdq("puedeEditar")
                                ? "disabled"
                                : ""}>

                            <i class="bi bi-check2-circle me-1"></i>

                            Seleccionar

                        </button>
                    `;


                    // =================================================
                    // HTML DE TARJETA
                    // =================================================

                    tarjeta.innerHTML = `
                <div class="adq-quote-provider-header">

                    <div class="adq-quote-card-selector">

                        <input type="checkbox"
                       class="form-check-input checkboxCotizacionAdq"
                       value="${cotizacionId}"
                       data-cotizacion-id="${cotizacionId}"

                       ${
                           !puedeModificarCotizacionHu8Adq(
                               cotizacionId,
                               "puedeEditar"
                           ) &&
                           !puedeModificarCotizacionHu8Adq(
                               cotizacionId,
                               "puedeEliminar"
                           )
                               ? "disabled"
                               : ""
                       }

                       aria-label="Seleccionar cotización de ${escapeAttributeAdq(
                           cotizacion.nombreProveedor
                           ??
                           "Proveedor"
                       )}" />

                    </div>


                    <div class="adq-quote-provider-number">

                        ${index + 1}

                    </div>


                    <div class="adq-quote-provider-content">

                        <div class="adq-quote-provider-top">

                            <div class="adq-quote-provider-identity">

                                <div class="adq-quote-provider-name-row">

                                    <strong class="adq-quote-provider-name">

                                        ${escapeHtmlAdq(
                        cotizacion.nombreProveedor
                        ??
                        "Proveedor"
                    )}

                                    </strong>


                                    ${badgePrecio}


                                    ${badgeSeleccionada}

                                </div>


                                <span class="adq-quote-provider-subtitle">

                                    Información general del proveedor

                                </span>

                            </div>


                            <div class="adq-quote-provider-actions">

                                <div class="adq-quote-history-amount">

                                    <span>
                                        Total
                                    </span>

                                    <strong>

                                        ${formatearMonedaCotizacionAdq(
                        total
                    )}

                                    </strong>

                                </div>


                                <button type="button"
                                        class="btn btn-sm btn-outline-primary btnVerDetalleCotizacionAdq"
                                        data-cotizacion-id="${cotizacionId}">

                                    <i class="bi bi-eye me-1"></i>

                                    Ver detalle

                                </button>


                                ${botonSeleccion}

                            </div>

                        </div>


                        <div class="adq-quote-provider-data-grid">

                            <div class="adq-quote-provider-data-item">

                                <div class="adq-quote-provider-data-icon">

                                    <i class="bi bi-building"></i>

                                </div>


                                <div>

                                    <span>
                                        RFC
                                    </span>

                                    <strong>

                                        ${rfc
                            ? escapeHtmlAdq(
                                rfc
                            )
                            : "No registrado"
                        }

                                    </strong>

                                </div>

                            </div>


                            <div class="adq-quote-provider-data-item">

                                <div class="adq-quote-provider-data-icon">

                                    <i class="bi bi-person"></i>

                                </div>


                                <div>

                                    <span>
                                        Contacto
                                    </span>

                                    <strong>

                                        ${contacto
                            ? escapeHtmlAdq(
                                contacto
                            )
                            : "No registrado"
                        }

                                    </strong>

                                </div>

                            </div>


                            <div class="adq-quote-provider-data-item">

                                <div class="adq-quote-provider-data-icon">

                                    <i class="bi bi-envelope"></i>

                                </div>


                                <div>

                                    <span>
                                        Correo electrónico
                                    </span>

                                    <strong>

                                        ${correo
                            ? escapeHtmlAdq(
                                correo
                            )
                            : "No registrado"
                        }

                                    </strong>

                                </div>

                            </div>


                            <div class="adq-quote-provider-data-item">

                                <div class="adq-quote-provider-data-icon">

                                    <i class="bi bi-telephone"></i>

                                </div>


                                <div>

                                    <span>
                                        Teléfono
                                    </span>

                                    <strong>

                                        ${telefono
                            ? escapeHtmlAdq(
                                telefono
                            )
                            : "No registrado"
                        }

                                    </strong>

                                </div>

                            </div>

                        </div>

                    </div>

                </div>


                <div class="adq-quote-history-detail d-none"
                     data-detalle-cotizacion-id="${cotizacionId}">

                    ${renderizarDetalleCotizacionRegistradaAdq(
                            cotizacion
                        )}

                </div>
            `;


                    listaCotizacionesRegistradasAdq
                        .appendChild(
                            tarjeta
                        );
                }
            );


            // =====================================================
            // REINICIAR ESTADO DE SELECCIÓN
            // =====================================================

            actualizarAccionesCotizacionesAdq();


            listaCotizacionesRegistradasAdq
                ?.querySelectorAll(
                    ".btnSeleccionarCotizacionAdq"
                )
                .forEach(
                    function(
                        boton
                    ) {

                        aplicarBloqueoPermisoAdq(
                            boton,
                            "puedeEditar",
                            "Opción bloqueada. No cuentas con el permiso de Editar correspondiente."
                        );
                    }
                );

        }

        // =========================================================
        // OBTENER COTIZACIONES MARCADAS
        // =========================================================

        function obtenerCotizacionesMarcadasAdq() {

            return Array.from(
                document.querySelectorAll(
                    ".checkboxCotizacionAdq:checked"
                )
            )
                .map(
                    function(
                        checkbox
                    ) {

                        return Number(
                            checkbox.dataset.cotizacionId
                            ??
                            0
                        );
                    }
                )
                .filter(
                    function(
                        id
                    ) {

                        return id >
                            0;
                    }
                );
        }


        // =========================================================
        // ACTUALIZAR ACCIONES DE COTIZACIONES
        // =========================================================

            function actualizarAccionesCotizacionesAdq() {

                const seleccionadas =
                    obtenerCotizacionesMarcadasAdq();

                const total =
                    seleccionadas.length;

                // =====================================================
                // CONTADOR DE COTIZACIONES SELECCIONADAS
                // =====================================================

                if (
                    contadorSeleccionCotizacionesAdq
                ) {
                    contadorSeleccionCotizacionesAdq.textContent =
                        total === 1
                            ? "1 seleccionada"
                            : `${total} seleccionadas`;
                }

                // =====================================================
                // HU8 - PERMISO DE EDICIÓN
                // =====================================================

                if (
                    btnEditarCotizacionSeleccionadaAdq
                ) {
                    const puedeEditar =
                        total === 1 &&
                        puedeModificarCotizacionHu8Adq(
                            seleccionadas[0],
                            "puedeEditar"
                        );

                    btnEditarCotizacionSeleccionadaAdq.disabled =
                        !puedeEditar;

                    aplicarBloqueoPermisoAdq(
                        btnEditarCotizacionSeleccionadaAdq,
                        "puedeEditar",
                        "Opción bloqueada. No cuentas con el permiso de Editar correspondiente."
                    );

                    if (!puedeEditar) {

                        btnEditarCotizacionSeleccionadaAdq.disabled =
                            true;
                    }
                }

                // =====================================================
                // HU8 - PERMISO DE ELIMINACIÓN
                // =====================================================

                if (
                    btnEliminarCotizacionesSeleccionadasAdq
                ) {
                    const puedeEliminar =
                        total > 0 &&
                        seleccionadas.every(
                            function(cotizacionId) {

                                return puedeModificarCotizacionHu8Adq(
                                    cotizacionId,
                                    "puedeEliminar"
                                );
                            }
                        );

                    btnEliminarCotizacionesSeleccionadasAdq.disabled =
                        !puedeEliminar;

                    aplicarBloqueoPermisoAdq(
                        btnEliminarCotizacionesSeleccionadasAdq,
                        "puedeEliminar",
                        "Opción bloqueada. No cuentas con el permiso de Eliminar correspondiente."
                    );

                    if (!puedeEliminar) {

                        btnEliminarCotizacionesSeleccionadasAdq.disabled =
                            true;
                    }
                }
                    }


        // =========================================================
        // CAMBIO DE SELECCIÓN
        // =========================================================

        document.addEventListener(
            "change",
            function(
                event
            ) {

                const checkbox =
                    event.target.closest(
                        ".checkboxCotizacionAdq"
                    );


                if (!checkbox) {
                    return;
                }


                const tarjeta =
                    checkbox.closest(
                        ".adq-quote-history-card"
                    );


                tarjeta
                    ?.classList
                    .toggle(
                        "adq-quote-card-checked",
                        checkbox.checked
                    );


                actualizarAccionesCotizacionesAdq();
            }
        );

        // =========================================================
        // EDITAR COTIZACIÓN SELECCIONADA
        // =========================================================

        btnEditarCotizacionSeleccionadaAdq
            ?.addEventListener(
                "click",
                async function() {

                    if (
                        !tienePermisoAbacAdq(
                            "puedeEditar"
                        )
                    ) {

                        mostrarAdvertenciaAdq(
                            "Acción no permitida",
                            "No cuentas con el permiso de Editar correspondiente."
                        );

                        return;
                    }

                    const seleccionadas =
                        obtenerCotizacionesMarcadasAdq();


                    if (
                        seleccionadas.length ===
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Selecciona una cotización",
                            "Debes seleccionar una cotización para poder editarla."
                        );

                        return;
                    }


                    if (
                        seleccionadas.length >
                        1
                    ) {

                        await confirmarAccionAdq(
                            {
                                titulo:
                                    "Solo una cotización",

                                mensaje:
                                    `
                            <p class="mb-3">
                                Para editar una cotización debes seleccionar solamente un registro.
                            </p>

                            <div class="alert alert-info mb-0">

                                <div class="d-flex gap-2">

                                    <i class="bi bi-info-circle-fill"></i>

                                    <div>
                                        Actualmente tienes seleccionadas
                                        <strong>
                                            ${seleccionadas.length}
                                        </strong>
                                        cotizaciones.
                                    </div>

                                </div>

                            </div>
                            `,

                                textoConfirmar:
                                    "Entendido",

                                textoCancelar:
                                    "Cerrar",

                                tipo:
                                    "primary",

                                icono:
                                    "bi-pencil-square"
                            }
                        );

                        return;
                    }


                    const cotizacionId =
                        Number(
                            seleccionadas[0]
                        );


                    // =====================================================
                    // IDENTIFICAR SOLICITUD
                    // =====================================================

                    const solicitudId =
                        Number(
                            solicitudCotizacionActualAdq
                                ?.id
                            ??
                            cotizacionSolicitudIdAdq
                                ?.value
                            ??
                            0
                        );


                    if (
                        solicitudId <=
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud de la cotización."
                        );

                        return;
                    }


                    // =====================================================
                    // CONSULTAR INFORMACIÓN ACTUALIZADA DESDE BD
                    // =====================================================

                    let cotizacionesActualizadas =
                        [];


                    try {

                        cotizacionesActualizadas =
                            await obtenerCotizacionesSolicitudAdq(
                                solicitudId
                            );

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            "Error al consultar la cotización para edición:",
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible editar",
                            error.message
                            ??
                            "No fue posible consultar la información actualizada de la cotización."
                        );

                        return;
                    }


                    cotizacionesRegistradasActualesAdq =
                        Array.isArray(
                            cotizacionesActualizadas
                        )
                            ? cotizacionesActualizadas
                            : [];


                    const cotizacion =
                        cotizacionesRegistradasActualesAdq
                            .find(
                                function(
                                    item
                                ) {

                                    return Number(
                                        item.id
                                        ??
                                        0
                                    ) ===
                                        cotizacionId;
                                }
                            );


                    if (
                        !cotizacion
                    ) {

                        mostrarAdvertenciaAdq(
                            "No fue posible editar",
                            "No se encontró la información de la cotización seleccionada."
                        );

                        return;
                    }


                    // =====================================================
                    // ACTIVAR MODO EDICIÓN
                    // =====================================================

                    cotizacionEditandoActualAdq =
                        cotizacion;

                    modoCapturaProveedorAdq =
                        false;

                    archivosCotizacionEliminadosAdq =
                        new Set();


                    sincronizarArchivosCotizacionEliminarAdq();


                    if (
                        cotizacionEditarIdAdq
                    ) {

                        cotizacionEditarIdAdq.value =
                            String(
                                cotizacionId
                            );
                    }


                    if (
                        formCotizacionAdq
                    ) {

                        formCotizacionAdq.action =
                            `${window.location.pathname}?handler=EditarCotizacion`;
                    }


                    // =====================================================
                    // DATOS DEL PROVEEDOR
                    // =====================================================

                    const nombreProveedor =
                        document.getElementById(
                            "cotizacionNombreProveedorAdq"
                        );


                    const rfc =
                        document.getElementById(
                            "cotizacionRfcProveedorAdq"
                        );


                    const telefono =
                        document.getElementById(
                            "cotizacionTelefonoProveedorAdq"
                        );


                    const contacto =
                        document.getElementById(
                            "cotizacionContactoProveedorAdq"
                        );


                    const email =
                        document.getElementById(
                            "cotizacionEmailProveedorAdq"
                        );


                    const observaciones =
                        document.getElementById(
                            "cotizacionObservacionesAdq"
                        );


                    if (
                        nombreProveedor
                    ) {

                        nombreProveedor.value =
                            cotizacion.nombreProveedor
                            ??
                            "";
                    }


                    if (
                        rfc
                    ) {

                        rfc.value =
                            cotizacion.rfcProveedor
                            ??
                            "";
                    }


                    if (
                        telefono
                    ) {

                        telefono.value =
                            cotizacion.telefonoProveedor
                            ??
                            "";
                    }


                    if (
                        contacto
                    ) {

                        contacto.value =
                            cotizacion.contactoProveedor
                            ??
                            "";
                    }


                    if (
                        email
                    ) {

                        email.value =
                            cotizacion.emailProveedor
                            ??
                            "";
                    }


                    if (
                        observaciones
                    ) {

                        observaciones.value =
                            cotizacion.observaciones
                            ??
                            "";
                    }


                    // =====================================================
                    // IVA
                    // =====================================================

                    if (
                        cotizacionAplicaIvaAdq
                    ) {

                        cotizacionAplicaIvaAdq.checked =
                            cotizacion.aplicaIva ===
                            true;
                    }


                    if (
                        cotizacionPorcentajeIvaAdq
                    ) {

                        cotizacionPorcentajeIvaAdq.value =
                            String(
                                cotizacion.porcentajeIva
                                ??
                                16
                            );
                    }


                    // =====================================================
                    // VOLVER A CREAR PRODUCTOS
                    // =====================================================

                    renderizarDetallesCotizacionAdq(
                        solicitudCotizacionActualAdq
                            ?.detalles
                        ??
                        []
                    );

                    actualizarModoCapturaCotizacionAdq();


                    // =====================================================
                    // CARGAR PRECIOS Y DESCRIPCIONES
                    // =====================================================

                    const detallesCotizacion =
                        Array.isArray(
                            cotizacion.detalles
                        )
                            ? [...cotizacion.detalles]
                            : [];


                    detallesCotizacion.sort(
                        function(
                            a,
                            b
                        ) {

                            return Number(
                                a.orden
                                ??
                                0
                            )
                                -
                                Number(
                                    b.orden
                                    ??
                                    0
                                );
                        }
                    );


                    const filasDetalles =
                        Array.from(
                            contenedorDetallesCotizacionAdq
                                ?.querySelectorAll(
                                    "tr"
                                )
                            ??
                            []
                        );


                    filasDetalles.forEach(
                        function(
                            fila,
                            index
                        ) {

                            const detalleCotizacion =
                                detallesCotizacion[
                                index
                                ];


                            if (
                                !detalleCotizacion
                            ) {
                                return;
                            }


                            const inputPrecio =
                                fila.querySelector(
                                    ".cotizacion-precio-unitario-adq"
                                );


                            if (
                                inputPrecio
                            ) {

                                inputPrecio.value =
                                    String(
                                        detalleCotizacion.precioUnitario
                                        ??
                                        0
                                    );
                            }


                            const inputDescripcion =
                                fila.querySelector(
                                    'textarea[name$=".DescripcionProveedor"], input[name$=".DescripcionProveedor"]'
                                );


                            if (
                                inputDescripcion
                            ) {

                                inputDescripcion.value =
                                    detalleCotizacion.descripcion
                                    ??
                                    "";
                            }
                        }
                    );


                    // =====================================================
                    // EVIDENCIAS EXISTENTES
                    // =====================================================

                    mostrarEvidenciasExistentesEdicionAdq(
                        cotizacion
                    );


                    // =====================================================
                    // ARCHIVOS ADICIONALES
                    // =====================================================

                    archivosCotizacionSeleccionadosAdq =
                        [];


                    sincronizarArchivosCotizacionAdq();


                    renderizarArchivosCotizacionSeleccionadosAdq();


                    calcularCotizacionAdq();


                    // =====================================================
                    // INTERFAZ DE EDICIÓN
                    // =====================================================

                    seccionCapturaProveedorAdq
                        ?.classList
                        .add(
                            "adq-quote-editing"
                        );


                    badgeEdicionCotizacionAdq
                        ?.classList
                        .remove(
                            "d-none"
                        );


                    btnCancelarEdicionCotizacionAdq
                        ?.classList
                        .remove(
                            "d-none"
                        );


                    if (
                        tituloCapturaCotizacionAdq
                    ) {

                        tituloCapturaCotizacionAdq.textContent =
                            "Editar cotización";
                    }


                    if (
                        subtituloCapturaCotizacionAdq
                    ) {

                        subtituloCapturaCotizacionAdq.textContent =
                            `Modificando la propuesta de ${cotizacion.nombreProveedor ?? "Proveedor"}.`;
                    }


                    if (
                        textoGuardarCotizacionAdq
                    ) {

                        textoGuardarCotizacionAdq.textContent =
                            "Guardar cambios";
                    }


                    // =====================================================
                    // BAJAR AL FORMULARIO
                    // =====================================================

                    setTimeout(
                        function() {

                            seccionCapturaProveedorAdq
                                ?.scrollIntoView(
                                    {
                                        behavior:
                                            "smooth",

                                        block:
                                            "start"
                                    }
                                );

                        },
                        100
                    );
                }
            );

        // =========================================================
        // ELIMINAR COTIZACIONES SELECCIONADAS
        // =========================================================

        btnEliminarCotizacionesSeleccionadasAdq
            ?.addEventListener(
                "click",
                async function() {

                    if (
                        !tienePermisoAbacAdq(
                            "puedeEliminar"
                        )
                    ) {

                        mostrarAdvertenciaAdq(
                            "Acción no permitida",
                            "No cuentas con el permiso de Eliminar correspondiente."
                        );

                        return;
                    }

                    const seleccionadas =
                        obtenerCotizacionesMarcadasAdq();


                    if (
                        seleccionadas.length ===
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Selecciona una cotización",
                            "Debes seleccionar al menos una cotización para eliminar."
                        );

                        return;
                    }


                    // =====================================================
                    // OBTENER NOMBRES DE PROVEEDORES
                    // =====================================================

                    const cotizacionesSeleccionadas =
                        cotizacionesRegistradasActualesAdq
                            .filter(
                                function(
                                    cotizacion
                                ) {

                                    return seleccionadas.includes(
                                        Number(
                                            cotizacion.id
                                            ??
                                            0
                                        )
                                    );
                                }
                            );


                    const proveedoresHtml =
                        cotizacionesSeleccionadas
                            .map(
                                function(
                                    cotizacion
                                ) {

                                    return `
                                <li class="mb-1">
                                    <strong>
                                        ${escapeHtmlAdq(
                                        cotizacion.nombreProveedor
                                        ??
                                        "Proveedor"
                                    )}
                                    </strong>

                                    <span class="text-muted ms-1">
                                        ${formatearMonedaCotizacionAdq(
                                        cotizacion.total
                                        ??
                                        0
                                    )}
                                    </span>
                                </li>
                            `;
                                }
                            )
                            .join(
                                ""
                            );


                    // =====================================================
                    // CONFIRMACIÓN
                    // =====================================================

                    const confirmado =
                        await confirmarAccionAdq(
                            {
                                titulo:
                                    seleccionadas.length ===
                                        1
                                        ? "Eliminar cotización"
                                        : "Eliminar cotizaciones",

                                mensaje:
                                    `
                            <p class="mb-3">

                                ${seleccionadas.length ===
                                        1
                                        ? "¿Deseas eliminar la cotización seleccionada?"
                                        : `¿Deseas eliminar las ${seleccionadas.length} cotizaciones seleccionadas?`
                                    }

                            </p>


                            ${proveedoresHtml
                                        ? `
                                        <div class="border rounded p-3 mb-3 bg-light">

                                            <div class="small fw-semibold text-muted mb-2">
                                                Cotizaciones seleccionadas
                                            </div>

                                            <ul class="mb-0 ps-3">
                                                ${proveedoresHtml}
                                            </ul>

                                        </div>
                                    `
                                        : ""
                                    }


                            <div class="alert alert-danger mb-0">

                                <div class="d-flex gap-2">

                                    <i class="bi bi-exclamation-triangle-fill"></i>

                                    <div>

                                        Las cotizaciones seleccionadas serán
                                        retiradas del comparativo.

                                        <div class="small mt-1">
                                            Esta acción se registrará en el historial.
                                        </div>

                                    </div>

                                </div>

                            </div>
                            `,

                                textoConfirmar:
                                    seleccionadas.length ===
                                        1
                                        ? "Eliminar"
                                        : `Eliminar ${seleccionadas.length}`,

                                textoCancelar:
                                    "Cancelar",

                                tipo:
                                    "danger",

                                icono:
                                    "bi-trash3"
                            }
                        );


                    if (
                        !confirmado
                    ) {
                        return;
                    }


                    // =====================================================
                    // PREPARAR REQUEST
                    // =====================================================

                    const token =
                        formCotizacionAdq
                            ?.querySelector(
                                'input[name="__RequestVerificationToken"]'
                            )
                            ?.value
                        ??
                        "";


                    const datos =
                        new FormData();


                    datos.append(
                        "__RequestVerificationToken",
                        token
                    );


                    seleccionadas.forEach(
                        function(
                            cotizacionId
                        ) {

                            datos.append(
                                "cotizacionIds",
                                String(
                                    cotizacionId
                                )
                            );
                        }
                    );


                    // =====================================================
                    // BLOQUEAR BOTÓN
                    // =====================================================

                    const htmlOriginal =
                        btnEliminarCotizacionesSeleccionadasAdq.innerHTML;


                    try {

                        btnEliminarCotizacionesSeleccionadasAdq.disabled =
                            true;


                        btnEditarCotizacionSeleccionadaAdq.disabled =
                            true;


                        btnEliminarCotizacionesSeleccionadasAdq.innerHTML =
                            `
                        <span class="spinner-border spinner-border-sm me-1"
                              role="status"
                              aria-hidden="true">
                        </span>

                        Eliminando...
                    `;


                        // =================================================
                        // ELIMINAR
                        // =================================================

                        const response =
                            await fetch(
                                "?handler=EliminarCotizaciones",
                                {
                                    method:
                                        "POST",

                                    body:
                                        datos,

                                    headers:
                                    {
                                        "X-Requested-With":
                                            "XMLHttpRequest"
                                    }
                                }
                            );


                        let resultado =
                            null;


                        try {

                            resultado =
                                await response.json();

                        }
                        catch {

                            resultado =
                                null;
                        }


                        if (
                            !response.ok
                            ||
                            !resultado?.success
                        ) {

                            throw new Error(
                                resultado?.message
                                ??
                                "No fue posible eliminar las cotizaciones seleccionadas."
                            );
                        }


                        // =================================================
                        // SI SE ESTABA EDITANDO UNA ELIMINADA,
                        // SALIMOS DEL MODO EDICIÓN
                        // =================================================

                        const cotizacionEditandoId =
                            Number(
                                cotizacionEditarIdAdq
                                    ?.value
                                ??
                                0
                            );


                        if (
                            cotizacionEditandoId >
                            0
                            &&
                            seleccionadas.includes(
                                cotizacionEditandoId
                            )
                        ) {

                            cotizacionEditandoActualAdq =
                                null;


                            archivosCotizacionEliminadosAdq =
                                new Set();


                            sincronizarArchivosCotizacionEliminarAdq();


                            if (
                                cotizacionEditarIdAdq
                            ) {

                                cotizacionEditarIdAdq.value =
                                    "0";
                            }


                            if (
                                formCotizacionAdq
                            ) {

                                formCotizacionAdq.reset();


                                formCotizacionAdq.action =
                                    `${window.location.pathname}?handler=GuardarCotizacion`;
                            }


                            seccionCapturaProveedorAdq
                                ?.classList
                                .remove(
                                    "adq-quote-editing"
                                );


                            badgeEdicionCotizacionAdq
                                ?.classList
                                .add(
                                    "d-none"
                                );


                            btnCancelarEdicionCotizacionAdq
                                ?.classList
                                .add(
                                    "d-none"
                                );


                            if (
                                tituloCapturaCotizacionAdq
                            ) {

                                tituloCapturaCotizacionAdq.textContent =
                                    "Datos del proveedor";
                            }


                            if (
                                subtituloCapturaCotizacionAdq
                            ) {

                                subtituloCapturaCotizacionAdq.textContent =
                                    "Información general del proveedor que emite la cotización.";
                            }


                            if (
                                textoGuardarCotizacionAdq
                            ) {

                                textoGuardarCotizacionAdq.textContent =
                                    "Guardar cotización";
                            }


                            archivosCotizacionSeleccionadosAdq =
                                [];


                            sincronizarArchivosCotizacionAdq();


                            renderizarDetallesCotizacionAdq(
                                solicitudCotizacionActualAdq
                                    ?.detalles
                                ??
                                []
                            );


                            renderizarArchivosCotizacionSeleccionadosAdq();


                            calcularCotizacionAdq();
                        }


                        // =================================================
                        // RECARGAR COMPARATIVO SIN CERRAR MODAL
                        // =================================================

                        const solicitudId =
                            Number(
                                resultado.solicitudId
                                ??
                                solicitudCotizacionActualAdq
                                    ?.id
                                ??
                                0
                            );


                        const cotizacionesActualizadas =
                            await obtenerCotizacionesSolicitudAdq(
                                solicitudId
                            );


                        renderizarCotizacionesRegistradasAdq(
                            cotizacionesActualizadas
                        );


                        // =================================================
                        // MENSAJE
                        // =================================================

                        await confirmarAccionAdq(
                            {
                                titulo:
                                    "Cotizaciones actualizadas",

                                mensaje:
                                    `
                                <p class="mb-0">

                                    ${escapeHtmlAdq(
                                        resultado.message
                                        ??
                                        "La eliminación se realizó correctamente."
                                    )}

                                </p>
                            `,

                                textoConfirmar:
                                    "Entendido",

                                textoCancelar:
                                    "Cerrar",

                                tipo:
                                    "success",

                                icono:
                                    "bi-check-circle-fill"
                            }
                        );

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            "Error al eliminar cotizaciones:",
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible eliminar",
                            error.message
                            ??
                            "Ocurrió un error al eliminar las cotizaciones seleccionadas."
                        );

                    }
                    finally {

                        btnEliminarCotizacionesSeleccionadasAdq.innerHTML =
                            htmlOriginal;


                        actualizarAccionesCotizacionesAdq();
                    }
                }
            );

        // =========================================================
        // CANCELAR EDICIÓN DE COTIZACIÓN
        // =========================================================

        btnCancelarEdicionCotizacionAdq
            ?.addEventListener(
                "click",
                function() {

                    cotizacionEditandoActualAdq =
                        null;

                    modoCapturaProveedorAdq =
                        false;

                    archivosCotizacionEliminadosAdq =
                        new Set();


                    sincronizarArchivosCotizacionEliminarAdq();

                    if (
                        formCotizacionAdq
                    ) {

                        formCotizacionAdq.action =
                            `${window.location.pathname}?handler=GuardarCotizacion`;
                    }


                    if (
                        cotizacionEditarIdAdq
                    ) {

                        cotizacionEditarIdAdq.value =
                            "0";
                    }


                    formCotizacionAdq
                        ?.reset();


                    seccionCapturaProveedorAdq
                        ?.classList
                        .remove(
                            "adq-quote-editing"
                        );


                    badgeEdicionCotizacionAdq
                        ?.classList
                        .add(
                            "d-none"
                        );


                    btnCancelarEdicionCotizacionAdq
                        ?.classList
                        .add(
                            "d-none"
                        );


                    if (
                        tituloCapturaCotizacionAdq
                    ) {

                        tituloCapturaCotizacionAdq.textContent =
                            "Datos del proveedor";
                    }


                    if (
                        subtituloCapturaCotizacionAdq
                    ) {

                        subtituloCapturaCotizacionAdq.textContent =
                            "Información general del proveedor que emite la cotización.";
                    }


                    if (
                        textoGuardarCotizacionAdq
                    ) {

                        textoGuardarCotizacionAdq.textContent =
                            "Guardar cotización";
                    }


                    renderizarDetallesCotizacionAdq(
                        solicitudCotizacionActualAdq
                            ?.detalles
                        ??
                        []
                    );

                    actualizarModoCapturaCotizacionAdq();


                    calcularCotizacionAdq();
                }
            );

        // =========================================================
        // VER / OCULTAR DETALLE DE COTIZACIÓN
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnVerDetalleCotizacionAdq"
                    );


                if (!boton) {
                    return;
                }


                const cotizacionId =
                    Number(
                        boton.dataset.cotizacionId
                        ??
                        0
                    );


                const detalle =
                    document.querySelector(
                        `[data-detalle-cotizacion-id="${cotizacionId}"]`
                    );


                if (!detalle) {
                    return;
                }


                const estaOculto =
                    detalle.classList.contains(
                        "d-none"
                    );


                detalle.classList.toggle(
                    "d-none"
                );


                boton.innerHTML =
                    estaOculto
                        ? `
                    <i class="bi bi-eye-slash me-1"></i>
                    Ocultar
                `
                        : `
                    <i class="bi bi-eye me-1"></i>
                    Ver detalle
                `;
            }
        );

        // =========================================================
        // SELECCIONAR COTIZACIÓN - EVENTO
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnSeleccionarCotizacionAdq"
                    );


                if (!boton) {
                    return;
                }

                                // HU8 - Validar selección administrativa.

                                if (
                                    !puedeAdministrarCotizacionesHu8Adq(
                                        "puedeSeleccionar"
                                    )
                                ) {
                                    mostrarAdvertenciaAdq(
                                        "Acción no permitida",
                                        "No tienes autorización para seleccionar el proveedor de esta solicitud."
                                    );

                                    return;
                                }

                if (
                    !tienePermisoAbacAdq(
                        "puedeEditar"
                    )
                ) {

                    mostrarAdvertenciaAdq(
                        "Acción no permitida",
                        "No cuentas con el permiso de Editar correspondiente."
                    );

                    return;
                }


                const cotizacionId =
                    Number(
                        boton.dataset.cotizacionId
                        ??
                        0
                    );


                const proveedor =
                    boton.dataset.proveedor
                    ??
                    "Proveedor";


                const total =
                    Number(
                        boton.dataset.total
                        ??
                        0
                    );


                if (
                    cotizacionId <=
                    0
                ) {
                    return;
                }

                const confirmado =
                    await confirmarAccionAdq(
                        {
                            titulo:
                                "Seleccionar cotización",

                            mensaje:
                                `
                <p class="mb-3">
                    Confirma que deseas seleccionar esta cotización como la propuesta elegida.
                </p>

                <div class="adq-confirm-data">

                    <div class="adq-confirm-data-item">

                        <span>
                            Proveedor
                        </span>

                        <strong>
                            ${escapeHtmlAdq(
                                    proveedor
                                    ??
                                    "Proveedor"
                                )}
                        </strong>

                    </div>

                    <div class="adq-confirm-data-item">

                        <span>
                            Total
                        </span>

                        <strong class="text-success fs-5">
                            ${formatearMonedaCotizacionAdq(
                                    total
                                )}
                        </strong>

                    </div>

                </div>

                <div class="small text-muted mt-3">
                    Puedes cambiar la selección mientras la etapa de cotización no haya sido finalizada.
                </div>
                `,

                            textoConfirmar:
                                "Seleccionar",

                            textoCancelar:
                                "Cancelar",

                            tipo:
                                "success",

                            icono:
                                "bi-file-earmark-check"
                        }
                    );


                if (!confirmado) {
                    return;
                }

                try {

                    boton.disabled =
                        true;




                    boton.innerHTML = `
                <span class="spinner-border spinner-border-sm me-1"></span>
                Seleccionando...
            `;


                    await seleccionarCotizacionAdq(
                        cotizacionId
                    );


                    const solicitudId =
                        Number(
                            solicitudCotizacionActualAdq?.id
                            ??
                            0
                        );


                    const cotizaciones =
                        await obtenerCotizacionesSolicitudAdq(
                            solicitudId
                        );


                    renderizarCotizacionesRegistradasAdq(
                        cotizaciones
                    );


                }
                catch (
                error
                ) {

                    console.error(
                        "Error al seleccionar cotización:",
                        error
                    );


                    mostrarAdvertenciaAdq(
                        "No fue posible seleccionar",
                        error.message
                        ??
                        "Ocurrió un error."
                    );
                }
            }
        );

        // =========================================================
        // ABRIR SOLICITUD DE PAGO DESDE COTIZACIÓN
        // =========================================================

        btnFinalizarCotizacionAdq
            ?.addEventListener(
                "click",
                async function() {

                    // HU8 - Validar finalización administrativa.

                    if (
                        !puedeAdministrarCotizacionesHu8Adq(
                            "puedeFinalizar"
                        )
                    ) {
                        mostrarAdvertenciaAdq(
                            "Acción no permitida",
                            "Esta solicitud no permite generar una solicitud de pago con tus permisos actuales."
                        );

                        return;
                    }

                    if (
                        !tienePermisoAbacAdq(
                            "puedeEditar"
                        )
                    ) {

                        mostrarAdvertenciaAdq(
                            "Acción no permitida",
                            "No cuentas con el permiso de Editar correspondiente."
                        );

                        return;
                    }

                    const solicitudId =
                        Number(
                            solicitudCotizacionActualAdq?.id
                            ??
                            0
                        );


                    if (
                        solicitudId <=
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud."
                        );

                        return;
                    }


                    try {

                        btnFinalizarCotizacionAdq.disabled =
                            true;


                        btnFinalizarCotizacionAdq.innerHTML = `
                    <span class="spinner-border spinner-border-sm me-1"></span>
                    Preparando...
                `;


                        await abrirSolicitudPagoAdq(
                            solicitudId
                        );

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            "Error al abrir Solicitud de Pago:",
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible abrir",
                            error?.message
                            ??
                            "No fue posible preparar la Solicitud de Pago."
                        );

                    }
                    finally {

                        btnFinalizarCotizacionAdq.innerHTML = `
                            <i class="bi bi-receipt me-1"></i>
                            Solicitud de Pago
                        `;


                        actualizarAccionesCotizacionesAdq();


                        aplicarBloqueoPermisoAdq(
                            btnFinalizarCotizacionAdq,
                            "puedeEditar",
                            "Opción bloqueada. No cuentas con el permiso de Editar correspondiente."
                        );
                    }
                }
            );

        // =========================================================
        // PREPARAR NUEVA COTIZACIÓN / PROVEEDOR ALTERNATIVO
        // =========================================================

        function prepararProveedorAlternativoAdq() {

            if (
                !solicitudCotizacionActualAdq
            ) {
                return;
            }

            modoCapturaProveedorAdq =
                true;

            // =====================================================
            // SALIR COMPLETAMENTE DEL MODO EDICIÓN
            // =====================================================

            cotizacionEditandoActualAdq =
                null;


            archivosCotizacionEliminadosAdq =
                new Set();


            sincronizarArchivosCotizacionEliminarAdq();


            if (
                cotizacionEditarIdAdq
            ) {

                cotizacionEditarIdAdq.value =
                    "0";
            }


            if (
                formCotizacionAdq
            ) {

                formCotizacionAdq.action =
                    `${window.location.pathname}?handler=GuardarCotizacion`;
            }


            seccionCapturaProveedorAdq
                ?.classList
                .remove(
                    "adq-quote-editing"
                );


            badgeEdicionCotizacionAdq
                ?.classList
                .add(
                    "d-none"
                );


            btnCancelarEdicionCotizacionAdq
                ?.classList
                .add(
                    "d-none"
                );


            if (
                tituloCapturaCotizacionAdq
            ) {

                tituloCapturaCotizacionAdq.textContent =
                    "Datos del proveedor";
            }


            if (
                subtituloCapturaCotizacionAdq
            ) {

                subtituloCapturaCotizacionAdq.textContent =
                    "Información general del proveedor que emite la cotización.";
            }


            if (
                textoGuardarCotizacionAdq
            ) {

                textoGuardarCotizacionAdq.textContent =
                    "Guardar cotización";
            }


            const solicitudId =
                Number(
                    solicitudCotizacionActualAdq.id
                    ??
                    0
                );


            /*
             * Limpiar solamente datos de captura.
             */
            const camposLimpiar =
                [
                    "cotizacionNombreProveedorAdq",
                    "cotizacionRfcProveedorAdq",
                    "cotizacionTelefonoProveedorAdq",
                    "cotizacionContactoProveedorAdq",
                    "cotizacionEmailProveedorAdq",
                    "cotizacionObservacionesAdq"
                ];


            camposLimpiar.forEach(
                function(
                    id
                ) {

                    const elemento =
                        document.getElementById(
                            id
                        );


                    if (
                        elemento
                    ) {

                        elemento.value =
                            "";
                    }
                }
            );


            if (
                cotizacionSolicitudIdAdq
            ) {

                cotizacionSolicitudIdAdq.value =
                    String(
                        solicitudId
                    );
            }


            if (
                cotizacionAplicaIvaAdq
            ) {

                cotizacionAplicaIvaAdq.checked =
                    true;
            }


            if (
                cotizacionPorcentajeIvaAdq
            ) {

                cotizacionPorcentajeIvaAdq.value =
                    "16";
            }


            /*
             * Volvemos a generar los productos
             * para limpiar precios y archivos.
             */
            renderizarDetallesCotizacionAdq(
                solicitudCotizacionActualAdq.detalles
            );

            actualizarModoCapturaCotizacionAdq();

            archivosCotizacionSeleccionadosAdq =
                [];


            sincronizarArchivosCotizacionAdq();

            renderizarArchivosCotizacionSeleccionadosAdq();


            calcularCotizacionAdq();


            /*
             * Llevar al usuario directamente
             * a los datos del nuevo proveedor.
             */
            setTimeout(
                function() {

                    seccionCapturaProveedorAdq
                        ?.scrollIntoView(
                            {
                                behavior:
                                    "smooth",

                                block:
                                    "start"
                            }
                        );

                },
                100
            );


            document
                .getElementById(
                    "cotizacionNombreProveedorAdq"
                )
                ?.focus();
        }

        btnAgregarProveedorAlternativoAdq
            ?.addEventListener(
                "click",
                prepararProveedorAlternativoAdq
            );

        // =========================================================
        // FORMATEAR MONEDA
        // =========================================================

        function formatearMonedaCotizacionAdq(
            valor
        ) {

            const numero =
                Number(
                    valor ?? 0
                );


            return numero.toLocaleString(
                "es-MX",
                {
                    style:
                        "currency",

                    currency:
                        "MXN"
                }
            );
        }


        // =========================================================
        // CALCULAR COTIZACIÓN
        // =========================================================

        function calcularCotizacionAdq() {

            let subtotal =
                0;


            document
                .querySelectorAll(
                    ".cotizacion-precio-unitario-adq"
                )
                .forEach(
                    function(input) {

                        const cantidad =
                            Number(
                                input.dataset.cantidad
                                ??
                                0
                            );


                        const precio =
                            Number(
                                input.value
                                ??
                                0
                            );


                        const importe =
                            cantidad *
                            precio;


                        subtotal +=
                            importe;


                        const fila =
                            input.closest(
                                "tr"
                            );


                        const importeElement =
                            fila?.querySelector(
                                ".cotizacion-importe-adq"
                            );


                        if (
                            importeElement
                        ) {

                            importeElement.textContent =
                                formatearMonedaCotizacionAdq(
                                    importe
                                );
                        }
                    }
                );


            const aplicaIva =
                cotizacionAplicaIvaAdq?.checked
                ??
                false;


            const porcentajeIva =
                aplicaIva
                    ? Number(
                        cotizacionPorcentajeIvaAdq?.value
                        ??
                        0
                    )
                    : 0;


            const importeIva =
                subtotal *
                (
                    porcentajeIva /
                    100
                );


            const total =
                subtotal +
                importeIva;


            if (
                cotizacionSubtotalAdq
            ) {

                cotizacionSubtotalAdq.textContent =
                    formatearMonedaCotizacionAdq(
                        subtotal
                    );
            }


            if (
                cotizacionIvaAdq
            ) {

                cotizacionIvaAdq.textContent =
                    formatearMonedaCotizacionAdq(
                        importeIva
                    );
            }


            if (
                cotizacionTotalAdq
            ) {

                cotizacionTotalAdq.textContent =
                    formatearMonedaCotizacionAdq(
                        total
                    );
            }


            if (
                cotizacionIvaLabelAdq
            ) {

                cotizacionIvaLabelAdq.textContent =
                    aplicaIva
                        ? `IVA ${porcentajeIva}%`
                        : "IVA";
            }


            if (
                cotizacionPorcentajeIvaAdq
            ) {

                cotizacionPorcentajeIvaAdq.disabled =
                    !aplicaIva;
            }
        }

        // =========================================================
        // RENDERIZAR PRODUCTOS DE COTIZACIÓN
        // =========================================================

        function renderizarDetallesCotizacionAdq(
            detalles
        ) {

            if (
                !contenedorDetallesCotizacionAdq
            ) {
                return;
            }


            contenedorDetallesCotizacionAdq.innerHTML =
                "";


            if (
                !Array.isArray(
                    detalles
                )
                ||
                detalles.length ===
                0
            ) {

                contenedorDetallesCotizacionAdq.innerHTML = `
            <tr>

                <td colspan="6"
                    class="text-center text-muted py-4">

                    La solicitud no contiene productos.

                </td>

            </tr>
        `;

                return;
            }


            detalles.forEach(
                function(
                    detalle,
                    index
                ) {

                    const fila =
                        document.createElement(
                            "tr"
                        );


                    const cantidad =
                        Number(
                            detalle.cantidad
                            ??
                            0
                        );


                    fila.innerHTML = `
                        <td>

                            <strong>
                                ${escapeHtmlAdq(
                        detalle.productoServicio
                        ??
                        ""
                    )}
                            </strong>

                            ${detalle.descripcion
                            ? `
                                        <small class="d-block text-muted mt-1">
                                            ${escapeHtmlAdq(
                                detalle.descripcion
                            )}
                                        </small>
                                    `
                            : ""
                        }

                            <input type="hidden"
                                   name="InputCotizacion.Detalles[${index}].SolicitudDetalleId"
                                   value="${Number(
                            detalle.id
                            ??
                            0
                        )}" />

                        </td>


                        <td>
                            ${cantidad}
                        </td>


                        <td>
                            ${escapeHtmlAdq(
                            detalle.unidad
                            ??
                            ""
                        )}
                        </td>


                        <td>

                            <div class="input-group input-group-sm">

                                <span class="input-group-text">
                                    $
                                </span>

                                <input type="number"
                                       class="form-control cotizacion-precio-unitario-adq"
                                       name="InputCotizacion.Detalles[${index}].PrecioUnitario"
                                       min="0.01"
                                       step="0.01"
                                       data-cantidad="${cantidad}"
                                       required />

                            </div>

                        </td>


                        <td class="text-end">

                            <strong class="cotizacion-importe-adq">
                                $0.00
                            </strong>

                        </td>


                        <td>

                            <input type="file"
                                   class="form-control form-control-sm cotizacion-evidencia-adq"
                                   name="InputCotizacion.Detalles[${index}].ArchivoEvidencia"
                                   accept=".pdf,.doc,.docx,.xls,.xlsx,.png,.jpg,.jpeg"
                                   required />

                            <small class="text-muted d-block mt-1">
                                Máximo 15 MB
                            </small>

                        </td>
                    `;


                    contenedorDetallesCotizacionAdq
                        .appendChild(
                            fila
                        );
                }
            );


            calcularCotizacionAdq();
        }

        // =========================================================
        // ABRIR COTIZACIÓN
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnGenerarCotizacionAdq"
                    );


                if (!boton) {
                    return;
                }

                if (
                    !tienePermisoAbacAdq(
                        "puedeCrear"
                    )
                ) {

                    mostrarAdvertenciaAdq(
                        "Acción no permitida",
                        "No cuentas con el permiso de Crear correspondiente."
                    );

                    return;
                }


                const solicitudId =
                    Number(
                        boton.dataset.id
                        ??
                        0
                    );


                if (
                    solicitudId <=
                    0
                ) {
                    return;
                }


                try {

                    boton.disabled =
                        true;


                    const [
                        solicitud,
                        cotizaciones
                    ] =
                        await Promise.all(
                            [
                                obtenerSolicitudAdq(
                                    solicitudId
                                ),

                                obtenerCotizacionesSolicitudAdq(
                                    solicitudId
                                )
                            ]
                        );


                    if (!solicitud) {

                        throw new Error(
                            "No fue posible obtener la solicitud."
                        );
                    }


                    solicitudCotizacionActualAdq =
                        solicitud;

                                // =====================================================
                                // HU8 - VALIDAR ACCESO AL MODAL DE COTIZACIONES
                                // =====================================================

                                const datosPermisosHu8 =
                                    obtenerPermisosCotizacionesHu8Adq(
                                        solicitudId
                                    );

                                if (!datosPermisosHu8) {

                                    throw new Error(
                                        "No fue posible validar los permisos de cotización."
                                    );
                                }

                                if (
                                    datosPermisosHu8.versionFlujo !== 0 &&
                                    (
                                        datosPermisosHu8.versionFlujo !== 8 ||
                                        datosPermisosHu8.permisos?.puedeCrear !== true
                                    )
                                ) {
                                    throw new Error(
                                        "No tienes autorización para registrar cotizaciones en la etapa actual de esta solicitud."
                                    );
                                }


                    if (
                        formCotizacionAdq
                    ) {

                        formCotizacionAdq.reset();
                    }

                    archivosCotizacionSeleccionadosAdq =
                        [];

                    cotizacionEditandoActualAdq =
                        null;

                    modoCapturaProveedorAdq =
                        false;


                    archivosCotizacionEliminadosAdq =
                        new Set();


                    sincronizarArchivosCotizacionEliminarAdq();


                    if (
                        cotizacionEditarIdAdq
                    ) {

                        cotizacionEditarIdAdq.value =
                            "0";
                    }


                    sincronizarArchivosCotizacionAdq();

                    renderizarArchivosCotizacionSeleccionadosAdq();


                    if (
                        cotizacionSolicitudIdAdq
                    ) {

                        cotizacionSolicitudIdAdq.value =
                            String(
                                solicitud.id
                            );
                    }


                    if (
                        folioCotizacionAdq
                    ) {

                        folioCotizacionAdq.textContent =
                            `${solicitud.folio ?? ""} · ${solicitud.titulo ?? ""}`;
                    }


                    if (
                        cotizacionAplicaIvaAdq
                    ) {

                        cotizacionAplicaIvaAdq.checked =
                            true;
                    }


                    if (
                        cotizacionPorcentajeIvaAdq
                    ) {

                        cotizacionPorcentajeIvaAdq.value =
                            "16";
                    }


                    renderizarDetallesCotizacionAdq(
                        solicitud.detalles
                    );


                    renderizarCotizacionesRegistradasAdq(
                        cotizaciones
                    );


                    actualizarModoCapturaCotizacionAdq();


                    calcularCotizacionAdq();


                    bootstrap.Modal
                        .getOrCreateInstance(
                            modalCotizacionElement
                        )
                        .show();

                }
                catch (
                error
                ) {

                    console.error(
                        "Error al preparar cotización:",
                        error
                    );

                    mostrarAdvertenciaAdq(
                        "No fue posible preparar la cotización.",
                        error.message
                        ??
                        "Ocurrió un error."
                    );

                }
                finally {

                    boton.disabled =
                        false;
                }
            }
        );

        // =========================================================
        // EVENTOS DE CÁLCULO
        // =========================================================

        document.addEventListener(
            "input",
            function(
                event
            ) {

                if (
                    event.target.matches(
                        ".cotizacion-precio-unitario-adq"
                    )
                ) {

                    calcularCotizacionAdq();
                }
            }
        );


        cotizacionPorcentajeIvaAdq
            ?.addEventListener(
                "input",
                calcularCotizacionAdq
            );


        cotizacionAplicaIvaAdq
            ?.addEventListener(
                "change",
                calcularCotizacionAdq
            );

        // =========================================================
        // MIS ÓRDENES ASIGNADAS - ABRIR CHAT
        // =========================================================

        document.addEventListener(
            "click",
            function(event) {

                const botonChat =
                    event.target.closest(
                        ".btnChatOrdenAdq"
                    );

                if (!botonChat) {
                    return;
                }

                const solicitudId =
                    Number(
                        botonChat.dataset.id
                        ??
                        0
                    );

                if (solicitudId <= 0) {
                    return;
                }

                const botonVer =
                    document.querySelector(
                        `.btnVerSolicitudAdq[data-id="${solicitudId}"]`
                    );

                if (!botonVer) {
                    return;
                }

                botonVer.click();


                setTimeout(
                    function() {

                        const tabChat =
                            document.querySelector(
                                "#tabSeguimientoAdq"
                            );

                        if (tabChat) {
                            tabChat.click();
                        }

                    },
                    350
                );
            }
        );

        // =========================================================
        // OBTENER CHAT / HISTORIAL
        // =========================================================

        async function obtenerSeguimientoAdq(
            solicitudId
        ) {

            const response =
                await fetch(
                    `?handler=SeguimientoSolicitud&id=${encodeURIComponent(
                        solicitudId
                    )}`,
                    {
                        method:
                            "GET",

                        headers: {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        }
                    }
                );


            const resultado =
                await response.json();


            if (
                !response.ok
                ||
                !resultado.success
            ) {

                throw new Error(
                    resultado.message
                    ??
                    "No fue posible consultar el seguimiento."
                );
            }


            return resultado.seguimiento;
        }

        // =========================================================
        // RENDERIZAR CHAT
        // =========================================================

        function renderizarComentariosAdq(
            comentarios
        ) {

            if (
                !listaComentariosAdq
            ) {
                return;
            }


            listaComentariosAdq.innerHTML =
                "";


            if (
                !Array.isArray(
                    comentarios
                )
                ||
                comentarios.length ===
                0
            ) {

                listaComentariosAdq.innerHTML = `
            <div class="adq-chat-empty">

                <i class="bi bi-chat-square-dots"></i>

                <strong>
                    Aún no hay mensajes
                </strong>

                <span>
                    Inicia la conversación relacionada
                    con esta solicitud.
                </span>

            </div>
        `;

                return;
            }


            comentarios.forEach(
                function(
                    comentario
                ) {

                    const elemento =
                        document.createElement(
                            "div"
                        );


                    elemento.className =
                        comentario.esUsuarioActual
                            ? "adq-chat-message adq-chat-message-own"
                            : "adq-chat-message";


                    const fecha =
                        new Date(
                            comentario.fechaCreacion
                        );


                    const adjuntos =
                        Array.isArray(
                            comentario.adjuntos
                        )
                            ? comentario.adjuntos
                            : [];


                    let htmlComentario =
                        "";


                    /*
                     * Un mensaje puede contener solamente
                     * archivos, por eso el texto es opcional.
                     */
                    if (
                        comentario.comentario
                        &&
                        comentario.comentario.trim()
                    ) {
                        htmlComentario = `
                    <div class="adq-chat-bubble">
                        ${escapeHtmlAdq(
                            comentario.comentario
                        )}
                    </div>
                `;
                    }


                    let htmlAdjuntos =
                        "";


                    if (
                        adjuntos.length >
                        0
                    ) {

                        htmlAdjuntos = `
                    <div class="adq-chat-attachments">

                        ${adjuntos
                                .map(
                                    function(
                                        archivo
                                    ) {

                                        return `
                                            <a href="${escapeAttributeAdq(
                                            archivo.rutaArchivo
                                        )}"
                                               target="_blank"
                                               rel="noopener noreferrer"
                                               class="adq-chat-attachment"
                                               title="Abrir ${escapeAttributeAdq(
                                            archivo.nombreOriginal
                                        )}">

                                                <div class="adq-chat-file-icon">

                                                    <i class="bi bi-file-earmark"></i>

                                                </div>


                                                <div class="adq-chat-file-name">

                                                    ${escapeHtmlAdq(
                                            archivo.nombreOriginal
                                        )}

                                                </div>


                                                <div class="adq-chat-file-size">

                                                    ${formatearTamanoAdq(
                                            Number(
                                                archivo.tamanoBytes
                                                ??
                                                0
                                            )
                                        )}

                                                </div>


                                                <div class="adq-chat-file-action">

                                                    <i class="bi bi-box-arrow-up-right"></i>

                                                </div>

                                            </a>
                                        `;
                                    }
                                )
                                .join(
                                    ""
                                )
                            }

                    </div>
                `;
                    }


                    elemento.innerHTML = `
                <div class="adq-chat-message-header">

                    <strong>

                        ${comentario.esUsuarioActual
                            ? "Tú"
                            : escapeHtmlAdq(
                                comentario.usuario
                            )
                        }

                    </strong>

                    <span>

                        ${fecha.toLocaleString(
                            "es-MX"
                        )}

                    </span>

                </div>


                ${htmlComentario}

                ${htmlAdjuntos}
            `;


                    listaComentariosAdq
                        .appendChild(
                            elemento
                        );
                }
            );


            listaComentariosAdq.scrollTop =
                listaComentariosAdq.scrollHeight;
        }

        // =========================================================
        // RENDERIZAR HISTORIAL
        // =========================================================

        function renderizarHistorialAdq(
            historial
        ) {

            if (
                !listaHistorialAdq
            ) {
                return;
            }


            listaHistorialAdq.innerHTML =
                "";


            if (
                !Array.isArray(
                    historial
                )
                ||
                historial.length ===
                0
            ) {

                listaHistorialAdq.innerHTML = `
                    <div class="text-muted small">
                        No existen movimientos registrados.
                    </div>
                `;

                return;
            }


            historial.forEach(
                function(
                    evento
                ) {

                    const fecha =
                        new Date(
                            evento.fechaEvento
                        );


                    const item =
                        document.createElement(
                            "div"
                        );


                    item.className =
                        "adq-history-item";


                    item.innerHTML = `
                        <div class="adq-history-marker">

                            <i class="bi bi-circle-fill"></i>

                        </div>


                        <div class="adq-history-content">

                            <strong>
                                ${escapeHtmlAdq(
                        evento.descripcion
                    )}
                            </strong>

                            <span>
                                ${escapeHtmlAdq(
                        evento.usuario
                        ||
                        "Sistema"
                    )
                        }
                                ·
                                ${fecha.toLocaleString(
                            "es-MX"
                        )}
                            </span>

                        </div>
                    `;


                    listaHistorialAdq
                        .appendChild(
                            item
                        );
                }
            );
        }

        // =========================================================
        // CARGAR SEGUIMIENTO
        // =========================================================

        async function cargarSeguimientoAdq(
            solicitudId
        ) {

            const seguimiento =
                await obtenerSeguimientoAdq(
                    solicitudId
                );

            if (
                badgeMensajesPendientesAdq
            ) {

                const pendientes =
                    Number(
                        seguimiento.mensajesPendientes ??
                        0
                    );


                if (
                    pendientes > 0
                ) {

                    badgeMensajesPendientesAdq
                        .classList
                        .remove(
                            "d-none"
                        );


                    badgeMensajesPendientesAdq.textContent =
                        String(
                            pendientes
                        );

                }
                else {

                    badgeMensajesPendientesAdq
                        .classList
                        .add(
                            "d-none"
                        );


                    badgeMensajesPendientesAdq.textContent =
                        "";
                }
            }


            if (
                inputSolicitudComentarioAdq
            ) {

                inputSolicitudComentarioAdq.value =
                    String(
                        solicitudId
                    );
            }


            if (
                seguimientoEstatusAdq
            ) {

                seguimientoEstatusAdq.textContent =
                    seguimiento.estatus
                    ??
                    "";
            }


            /*
             * La escritura del chat la determina el backend.
             * Puede incluir solicitante, gerente/aprobador,
             * Adquisiciones y agente asignado.
             */
            if (
                formComentarioAdq
            ) {

                formComentarioAdq.classList.toggle(
                    "d-none",
                    seguimiento.puedeEscribir !==
                    true
                );
            }


            renderizarComentariosAdq(
                seguimiento.comentarios
            );


            renderizarHistorialAdq(
                seguimiento.historial
            );
        }


        document.addEventListener(
            "click",
            function(event) {

                const boton =
                    event.target.closest(
                        ".btnDecisionAprobacionAdq"
                    );


                if (!boton) {
                    return;
                }


                const id =
                    boton.dataset.id;

                const folio =
                    boton.dataset.folio ??
                    "";

                const accion =
                    boton.dataset.accion;


                inputSolicitudDecision.value =
                    id;

                inputComentarioDecision.value =
                    "";


                folioDecisionGerente.textContent =
                    folio;


                if (
                    accion ===
                    "aprobar"
                ) {
                    tituloDecisionGerente.textContent =
                        "Aprobar solicitud";


                    mensajeDecisionGerente.className =
                        "alert alert-success mb-3";


                    mensajeDecisionGerente.innerHTML = `
                        <i class="bi bi-check-circle me-1"></i>

                        La solicitud será aprobada y enviada
                        al área de Adquisiciones.
                    `;


                    labelComentarioDecision.textContent =
                        "Comentario (opcional)";


                    ayudaComentarioDecision.textContent =
                        "Puedes agregar una observación para el solicitante.";


                    inputComentarioDecision.required =
                        false;


                    btnConfirmarAprobacion
                        .classList.remove(
                            "d-none"
                        );


                    btnConfirmarRechazo
                        .classList.add(
                            "d-none"
                        );
                }
                else {
                    tituloDecisionGerente.textContent =
                        "Rechazar solicitud";


                    mensajeDecisionGerente.className =
                        "alert alert-danger mb-3";


                    mensajeDecisionGerente.innerHTML = `
                        <i class="bi bi-exclamation-triangle me-1"></i>

                        La solicitud quedará marcada
                        como rechazada.
                    `;


                    labelComentarioDecision.textContent =
                        "Motivo del rechazo";


                    ayudaComentarioDecision.textContent =
                        "El motivo es obligatorio y quedará registrado en el historial.";


                    inputComentarioDecision.required =
                        true;


                    btnConfirmarRechazo
                        .classList.remove(
                            "d-none"
                        );


                    btnConfirmarAprobacion
                        .classList.add(
                            "d-none"
                        );
                }


                bootstrap.Modal
                    .getOrCreateInstance(
                        modalDecisionGerenteElement
                    )
                    .show();

            }
        );

        // =========================================================
        // REFERENCIAS GENERALES
        // =========================================================

        const formulario =
            document.getElementById(
                "formNuevaSolicitudAdq"
            );

        const modalNuevaSolicitudElement =
            document.getElementById(
                "modalNuevaSolicitud"
            );

        const modalVerSolicitudElement =
            document.getElementById(
                "modalVerSolicitudAdq"
            );

        const btnNuevaSolicitud =
            document.getElementById(
                "btnNuevaSolicitudAdq"
            );

        const btnEnviar =
            document.getElementById(
                "btnEnviarSolicitudAdq"
            );

        const btnGuardarBorrador =
            document.getElementById(
                "btnGuardarBorradorAdq"
            );

        const btnGuardarCambios =
            document.getElementById(
                "btnGuardarCambiosAdq"
            );

        const btnEnviarBorrador =
            document.getElementById(
                "btnEnviarBorradorAdq"
            );

        const solicitudEditarId =
            document.getElementById(
                "SolicitudEditarId"
            );

        const tituloModal =
            document.getElementById(
                "modalNuevaSolicitudLabel"
            );


        // =========================================================
        // PRODUCTOS
        // =========================================================

        const contenedorDetalles =
            document.getElementById(
                "contenedorDetallesAdq"
            );

        const btnAgregarProducto =
            document.getElementById(
                "btnAgregarDetalleAdq"
            );

        const inputProducto =
            document.getElementById(
                "adqProductoServicio"
            );

        const inputCantidad =
            document.getElementById(
                "adqCantidad"
            );

        const inputUnidad =
            document.getElementById(
                "adqUnidad"
            );

        const inputDescripcionProducto =
            document.getElementById(
                "adqDescripcionProducto"
            );

        const contadorProductos =
            document.getElementById(
                "adqContadorProductos"
            );


        // =========================================================
        // ARCHIVOS
        // =========================================================

        const inputArchivos =
            document.getElementById(
                "ArchivosSolicitud"
            );

        const btnAgregarArchivos =
            document.getElementById(
                "btnAgregarArchivosAdq"
            );

        const listaArchivos =
            document.getElementById(
                "listaArchivosAdq"
            );

        const contadorArchivos =
            document.getElementById(
                "contadorArchivosAdq"
            );


        /*
         * Aquí conservaremos todos los archivos
         * aunque el usuario abra varias veces
         * el selector.
         */
        let archivosSeleccionadosAdq =
            [];

        /*
         * Archivos que ya existen en la BD
         * cuando estamos editando una solicitud.
         */
        let archivosExistentesAdq =
            [];


        /*
         * IDs de archivos existentes que el
         * usuario decidió eliminar.
         */
        let adjuntosEliminarIdsAdq =
            [];


        const extensionesPermitidasAdq =
            [
                ".pdf",
                ".doc",
                ".docx",
                ".xls",
                ".xlsx",
                ".png",
                ".jpg",
                ".jpeg"
            ];

        const tamanoMaximoArchivoAdq =
            15 * 1024 * 1024;


        // =========================================================
        // FILTROS
        // =========================================================

        const filtroBusqueda =
            document.getElementById(
                "adqFiltroBusqueda"
            );

        const filtroEstatus =
            document.getElementById(
                "adqFiltroEstatus"
            );

        const btnLimpiarFiltros =
            document.getElementById(
                "btnLimpiarFiltrosAdq"
            );

        // =========================================================
        // PAGINACIÓN - REFERENCIAS
        // =========================================================

        const paginacionLista =
            document.getElementById(
                "adqPaginacionLista"
            );


        const paginacionContenedor =
            document.getElementById(
                "paginacionSolicitudesAdq"
            );


        const paginaInicio =
            document.getElementById(
                "adqPaginaInicio"
            );


        const paginaFin =
            document.getElementById(
                "adqPaginaFin"
            );


        const paginaTotal =
            document.getElementById(
                "adqPaginaTotal"
            );


        const registrosPorPaginaAdq =
            10;


        let paginaActualAdq =
            1;


        // =========================================================
        // HISTORIAL DE APROBACIONES - FILTROS + PAGINACIÓN
        // =========================================================

        const filtroHistorialAprobacionesAdq =
            document.getElementById(
                "adqFiltroHistorialAprobaciones"
            );

        const filtroDecisionHistorialAdq =
            document.getElementById(
                "adqFiltroDecisionHistorial"
            );

        const btnLimpiarHistorialAprobacionesAdq =
            document.getElementById(
                "btnLimpiarHistorialAprobaciones"
            );

        const paginacionHistorialAdq =
            document.getElementById(
                "paginacionHistorialAprobacionesAdq"
            );

        const listaPaginacionHistorialAdq =
            document.getElementById(
                "adqHistorialPaginacionLista"
            );

        const historialPaginaInicioAdq =
            document.getElementById(
                "adqHistorialPaginaInicio"
            );

        const historialPaginaFinAdq =
            document.getElementById(
                "adqHistorialPaginaFin"
            );

        const historialPaginaTotalAdq =
            document.getElementById(
                "adqHistorialPaginaTotal"
            );

        const registrosPorPaginaHistorialAdq =
            10;

        let paginaActualHistorialAdq =
            1;

        // =========================================================
        // BORRADOR LOCAL - PRODUCTOS DE ADQUISICIONES
        // =========================================================

        function obtenerClaveBorradorProductosAdq() {

            const usuario =
                document.getElementById(
                    "intranetCurrentUser"
                );


            const usuarioId =
                usuario?.dataset?.userId
                ?? "sin-usuario";


            const ruta =
                window.location.pathname
                    .toLowerCase();


            return (
                "ERPSEI_ADQ_PRODUCTOS_DRAFT:"
                + usuarioId
                + ":"
                + ruta
            );
        }


        function obtenerProductosActualesAdq() {

            if (!contenedorDetalles) {
                return [];
            }


            const productos = [];


            contenedorDetalles
                .querySelectorAll(
                    ".adq-product-item"
                )
                .forEach(
                    function(item) {

                        const producto =
                            item.querySelector(
                                '[data-field="ProductoServicio"]'
                            );

                        const cantidad =
                            item.querySelector(
                                '[data-field="Cantidad"]'
                            );

                        const unidad =
                            item.querySelector(
                                '[data-field="Unidad"]'
                            );

                        const descripcion =
                            item.querySelector(
                                '[data-field="Descripcion"]'
                            );


                        productos.push({
                            productoServicio:
                                producto?.value ?? "",

                            cantidad:
                                cantidad?.value ?? "",

                            unidad:
                                unidad?.value ?? "",

                            descripcion:
                                descripcion?.value ?? ""
                        });
                    }
                );


            return productos;
        }


        function guardarBorradorProductosAdq() {

            try {

                const productos =
                    obtenerProductosActualesAdq();


                const clave =
                    obtenerClaveBorradorProductosAdq();


                if (
                    productos.length ===
                    0
                ) {

                    localStorage.removeItem(
                        clave
                    );

                    return;
                }


                localStorage.setItem(
                    clave,
                    JSON.stringify({
                        version: 1,
                        fecha:
                            new Date()
                                .toISOString(),
                        productos:
                            productos
                    })
                );

            } catch (error) {

                console.warn(
                    "No fue posible guardar el borrador de productos de Adquisiciones.",
                    error
                );
            }
        }


        function restaurarBorradorProductosAdq() {

            try {

                if (
                    solicitudEditarId?.value
                ) {

                    return false;
                }


                const clave =
                    obtenerClaveBorradorProductosAdq();


                const json =
                    localStorage.getItem(
                        clave
                    );


                if (!json) {
                    return false;
                }


                const borrador =
                    JSON.parse(
                        json
                    );


                if (
                    !Array.isArray(
                        borrador?.productos
                    )
                    ||
                    borrador.productos.length ===
                    0
                ) {

                    return false;
                }


                limpiarProductosAdq();


                borrador.productos.forEach(
                    function(producto) {

                        agregarProductoExistenteAdq({
                            productoServicio:
                                producto.productoServicio
                                ?? "",

                            cantidad:
                                producto.cantidad
                                ?? "1",

                            unidad:
                                producto.unidad
                                ?? "",

                            descripcion:
                                producto.descripcion
                                ?? ""
                        });
                    }
                );


                renumerarProductosAdq();

                actualizarContadorProductosAdq();

                verificarListaProductosVaciaAdq();

                actualizarEstadoEnviar();


                return true;

            } catch (error) {

                console.warn(
                    "No fue posible recuperar los productos de Adquisiciones.",
                    error
                );

                return false;
            }
        }


        function eliminarBorradorProductosAdq() {

            try {

                localStorage.removeItem(
                    obtenerClaveBorradorProductosAdq()
                );

            } catch (error) {

                console.warn(
                    "No fue posible eliminar el borrador de productos.",
                    error
                );
            }
        }

        // =========================================================
        // UTILIDADES
        // =========================================================

        function escapeHtmlAdq(
            texto
        ) {

            const elemento =
                document.createElement(
                    "div"
                );

            elemento.textContent =
                texto ?? "";

            return elemento.innerHTML;
        }


        function escapeAttributeAdq(
            texto
        ) {

            return String(
                texto ?? ""
            )
                .replaceAll(
                    "&",
                    "&amp;"
                )
                .replaceAll(
                    "\"",
                    "&quot;"
                )
                .replaceAll(
                    "<",
                    "&lt;"
                )
                .replaceAll(
                    ">",
                    "&gt;"
                );
        }


        function obtenerExtensionAdq(
            nombreArchivo
        ) {

            const indice =
                nombreArchivo.lastIndexOf(
                    "."
                );

            if (indice < 0) {
                return "";
            }

            return nombreArchivo
                .substring(
                    indice
                )
                .toLowerCase();
        }


        function formatearTamanoAdq(
            bytes
        ) {

            if (bytes < 1024) {

                return `${bytes} B`;

            }

            if (
                bytes <
                1024 * 1024
            ) {

                return (
                    bytes /
                    1024
                )
                    .toFixed(2) +
                    " KB";
            }

            return (
                bytes /
                1024 /
                1024
            )
                .toFixed(2) +
                " MB";
        }


        function mostrarAdvertenciaAdq(
            titulo,
            mensaje
        ) {

            const overlayAnterior =
                document.getElementById(
                    "adqMensajeOverlay"
                );


            overlayAnterior
                ?.remove();


            const overlay =
                document.createElement(
                    "div"
                );


            overlay.id =
                "adqMensajeOverlay";


            overlay.className =
                "adq-confirm-overlay";


            overlay.innerHTML = `
        <div class="adq-confirm-dialog"
             role="alertdialog"
             aria-modal="true">

            <div class="adq-confirm-body">

                <div class="adq-confirm-icon adq-confirm-icon-warning">

                    <i class="bi bi-exclamation-triangle"></i>

                </div>


                <div class="adq-confirm-content">

                    <h5 class="adq-confirm-title">

                        ${escapeHtmlAdq(
                titulo
                ??
                "Advertencia"
            )}

                    </h5>

                    <div class="adq-confirm-message">

                        ${escapeHtmlAdq(
                mensaje
                ??
                "Ocurrió un error."
            )}

                    </div>

                </div>

            </div>


            <div class="adq-confirm-footer">

                <button type="button"
                        class="btn btn-primary"
                        data-adq-mensaje-aceptar>

                    <i class="bi bi-check2 me-1"></i>

                    Entendido

                </button>

            </div>

        </div>
    `;


            document.body.appendChild(
                overlay
            );


            const boton =
                overlay.querySelector(
                    "[data-adq-mensaje-aceptar]"
                );


            function cerrar() {

                overlay.classList.remove(
                    "adq-confirm-overlay-visible"
                );


                setTimeout(
                    function() {

                        overlay.remove();

                    },
                    150
                );
            }


            boton
                ?.addEventListener(
                    "click",
                    cerrar
                );


            requestAnimationFrame(
                function() {

                    overlay.classList.add(
                        "adq-confirm-overlay-visible"
                    );


                    boton
                        ?.focus();
                }
            );
        }

        // =========================================================
        // CHAT - RENDERIZAR ARCHIVOS SELECCIONADOS
        // =========================================================

        function renderizarAdjuntosComentarioSeleccionadosAdq() {

            if (
                !listaAdjuntosComentarioAdq
            ) {
                return;
            }


            listaAdjuntosComentarioAdq.innerHTML =
                "";


            if (
                archivosComentarioSeleccionadosAdq.length ===
                0
            ) {
                return;
            }


            archivosComentarioSeleccionadosAdq
                .forEach(
                    function(
                        archivo,
                        indice
                    ) {

                        const item =
                            document.createElement(
                                "div"
                            );


                        item.className =
                            "adq-chat-selected-file";


                        item.innerHTML = `
                            <div class="adq-chat-file-icon">

                                <i class="bi bi-file-earmark"></i>

                            </div>


                            <div class="adq-chat-file-name"
                                 title="${escapeAttributeAdq(
                            archivo.name
                        )}">

                                ${escapeHtmlAdq(
                            archivo.name
                        )}

                            </div>


                            <div class="adq-chat-file-size">

                                ${formatearTamanoAdq(
                            archivo.size
                        )}

                            </div>


                            <button type="button"
                                    class="adq-chat-file-action adq-chat-file-remove btnEliminarAdjuntoComentarioAdq"
                                    data-index="${indice}"
                                    title="Quitar archivo"
                                    aria-label="Quitar archivo">

                                <i class="bi bi-x-lg"></i>

                            </button>
                        `;


                        listaAdjuntosComentarioAdq
                            .appendChild(
                                item
                            );
                    }
                );
        }


        // =========================================================
        // CHAT - AGREGAR ARCHIVOS
        // =========================================================

        function agregarAdjuntosComentarioAdq(
            archivosNuevos
        ) {

            const clavesExistentes =
                new Set(
                    archivosComentarioSeleccionadosAdq
                        .map(
                            obtenerClaveArchivoAdq
                        )
                );


            archivosNuevos.forEach(
                function(
                    archivo
                ) {

                    const clave =
                        obtenerClaveArchivoAdq(
                            archivo
                        );


                    /*
                     * Evitamos agregar el mismo archivo
                     * varias veces.
                     */
                    if (
                        clavesExistentes.has(
                            clave
                        )
                    ) {
                        return;
                    }


                    const validacion =
                        archivoValidoAdq(
                            archivo
                        );


                    if (
                        !validacion.formatoValido
                    ) {
                        mostrarAdvertenciaAdq(
                            "Formato no permitido",
                            `El archivo ${archivo.name} no tiene un formato permitido.`
                        );

                        return;
                    }


                    if (
                        !validacion.tamanoValido
                    ) {
                        mostrarAdvertenciaAdq(
                            "Archivo demasiado grande",
                            `El archivo ${archivo.name} supera el límite de 15 MB.`
                        );

                        return;
                    }


                    archivosComentarioSeleccionadosAdq
                        .push(
                            archivo
                        );


                    clavesExistentes.add(
                        clave
                    );
                }
            );


            renderizarAdjuntosComentarioSeleccionadosAdq();
        }


        // =========================================================
        // CHAT - ELIMINAR ARCHIVO SELECCIONADO
        // =========================================================

        function eliminarAdjuntoComentarioAdq(
            indice
        ) {

            if (
                indice < 0
                ||
                indice >=
                archivosComentarioSeleccionadosAdq.length
            ) {
                return;
            }


            archivosComentarioSeleccionadosAdq
                .splice(
                    indice,
                    1
                );


            renderizarAdjuntosComentarioSeleccionadosAdq();
        }


        // =========================================================
        // CHAT - LIMPIAR ARCHIVOS
        // =========================================================

        function limpiarAdjuntosComentarioAdq() {

            archivosComentarioSeleccionadosAdq =
                [];


            if (
                inputArchivoComentarioAdq
            ) {
                inputArchivoComentarioAdq.value =
                    "";
            }


            renderizarAdjuntosComentarioSeleccionadosAdq();
        }

        // =========================================================
        // CHAT - EVENTOS DE ARCHIVOS
        // =========================================================

        btnSeleccionarAdjuntoComentarioAdq
            ?.addEventListener(
                "click",
                function() {

                    inputArchivoComentarioAdq
                        ?.click();
                }
            );


        inputArchivoComentarioAdq
            ?.addEventListener(
                "change",
                function() {

                    const archivos =
                        Array.from(
                            inputArchivoComentarioAdq.files
                            ??
                            []
                        );


                    agregarAdjuntosComentarioAdq(
                        archivos
                    );


                    /*
                     * Limpiamos el input real para permitir
                     * volver a seleccionar archivos.
                     *
                     * Los File quedan almacenados en nuestro
                     * arreglo independiente.
                     */
                    inputArchivoComentarioAdq.value =
                        "";
                }
            );


        listaAdjuntosComentarioAdq
            ?.addEventListener(
                "click",
                function(
                    event
                ) {

                    const boton =
                        event.target.closest(
                            ".btnEliminarAdjuntoComentarioAdq"
                        );


                    if (
                        !boton
                    ) {
                        return;
                    }


                    const indice =
                        Number(
                            boton.dataset.index
                        );


                    if (
                        Number.isNaN(
                            indice
                        )
                    ) {
                        return;
                    }


                    eliminarAdjuntoComentarioAdq(
                        indice
                    );
                }
            );


        // =========================================================
        // PRODUCTOS - CREAR ELEMENTO
        // =========================================================

        function crearElementoProductoAdq(
            producto,
            cantidad,
            unidad,
            descripcion
        ) {

            const fila =
                document.createElement(
                    "div"
                );

            fila.className =
                "adq-product-item";

            fila.innerHTML = `
                <div class="adq-product-main">

                    <div class="adq-product-icon">

                        <i class="bi bi-box-seam"></i>

                    </div>

                    <div class="adq-product-information">

                        <strong class="adq-product-name">
                            ${escapeHtmlAdq(producto)}
                        </strong>

                        <span class="adq-product-description">
                            ${descripcion
                    ? escapeHtmlAdq(
                        descripcion
                    )
                    : "Sin descripción adicional"
                }
                        </span>

                    </div>

                </div>

                <div class="adq-product-data">

                    <div>

                        <span>
                            Cantidad
                        </span>

                        <strong>
                            ${escapeHtmlAdq(cantidad)}
                        </strong>

                    </div>

                    <div>

                        <span>
                            Unidad
                        </span>

                        <strong>
                            ${escapeHtmlAdq(unidad)}
                        </strong>

                    </div>

                </div>

                <button type="button"
                        class="btn btn-outline-danger btnEliminarDetalleAdq"
                        title="Eliminar producto">

                    <i class="bi bi-trash"></i>

                </button>

                <input type="hidden"
                       data-field="ProductoServicio"
                       value="${escapeAttributeAdq(producto)}" />

                <input type="hidden"
                       data-field="Cantidad"
                       value="${escapeAttributeAdq(cantidad)}" />

                <input type="hidden"
                       data-field="Unidad"
                       value="${escapeAttributeAdq(unidad)}" />

                <input type="hidden"
                       data-field="Descripcion"
                       value="${escapeAttributeAdq(descripcion)}" />
            `;

            return fila;
        }


        // =========================================================
        // PRODUCTOS - AGREGAR
        // =========================================================

        function agregarProductoAdq() {

            if (
                !contenedorDetalles ||
                !inputProducto ||
                !inputCantidad ||
                !inputUnidad
            ) {
                return;
            }

            const producto =
                inputProducto.value
                    .trim();

            const cantidadTexto =
                inputCantidad.value
                    .trim();

            const cantidad =
                Number(
                    cantidadTexto
                );

            const unidad =
                inputUnidad.value
                    .trim();

            const descripcion =
                inputDescripcionProducto
                    ?.value
                    .trim() ??
                "";


            if (!producto) {

                mostrarAdvertenciaAdq(
                    "Producto incompleto",
                    "Captura el producto o servicio."
                );

                inputProducto.focus();

                return;
            }


            if (
                !cantidadTexto ||
                Number.isNaN(
                    cantidad
                ) ||
                cantidad <= 0
            ) {

                mostrarAdvertenciaAdq(
                    "Cantidad incorrecta",
                    "La cantidad debe ser mayor a cero."
                );

                inputCantidad.focus();

                return;
            }


            if (!unidad) {

                mostrarAdvertenciaAdq(
                    "Unidad requerida",
                    "Selecciona una unidad."
                );

                inputUnidad.focus();

                return;
            }


            document
                .getElementById(
                    "adqProductosVacio"
                )
                ?.remove();


            const elemento =
                crearElementoProductoAdq(
                    producto,
                    cantidadTexto,
                    unidad,
                    descripcion
                );


            contenedorDetalles
                .appendChild(
                    elemento
                );


            renumerarProductosAdq();

            actualizarContadorProductosAdq();

            limpiarCapturaProductoAdq();

            actualizarEstadoEnviar();


            // =========================================================
            // GUARDAR BORRADOR DE PRODUCTOS
            // =========================================================

            guardarBorradorProductosAdq();
        }


        // =========================================================
        // PRODUCTOS - CARGAR EXISTENTE
        // =========================================================

        function agregarProductoExistenteAdq(
            detalle
        ) {

            if (!contenedorDetalles) {
                return;
            }


            document
                .getElementById(
                    "adqProductosVacio"
                )
                ?.remove();


            const elemento =
                crearElementoProductoAdq(
                    detalle.productoServicio,
                    detalle.cantidad,
                    detalle.unidad,
                    detalle.descripcion ?? ""
                );


            contenedorDetalles
                .appendChild(
                    elemento
                );


            renumerarProductosAdq();

            actualizarContadorProductosAdq();
        }


        // =========================================================
        // PRODUCTOS - ELIMINAR
        // =========================================================

        function eliminarProductoAdq(
            boton
        ) {

            const item =
                boton.closest(
                    ".adq-product-item"
                );

            if (!item) {
                return;
            }


            item.remove();

            renumerarProductosAdq();

            actualizarContadorProductosAdq();

            verificarListaProductosVaciaAdq();

            actualizarEstadoEnviar();


            // =========================================================
            // ACTUALIZAR BORRADOR
            // =========================================================

            guardarBorradorProductosAdq();
        }


        // =========================================================
        // PRODUCTOS - RENUMERAR
        // =========================================================

        function renumerarProductosAdq() {

            if (!contenedorDetalles) {
                return;
            }


            const productos =
                contenedorDetalles
                    .querySelectorAll(
                        ".adq-product-item"
                    );


            productos.forEach(
                function(
                    producto,
                    indice
                ) {

                    const campos =
                        producto
                            .querySelectorAll(
                                "[data-field]"
                            );


                    campos.forEach(
                        function(
                            campo
                        ) {

                            const nombre =
                                campo.dataset.field;


                            campo.name =
                                `Input.Detalles[${indice}].${nombre}`;
                        }
                    );

                }
            );
        }


        // =========================================================
        // PRODUCTOS - LIMPIAR CAPTURA
        // =========================================================

        function limpiarCapturaProductoAdq() {

            if (inputProducto) {
                inputProducto.value =
                    "";
            }

            if (inputCantidad) {
                inputCantidad.value =
                    "1";
            }

            if (inputUnidad) {
                inputUnidad.value =
                    "";
            }

            if (
                inputDescripcionProducto
            ) {
                inputDescripcionProducto.value =
                    "";
            }


            inputProducto?.focus();
        }


        // =========================================================
        // PRODUCTOS - CONTADOR
        // =========================================================

        function actualizarContadorProductosAdq() {

            if (
                !contenedorDetalles ||
                !contadorProductos
            ) {
                return;
            }


            const cantidad =
                contenedorDetalles
                    .querySelectorAll(
                        ".adq-product-item"
                    )
                    .length;


            contadorProductos.textContent =
                cantidad === 1
                    ? "1 producto"
                    : `${cantidad} productos`;
        }


        // =========================================================
        // PRODUCTOS - VACÍO
        // =========================================================

        function verificarListaProductosVaciaAdq() {

            if (!contenedorDetalles) {
                return;
            }


            const cantidad =
                contenedorDetalles
                    .querySelectorAll(
                        ".adq-product-item"
                    )
                    .length;


            if (cantidad > 0) {
                return;
            }


            if (
                document.getElementById(
                    "adqProductosVacio"
                )
            ) {
                return;
            }


            const vacio =
                document.createElement(
                    "div"
                );


            vacio.id =
                "adqProductosVacio";

            vacio.className =
                "adq-products-empty";


            vacio.innerHTML = `
                <i class="bi bi-box"></i>

                <strong>
                    Aún no has agregado productos o servicios
                </strong>

                <span>
                    Captura la información superior
                    y presiona el botón +.
                </span>
            `;


            contenedorDetalles
                .appendChild(
                    vacio
                );
        }


        function limpiarProductosAdq() {

            if (!contenedorDetalles) {
                return;
            }


            contenedorDetalles.innerHTML =
                "";


            verificarListaProductosVaciaAdq();

            actualizarContadorProductosAdq();
        }


        // =========================================================
        // EVENTOS DE PRODUCTOS
        // =========================================================

        btnAgregarProducto
            ?.addEventListener(
                "click",
                agregarProductoAdq
            );


        contenedorDetalles
            ?.addEventListener(
                "click",
                function(
                    event
                ) {

                    const boton =
                        event.target.closest(
                            ".btnEliminarDetalleAdq"
                        );


                    if (!boton) {
                        return;
                    }


                    eliminarProductoAdq(
                        boton
                    );
                }
            );


        inputProducto
            ?.addEventListener(
                "keydown",
                function(
                    event
                ) {

                    if (
                        event.key !==
                        "Enter"
                    ) {
                        return;
                    }


                    event.preventDefault();

                    agregarProductoAdq();
                }
            );


        inputDescripcionProducto
            ?.addEventListener(
                "keydown",
                function(
                    event
                ) {

                    if (
                        event.key !==
                        "Enter"
                    ) {
                        return;
                    }


                    event.preventDefault();

                    agregarProductoAdq();
                }
            );


        // =========================================================
        // ARCHIVOS - VALIDACIÓN
        // =========================================================

        function archivoValidoAdq(
            archivo
        ) {

            const extension =
                obtenerExtensionAdq(
                    archivo.name
                );


            const formatoValido =
                extensionesPermitidasAdq
                    .includes(
                        extension
                    );


            const tamanoValido =
                archivo.size <=
                tamanoMaximoArchivoAdq;


            return {
                valido:
                    formatoValido &&
                    tamanoValido,

                formatoValido:
                    formatoValido,

                tamanoValido:
                    tamanoValido
            };
        }


        // =========================================================
        // ARCHIVOS - IDENTIFICADOR
        // =========================================================

        function obtenerClaveArchivoAdq(
            archivo
        ) {

            return [
                archivo.name,
                archivo.size,
                archivo.lastModified
            ]
                .join(
                    "|"
                );
        }


        // =========================================================
        // ARCHIVOS - SINCRONIZAR INPUT
        // =========================================================

        function sincronizarInputArchivosAdq() {

            if (!inputArchivos) {
                return;
            }


            const transferencia =
                new DataTransfer();


            archivosSeleccionadosAdq
                .forEach(
                    function(
                        archivo
                    ) {

                        transferencia.items.add(
                            archivo
                        );

                    }
                );


            inputArchivos.files =
                transferencia.files;
        }

        // =========================================================
        // ARCHIVOS EXISTENTES - SINCRONIZAR ELIMINADOS
        // =========================================================

        function sincronizarAdjuntosEliminarAdq() {

            const contenedor =
                document.getElementById(
                    "contenedorAdjuntosEliminarAdq"
                );


            if (!contenedor) {
                return;
            }


            contenedor.innerHTML =
                "";


            adjuntosEliminarIdsAdq
                .forEach(
                    function(
                        id
                    ) {

                        const input =
                            document.createElement(
                                "input"
                            );


                        input.type =
                            "hidden";


                        input.name =
                            "AdjuntosEliminarIds";


                        input.value =
                            String(
                                id
                            );


                        contenedor.appendChild(
                            input
                        );
                    }
                );
        }

        // =========================================================
        // ARCHIVOS - RENDERIZAR
        // =========================================================

        function renderizarArchivosSeleccionadosAdq() {

            if (!listaArchivos) {
                return;
            }


            listaArchivos.innerHTML =
                "";


            const existentesActivos =
                archivosExistentesAdq
                    .filter(
                        function(
                            archivo
                        ) {

                            return !adjuntosEliminarIdsAdq
                                .includes(
                                    Number(
                                        archivo.id
                                    )
                                );
                        }
                    );


            const cantidadTotal =
                existentesActivos.length +
                archivosSeleccionadosAdq.length;


            if (contadorArchivos) {

                contadorArchivos.textContent =
                    cantidadTotal === 1
                        ? "1 archivo agregado"
                        : `${cantidadTotal} archivos agregados`;
            }


            if (cantidadTotal === 0) {

                const vacio =
                    document.createElement(
                        "div"
                    );


                vacio.className =
                    "adq-files-empty";


                vacio.innerHTML = `
                    <i class="bi bi-folder2-open"></i>

                    <span>
                        Aún no has agregado archivos.
                    </span>
                `;


                listaArchivos.appendChild(
                    vacio
                );


                return;
            }


            // =====================================================
            // ARCHIVOS EXISTENTES
            // =====================================================

            existentesActivos
                .forEach(
                    function(
                        archivo
                    ) {

                        const item =
                            document.createElement(
                                "div"
                            );


                        item.className =
                            "adq-file-item";


                        item.innerHTML = `
                            <div class="adq-file-item-main">

                                <div class="adq-file-item-icon">

                                    <i class="bi bi-file-earmark-check"></i>

                                </div>


                                <div class="adq-file-item-info">

                                    <strong>
                                        ${escapeHtmlAdq(
                            archivo.nombreOriginal
                        )}
                                    </strong>

                                    <span>
                                        ${formatearTamanoAdq(
                            archivo.tamanoBytes ?? 0
                        )}
                                        · Archivo existente
                                    </span>

                                </div>

                            </div>


                            <div class="d-flex gap-2">

                                <a href="${escapeAttributeAdq(
                            archivo.rutaArchivo
                        )}"
                                   target="_blank"
                                   class="btn btn-sm btn-outline-primary"
                                   title="Abrir archivo">

                                    <i class="bi bi-eye"></i>

                                </a>


                                <button type="button"
                                        class="btn btn-sm btn-outline-danger btnEliminarArchivoExistenteAdq"
                                        data-id="${archivo.id}"
                                        title="Eliminar archivo">

                                    <i class="bi bi-trash"></i>

                                </button>

                            </div>
                        `;


                        listaArchivos.appendChild(
                            item
                        );
                    }
                );


            // =====================================================
            // ARCHIVOS NUEVOS
            // =====================================================

            archivosSeleccionadosAdq
                .forEach(
                    function(
                        archivo,
                        indice
                    ) {

                        const validacion =
                            archivoValidoAdq(
                                archivo
                            );


                        const item =
                            document.createElement(
                                "div"
                            );


                        item.className =
                            "adq-file-item";


                        if (!validacion.valido) {

                            item.classList.add(
                                "adq-file-item-error"
                            );
                        }


                        let estado =
                            "Archivo nuevo";


                        if (!validacion.formatoValido) {

                            estado =
                                "Formato no permitido";
                        }
                        else if (!validacion.tamanoValido) {

                            estado =
                                "Supera 15 MB";
                        }


                        item.innerHTML = `
                            <div class="adq-file-item-main">

                                <div class="adq-file-item-icon">

                                    <i class="bi ${validacion.valido
                                ? "bi-file-earmark-plus"
                                : "bi-file-earmark-x"
                            }"></i>

                                </div>


                                <div class="adq-file-item-info">

                                    <strong>
                                        ${escapeHtmlAdq(
                                archivo.name
                            )}
                                    </strong>

                                    <span>
                                        ${formatearTamanoAdq(
                                archivo.size
                            )}
                                        ·
                                        ${escapeHtmlAdq(
                                estado
                            )}
                                    </span>

                                </div>

                            </div>


                            <button type="button"
                                    class="btn btn-sm btn-outline-danger btnEliminarArchivoAdq"
                                    data-index="${indice}"
                                    title="Eliminar archivo">

                                <i class="bi bi-trash"></i>

                            </button>
                        `;


                        listaArchivos.appendChild(
                            item
                        );
                    }
                );
        }


        // =========================================================
        // ARCHIVOS - AGREGAR
        // =========================================================

        function agregarArchivosAdq(
            archivosNuevos
        ) {

            const clavesExistentes =
                new Set(
                    archivosSeleccionadosAdq
                        .map(
                            obtenerClaveArchivoAdq
                        )
                );


            let archivoInvalido =
                false;


            archivosNuevos
                .forEach(
                    function(
                        archivo
                    ) {

                        const clave =
                            obtenerClaveArchivoAdq(
                                archivo
                            );


                        if (
                            clavesExistentes.has(
                                clave
                            )
                        ) {

                            return;
                        }


                        const validacion =
                            archivoValidoAdq(
                                archivo
                            );


                        if (
                            !validacion.valido
                        ) {

                            archivoInvalido =
                                true;

                        }


                        archivosSeleccionadosAdq
                            .push(
                                archivo
                            );


                        clavesExistentes.add(
                            clave
                        );

                    }
                );


            sincronizarInputArchivosAdq();

            renderizarArchivosSeleccionadosAdq();

            actualizarEstadoEnviar();


            if (archivoInvalido) {

                mostrarAdvertenciaAdq(
                    "Revisa los archivos",
                    "Uno o más archivos tienen un formato no permitido o superan el límite de 15 MB."
                );

            }
        }


        // =========================================================
        // ARCHIVOS - ELIMINAR
        // =========================================================

        function eliminarArchivoAdq(
            indice
        ) {

            archivosSeleccionadosAdq
                .splice(
                    indice,
                    1
                );


            sincronizarInputArchivosAdq();

            renderizarArchivosSeleccionadosAdq();

            actualizarEstadoEnviar();
        }


        // =========================================================
        // EVENTOS DE ARCHIVOS
        // =========================================================

        btnAgregarArchivos
            ?.addEventListener(
                "click",
                function() {

                    inputArchivos
                        ?.click();

                }
            );


        inputArchivos
            ?.addEventListener(
                "change",
                function() {

                    const archivos =
                        Array.from(
                            inputArchivos.files ??
                            []
                        );


                    agregarArchivosAdq(
                        archivos
                    );

                }
            );


        listaArchivos
            ?.addEventListener(
                "click",
                function(
                    event
                ) {

                    const boton =
                        event.target.closest(
                            ".btnEliminarArchivoAdq"
                        );


                    if (!boton) {
                        return;
                    }


                    const indice =
                        Number(
                            boton.dataset.index
                        );


                    if (
                        Number.isNaN(
                            indice
                        )
                    ) {
                        return;
                    }


                    eliminarArchivoAdq(
                        indice
                    );
                }
            );

        // =========================================================
        // ARCHIVOS EXISTENTES - ELIMINAR
        // =========================================================

        listaArchivos
            ?.addEventListener(
                "click",
                function(
                    event
                ) {

                    const boton =
                        event.target.closest(
                            ".btnEliminarArchivoExistenteAdq"
                        );


                    if (!boton) {
                        return;
                    }


                    const id =
                        Number(
                            boton.dataset.id
                        );


                    if (
                        !id ||
                        Number.isNaN(
                            id
                        )
                    ) {
                        return;
                    }


                    if (
                        !adjuntosEliminarIdsAdq
                            .includes(
                                id
                            )
                    ) {

                        adjuntosEliminarIdsAdq
                            .push(
                                id
                            );
                    }


                    sincronizarAdjuntosEliminarAdq();

                    renderizarArchivosSeleccionadosAdq();

                    actualizarEstadoEnviar();
                }
            );


        // =========================================================
        // ARCHIVOS - VALIDAR TODOS
        // =========================================================

        function archivosValidosAdq() {

            return archivosSeleccionadosAdq
                .every(
                    function(
                        archivo
                    ) {

                        return archivoValidoAdq(
                            archivo
                        ).valido;

                    }
                );
        }


        // =========================================================
        // FORMULARIO COMPLETO
        // =========================================================

        function formularioCompleto() {

            if (!formulario) {
                return false;
            }


            const titulo =
                formulario.querySelector(
                    '[name="Input.Titulo"]'
                );

            const tipoDocumento =
                formulario.querySelector(
                    '[name="Input.TipoDocumentoSolicitud"]:checked'
                );

            const area =
                formulario.querySelector(
                    '[name="Input.AreaId"]'
                );

            const descripcion =
                formulario.querySelector(
                    '[name="Input.Descripcion"]'
                );

            const justificacion =
                formulario.querySelector(
                    '[name="Input.Justificacion"]'
                );


            if (
                !titulo?.value.trim() ||
                !tipoDocumento?.value ||
                !area?.value ||
                area.value === "0" ||
                !descripcion?.value.trim() ||
                !justificacion?.value.trim()
            ) {
                return false;
            }


            const productos =
                formulario.querySelectorAll(
                    ".adq-product-item"
                );


            if (
                productos.length ===
                0
            ) {
                return false;
            }


            if (
                !archivosValidosAdq()
            ) {
                return false;
            }


            return true;
        }


        function actualizarEstadoEnviar() {

            if (!btnEnviar) {
                return;
            }


            const editando =
                Boolean(
                    solicitudEditarId?.value
                );


            if (editando) {

                btnEnviar.disabled =
                    false;

                return;
            }


            btnEnviar.disabled =
                !formularioCompleto();
        }


        formulario
            ?.addEventListener(
                "input",
                actualizarEstadoEnviar
            );


        formulario
            ?.addEventListener(
                "change",
                actualizarEstadoEnviar
            );


        // =========================================================
        // RESET DE ARCHIVOS
        // =========================================================

        function limpiarArchivosAdq() {

            archivosSeleccionadosAdq =
                [];


            archivosExistentesAdq =
                [];


            adjuntosEliminarIdsAdq =
                [];


            sincronizarInputArchivosAdq();

            sincronizarAdjuntosEliminarAdq();

            renderizarArchivosSeleccionadosAdq();
        }


        // =========================================================
        // NUEVA SOLICITUD
        // =========================================================

        function prepararNuevaSolicitudAdq() {

            if (!formulario) {
                return;
            }


            // =========================================================
            // BORRADOR AUTOMÁTICO
            // =========================================================

            const conservarBorrador =
                formulario.dataset.draftRestored ===
                "true"
                &&
                !solicitudEditarId?.value;


            // =========================================================
            // SOLICITUD NUEVA SIN BORRADOR
            // =========================================================

            if (!conservarBorrador) {

                formulario.reset();


                if (
                    solicitudEditarId
                ) {

                    solicitudEditarId.value =
                        "";
                }


                limpiarProductosAdq();

                limpiarArchivosAdq();

                limpiarCapturaProductoAdq();
            }


            // =========================================================
            // TÍTULO DEL MODAL
            // =========================================================

            if (tituloModal) {

                tituloModal.innerHTML = `
            <i class="bi bi-cart-plus me-2"></i>
            Nueva solicitud de compra
        `;
            }


            // =========================================================
            // BOTONES
            // =========================================================

            btnGuardarCambios
                ?.classList.add(
                    "d-none"
                );


            btnEnviarBorrador
                ?.classList.add(
                    "d-none"
                );


            btnGuardarBorrador
                ?.classList.remove(
                    "d-none"
                );


            btnEnviar
                ?.classList.remove(
                    "d-none"
                );


            actualizarEstadoEnviar();
        }


        btnNuevaSolicitud
            ?.addEventListener(
                "click",
                prepararNuevaSolicitudAdq
            );


        // =========================================================
        // CONSULTAR SOLICITUD
        // =========================================================

        async function obtenerSolicitudAdq(
            id
        ) {

            const response =
                await fetch(
                    `?handler=DetalleSolicitud&id=${encodeURIComponent(id)}`,
                    {
                        method: "GET",
                        headers: {
                            "X-Requested-With":
                                "XMLHttpRequest"
                        }
                    }
                );


            if (!response.ok) {

                throw new Error(
                    "No fue posible consultar la solicitud."
                );

            }


            const resultado =
                await response.json();


            if (
                !resultado.success ||
                !resultado.solicitud
            ) {

                throw new Error(
                    resultado.message ??
                    "No fue posible consultar la solicitud."
                );

            }


            return resultado.solicitud;
        }


        // =========================================================
        // VER SOLICITUD
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnVerSolicitudAdq"
                    );


                if (!boton) {
                    return;
                }


                try {
                    boton.disabled =
                        true;


                    const solicitud =
                        await obtenerSolicitudAdq(
                            boton.dataset.id
                        );

                    limpiarAdjuntosComentarioAdq();


                    if (
                        inputNuevoComentarioAdq
                    ) {
                        inputNuevoComentarioAdq.value =
                            "";
                    }

                    solicitudDetalleActualAdq =
                        solicitud;


                    /*
                     * Siempre reiniciamos el detalle
                     * en la pestaña Información.
                     */
                    const tabInformacion =
                        document.getElementById(
                            "tabInformacionAdq"
                        );


                    if (
                        tabInformacion
                    ) {

                        bootstrap.Tab
                            .getOrCreateInstance(
                                tabInformacion
                            )
                            .show();
                    }


                    /*
                     * El chat comienza cuando el usuario
                     * ya envió la solicitud.
                     */
                    if (
                        solicitud.estatusId !==
                        1
                    ) {

                        itemTabSeguimientoAdq
                            ?.classList.remove(
                                "d-none"
                            );


                        itemTabHistorialAdq
                            ?.classList.remove(
                                "d-none"
                            );


                        try {

                            await cargarSeguimientoAdq(
                                solicitud.id
                            );

                            if (
                                intervaloSeguimientoAdq
                            ) {

                                clearInterval(
                                    intervaloSeguimientoAdq
                                );
                            }

                            intervaloSeguimientoAdq =
                                setInterval(
                                    async function() {

                                        if (
                                            !solicitudDetalleActualAdq?.id
                                        ) {
                                            return;
                                        }

                                        try {

                                            await cargarSeguimientoAdq(
                                                solicitudDetalleActualAdq.id
                                            );

                                        }
                                        catch (
                                        error
                                        ) {

                                            console.error(
                                                "Error al actualizar seguimiento:",
                                                error
                                            );
                                        }

                                    },
                                    20000
                                );

                        }
                        catch (
                        error
                        ) {

                            console.error(
                                "Error al cargar seguimiento:",
                                error
                            );
                        }

                    }
                    else {

                        itemTabSeguimientoAdq
                            ?.classList.add(
                                "d-none"
                            );


                        itemTabHistorialAdq
                            ?.classList.add(
                                "d-none"
                            );


                        if (
                            inputNuevoComentarioAdq
                        ) {

                            inputNuevoComentarioAdq.value =
                                "";
                        }
                    }

                    document.getElementById(
                        "verSolicitudFolio"
                    ).textContent =
                        solicitud.folio;


                    document.getElementById(
                        "verSolicitudTitulo"
                    ).textContent =
                        solicitud.titulo;

                    document.getElementById(
                        "verSolicitudSolicitante"
                    ).textContent =
                        solicitud.solicitante ??
                        "No disponible";


                    document.getElementById(
                        "verSolicitudArea"
                    ).textContent =
                        solicitud.area;


                    document.getElementById(
                        "verSolicitudEstatus"
                    ).textContent =
                        solicitud.estatus;


                    document.getElementById(
                        "verSolicitudDescripcion"
                    ).textContent =
                        solicitud.descripcion;


                    document.getElementById(
                        "verSolicitudJustificacion"
                    ).textContent =
                        solicitud.justificacion;


                    const fecha =
                        new Date(
                            solicitud.fechaSolicitud
                        );


                    document.getElementById(
                        "verSolicitudFecha"
                    ).textContent =
                        fecha.toLocaleDateString(
                            "es-MX"
                        );


                    const productos =
                        document.getElementById(
                            "verSolicitudProductos"
                        );


                    productos.innerHTML =
                        "";


                    solicitud.detalles
                        .forEach(
                            function(
                                detalle
                            ) {

                                const item =
                                    document.createElement(
                                        "div"
                                    );


                                item.className =
                                    "adq-detail-product-item";


                                item.innerHTML = `
                                    <div class="adq-detail-product-main">

                                        <div class="adq-detail-product-icon">

                                            <i class="bi bi-box-seam"></i>

                                        </div>


                                        <div class="adq-detail-product-info">

                                            <span class="adq-detail-product-title">
                                                ${escapeHtmlAdq(
                                    detalle.productoServicio
                                )}
                                            </span>

                                            <span class="adq-detail-product-description">

                                                ${escapeHtmlAdq(
                                    detalle.descripcion ??
                                    "Sin descripción adicional"
                                )}

                                            </span>

                                        </div>

                                    </div>


                                    <div class="adq-detail-product-meta">

                                        <div>

                                            <span class="adq-detail-meta-label">
                                                Cantidad
                                            </span>

                                            <span class="adq-detail-meta-value">
                                                ${escapeHtmlAdq(
                                    detalle.cantidad
                                )}
                                            </span>

                                        </div>


                                        <div>

                                            <span class="adq-detail-meta-label">
                                                Unidad
                                            </span>

                                            <span class="adq-detail-meta-value">
                                                ${escapeHtmlAdq(
                                    detalle.unidad
                                )}
                                            </span>

                                        </div>

                                    </div>
                                `;


                                productos.appendChild(
                                    item
                                );

                            }
                        );


                    const documentos =
                        document.getElementById(
                            "verSolicitudDocumentos"
                        );


                    documentos.innerHTML =
                        "";


                    if (
                        !solicitud.adjuntos ||
                        solicitud.adjuntos.length ===
                        0
                    ) {

                        documentos.innerHTML = `
                            <div class="text-muted small">
                                No existen documentos adjuntos.
                            </div>
                        `;

                    }
                    else {

                        solicitud.adjuntos
                            .forEach(
                                function(
                                    archivo
                                ) {

                                    const enlace =
                                        document.createElement(
                                            "a"
                                        );


                                    enlace.className =
                                        "adq-file-item text-decoration-none";


                                    enlace.href =
                                        archivo.rutaArchivo;


                                    enlace.target =
                                        "_blank";


                                    enlace.rel =
                                        "noopener noreferrer";

                                    if (
                                        !tienePermisoAbacAdq(
                                            "puedeDescargar"
                                        )
                                    ) {

                                        enlace.classList.add(
                                            "disabled"
                                        );


                                        enlace.removeAttribute(
                                            "href"
                                        );


                                        enlace.setAttribute(
                                            "aria-disabled",
                                            "true"
                                        );


                                        enlace.style.cursor =
                                            "not-allowed";


                                        enlace.title =
                                            "No tienes permiso para descargar archivos.";
                                    }


                                    enlace.innerHTML = `
                                        <div class="adq-file-item-main">

                                            <div class="adq-file-item-icon">

                                                <i class="bi bi-file-earmark"></i>

                                            </div>

                                            <div class="adq-file-item-info">

                                                <strong>
                                                    ${escapeHtmlAdq(
                                        archivo.nombreOriginal
                                    )}
                                                </strong>

                                                <span>
                                                    Abrir documento
                                                </span>

                                            </div>

                                        </div>
                                    `;


                                    documentos.appendChild(
                                        enlace
                                    );

                                }
                            );

                    }

                    // =========================================================
                    // INFORMACIÓN DE SOLICITUD DE PAGO
                    // =========================================================

                    if (
                        Number(
                            solicitud.estatusId
                            ??
                            0
                        ) >=
                        10
                    ) {

                        seccionDatosPagoDetalleAdq
                            ?.classList
                            .remove(
                                "d-none"
                            );


                        await cargarDatosPagoDetalleAdq(
                            solicitud.id
                        );

                    }
                    else {

                        seccionDatosPagoDetalleAdq
                            ?.classList
                            .add(
                                "d-none"
                            );
                    }

                    // =========================================================
                    // ACCIONES DISPONIBLES DESDE EL DETALLE
                    // =========================================================

                    /*
                     * IMPORTANTE:
                     *
                     * El Administrador tiene acceso total mediante ABAC,
                     * pero las acciones siguen dependiendo del estado
                     * actual de la solicitud.
                     *
                     * No se deben mostrar acciones incompatibles con
                     * el flujo solamente por ser Administrador.
                     */

                    btnEditarDesdeDetalle
                        ?.classList.add(
                            "d-none"
                        );


                    btnCancelarDesdeDetalle
                        ?.classList.add(
                            "d-none"
                        );


                    btnEnviarDesdeDetalle
                        ?.classList.add(
                            "d-none"
                        );


                    btnGenerarSolicitudPagoDesdeDetalle
                        ?.classList.add(
                            "d-none"
                        );

                    btnGenerarSolicitudPagoAdq
                        ?.classList.add(
                            "d-none"
                        );


                    /*
                     * Borrador:
                     * editar + cancelar + enviar.
                     */

                    if (
                        solicitud.estatusId ===
                        1
                    ) {

                        btnEditarDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );

                        btnCancelarDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );

                        btnEnviarDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );
                    }


                    /*
                     * Pendiente del gerente:
                     * editar + cancelar.
                     */
                    else if (
                        solicitud.estatusId ===
                        2
                    ) {

                        btnEditarDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );

                        btnCancelarDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );
                    }


                    /*
                     * Gerente aprobó y llegó a Adquisiciones.
                     */
                    else if (
                        solicitud.estatusId ===
                        3
                    ) {

                        btnCancelarDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );
                    }


                    /*
 * Aprobación presupuestal completada.
 */
                    else if (
                        solicitud.estatusId ===
                        13
                    ) {

                        btnGenerarSolicitudPagoDesdeDetalle
                            ?.classList.remove(
                                "d-none"
                            );


                        if (
                            solicitud.pdfSolicitudPagoGenerado
                        ) {

                            btnGenerarSolicitudPagoDesdeDetalle.innerHTML = `
                        <i class="bi bi-download me-1"></i>
                        Descargar Solicitud de Pago
                    `;

                            aplicarBloqueoPermisoAdq(
                                btnGenerarSolicitudPagoDesdeDetalle,
                                "puedeDescargar"
                            );


                            btnGenerarSolicitudPagoDesdeDetalle.title =
                                btnGenerarSolicitudPagoDesdeDetalle.disabled
                                    ? "No tienes permiso para descargar archivos."
                                    : "Descargar Solicitud de Pago";
                        }
                        else {

                            btnGenerarSolicitudPagoDesdeDetalle.innerHTML = `
        <i class="bi bi-file-earmark-pdf me-1"></i>
        Generar Solicitud de Pago
    `;


                            if (
                                !puedeGestionarSolicitudPagoAdq()
                            ) {

                                btnGenerarSolicitudPagoDesdeDetalle.disabled =
                                    true;


                                let contenedor =
                                    btnGenerarSolicitudPagoDesdeDetalle.closest(
                                        ".adq-permiso-tooltip"
                                    );


                                if (!contenedor) {

                                    contenedor =
                                        document.createElement(
                                            "span"
                                        );


                                    contenedor.className =
                                        "adq-permiso-tooltip d-inline-block";


                                    btnGenerarSolicitudPagoDesdeDetalle
                                        .parentNode
                                        ?.insertBefore(
                                            contenedor,
                                            btnGenerarSolicitudPagoDesdeDetalle
                                        );


                                    contenedor.appendChild(
                                        btnGenerarSolicitudPagoDesdeDetalle
                                    );
                                }


                                contenedor.setAttribute(
                                    "tabindex",
                                    "0"
                                );


                                contenedor.setAttribute(
                                    "data-bs-toggle",
                                    "tooltip"
                                );


                                contenedor.setAttribute(
                                    "data-bs-placement",
                                    "top"
                                );


                                contenedor.setAttribute(
                                    "title",
                                    "Opción bloqueada. Necesitas el permiso de Crear o Editar."
                                );


                                btnGenerarSolicitudPagoDesdeDetalle.style.pointerEvents =
                                    "none";


                                bootstrap.Tooltip
                                    .getOrCreateInstance(
                                        contenedor
                                    );
                            }
                        }
                    }

                    // =========================================================
                    // APLICAR ABAC A ACCIONES DEL DETALLE
                    // =========================================================

                    if (
                        btnEditarDesdeDetalle
                    ) {

                        aplicarBloqueoPermisoAdq(
                            btnEditarDesdeDetalle,
                            "puedeEditar",
                            "Opción bloqueada. No cuentas con el permiso de Editar correspondiente."
                        );
                    }


                    if (
                        btnCancelarDesdeDetalle
                    ) {

                        aplicarBloqueoPermisoAdq(
                            btnCancelarDesdeDetalle,
                            "puedeEliminar",
                            "Opción bloqueada. No cuentas con el permiso de Eliminar correspondiente."
                        );
                    }


                    if (
                        btnEnviarDesdeDetalle
                    ) {

                        aplicarBloqueoPermisoAdq(
                            btnEnviarDesdeDetalle,
                            "puedeCrear",
                            "Opción bloqueada. No cuentas con el permiso de Crear correspondiente."
                        );
                    }


                    // =========================================================
                    // CARGAR DATOS DE SOLICITUD DE PAGO
                    // =========================================================

                    cargarDatosPagoDetalleAdq(
                        Number(
                            solicitud.id
                            ??
                            0
                        )
                    );


                    // =========================================================
                    // CARGAR HISTORIAL PRESUPUESTAL EN EL DETALLE
                    // =========================================================

                    cargarHistorialPresupuestalDetalleAdq(
                        Number(
                            solicitud.id
                            ??
                            0
                        )
                    );


                    // =========================================================
                    // ABRIR MODAL DE DETALLE
                    // =========================================================

                    bootstrap.Modal
                        .getOrCreateInstance(
                            modalVerSolicitudElement
                        )
                        .show();

                }
                catch (
                error
                ) {
                    console.error(
                        error
                    );


                    mostrarAdvertenciaAdq(
                        "No fue posible consultar",
                        error.message
                    );

                }
                finally {
                    boton.disabled =
                        false;
                }
            }
        );

        // =========================================================
        // DETENER ACTUALIZACIÓN DEL CHAT AL CERRAR DETALLE
        // =========================================================

        modalVerSolicitudElement
            ?.addEventListener(
                "hidden.bs.modal",
                function() {

                    if (
                        intervaloSeguimientoAdq
                    ) {

                        clearInterval(
                            intervaloSeguimientoAdq
                        );

                        intervaloSeguimientoAdq =
                            null;

                        limpiarAdjuntosComentarioAdq();


                        if (
                            inputNuevoComentarioAdq
                        ) {
                            inputNuevoComentarioAdq.value =
                                "";
                        }
                    }

                    solicitudDetalleActualAdq =
                        null;

                    if (
                        badgeMensajesPendientesAdq
                    ) {

                        badgeMensajesPendientesAdq
                            .classList
                            .add(
                                "d-none"
                            );

                        badgeMensajesPendientesAdq.textContent =
                            "";
                    }
                }
            );


        // =========================================================
        // EDITAR DESDE DETALLE
        // =========================================================

        btnEditarDesdeDetalle
            ?.addEventListener(
                "click",
                function() {

                    if (
                        !solicitudDetalleActualAdq
                    ) {
                        return;
                    }


                    const id =
                        solicitudDetalleActualAdq.id;


                    bootstrap.Modal
                        .getInstance(
                            modalVerSolicitudElement
                        )
                        ?.hide();


                    const botonEditar =
                        document.querySelector(
                            `.btnEditarSolicitudAdq[data-id="${id}"]`
                        );


                    botonEditar?.click();
                }
            );

        // =========================================================
        // CANCELAR DESDE DETALLE
        // =========================================================

        btnCancelarDesdeDetalle
            ?.addEventListener(
                "click",
                function() {

                    if (
                        !solicitudDetalleActualAdq
                    ) {
                        return;
                    }


                    abrirCancelacionSolicitudUsuarioAdq(
                        solicitudDetalleActualAdq.id,
                        solicitudDetalleActualAdq.folio
                    );


                    bootstrap.Modal
                        .getInstance(
                            modalVerSolicitudElement
                        )
                        ?.hide();
                }
            );

        // =========================================================
        // ABRIR CANCELACIÓN DEL SOLICITANTE
        // =========================================================

        function abrirCancelacionSolicitudUsuarioAdq(
            id,
            folio
        ) {

            const modalElement =
                document.getElementById(
                    "modalCancelarSolicitudUsuarioAdq"
                );


            const inputId =
                document.getElementById(
                    "SolicitudCancelarUsuarioId"
                );


            const folioElemento =
                document.getElementById(
                    "folioCancelarSolicitudUsuarioAdq"
                );


            const motivo =
                document.getElementById(
                    "MotivoCancelacionUsuario"
                );


            if (
                !modalElement ||
                !inputId
            ) {
                return;
            }


            inputId.value =
                id;


            if (folioElemento) {
                folioElemento.textContent =
                    folio ?? "";
            }


            if (motivo) {
                motivo.value =
                    "";
            }


            bootstrap.Modal
                .getOrCreateInstance(
                    modalElement
                )
                .show();
        }

        // =========================================================
        // CANCELAR DESDE MIS SOLICITUDES
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnCancelarSolicitudUsuarioAdq"
                    );


                if (!boton) {
                    return;
                }


                abrirCancelacionSolicitudUsuarioAdq(
                    boton.dataset.id,
                    boton.dataset.folio
                );
            }
        );

        // =========================================================
        // ENVIAR BORRADOR DESDE DETALLE
        // =========================================================

        btnEnviarDesdeDetalle
            ?.addEventListener(
                "click",
                function() {

                    if (
                        !solicitudDetalleActualAdq ||
                        solicitudDetalleActualAdq.estatusId !== 1
                    ) {
                        return;
                    }


                    const id =
                        solicitudDetalleActualAdq.id;


                    bootstrap.Modal
                        .getInstance(
                            modalVerSolicitudElement
                        )
                        ?.hide();


                    const botonEditar =
                        document.querySelector(
                            `.btnEditarSolicitudAdq[data-id="${id}"]`
                        );


                    botonEditar?.click();
                }
            );

        // =========================================================
        // EDITAR SOLICITUD
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnEditarSolicitudAdq"
                    );


                if (!boton) {
                    return;
                }


                try {
                    boton.disabled =
                        true;


                    const solicitud =
                        await obtenerSolicitudAdq(
                            boton.dataset.id
                        );


                    if (
                        solicitud.estatusId !== 1 &&
                        solicitud.estatusId !== 2
                    ) {

                        mostrarAdvertenciaAdq(
                            "Edición no disponible",
                            "La solicitud ya no puede modificarse porque ya fue aprobada por el gerente."
                        );

                        return;
                    }


                    prepararNuevaSolicitudAdq();


                    solicitudEditarId.value =
                        solicitud.id;


                    document.querySelector(
                        '[name="Input.Titulo"]'
                    ).value =
                        solicitud.titulo;

                    const tipoDocumentoSolicitudAdq =
                        solicitud.tipoDocumentoSolicitud
                        ??
                        "Cotizaciones";


                    document.querySelectorAll(
                        '[name="Input.TipoDocumentoSolicitud"]'
                    )
                        .forEach(
                            function(
                                radio
                            ) {

                                radio.checked =
                                    radio.value ===
                                    tipoDocumentoSolicitudAdq;
                            }
                        );


                    document.querySelector(
                        '[name="Input.AreaId"]'
                    ).value =
                        String(
                            solicitud.areaId
                        );


                    document.querySelector(
                        '[name="Input.Descripcion"]'
                    ).value =
                        solicitud.descripcion;


                    document.querySelector(
                        '[name="Input.Justificacion"]'
                    ).value =
                        solicitud.justificacion;


                    limpiarProductosAdq();


                    solicitud.detalles
                        .forEach(
                            function(
                                detalle
                            ) {

                                agregarProductoExistenteAdq(
                                    detalle
                                );

                            }
                        );

                    // =========================================================
                    // CARGAR ARCHIVOS EXISTENTES
                    // =========================================================

                    archivosExistentesAdq =
                        Array.isArray(
                            solicitud.adjuntos
                        )
                            ? solicitud.adjuntos
                                .map(
                                    function(
                                        archivo
                                    ) {

                                        return {
                                            id:
                                                Number(
                                                    archivo.id
                                                ),

                                            nombreOriginal:
                                                archivo.nombreOriginal,

                                            rutaArchivo:
                                                archivo.rutaArchivo,

                                            extension:
                                                archivo.extension,

                                            mimeType:
                                                archivo.mimeType,

                                            tamanoBytes:
                                                Number(
                                                    archivo.tamanoBytes ??
                                                    0
                                                )
                                        };
                                    }
                                )
                            : [];


                    adjuntosEliminarIdsAdq =
                        [];


                    archivosSeleccionadosAdq =
                        [];


                    sincronizarInputArchivosAdq();

                    sincronizarAdjuntosEliminarAdq();

                    renderizarArchivosSeleccionadosAdq();


                    if (tituloModal) {

                        let textoEstado =
                            "";

                        if (solicitud.estatusId === 1) {
                            textoEstado =
                                "Borrador";
                        }
                        else if (solicitud.estatusId === 2) {
                            textoEstado =
                                "Pendiente aprobación gerente";
                        }
                        else if (solicitud.estatusId === 3) {
                            textoEstado =
                                "Solicitud enviada";
                        }


                        tituloModal.innerHTML = `
                            <i class="bi bi-pencil-square me-2"></i>
                            Editar solicitud
                            <small class="d-block mt-1 text-muted">
                                ${escapeHtmlAdq(textoEstado)}
                            </small>
                        `;
                    }


                    btnGuardarCambios
                        ?.classList.remove(
                            "d-none"
                        );

                    if (
                        solicitud.estatusId ===
                        1
                    ) {

                        btnEnviarBorrador
                            ?.classList.remove(
                                "d-none"
                            );
                    }
                    else {

                        btnEnviarBorrador
                            ?.classList.add(
                                "d-none"
                            );
                    }


                    btnGuardarBorrador
                        ?.classList.add(
                            "d-none"
                        );


                    btnEnviar
                        ?.classList.add(
                            "d-none"
                        );


                    actualizarContadorProductosAdq();


                    bootstrap.Modal
                        .getOrCreateInstance(
                            modalNuevaSolicitudElement
                        )
                        .show();

                }
                catch (
                error
                ) {
                    console.error(
                        error
                    );


                    mostrarAdvertenciaAdq(
                        "No fue posible editar",
                        error.message
                    );

                }
                finally {
                    boton.disabled =
                        false;
                }
            }
        );


        function obtenerValorRadioSolicitudPagoAdq(
            nombre
        ) {

            return document
                .querySelector(
                    `[name="${nombre}"]:checked`
                )
                ?.value
                ??
                "";
        }

        btnConfirmarGenerarSolicitudPagoAdq
            ?.addEventListener(
                "click",
                async function() {

                    const solicitudId =
                        Number(
                            solicitudPagoSolicitudIdAdq
                                ?.value
                            ??
                            0
                        );


                    if (
                        solicitudId <=
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud."
                        );

                        return;
                    }


                    const compania =
                        companiaSolicitudPagoAdq
                            ?.value
                            .trim()
                        ??
                        "";


                    const conceptoPago =
                        conceptoSolicitudPagoAdq
                            ?.value
                            .trim()
                        ??
                        "";


                    if (
                        !compania
                    ) {

                        mostrarAdvertenciaAdq(
                            "Datos incompletos",
                            "Debes indicar la compañía."
                        );


                        companiaSolicitudPagoAdq
                            ?.focus();


                        return;
                    }


                    if (
                        !conceptoPago
                    ) {

                        mostrarAdvertenciaAdq(
                            "Datos incompletos",
                            "Debes indicar el concepto de pago."
                        );


                        conceptoSolicitudPagoAdq
                            ?.focus();


                        return;
                    }


                    // =====================================================
                    // VALIDAR PLAN DE PAGOS
                    // =====================================================

                    let parcialidades;

                    try {
                        parcialidades =
                            obtenerParcialidadesValidasAdq();
                    }
                    catch (error) {
                        mostrarAdvertenciaAdq(
                            "Distribución de pagos incompleta",
                            error.message
                        );

                        return;
                    }


                    const payload =
                    {
                        solicitudId,

                        compania,

                        moneda:
                            obtenerValorRadioSolicitudPagoAdq(
                                "monedaSolicitudPagoAdq"
                            ),

                        formaPago:
                            obtenerValorRadioSolicitudPagoAdq(
                                "formaPagoSolicitudPagoAdq"
                            ),

                        conceptoPago,

                        banco:
                            bancoSolicitudPagoAdq
                                ?.value
                                .trim()
                            ??
                            "",

                        cuenta:
                            cuentaSolicitudPagoAdq
                                ?.value
                                .trim()
                            ??
                            "",

                        clabeInterbancaria:
                            clabeSolicitudPagoAdq
                                ?.value
                                .trim()
                            ??
                            "",

                        comprobanteAdjunto:
                            Boolean(
                                comprobanteAdjuntoSolicitudPagoAdq
                                    ?.checked
                            ),

                        retencionIva:
                            Number(
                                retencionIvaSolicitudPagoAdq
                                    ?.value
                                ??
                                0
                            ),

                        retencionIsr:
                            Number(
                                retencionIsrSolicitudPagoAdq
                                    ?.value
                                ??
                                0
                            ),

                        otrosImpuestos:
                            Number(
                                otrosImpuestosSolicitudPagoAdq
                                    ?.value
                                ??
                                0
                            ),


                        otrosServicios:
                            Number(
                                otrosServiciosSolicitudPagoAdq
                                    ?.value
                                ?? 0
                            ),

                        // HU#1 - Plan de pagos
                        parcialidades: parcialidades

                    };


                    // =====================================================
                    // CONFIRMACIÓN
                    // =====================================================

                    const confirmado =
                        await confirmarAccionAdq(
                            {
                                titulo:
                                    "Finalizar cotización",

                                mensaje:
                                    `
                            <p class="mb-3">
                                La información de la Solicitud de Pago será registrada
                                y la cotización seleccionada quedará finalizada.
                            </p>

                            <div class="alert alert-warning mb-0">

                                <div class="d-flex gap-2">

                                    <i class="bi bi-exclamation-triangle-fill"></i>

                                    <div>
                                        Después de finalizar esta etapa ya no podrás
                                        cambiar el proveedor desde la fase de cotización.
                                        Esta información será la que revisarán los
                                        aprobadores presupuestales.
                                    </div>

                                </div>

                            </div>
                            `,

                                textoConfirmar:
                                    "Finalizar cotización",

                                textoCancelar:
                                    "Regresar",

                                tipo:
                                    "success",

                                icono:
                                    "bi-check2-circle"
                            }
                        );


                    if (
                        !confirmado
                    ) {
                        return;
                    }


                    try {

                        btnConfirmarGenerarSolicitudPagoAdq
                            .disabled =
                            true;


                        btnConfirmarGenerarSolicitudPagoAdq
                            .innerHTML = `
                        <span class="spinner-border spinner-border-sm me-2"></span>
                        Finalizando...
                    `;


                        const response =
                            await fetch(
                                `${window.location.pathname}?handler=FinalizarCotizacionSolicitudPago`,
                                {
                                    method:
                                        "POST",

                                    headers:
                                    {
                                        "Content-Type":
                                            "application/json",

                                        "RequestVerificationToken":
                                            document.querySelector(
                                                'input[name="__RequestVerificationToken"]'
                                            )?.value
                                            ??
                                            "",

                                        "X-Requested-With":
                                            "XMLHttpRequest"
                                    },

                                    body:
                                        JSON.stringify(
                                            payload
                                        )
                                }
                            );


                        const resultado =
                            await response.json();


                        if (
                            !response.ok
                            ||
                            !resultado?.success
                        ) {

                            throw new Error(
                                resultado?.message
                                ??
                                "No fue posible finalizar la cotización."
                            );
                        }


                        bootstrap.Modal
                            .getInstance(
                                modalSolicitudPagoElementAdq
                            )
                            ?.hide();


                        mostrarAdvertenciaAdq(
                            "Cotización finalizada",
                            resultado.message
                            ??
                            "La Solicitud de Pago fue registrada correctamente."
                        );


                        setTimeout(
                            function() {

                                window.location.reload();

                            },
                            900
                        );

                    }
                    catch (
                    error
                    ) {

                        console.error(
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible finalizar",
                            error?.message
                            ??
                            "Ocurrió un error al guardar la Solicitud de Pago."
                        );

                    }
                    finally {

                        btnConfirmarGenerarSolicitudPagoAdq
                            .disabled =
                            false;


                        btnConfirmarGenerarSolicitudPagoAdq
                            .innerHTML = `
                        <i class="bi bi-check2-circle me-1"></i>
                        Finalizar cotización
                    `;
                    }
                }
            );

        // =========================================================
        // FILTROS + PAGINACIÓN - SOLICITUDES
        // =========================================================

        function aplicarFiltros(
            reiniciarPagina = true
        ) {

            const texto =
                filtroBusqueda
                    ?.value
                    .trim()
                    .toLowerCase() ??
                "";


            const estatus =
                filtroEstatus
                    ?.value ??
                "";


            const filas =
                Array.from(
                    document.querySelectorAll(
                        "#tablaSolicitudesAdq .adq-solicitud-row"
                    )
                );


            const filasFiltradas =
                filas.filter(
                    function(
                        fila
                    ) {

                        const folio =
                            fila.dataset.folio ??
                            "";

                        const titulo =
                            fila.dataset.titulo ??
                            "";

                        const area =
                            fila.dataset.area ??
                            "";

                        const filaEstatus =
                            fila.dataset.estatus ??
                            "";


                        const coincideTexto =
                            !texto ||
                            folio.includes(
                                texto
                            ) ||
                            titulo.includes(
                                texto
                            ) ||
                            area.includes(
                                texto
                            );


                        const coincideEstatus =
                            !estatus ||
                            filaEstatus ===
                            estatus;


                        return (
                            coincideTexto &&
                            coincideEstatus
                        );
                    }
                );


            if (
                reiniciarPagina
            ) {
                paginaActualAdq =
                    1;
            }


            renderizarPaginaSolicitudesAdq(
                filas,
                filasFiltradas
            );
        }

        // =========================================================
        // RENDERIZAR PÁGINA DE SOLICITUDES
        // =========================================================

        function renderizarPaginaSolicitudesAdq(
            todasLasFilas,
            filasFiltradas
        ) {

            /*
             * Primero ocultamos absolutamente
             * todas las filas.
             */
            todasLasFilas
                .forEach(
                    function(
                        fila
                    ) {

                        fila.classList.add(
                            "d-none"
                        );
                    }
                );


            const totalRegistros =
                filasFiltradas.length;


            const totalPaginas =
                Math.max(
                    1,
                    Math.ceil(
                        totalRegistros /
                        registrosPorPaginaAdq
                    )
                );


            /*
             * Evitamos quedar en una página
             * que ya no exista después de filtrar.
             */
            if (
                paginaActualAdq >
                totalPaginas
            ) {

                paginaActualAdq =
                    totalPaginas;
            }


            const inicio =
                (
                    paginaActualAdq -
                    1
                ) *
                registrosPorPaginaAdq;


            const fin =
                Math.min(
                    inicio +
                    registrosPorPaginaAdq,
                    totalRegistros
                );


            /*
             * Mostramos únicamente los registros
             * correspondientes a la página.
             */
            filasFiltradas
                .slice(
                    inicio,
                    fin
                )
                .forEach(
                    function(
                        fila
                    ) {

                        fila.classList.remove(
                            "d-none"
                        );
                    }
                );


            actualizarInformacionPaginacionAdq(
                inicio,
                fin,
                totalRegistros
            );


            renderizarControlesPaginacionAdq(
                totalPaginas,
                totalRegistros
            );
        }

        // =========================================================
        // INFORMACIÓN DE PAGINACIÓN
        // =========================================================

        function actualizarInformacionPaginacionAdq(
            inicio,
            fin,
            total
        ) {

            if (
                paginaInicio
            ) {

                paginaInicio.textContent =
                    total === 0
                        ? "0"
                        : String(
                            inicio + 1
                        );
            }


            if (
                paginaFin
            ) {

                paginaFin.textContent =
                    String(
                        fin
                    );
            }


            if (
                paginaTotal
            ) {

                paginaTotal.textContent =
                    String(
                        total
                    );
            }
        }

        // =========================================================
        // CONTROLES DE PAGINACIÓN
        // =========================================================

        function renderizarControlesPaginacionAdq(
            totalPaginas,
            totalRegistros
        ) {

            if (
                !paginacionLista ||
                !paginacionContenedor
            ) {
                return;
            }


            paginacionLista.innerHTML =
                "";


            /*
             * Si no existen registros,
             * ocultamos completamente el paginador.
             */
            if (
                totalRegistros === 0
            ) {

                paginacionContenedor
                    .classList
                    .add(
                        "d-none"
                    );

                return;
            }


            paginacionContenedor
                .classList
                .remove(
                    "d-none"
                );


            // =====================================================
            // ANTERIOR
            // =====================================================

            crearBotonPaginacionAdq(
                "Anterior",
                paginaActualAdq - 1,
                paginaActualAdq === 1,
                false
            );


            // =====================================================
            // NÚMEROS
            // =====================================================

            for (
                let pagina = 1;
                pagina <= totalPaginas;
                pagina++
            ) {

                crearBotonPaginacionAdq(
                    String(
                        pagina
                    ),
                    pagina,
                    false,
                    pagina === paginaActualAdq
                );
            }


            // =====================================================
            // SIGUIENTE
            // =====================================================

            crearBotonPaginacionAdq(
                "Siguiente",
                paginaActualAdq + 1,
                paginaActualAdq ===
                totalPaginas,
                false
            );
        }

        // =========================================================
        // CREAR BOTÓN DE PAGINACIÓN
        // =========================================================

        function crearBotonPaginacionAdq(
            texto,
            pagina,
            deshabilitado,
            activo
        ) {

            if (
                !paginacionLista
            ) {
                return;
            }


            const item =
                document.createElement(
                    "li"
                );


            item.className =
                "page-item";


            if (
                deshabilitado
            ) {

                item.classList.add(
                    "disabled"
                );
            }


            if (
                activo
            ) {

                item.classList.add(
                    "active"
                );
            }


            const boton =
                document.createElement(
                    "button"
                );


            boton.type =
                "button";


            boton.className =
                "page-link";


            boton.textContent =
                texto;


            boton.disabled =
                deshabilitado;


            boton.addEventListener(
                "click",
                function() {

                    if (
                        deshabilitado
                    ) {
                        return;
                    }


                    paginaActualAdq =
                        pagina;


                    aplicarFiltros(
                        false
                    );


                    /*
                     * Regresamos suavemente
                     * al inicio de la tabla.
                     */
                    document
                        .getElementById(
                            "tablaSolicitudesAdq"
                        )
                        ?.scrollIntoView({
                            behavior:
                                "smooth",

                            block:
                                "start"
                        });
                }
            );


            item.appendChild(
                boton
            );


            paginacionLista.appendChild(
                item
            );
        }


        filtroBusqueda
            ?.addEventListener(
                "input",
                function() {

                    aplicarFiltros(
                        true
                    );
                }
            );


        filtroEstatus
            ?.addEventListener(
                "change",
                function() {

                    aplicarFiltros(
                        true
                    );
                }
            );


        btnLimpiarFiltros
            ?.addEventListener(
                "click",
                function() {

                    if (
                        filtroBusqueda
                    ) {

                        filtroBusqueda.value =
                            "";

                    }


                    if (
                        filtroEstatus
                    ) {

                        filtroEstatus.value =
                            "";

                    }

                    paginaActualAdq =
                        1;


                    aplicarFiltros(
                        true
                    );
                }
            );


        // =========================================================
        // EVITAR DOBLE SUBMIT
        // =========================================================

        formulario
            ?.addEventListener(
                "submit",
                function() {

                    sincronizarInputArchivosAdq();

                    renumerarProductosAdq();


                    setTimeout(
                        function() {

                            const botones =
                                formulario.querySelectorAll(
                                    'button[type="submit"]'
                                );


                            botones.forEach(
                                function(
                                    boton
                                ) {

                                    boton.disabled =
                                        true;

                                }
                            );

                        },
                        0
                    );
                }
            );

        // =========================================================
        // ACCIONES DE ADQUISICIONES
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnAccionAdquisiciones"
                    );


                if (!boton) {
                    return;
                }


                const id =
                    boton.dataset.id;

                const folio =
                    boton.dataset.folio ??
                    "";

                const accion =
                    boton.dataset.accion;


                const inputId =
                    document.getElementById(
                        "SolicitudAdquisicionesId"
                    );


                const titulo =
                    document.getElementById(
                        "tituloAccionAdquisiciones"
                    );


                const folioElemento =
                    document.getElementById(
                        "folioAccionAdquisiciones"
                    );


                const mensaje =
                    document.getElementById(
                        "mensajeAccionAdquisiciones"
                    );


                const comentario =
                    document.getElementById(
                        "ComentarioAdquisiciones"
                    );


                const labelComentario =
                    document.getElementById(
                        "labelComentarioAdquisiciones"
                    );


                const ayudaComentario =
                    document.getElementById(
                        "ayudaComentarioAdquisiciones"
                    );


                const btnAprobar =
                    document.getElementById(
                        "btnAprobarAdquisiciones"
                    );


                const btnCancelar =
                    document.getElementById(
                        "btnCancelarAdquisiciones"
                    );


                inputId.value =
                    id;


                folioElemento.textContent =
                    folio;


                comentario.value =
                    "";


                if (
                    accion ===
                    "aprobar"
                ) {
                    titulo.textContent =
                        "Aprobar solicitud";


                    mensaje.className =
                        "alert alert-success mb-3";


                    mensaje.innerHTML = `
                        <i class="bi bi-check-circle me-1"></i>

                        La solicitud será aprobada por el área
                        de Adquisiciones.
                    `;


                    labelComentario.textContent =
                        "Comentario (opcional)";


                    ayudaComentario.textContent =
                        "Puedes registrar una observación de la revisión.";


                    comentario.required =
                        false;


                    btnAprobar.classList.remove(
                        "d-none"
                    );


                    btnCancelar.classList.add(
                        "d-none"
                    );
                }
                else {
                    titulo.textContent =
                        "Cancelar solicitud";


                    mensaje.className =
                        "alert alert-danger mb-3";


                    mensaje.innerHTML = `
                        <i class="bi bi-exclamation-triangle me-1"></i>

                        La solicitud será cancelada
                        y no continuará con el proceso de compra.
                    `;


                    labelComentario.textContent =
                        "Motivo de cancelación";


                    ayudaComentario.textContent =
                        "Este campo es obligatorio.";


                    comentario.required =
                        true;


                    btnCancelar.classList.remove(
                        "d-none"
                    );


                    btnAprobar.classList.add(
                        "d-none"
                    );
                }


                bootstrap.Modal
                    .getOrCreateInstance(
                        document.getElementById(
                            "modalAccionAdquisiciones"
                        )
                    )
                    .show();

            }
        );


        // =========================================================
        // ASIGNAR AGENTE
        // =========================================================

    // =========================================================
    // HU6 / HU8 - ASIGNAR AGENTE DE COMPRAS
    // =========================================================

    const selectorAgenteHu8Adq =
        document.getElementById(
            "usuarioAsignadoHu8Adq"
        );

    const modalAsignacionHu8Adq =
        document.getElementById(
            "modalAsignarAdquisiciones"
        );

    const opcionesOriginalesHu6Adq =
        selectorAgenteHu8Adq
            ? Array.from(
                selectorAgenteHu8Adq.options
            ).map(opcion => opcion.cloneNode(true))
            : [];

    let secuenciaCargaAgentesHu8Adq = 0;

    // =========================================================
    // ABRIR MODAL DE ASIGNACIÓN
    // =========================================================

    document.addEventListener(
        "click",
        function(event) {

            const boton =
                event.target.closest(
                    ".btnAsignarAdquisiciones"
                );

            if (!boton) {
                return;
            }

            document.getElementById(
                "SolicitudAsignarAdqId"
            ).value =
                boton.dataset.id;

            document.getElementById(
                "folioAsignarAdq"
            ).textContent =
                boton.dataset.folio ?? "";

            if (modalAsignacionHu8Adq) {

                bootstrap.Modal
                    .getOrCreateInstance(
                        modalAsignacionHu8Adq
                    )
                    .show();
            }
        }
    );

    // =========================================================
    // HU8 - CATÁLOGO DINÁMICO DE AGENTES DE COMPRAS
    // =========================================================

    if (
        selectorAgenteHu8Adq &&
        modalAsignacionHu8Adq
    ) {

        modalAsignacionHu8Adq.addEventListener(
            "show.bs.modal",
            async function() {

                const secuencia =
                    ++secuenciaCargaAgentesHu8Adq;

                const solicitudId = Number(
                    document.getElementById(
                        "SolicitudAsignarAdqId"
                    )?.value ?? 0
                );

                const formulario =
                    selectorAgenteHu8Adq.closest("form");

                const botonGuardar =
                    formulario?.querySelector(
                        'button[type="submit"]'
                    );

                selectorAgenteHu8Adq.disabled = true;

                if (botonGuardar) {
                    botonGuardar.disabled = true;
                }

                selectorAgenteHu8Adq.replaceChildren(
                    new Option("Cargando agentes...", "")
                );

                try {

                    if (solicitudId <= 0) {

                        throw new Error(
                            "No se identificó la solicitud."
                        );
                    }

                    const respuesta = await fetch(
                        `/ERP/Adquisiciones?handler=AgentesAsignacionHu8&solicitudId=${encodeURIComponent(solicitudId)}`,
                        {
                            method: "GET",

                            cache: "no-store",

                            headers: {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );

                    if (!respuesta.ok) {

                        throw new Error(
                            "No fue posible consultar los agentes autorizados."
                        );
                    }

                    const datos =
                        await respuesta.json();

                    // Evitar aplicar respuestas de una
                    // solicitud abierta anteriormente.

                    if (
                        secuencia !==
                        secuenciaCargaAgentesHu8Adq
                    ) {
                        return;
                    }

                    // =============================================
                    // HU6 - CONSERVAR CATÁLOGO ORIGINAL
                    // =============================================

                    if (
                        datos.versionFlujo === 0 &&
                        datos.usarCatalogoAnterior === true
                    ) {

                        selectorAgenteHu8Adq.replaceChildren(
                            ...opcionesOriginalesHu6Adq.map(
                                opcion =>
                                    opcion.cloneNode(true)
                            )
                        );

                        // Conservar selección automática HU6.

                        const candidatos =
                            Array.from(
                                selectorAgenteHu8Adq.options
                            ).filter(
                                opcion =>
                                    opcion.value &&
                                    !opcion.disabled
                            );

                        selectorAgenteHu8Adq.value =
                            candidatos.length === 1
                                ? candidatos[0].value
                                : "";
                    }

                    // =============================================
                    // HU8 - ADMINISTRADORES CENTRALES
                    // =============================================

                    else if (
                        datos.versionFlujo === 8 &&
                        Array.isArray(datos.agentes)
                    ) {

                        selectorAgenteHu8Adq.replaceChildren(
                            new Option("Selecciona...", "")
                        );

                        datos.agentes.forEach(agente => {

                            const texto =
                                agente.correo
                                    ? `${agente.nombre} (${agente.correo})`
                                    : agente.nombre;

                            selectorAgenteHu8Adq.add(
                                new Option(
                                    texto,
                                    agente.id
                                )
                            );
                        });

                        selectorAgenteHu8Adq.value = "";
                    }

                    else {

                        throw new Error(
                            "No se pudo identificar el catálogo autorizado."
                        );
                    }

                    const agentesDisponibles =
                        Array.from(
                            selectorAgenteHu8Adq.options
                        ).filter(
                            opcion =>
                                opcion.value &&
                                !opcion.disabled
                        );

                    selectorAgenteHu8Adq.disabled =
                        agentesDisponibles.length === 0;

                    if (botonGuardar) {

                        botonGuardar.disabled =
                            selectorAgenteHu8Adq.disabled ||
                            !tienePermisoAbacAdq("puedeEditar");
                    }

                }
                catch (error) {

                    if (
                        secuencia !==
                        secuenciaCargaAgentesHu8Adq
                    ) {
                        return;
                    }

                    console.error(
                        "HU8 - Error cargando agentes:",
                        error
                    );

                    selectorAgenteHu8Adq.replaceChildren(
                        new Option(
                            "No hay agentes disponibles",
                            ""
                        )
                    );

                    selectorAgenteHu8Adq.disabled = true;

                    if (botonGuardar) {

                        botonGuardar.disabled = true;
                    }
                }
            }
        );

        modalAsignacionHu8Adq.addEventListener(
            "hidden.bs.modal",
            function() {

                ++secuenciaCargaAgentesHu8Adq;
            }
        );
    }

        // =========================================================
        // ENVIAR MENSAJE DEL CHAT
        // =========================================================

        // =========================================================
        // ENVIAR MENSAJE DEL CHAT
        // =========================================================

        btnEnviarComentarioAdq
            ?.addEventListener(
                "click",
                async function() {

                    const solicitudId =
                        Number(
                            inputSolicitudComentarioAdq
                                ?.value
                            ??
                            0
                        );


                    const comentario =
                        inputNuevoComentarioAdq
                            ?.value
                            .trim()
                        ??
                        "";


                    if (
                        !solicitudId
                    ) {
                        return;
                    }


                    /*
                     * Permitimos:
                     *
                     * mensaje
                     * mensaje + archivo
                     * solo archivo
                     */
                    if (
                        !comentario
                        &&
                        archivosComentarioSeleccionadosAdq.length ===
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Mensaje requerido",
                            "Escribe un mensaje o adjunta al menos un archivo."
                        );


                        inputNuevoComentarioAdq
                            ?.focus();


                        return;
                    }


                    const token =
                        document.querySelector(
                            'input[name="__RequestVerificationToken"]'
                        )
                            ?.value;


                    const datos =
                        new FormData();


                    datos.append(
                        "SolicitudComentarioId",
                        String(
                            solicitudId
                        )
                    );


                    datos.append(
                        "NuevoComentarioAdq",
                        comentario
                    );


                    /*
                     * ASP.NET Core enlazará cada elemento
                     * con:
                     *
                     * List<IFormFile> ArchivosComentarioAdq
                     */
                    archivosComentarioSeleccionadosAdq
                        .forEach(
                            function(
                                archivo
                            ) {

                                datos.append(
                                    "ArchivosComentarioAdq",
                                    archivo,
                                    archivo.name
                                );
                            }
                        );


                    try {

                        btnEnviarComentarioAdq.disabled =
                            true;


                        const contenidoOriginal =
                            btnEnviarComentarioAdq.innerHTML;


                        btnEnviarComentarioAdq.innerHTML = `
                    <span class="spinner-border spinner-border-sm me-1"></span>
                    Enviando...
                `;


                        try {

                            const response =
                                await fetch(
                                    "?handler=AgregarComentarioAdq",
                                    {
                                        method:
                                            "POST",

                                        headers: {
                                            "RequestVerificationToken":
                                                token
                                                ??
                                                ""
                                        },

                                        body:
                                            datos
                                    }
                                );


                            const resultado =
                                await response.json();


                            if (
                                !response.ok
                                ||
                                !resultado.success
                            ) {

                                throw new Error(
                                    resultado.message
                                    ??
                                    "No fue posible enviar el mensaje."
                                );
                            }


                            // ==========================================
                            // LIMPIAR MENSAJE
                            // ==========================================

                            if (
                                inputNuevoComentarioAdq
                            ) {

                                inputNuevoComentarioAdq.value =
                                    "";
                            }


                            // ==========================================
                            // LIMPIAR ARCHIVOS
                            // ==========================================

                            limpiarAdjuntosComentarioAdq();


                            // ==========================================
                            // RECARGAR CHAT
                            // ==========================================

                            await cargarSeguimientoAdq(
                                solicitudId
                            );

                        }
                        finally {

                            btnEnviarComentarioAdq.disabled =
                                false;


                            btnEnviarComentarioAdq.innerHTML =
                                contenidoOriginal;
                        }

                    }
                    catch (
                    error
                    ) {

                        mostrarAdvertenciaAdq(
                            "No fue posible enviar",
                            error.message
                            ??
                            "Ocurrió un error al enviar el mensaje."
                        );
                    }
                }
            );


        // =========================================================
        // HISTORIAL DE APROBACIONES - FILTROS
        // =========================================================

        function aplicarFiltrosHistorialAdq(
            reiniciarPagina = true
        ) {

            const texto =
                filtroHistorialAprobacionesAdq
                    ?.value
                    .trim()
                    .toLowerCase()
                ??
                "";

            const decision =
                filtroDecisionHistorialAdq
                    ?.value
                    .trim()
                    .toLowerCase()
                ??
                "";

            const filas =
                Array.from(
                    document.querySelectorAll(
                        "#tablaHistorialAprobacionesAdq .adq-historial-aprobacion-row"
                    )
                );

            const filasFiltradas =
                filas.filter(
                    function(
                        fila
                    ) {

                        const folio =
                            fila.dataset.folio ??
                            "";

                        const titulo =
                            fila.dataset.titulo ??
                            "";

                        const solicitante =
                            fila.dataset.solicitante ??
                            "";

                        const area =
                            fila.dataset.area ??
                            "";

                        const decisionFila =
                            fila.dataset.decision ??
                            "";

                        const coincideTexto =
                            !texto
                            ||
                            folio.includes(
                                texto
                            )
                            ||
                            titulo.includes(
                                texto
                            )
                            ||
                            solicitante.includes(
                                texto
                            )
                            ||
                            area.includes(
                                texto
                            );

                        const coincideDecision =
                            !decision
                            ||
                            decisionFila ===
                            decision;

                        return (
                            coincideTexto
                            &&
                            coincideDecision
                        );
                    }
                );

            if (
                reiniciarPagina
            ) {

                paginaActualHistorialAdq =
                    1;
            }

            renderizarPaginaHistorialAdq(
                filas,
                filasFiltradas
            );
        }


        // =========================================================
        // HISTORIAL DE APROBACIONES - RENDERIZAR PÁGINA
        // =========================================================

        function renderizarPaginaHistorialAdq(
            todasLasFilas,
            filasFiltradas
        ) {

            todasLasFilas.forEach(
                function(
                    fila
                ) {

                    fila.classList.add(
                        "d-none"
                    );
                }
            );

            const totalRegistros =
                filasFiltradas.length;

            const totalPaginas =
                Math.max(
                    1,
                    Math.ceil(
                        totalRegistros /
                        registrosPorPaginaHistorialAdq
                    )
                );

            if (
                paginaActualHistorialAdq >
                totalPaginas
            ) {

                paginaActualHistorialAdq =
                    totalPaginas;
            }

            const inicio =
                (
                    paginaActualHistorialAdq -
                    1
                )
                *
                registrosPorPaginaHistorialAdq;

            const fin =
                Math.min(
                    inicio +
                    registrosPorPaginaHistorialAdq,
                    totalRegistros
                );

            filasFiltradas
                .slice(
                    inicio,
                    fin
                )
                .forEach(
                    function(
                        fila
                    ) {

                        fila.classList.remove(
                            "d-none"
                        );
                    }
                );

            actualizarInformacionHistorialAdq(
                inicio,
                fin,
                totalRegistros
            );

            renderizarPaginacionHistorialAdq(
                totalPaginas,
                totalRegistros
            );
        }


        // =========================================================
        // HISTORIAL DE APROBACIONES - INFORMACIÓN
        // =========================================================

        function actualizarInformacionHistorialAdq(
            inicio,
            fin,
            total
        ) {

            if (
                historialPaginaInicioAdq
            ) {

                historialPaginaInicioAdq.textContent =
                    total === 0
                        ? "0"
                        : String(
                            inicio + 1
                        );
            }

            if (
                historialPaginaFinAdq
            ) {

                historialPaginaFinAdq.textContent =
                    String(
                        fin
                    );
            }

            if (
                historialPaginaTotalAdq
            ) {

                historialPaginaTotalAdq.textContent =
                    String(
                        total
                    );
            }
        }


        // =========================================================
        // HISTORIAL DE APROBACIONES - PAGINACIÓN
        // =========================================================

        function renderizarPaginacionHistorialAdq(
            totalPaginas,
            totalRegistros
        ) {

            if (
                !listaPaginacionHistorialAdq
                ||
                !paginacionHistorialAdq
            ) {
                return;
            }

            listaPaginacionHistorialAdq.innerHTML =
                "";

            if (
                totalRegistros === 0
            ) {

                paginacionHistorialAdq
                    .classList
                    .add(
                        "d-none"
                    );

                return;
            }

            paginacionHistorialAdq
                .classList
                .remove(
                    "d-none"
                );

            crearBotonPaginacionHistorialAdq(
                "Anterior",
                paginaActualHistorialAdq - 1,
                paginaActualHistorialAdq === 1,
                false
            );

            for (
                let pagina = 1;
                pagina <= totalPaginas;
                pagina++
            ) {

                crearBotonPaginacionHistorialAdq(
                    String(
                        pagina
                    ),
                    pagina,
                    false,
                    pagina ===
                    paginaActualHistorialAdq
                );
            }

            crearBotonPaginacionHistorialAdq(
                "Siguiente",
                paginaActualHistorialAdq + 1,
                paginaActualHistorialAdq ===
                totalPaginas,
                false
            );
        }


        function crearBotonPaginacionHistorialAdq(
            texto,
            pagina,
            deshabilitado = false,
            activo = false
        ) {

            if (
                !listaPaginacionHistorialAdq
            ) {
                return;
            }

            const item =
                document.createElement(
                    "li"
                );

            item.className =
                "page-item";

            if (
                activo
            ) {

                item.classList.add(
                    "active"
                );
            }

            if (
                deshabilitado
            ) {

                item.classList.add(
                    "disabled"
                );
            }

            const boton =
                document.createElement(
                    "button"
                );

            boton.type =
                "button";

            boton.className =
                "page-link";

            boton.textContent =
                texto;

            boton.disabled =
                deshabilitado;

            boton.addEventListener(
                "click",
                function() {

                    if (
                        deshabilitado
                    ) {
                        return;
                    }

                    paginaActualHistorialAdq =
                        pagina;

                    aplicarFiltrosHistorialAdq(
                        false
                    );


                    document
                        .getElementById(
                            "tablaHistorialAprobacionesAdq"
                        )
                        ?.scrollIntoView({
                            behavior:
                                "smooth",

                            block:
                                "start"
                        });
                }
            );

            item.appendChild(
                boton
            );

            listaPaginacionHistorialAdq
                .appendChild(
                    item
                );
        }


        // =========================================================
        // HISTORIAL DE APROBACIONES - EVENTOS
        // =========================================================

        filtroHistorialAprobacionesAdq
            ?.addEventListener(
                "input",
                function() {

                    aplicarFiltrosHistorialAdq(
                        true
                    );
                }
            );

        filtroDecisionHistorialAdq
            ?.addEventListener(
                "change",
                function() {

                    aplicarFiltrosHistorialAdq(
                        true
                    );
                }
            );

        btnLimpiarHistorialAprobacionesAdq
            ?.addEventListener(
                "click",
                function() {

                    if (
                        filtroHistorialAprobacionesAdq
                    ) {

                        filtroHistorialAprobacionesAdq.value =
                            "";
                    }

                    if (
                        filtroDecisionHistorialAdq
                    ) {

                        filtroDecisionHistorialAdq.value =
                            "";
                    }

                    aplicarFiltrosHistorialAdq(
                        true
                    );
                }
            );

        // =========================================================
        // MIS FIRMAS - APROBACIÓN PRESUPUESTAL
        // =========================================================

        const btnMisFirmasAdq =
            document.getElementById(
                "btnMisFirmasAdq"
            );


        const modalMisFirmasElementAdq =
            document.getElementById(
                "modalMisFirmasAdq"
            );


        const modalPinFirmaElementAdq =
            document.getElementById(
                "modalPinFirmaAdq"
            );


        const cargandoMisFirmasAdq =
            document.getElementById(
                "cargandoMisFirmasAdq"
            );


        const contenidoMisFirmasAdq =
            document.getElementById(
                "contenidoMisFirmasAdq"
            );


        const badgeEstadoPinFirmaAdq =
            document.getElementById(
                "badgeEstadoPinFirmaAdq"
            );


        const textoEstadoPinFirmaAdq =
            document.getElementById(
                "textoEstadoPinFirmaAdq"
            );


        const btnConfigurarPinFirmaAdq =
            document.getElementById(
                "btnConfigurarPinFirmaAdq"
            );


        const ultimasFirmasAdq =
            document.getElementById(
                "ultimasFirmasAdq"
            );


        const listaFirmasUsuarioAdq =
            document.getElementById(
                "listaFirmasUsuarioAdq"
            );


        const btnNuevaFirmaAdq =
            document.getElementById(
                "btnNuevaFirmaAdq"
            );


        const btnCancelarNuevaFirmaAdq =
            document.getElementById(
                "btnCancelarNuevaFirmaAdq"
            );


        const seccionNuevaFirmaAdq =
            document.getElementById(
                "seccionNuevaFirmaAdq"
            );


        const nombreFirmaAdq =
            document.getElementById(
                "nombreFirmaAdq"
            );


        const panelFirmaDibujadaAdq =
            document.getElementById(
                "panelFirmaDibujadaAdq"
            );


        const panelFirmaArchivoAdq =
            document.getElementById(
                "panelFirmaArchivoAdq"
            );


        const panelFirmaTipograficaAdq =
            document.getElementById(
                "panelFirmaTipograficaAdq"
            );


        const canvasFirmaAdq =
            document.getElementById(
                "canvasFirmaAdq"
            );


        const btnLimpiarFirmaCanvasAdq =
            document.getElementById(
                "btnLimpiarFirmaCanvasAdq"
            );


        const archivoFirmaAdq =
            document.getElementById(
                "archivoFirmaAdq"
            );


        const previewArchivoFirmaAdq =
            document.getElementById(
                "previewArchivoFirmaAdq"
            );


        const imagenPreviewFirmaAdq =
            document.getElementById(
                "imagenPreviewFirmaAdq"
            );


        const propuestasFirmaTipograficaAdq =
            document.getElementById(
                "propuestasFirmaTipograficaAdq"
            );


        const firmaPredeterminadaAdq =
            document.getElementById(
                "firmaPredeterminadaAdq"
            );


        const btnGuardarFirmaUsuarioAdq =
            document.getElementById(
                "btnGuardarFirmaUsuarioAdq"
            );


        const pinFirmaAdq =
            document.getElementById(
                "pinFirmaAdq"
            );


        const confirmarPinFirmaAdq =
            document.getElementById(
                "confirmarPinFirmaAdq"
            );


        const btnGuardarPinFirmaAdq =
            document.getElementById(
                "btnGuardarPinFirmaAdq"
            );


        let modalMisFirmasAdq =
            null;


        let modalPinFirmaAdq =
            null;


        let tipoFirmaActualAdq =
            "Dibujada";


        let firmaArchivoBase64Adq =
            "";


        let firmaTipograficaBase64Adq =
            "";


        let nombreUsuarioFirmaAdq =
            "";


        let canvasFirmaContextoAdq =
            null;


        let dibujandoFirmaAdq =
            false;


        let firmaCanvasTieneContenidoAdq =
            false;


        // =========================================================
        // TOKEN ANTIFORGERY
        // =========================================================

        function obtenerTokenFirmaAdq() {

            return document.querySelector(
                'input[name="__RequestVerificationToken"]'
            )
                ?.value
                ??
                "";
        }


        // =========================================================
        // ESCAPAR HTML
        // =========================================================

        function escapeHtmlFirmaAdq(
            valor
        ) {

            return String(
                valor
                ??
                ""
            )
                .replaceAll(
                    "&",
                    "&amp;"
                )
                .replaceAll(
                    "<",
                    "&lt;"
                )
                .replaceAll(
                    ">",
                    "&gt;"
                )
                .replaceAll(
                    '"',
                    "&quot;"
                )
                .replaceAll(
                    "'",
                    "&#039;"
                );
        }


        // =========================================================
        // FORMATEAR FECHA
        // =========================================================

        function formatearFechaFirmaAdq(
            valor
        ) {

            if (
                !valor
            ) {
                return "Sin uso";
            }


            const fecha =
                new Date(
                    valor
                );


            if (
                Number.isNaN(
                    fecha.getTime()
                )
            ) {
                return "Sin uso";
            }


            return fecha.toLocaleString(
                "es-MX",
                {
                    dateStyle:
                        "medium",

                    timeStyle:
                        "short"
                }
            );
        }

        async function abrirSolicitudPagoAdq(
            solicitudIdForzado = 0
        ) {

            const solicitudId =
                Number(
                    solicitudIdForzado
                    ||
                    solicitudDetalleActualAdq?.id
                    ||
                    0
                );


            if (
                solicitudId <=
                0
            ) {

                mostrarAdvertenciaAdq(
                    "Solicitud no identificada",
                    "No fue posible identificar la solicitud."
                );

                return;
            }


            if (
                mensajeSolicitudPagoAdq
            ) {

                mensajeSolicitudPagoAdq.textContent =
                    "";

                mensajeSolicitudPagoAdq.classList.add(
                    "d-none"
                );
            }


            try {

                btnGenerarSolicitudPagoAdq.disabled =
                    true;


                const response =
                    await fetch(
                        `${window.location.pathname}?handler=DatosSolicitudPago&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cargar la información de la solicitud de pago."
                    );
                }


                solicitudPagoSolicitudIdAdq.value =
                    String(
                        resultado.solicitudId
                    );


                folioSolicitudPagoAdq.textContent =
                    resultado.folio
                    ??
                    "-";


                areaSolicitudPagoAdq.textContent =
                    resultado.area
                    ??
                    "-";


                proveedorSolicitudPagoAdq.textContent =
                    resultado.proveedor
                    ??
                    "-";


                subtotalSolicitudPagoAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.subtotal
                            ??
                            0
                        )
                    );


                ivaSolicitudPagoAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.iva
                            ??
                            0
                        )
                    );


                totalSolicitudPagoAdq.textContent =
                    formatearMonedaAdq(
                        Number(
                            resultado.total
                            ??
                            0
                        )
                    );


                // =====================================================
                // INICIALIZAR PLAN DE PAGOS
                // =====================================================

                basePagoParcialidadesAdq = {
                    subtotal: Number(resultado.subtotal ?? 0),
                    iva: Number(resultado.iva ?? 0)
                };

                porcentajesParcialidadesAdq = [100];

                const radioPagoUnico = document.querySelector(
                    'input[name="modalidadPagoAdq"][value="Unico"]'
                );

                if (radioPagoUnico) {
                    radioPagoUnico.checked = true;
                }



                companiaSolicitudPagoAdq.value =
                    resultado.compania
                    ??
                    "";


                conceptoSolicitudPagoAdq.value =
                    resultado.conceptoPago
                    ??
                    "";


                bancoSolicitudPagoAdq.value =
                    resultado.banco
                    ??
                    "";


                cuentaSolicitudPagoAdq.value =
                    resultado.cuenta
                    ??
                    "";


                clabeSolicitudPagoAdq.value =
                    resultado.clabeInterbancaria
                    ??
                    "";


                comprobanteAdjuntoSolicitudPagoAdq.checked =
                    Boolean(
                        resultado.comprobanteAdjunto
                    );


                retencionIvaSolicitudPagoAdq.value =
                    Number(
                        resultado.retencionIva
                        ??
                        0
                    );


                retencionIsrSolicitudPagoAdq.value =
                    Number(
                        resultado.retencionIsr
                        ??
                        0
                    );


                otrosImpuestosSolicitudPagoAdq.value =
                    Number(
                        resultado.otrosImpuestos
                        ??
                        0
                    );


                otrosServiciosSolicitudPagoAdq.value =
                    Number(
                        resultado.otrosServicios
                        ??
                        0
                    );


                tipoDocumentoSolicitudPagoAdq.textContent =
                    resultado.tipoDocumento
                    ??
                    "No definido";

                renderizarParcialidadesAdq();

                if (
                    resultado.pdfGenerado
                    &&
                    resultado.descargarUrl
                ) {

                    if (
                        nombreArchivoSolicitudPagoAdq
                    ) {

                        nombreArchivoSolicitudPagoAdq.textContent =
                            resultado.nombreArchivo
                            ??
                            "Solicitud de Pago.pdf";
                    }


                    if (
                        btnDescargarSolicitudPagoAdq
                    ) {

                        if (
                            tienePermisoAbacAdq(
                                "puedeDescargar"
                            )
                        ) {

                            btnDescargarSolicitudPagoAdq.href =
                                resultado.descargarUrl;


                            btnDescargarSolicitudPagoAdq.classList.remove(
                                "disabled"
                            );


                            btnDescargarSolicitudPagoAdq.removeAttribute(
                                "aria-disabled"
                            );
                        }
                        else {

                            btnDescargarSolicitudPagoAdq.removeAttribute(
                                "href"
                            );


                            btnDescargarSolicitudPagoAdq.classList.add(
                                "disabled"
                            );


                            btnDescargarSolicitudPagoAdq.setAttribute(
                                "aria-disabled",
                                "true"
                            );


                            btnDescargarSolicitudPagoAdq.setAttribute(
                                "data-bs-toggle",
                                "tooltip"
                            );


                            btnDescargarSolicitudPagoAdq.setAttribute(
                                "data-bs-placement",
                                "top"
                            );


                            btnDescargarSolicitudPagoAdq.setAttribute(
                                "title",
                                "Opción bloqueada. No cuentas con el permiso de Descargar correspondiente."
                            );


                            bootstrap.Tooltip
                                .getOrCreateInstance(
                                    btnDescargarSolicitudPagoAdq
                                );
                        }
                    }


                    bootstrap.Modal
                        .getInstance(
                            document.getElementById(
                                "modalVerSolicitudAdq"
                            )
                        )
                        ?.hide();


                    bootstrap.Modal
                        .getOrCreateInstance(
                            modalResultadoSolicitudPagoElementAdq
                        )
                        .show();


                    return;
                }


                document
                    .querySelectorAll(
                        '[name="monedaSolicitudPagoAdq"]'
                    )
                    .forEach(
                        function(
                            radio
                        ) {

                            radio.checked =
                                radio.value ===
                                (
                                    resultado.moneda
                                    ??
                                    "Pesos"
                                );
                        }
                    );


                document
                    .querySelectorAll(
                        '[name="formaPagoSolicitudPagoAdq"]'
                    )
                    .forEach(
                        function(
                            radio
                        ) {

                            radio.checked =
                                radio.value ===
                                (
                                    resultado.formaPago
                                    ??
                                    "Transferencia"
                                );
                        }
                    );


                bootstrap.Modal
                    .getInstance(
                        document.getElementById(
                            "modalVerSolicitudAdq"
                        )
                    )
                    ?.hide();


                bootstrap.Modal
                    .getOrCreateInstance(
                        modalSolicitudPagoElementAdq
                    )
                    .show();

            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarAdvertenciaAdq(
                    "No fue posible abrir la solicitud de pago",
                    error?.message
                    ??
                    "Ocurrió un error al consultar la información."
                );

            }
            finally {

                btnGenerarSolicitudPagoAdq.disabled =
                    false;
            }
        }

        // =========================================================
        // GENERAR PDF FINAL DE SOLICITUD DE PAGO
        // =========================================================

        async function generarSolicitudPagoFinalAdq() {

            const solicitudId =
                Number(
                    solicitudDetalleActualAdq?.id
                    ??
                    0
                );


            if (
                solicitudId <=
                0
            ) {

                mostrarAdvertenciaAdq(
                    "Solicitud no identificada",
                    "No fue posible identificar la solicitud."
                );

                return;
            }


            const confirmado =
                await confirmarAccionAdq(
                    {
                        titulo:
                            "Generar Solicitud de Pago",

                        mensaje:
                            `
                    <p class="mb-3">
                        Se generará el PDF final de la Solicitud de Pago.
                    </p>

                    <div class="alert alert-info mb-0">

                        <div class="d-flex gap-2">

                            <i class="bi bi-info-circle-fill"></i>

                            <div>
                                El documento utilizará la información previamente registrada
                                y las firmas requeridas de aprobación presupuestal.
                            </div>

                        </div>

                    </div>
                `,

                        textoConfirmar:
                            "Generar PDF",

                        textoCancelar:
                            "Cancelar",

                        tipo:
                            "success",

                        icono:
                            "bi-file-earmark-pdf"
                    }
                );


            if (
                !confirmado
            ) {
                return;
            }


            try {

                btnGenerarSolicitudPagoDesdeDetalle.disabled =
                    true;


                btnGenerarSolicitudPagoDesdeDetalle.innerHTML = `
            <span class="spinner-border spinner-border-sm me-2"></span>
            Generando...
        `;


                const token =
                    document.querySelector(
                        'input[name="__RequestVerificationToken"]'
                    )?.value
                    ??
                    "";


                const response =
                    await fetch(
                        `${window.location.pathname}?handler=GenerarSolicitudPagoFinal&solicitudId=${encodeURIComponent(
                            solicitudId
                        )}`,
                        {
                            method:
                                "POST",

                            headers:
                            {
                                "RequestVerificationToken":
                                    token,

                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await response.json();


                if (
                    !response.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible generar la Solicitud de Pago."
                    );
                }


                solicitudDetalleActualAdq.pdfSolicitudPagoGenerado =
                    true;


                if (
                    nombreArchivoSolicitudPagoAdq
                ) {

                    nombreArchivoSolicitudPagoAdq.textContent =
                        resultado.nombreArchivo
                        ??
                        "Solicitud de Pago.pdf";
                }


                if (
                    btnDescargarSolicitudPagoAdq
                ) {

                    btnDescargarSolicitudPagoAdq.href =
                        resultado.descargarUrl;

                    btnDescargarSolicitudPagoAdq.classList.remove(
                        "disabled"
                    );

                    btnDescargarSolicitudPagoAdq.removeAttribute(
                        "aria-disabled"
                    );
                }


                bootstrap.Modal
                    .getInstance(
                        document.getElementById(
                            "modalVerSolicitudAdq"
                        )
                    )
                    ?.hide();


                bootstrap.Modal
                    .getOrCreateInstance(
                        modalResultadoSolicitudPagoElementAdq
                    )
                    .show();

            }
            catch (
            error
            ) {

                console.error(
                    "Error al generar Solicitud de Pago:",
                    error
                );


                mostrarAdvertenciaAdq(
                    "No fue posible generar la Solicitud de Pago",
                    error?.message
                    ??
                    "Ocurrió un error al generar el documento."
                );

            }
            finally {

                btnGenerarSolicitudPagoDesdeDetalle.disabled =
                    false;


                if (
                    solicitudDetalleActualAdq
                        ?.pdfSolicitudPagoGenerado
                ) {

                    btnGenerarSolicitudPagoDesdeDetalle.innerHTML = `
                <i class="bi bi-download me-1"></i>
                Descargar Solicitud de Pago
            `;
                }
                else {

                    btnGenerarSolicitudPagoDesdeDetalle.innerHTML = `
                <i class="bi bi-file-earmark-pdf me-1"></i>
                Generar Solicitud de Pago
            `;
                }
            }
        }

        btnGenerarSolicitudPagoDesdeDetalle
            ?.addEventListener(
                "click",
                async function() {

                    const solicitudId =
                        Number(
                            solicitudDetalleActualAdq?.id
                            ??
                            0
                        );


                    if (
                        solicitudId <=
                        0
                    ) {

                        mostrarAdvertenciaAdq(
                            "Solicitud no identificada",
                            "No fue posible identificar la solicitud."
                        );

                        return;
                    }


                    // =============================================
                    // PDF YA GENERADO
                    // =============================================

                    if (
                        solicitudDetalleActualAdq
                            ?.pdfSolicitudPagoGenerado
                    ) {

                        window.location.href =
                            `${window.location.pathname}?handler=DescargarSolicitudPago&solicitudId=${encodeURIComponent(
                                solicitudId
                            )}`;

                        return;
                    }


                    // =============================================
                    // GENERAR PDF FINAL
                    // =============================================

                    await generarSolicitudPagoFinalAdq();

                }
            );


        // =========================================================
        // CARGAR MIS FIRMAS
        // =========================================================

        async function cargarMisFirmasAdq() {

            if (
                !modalMisFirmasElementAdq
            ) {
                return;
            }


            cargandoMisFirmasAdq
                ?.classList
                .remove(
                    "d-none"
                );


            contenidoMisFirmasAdq
                ?.classList
                .add(
                    "d-none"
                );


            try {

                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=MisFirmas`,
                        {
                            method:
                                "GET",

                            headers:
                            {
                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cargar tus firmas."
                    );
                }


                nombreUsuarioFirmaAdq =
                    resultado.nombreUsuario
                    ??
                    "";


                actualizarEstadoPinFirmaAdq(
                    Boolean(
                        resultado.tienePin
                    )
                );


                renderizarFirmasUsuarioAdq(
                    Array.isArray(
                        resultado.firmas
                    )
                        ? resultado.firmas
                        : []
                );


                renderizarUltimasFirmasAdq(
                    Array.isArray(
                        resultado.ultimasFirmas
                    )
                        ? resultado.ultimasFirmas
                        : []
                );
            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarAdvertenciaAdq(
                    "No fue posible cargar tus firmas",
                    error.message
                    ??
                    "Ocurrió un error al consultar tus firmas."
                );
            }
            finally {

                cargandoMisFirmasAdq
                    ?.classList
                    .add(
                        "d-none"
                    );


                contenidoMisFirmasAdq
                    ?.classList
                    .remove(
                        "d-none"
                    );
            }
        }


        function actualizarEstadoPinFirmaAdq(
            tienePin
        ) {

            const btnAyudaCambioPinFirmaAdq =
                document.getElementById(
                    "btnAyudaCambioPinFirmaAdq"
                );


            if (
                badgeEstadoPinFirmaAdq
            ) {

                badgeEstadoPinFirmaAdq.className =
                    tienePin
                        ? "badge text-bg-success"
                        : "badge text-bg-secondary";


                badgeEstadoPinFirmaAdq.textContent =
                    tienePin
                        ? "PIN protegido"
                        : "Sin configurar";
            }


            if (
                textoEstadoPinFirmaAdq
            ) {

                textoEstadoPinFirmaAdq.textContent =
                    tienePin
                        ? "Tu PIN está configurado y protegido. No puede modificarse directamente."
                        : "Configura un PIN antes de utilizar tus firmas en una aprobación.";
            }


            if (
                btnConfigurarPinFirmaAdq
            ) {

                btnConfigurarPinFirmaAdq.disabled =
                    tienePin;


                btnConfigurarPinFirmaAdq.className =
                    tienePin
                        ? "btn btn-outline-secondary"
                        : "btn btn-outline-primary";


                btnConfigurarPinFirmaAdq.innerHTML =
                    tienePin
                        ? `<i class="bi bi-lock-fill me-1"></i> PIN configurado`
                        : `<i class="bi bi-key me-1"></i> Configurar PIN`;
            }


            btnAyudaCambioPinFirmaAdq
                ?.classList
                .toggle(
                    "d-none",
                    !tienePin
                );
        }

        document.getElementById(
            "btnAyudaCambioPinFirmaAdq"
        )
            ?.addEventListener(
                "click",
                function() {

                    mostrarAdvertenciaAdq(
                        "PIN protegido",
                        "Por seguridad, el PIN de firma no puede modificarse directamente. Si necesitas cambiarlo, solicita al administrador del sistema que restablezca tu PIN."
                    );
                }
            );


        // =========================================================
        // RENDERIZAR FIRMAS
        // =========================================================

        function renderizarFirmasUsuarioAdq(
            firmas
        ) {

            if (
                !listaFirmasUsuarioAdq
            ) {
                return;
            }


            if (
                firmas.length ===
                0
            ) {

                listaFirmasUsuarioAdq.innerHTML =
                    `
                <div class="adq-signature-empty">

                    <i class="bi bi-vector-pen"></i>

                    <strong>
                        No tienes firmas registradas
                    </strong>

                    <span>
                        Crea tu primera firma para utilizarla
                        durante las aprobaciones.
                    </span>

                </div>
            `;


                return;
            }


            listaFirmasUsuarioAdq.innerHTML =
                firmas
                    .map(
                        firma =>
                            crearTarjetaFirmaAdq(
                                firma,
                                true
                            )
                    )
                    .join(
                        ""
                    );
        }


        // =========================================================
        // RENDERIZAR ÚLTIMAS 3
        // =========================================================

        function renderizarUltimasFirmasAdq(
            firmas
        ) {

            if (
                !ultimasFirmasAdq
            ) {
                return;
            }


            if (
                firmas.length ===
                0
            ) {

                ultimasFirmasAdq.innerHTML =
                    `
                <div class="adq-signature-empty-small">

                    <i class="bi bi-pen"></i>

                    <span>
                        Aún no tienes firmas utilizadas.
                    </span>

                </div>
            `;


                return;
            }


            ultimasFirmasAdq.innerHTML =
                firmas
                    .slice(
                        0,
                        3
                    )
                    .map(
                        firma =>
                            crearTarjetaFirmaAdq(
                                firma,
                                false
                            )
                    )
                    .join(
                        ""
                    );
        }


        // =========================================================
        // CREAR TARJETA DE FIRMA
        // =========================================================

        function crearTarjetaFirmaAdq(
            firma,
            mostrarAcciones
        ) {

            const predeterminada =
                Boolean(
                    firma.esPredeterminada
                );


            return `
        <div class="adq-signature-card
                    ${predeterminada ? "is-default" : ""}">

            <div class="adq-signature-card-image">

                <img src="${escapeHtmlFirmaAdq(
                firma.rutaArchivo
            )}"
                     alt="Firma ${escapeHtmlFirmaAdq(
                firma.nombreFirma
            )}" />

            </div>


            <div class="d-flex
                        justify-content-between
                        align-items-start
                        gap-2">

                <div>

                    <div class="adq-signature-card-name">
                        ${escapeHtmlFirmaAdq(
                firma.nombreFirma
            )}
                    </div>

                    <div class="adq-signature-card-meta">

                        ${escapeHtmlFirmaAdq(
                firma.tipoFirma
            )}

                        ·

                        ${Number(
                firma.totalUsos
                ??
                0
            )} usos

                    </div>

                </div>


                ${predeterminada
                    ?
                    `
                            <span class="badge text-bg-primary">
                                Predeterminada
                            </span>
                        `
                    :
                    ""
                }

            </div>


            <div class="adq-signature-card-meta">

                Último uso:
                ${escapeHtmlFirmaAdq(
                    formatearFechaFirmaAdq(
                        firma.fechaUltimoUso
                    )
                )}

            </div>


            ${mostrarAcciones
                    ?
                    `
                        <div class="adq-signature-card-actions">

                            ${!predeterminada
                        ?
                        `
                                        <button type="button"
                                                class="btn btn-sm
                                                       btn-outline-primary
                                                       btnPredeterminarFirmaAdq"
                                                data-firma-id="${Number(
                            firma.id
                            ??
                            0
                        )}">

                                            <i class="bi bi-star me-1"></i>

                                            Predeterminada

                                        </button>
                                    `
                        :
                        ""
                    }


                            <button type="button"
                                    class="btn btn-sm
                                           btn-outline-danger
                                           btnEliminarFirmaAdq"
                                    data-firma-id="${Number(
                        firma.id
                        ??
                        0
                    )}">

                                <i class="bi bi-trash me-1"></i>

                                Eliminar

                            </button>

                        </div>
                    `
                    :
                    ""
                }

        </div>
    `;
        }


        // =========================================================
        // ABRIR MODAL MIS FIRMAS
        // =========================================================

        btnMisFirmasAdq
            ?.addEventListener(
                "click",
                async function() {

                    modalMisFirmasAdq =
                        bootstrap.Modal
                            .getOrCreateInstance(
                                modalMisFirmasElementAdq
                            );


                    modalMisFirmasAdq.show();


                    await cargarMisFirmasAdq();
                }
            );


        // =========================================================
        // CONFIGURAR PIN
        // =========================================================

        btnConfigurarPinFirmaAdq
            ?.addEventListener(
                "click",
                function() {

                    if (
                        pinFirmaAdq
                    ) {
                        pinFirmaAdq.value =
                            "";
                    }


                    if (
                        confirmarPinFirmaAdq
                    ) {
                        confirmarPinFirmaAdq.value =
                            "";
                    }


                    modalPinFirmaAdq =
                        bootstrap.Modal
                            .getOrCreateInstance(
                                modalPinFirmaElementAdq
                            );


                    modalPinFirmaAdq.show();


                    setTimeout(
                        function() {

                            pinFirmaAdq
                                ?.focus();
                        },
                        250
                    );
                }
            );


        // =========================================================
        // MOSTRAR / OCULTAR PIN
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const boton =
                    event.target.closest(
                        ".btnVerPinFirmaAdq"
                    );


                if (
                    !boton
                ) {
                    return;
                }


                const targetId =
                    boton.dataset.target
                    ??
                    "";


                const input =
                    document.getElementById(
                        targetId
                    );


                if (
                    !input
                ) {
                    return;
                }


                const mostrar =
                    input.type ===
                    "password";


                input.type =
                    mostrar
                        ? "text"
                        : "password";


                boton.innerHTML =
                    mostrar
                        ? `<i class="bi bi-eye-slash"></i>`
                        : `<i class="bi bi-eye"></i>`;
            }
        );


        // =========================================================
        // GUARDAR PIN
        // =========================================================

        btnGuardarPinFirmaAdq
            ?.addEventListener(
                "click",
                async function() {

                    const pin =
                        pinFirmaAdq
                            ?.value
                            .trim()
                        ??
                        "";


                    const confirmacion =
                        confirmarPinFirmaAdq
                            ?.value
                            .trim()
                        ??
                        "";


                    if (
                        pin.length <
                        4
                        ||
                        pin.length >
                        20
                    ) {

                        mostrarAdvertenciaAdq(
                            "PIN no válido",
                            "El PIN debe contener entre 4 y 20 caracteres."
                        );

                        pinFirmaAdq
                            ?.focus();

                        return;
                    }


                    if (
                        pin !==
                        confirmacion
                    ) {

                        mostrarAdvertenciaAdq(
                            "Los PIN no coinciden",
                            "Verifica la confirmación del PIN."
                        );

                        confirmarPinFirmaAdq
                            ?.focus();

                        return;
                    }


                    const htmlOriginal =
                        btnGuardarPinFirmaAdq.innerHTML;


                    btnGuardarPinFirmaAdq.disabled =
                        true;


                    btnGuardarPinFirmaAdq.innerHTML =
                        `
                    <span class="spinner-border
                                 spinner-border-sm
                                 me-2">
                    </span>

                    Guardando...
                `;


                    try {

                        const token =
                            obtenerTokenFirmaAdq();


                        const respuesta =
                            await fetch(
                                `${window.location.pathname}?handler=ConfigurarPinFirma`,
                                {
                                    method:
                                        "POST",

                                    headers:
                                    {
                                        "Content-Type":
                                            "application/json",

                                        "RequestVerificationToken":
                                            token,

                                        "X-Requested-With":
                                            "XMLHttpRequest"
                                    },

                                    body:
                                        JSON.stringify(
                                            {
                                                pin,

                                                confirmarPin:
                                                    confirmacion
                                            }
                                        )
                                }
                            );


                        const resultado =
                            await respuesta.json();


                        if (
                            !respuesta.ok
                            ||
                            !resultado?.success
                        ) {

                            throw new Error(
                                resultado?.message
                                ??
                                "No fue posible guardar el PIN."
                            );
                        }


                        modalPinFirmaAdq
                            ?.hide();


                        actualizarEstadoPinFirmaAdq(
                            true
                        );


                        mostrarAdvertenciaAdq(
                            "PIN configurado",
                            resultado.message
                            ??
                            "El PIN de firma fue configurado correctamente."
                        );
                    }
                    catch (
                    error
                    ) {

                        console.error(
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible guardar el PIN",
                            error.message
                            ??
                            "Ocurrió un error al configurar el PIN."
                        );
                    }
                    finally {

                        btnGuardarPinFirmaAdq.disabled =
                            false;


                        btnGuardarPinFirmaAdq.innerHTML =
                            htmlOriginal;
                    }
                }
            );


        // =========================================================
        // NUEVA FIRMA
        // =========================================================

        btnNuevaFirmaAdq
            ?.addEventListener(
                "click",
                function() {

                    reiniciarCapturaFirmaAdq();


                    seccionNuevaFirmaAdq
                        ?.classList
                        .remove(
                            "d-none"
                        );


                    setTimeout(
                        function() {

                            inicializarCanvasFirmaAdq();


                            seccionNuevaFirmaAdq
                                ?.scrollIntoView(
                                    {
                                        behavior:
                                            "smooth",

                                        block:
                                            "start"
                                    }
                                );
                        },
                        100
                    );


                    nombreFirmaAdq
                        ?.focus();
                }
            );


        // =========================================================
        // CANCELAR NUEVA FIRMA
        // =========================================================

        btnCancelarNuevaFirmaAdq
            ?.addEventListener(
                "click",
                function() {

                    seccionNuevaFirmaAdq
                        ?.classList
                        .add(
                            "d-none"
                        );


                    reiniciarCapturaFirmaAdq();
                }
            );


        // =========================================================
        // CAMBIAR TIPO DE FIRMA
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const botonTipo =
                    event.target.closest(
                        ".adq-signature-type-card"
                    );


                if (
                    !botonTipo
                ) {
                    return;
                }


                tipoFirmaActualAdq =
                    botonTipo.dataset.tipoFirma
                    ??
                    "Dibujada";


                document.querySelectorAll(
                    ".adq-signature-type-card"
                )
                    .forEach(
                        boton => {

                            boton.classList.toggle(
                                "active",
                                boton ===
                                botonTipo
                            );
                        }
                    );


                panelFirmaDibujadaAdq
                    ?.classList
                    .toggle(
                        "d-none",
                        tipoFirmaActualAdq !==
                        "Dibujada"
                    );


                panelFirmaArchivoAdq
                    ?.classList
                    .toggle(
                        "d-none",
                        tipoFirmaActualAdq !==
                        "Archivo"
                    );


                panelFirmaTipograficaAdq
                    ?.classList
                    .toggle(
                        "d-none",
                        tipoFirmaActualAdq !==
                        "Tipografica"
                    );


                if (
                    tipoFirmaActualAdq ===
                    "Dibujada"
                ) {

                    setTimeout(
                        inicializarCanvasFirmaAdq,
                        50
                    );
                }


                if (
                    tipoFirmaActualAdq ===
                    "Tipografica"
                ) {

                    generarPropuestasTipograficasAdq();
                }
            }
        );


        // =========================================================
        // INICIALIZAR CANVAS
        // =========================================================

        function inicializarCanvasFirmaAdq() {

            if (
                !canvasFirmaAdq
            ) {
                return;
            }


            const rect =
                canvasFirmaAdq
                    .getBoundingClientRect();


            if (
                rect.width <=
                0
            ) {
                return;
            }


            const ratio =
                window.devicePixelRatio
                ||
                1;


            canvasFirmaAdq.width =
                Math.floor(
                    rect.width *
                    ratio
                );


            canvasFirmaAdq.height =
                Math.floor(
                    220 *
                    ratio
                );


            canvasFirmaAdq.style.height =
                "220px";


            canvasFirmaContextoAdq =
                canvasFirmaAdq
                    .getContext(
                        "2d"
                    );


            canvasFirmaContextoAdq.setTransform(
                ratio,
                0,
                0,
                ratio,
                0,
                0
            );


            canvasFirmaContextoAdq.lineWidth =
                2.2;


            canvasFirmaContextoAdq.lineCap =
                "round";


            canvasFirmaContextoAdq.lineJoin =
                "round";


            canvasFirmaContextoAdq.strokeStyle =
                "#111111";


            firmaCanvasTieneContenidoAdq =
                false;
        }


        // =========================================================
        // POSICIÓN DEL CURSOR / TOUCH
        // =========================================================

        function obtenerPuntoCanvasFirmaAdq(
            event
        ) {

            const rect =
                canvasFirmaAdq
                    .getBoundingClientRect();


            return {
                x:
                    event.clientX -
                    rect.left,

                y:
                    event.clientY -
                    rect.top
            };
        }


        // =========================================================
        // DIBUJAR CANVAS
        // =========================================================

        canvasFirmaAdq
            ?.addEventListener(
                "pointerdown",
                function(
                    event
                ) {

                    if (
                        !canvasFirmaContextoAdq
                    ) {
                        return;
                    }


                    dibujandoFirmaAdq =
                        true;


                    firmaCanvasTieneContenidoAdq =
                        true;


                    canvasFirmaAdq
                        .setPointerCapture(
                            event.pointerId
                        );


                    const punto =
                        obtenerPuntoCanvasFirmaAdq(
                            event
                        );


                    canvasFirmaContextoAdq
                        .beginPath();


                    canvasFirmaContextoAdq
                        .moveTo(
                            punto.x,
                            punto.y
                        );
                }
            );


        canvasFirmaAdq
            ?.addEventListener(
                "pointermove",
                function(
                    event
                ) {

                    if (
                        !dibujandoFirmaAdq
                        ||
                        !canvasFirmaContextoAdq
                    ) {
                        return;
                    }


                    const punto =
                        obtenerPuntoCanvasFirmaAdq(
                            event
                        );


                    canvasFirmaContextoAdq
                        .lineTo(
                            punto.x,
                            punto.y
                        );


                    canvasFirmaContextoAdq
                        .stroke();
                }
            );


        function terminarTrazoFirmaAdq() {

            if (
                !dibujandoFirmaAdq
            ) {
                return;
            }


            dibujandoFirmaAdq =
                false;


            canvasFirmaContextoAdq
                ?.closePath();
        }


        canvasFirmaAdq
            ?.addEventListener(
                "pointerup",
                terminarTrazoFirmaAdq
            );


        canvasFirmaAdq
            ?.addEventListener(
                "pointercancel",
                terminarTrazoFirmaAdq
            );


        canvasFirmaAdq
            ?.addEventListener(
                "pointerleave",
                terminarTrazoFirmaAdq
            );


        // =========================================================
        // LIMPIAR CANVAS
        // =========================================================

        btnLimpiarFirmaCanvasAdq
            ?.addEventListener(
                "click",
                function() {

                    if (
                        !canvasFirmaAdq
                        ||
                        !canvasFirmaContextoAdq
                    ) {
                        return;
                    }


                    canvasFirmaContextoAdq
                        .clearRect(
                            0,
                            0,
                            canvasFirmaAdq.width,
                            canvasFirmaAdq.height
                        );


                    firmaCanvasTieneContenidoAdq =
                        false;
                }
            );


        // =========================================================
        // SUBIR PNG
        // =========================================================

        archivoFirmaAdq
            ?.addEventListener(
                "change",
                function() {

                    firmaArchivoBase64Adq =
                        "";


                    previewArchivoFirmaAdq
                        ?.classList
                        .add(
                            "d-none"
                        );


                    if (
                        imagenPreviewFirmaAdq
                    ) {

                        imagenPreviewFirmaAdq.src =
                            "";
                    }


                    const archivo =
                        archivoFirmaAdq.files?.[0];


                    if (
                        !archivo
                    ) {
                        return;
                    }


                    if (
                        archivo.type !==
                        "image/png"
                    ) {

                        mostrarAdvertenciaAdq(
                            "Formato no permitido",
                            "La firma debe cargarse en formato PNG."
                        );


                        archivoFirmaAdq.value =
                            "";

                        return;
                    }


                    if (
                        archivo.size >
                        2 * 1024 * 1024
                    ) {

                        mostrarAdvertenciaAdq(
                            "Archivo demasiado grande",
                            "La firma no puede superar los 2 MB."
                        );


                        archivoFirmaAdq.value =
                            "";

                        return;
                    }


                    const lector =
                        new FileReader();


                    lector.onload =
                        function(
                            event
                        ) {

                            firmaArchivoBase64Adq =
                                event.target?.result
                                ??
                                "";


                            if (
                                imagenPreviewFirmaAdq
                            ) {

                                imagenPreviewFirmaAdq.src =
                                    firmaArchivoBase64Adq;
                            }


                            previewArchivoFirmaAdq
                                ?.classList
                                .remove(
                                    "d-none"
                                );
                        };


                    lector.readAsDataURL(
                        archivo
                    );
                }
            );


        // =========================================================
        // PROPUESTAS TIPOGRÁFICAS
        // =========================================================

        function obtenerVariacionesNombreFirmaAdq() {

            const nombreCompleto =
                nombreUsuarioFirmaAdq
                    .trim();


            if (
                !nombreCompleto
            ) {

                return [
                    "Firma",
                    "Mi firma",
                    "Autorizado"
                ];
            }


            const partes =
                nombreCompleto
                    .split(
                        /\s+/
                    )
                    .filter(
                        Boolean
                    );


            const primerNombre =
                partes[0]
                ??
                nombreCompleto;


            const apellido =
                partes.length >
                    1
                    ? partes[
                    partes.length -
                    1
                    ]
                    : "";


            const iniciales =
                partes
                    .map(
                        parte =>
                            parte.charAt(
                                0
                            )
                                .toUpperCase()
                    )
                    .join(
                        ""
                    );


            const propuestas =
                [
                    nombreCompleto,

                    apellido
                        ? `${primerNombre} ${apellido}`
                        : primerNombre,

                    apellido
                        ? `${primerNombre.charAt(0)}. ${apellido}`
                        : primerNombre,

                    iniciales
                ];


            return [
                ...new Set(
                    propuestas
                        .filter(
                            Boolean
                        )
                )
            ]
                .slice(
                    0,
                    4
                );
        }


        // =========================================================
        // GENERAR PROPUESTAS TIPOGRÁFICAS
        // =========================================================

        function generarPropuestasTipograficasAdq() {

            if (
                !propuestasFirmaTipograficaAdq
            ) {
                return;
            }


            firmaTipograficaBase64Adq =
                "";


            const propuestas =
                obtenerVariacionesNombreFirmaAdq();


            propuestasFirmaTipograficaAdq.innerHTML =
                propuestas
                    .map(
                        (
                            texto,
                            indice
                        ) =>
                            `
                        <button type="button"
                                class="adq-signature-typographic-option"
                                data-texto="${escapeHtmlFirmaAdq(
                                texto
                            )}"
                                data-estilo="${indice}">

                            <span class="adq-signature-typographic-text">
                                ${escapeHtmlFirmaAdq(
                                texto
                            )}
                            </span>

                        </button>
                    `
                    )
                    .join(
                        ""
                    );
        }


        // =========================================================
        // SELECCIONAR FIRMA TIPOGRÁFICA
        // =========================================================

        document.addEventListener(
            "click",
            function(
                event
            ) {

                const opcion =
                    event.target.closest(
                        ".adq-signature-typographic-option"
                    );


                if (
                    !opcion
                ) {
                    return;
                }


                document.querySelectorAll(
                    ".adq-signature-typographic-option"
                )
                    .forEach(
                        item => {

                            item.classList.toggle(
                                "active",
                                item ===
                                opcion
                            );
                        }
                    );


                firmaTipograficaBase64Adq =
                    generarImagenFirmaTipograficaAdq(
                        opcion.dataset.texto
                        ??
                        nombreUsuarioFirmaAdq,
                        Number(
                            opcion.dataset.estilo
                            ??
                            0
                        )
                    );
            }
        );


        // =========================================================
        // CREAR PNG DE FIRMA TIPOGRÁFICA
        // =========================================================

        function generarImagenFirmaTipograficaAdq(
            texto,
            estilo
        ) {

            const canvas =
                document.createElement(
                    "canvas"
                );


            canvas.width =
                1000;


            canvas.height =
                300;


            const contexto =
                canvas.getContext(
                    "2d"
                );


            /*
             * Fondo transparente.
             */

            contexto.clearRect(
                0,
                0,
                canvas.width,
                canvas.height
            );


            const fuentes =
                [
                    "italic 76px cursive",
                    "italic 72px Georgia",
                    "italic 74px 'Times New Roman'",
                    "italic 80px cursive"
                ];


            contexto.font =
                fuentes[
                estilo %
                fuentes.length
                ];


            contexto.fillStyle =
                "#111111";


            contexto.textAlign =
                "center";


            contexto.textBaseline =
                "middle";


            contexto.fillText(
                texto,
                canvas.width /
                2,
                canvas.height /
                2
            );


            return canvas.toDataURL(
                "image/png"
            );
        }


        // =========================================================
        // OBTENER BASE64 DE LA FIRMA ACTUAL
        // =========================================================

        function obtenerFirmaBase64ActualAdq() {

            if (
                tipoFirmaActualAdq ===
                "Dibujada"
            ) {

                if (
                    !firmaCanvasTieneContenidoAdq
                    ||
                    !canvasFirmaAdq
                ) {
                    return "";
                }


                return canvasFirmaAdq.toDataURL(
                    "image/png"
                );
            }


            if (
                tipoFirmaActualAdq ===
                "Archivo"
            ) {

                return firmaArchivoBase64Adq;
            }


            if (
                tipoFirmaActualAdq ===
                "Tipografica"
            ) {

                return firmaTipograficaBase64Adq;
            }


            return "";
        }


        // =========================================================
        // GUARDAR FIRMA
        // =========================================================

        btnGuardarFirmaUsuarioAdq
            ?.addEventListener(
                "click",
                async function() {

                    const nombre =
                        nombreFirmaAdq
                            ?.value
                            .trim()
                        ??
                        "";


                    if (
                        !nombre
                    ) {

                        mostrarAdvertenciaAdq(
                            "Nombre requerido",
                            "Debes indicar un nombre para identificar la firma."
                        );


                        nombreFirmaAdq
                            ?.focus();

                        return;
                    }


                    const firmaBase64 =
                        obtenerFirmaBase64ActualAdq();


                    if (
                        !firmaBase64
                    ) {

                        mostrarAdvertenciaAdq(
                            "Firma requerida",
                            tipoFirmaActualAdq ===
                                "Dibujada"
                                ? "Dibuja tu firma antes de guardarla."
                                : tipoFirmaActualAdq ===
                                    "Archivo"
                                    ? "Selecciona un archivo PNG antes de guardar."
                                    : "Selecciona una propuesta de firma tipográfica."
                        );


                        return;
                    }


                    const htmlOriginal =
                        btnGuardarFirmaUsuarioAdq.innerHTML;


                    btnGuardarFirmaUsuarioAdq.disabled =
                        true;


                    btnGuardarFirmaUsuarioAdq.innerHTML =
                        `
                    <span class="spinner-border
                                 spinner-border-sm
                                 me-2">
                    </span>

                    Guardando...
                `;


                    try {

                        const token =
                            obtenerTokenFirmaAdq();


                        const respuesta =
                            await fetch(
                                `${window.location.pathname}?handler=GuardarFirmaUsuario`,
                                {
                                    method:
                                        "POST",

                                    headers:
                                    {
                                        "Content-Type":
                                            "application/json",

                                        "RequestVerificationToken":
                                            token,

                                        "X-Requested-With":
                                            "XMLHttpRequest"
                                    },

                                    body:
                                        JSON.stringify(
                                            {
                                                nombreFirma:
                                                    nombre,

                                                tipoFirma:
                                                    tipoFirmaActualAdq,

                                                firmaBase64,

                                                esPredeterminada:
                                                    Boolean(
                                                        firmaPredeterminadaAdq
                                                            ?.checked
                                                    )
                                            }
                                        )
                                }
                            );


                        const resultado =
                            await respuesta.json();


                        if (
                            !respuesta.ok
                            ||
                            !resultado?.success
                        ) {

                            throw new Error(
                                resultado?.message
                                ??
                                "No fue posible guardar la firma."
                            );
                        }


                        seccionNuevaFirmaAdq
                            ?.classList
                            .add(
                                "d-none"
                            );


                        reiniciarCapturaFirmaAdq();


                        await cargarMisFirmasAdq();


                        mostrarAdvertenciaAdq(
                            "Firma guardada",
                            resultado.message
                            ??
                            "La firma fue guardada correctamente."
                        );
                    }
                    catch (
                    error
                    ) {

                        console.error(
                            error
                        );


                        mostrarAdvertenciaAdq(
                            "No fue posible guardar la firma",
                            error.message
                            ??
                            "Ocurrió un error al guardar la firma."
                        );
                    }
                    finally {

                        btnGuardarFirmaUsuarioAdq.disabled =
                            false;


                        btnGuardarFirmaUsuarioAdq.innerHTML =
                            htmlOriginal;
                    }
                }
            );


        // =========================================================
        // PREDETERMINAR / ELIMINAR
        // =========================================================

        document.addEventListener(
            "click",
            async function(
                event
            ) {

                const botonPredeterminar =
                    event.target.closest(
                        ".btnPredeterminarFirmaAdq"
                    );


                if (
                    botonPredeterminar
                ) {

                    const firmaId =
                        Number(
                            botonPredeterminar.dataset.firmaId
                            ??
                            0
                        );


                    if (
                        firmaId <=
                        0
                    ) {
                        return;
                    }


                    await cambiarFirmaPredeterminadaAdq(
                        firmaId
                    );


                    return;
                }


                const botonEliminar =
                    event.target.closest(
                        ".btnEliminarFirmaAdq"
                    );


                if (
                    botonEliminar
                ) {

                    const firmaId =
                        Number(
                            botonEliminar.dataset.firmaId
                            ??
                            0
                        );


                    if (
                        firmaId <=
                        0
                    ) {
                        return;
                    }


                    await eliminarFirmaUsuarioAdq(
                        firmaId
                    );
                }
            }
        );


        // =========================================================
        // CAMBIAR PREDETERMINADA
        // =========================================================

        async function cambiarFirmaPredeterminadaAdq(
            firmaId
        ) {

            try {

                const token =
                    obtenerTokenFirmaAdq();


                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=PredeterminarFirma&firmaId=${encodeURIComponent(
                            firmaId
                        )}`,
                        {
                            method:
                                "POST",

                            headers:
                            {
                                "RequestVerificationToken":
                                    token,

                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible cambiar la firma predeterminada."
                    );
                }


                await cargarMisFirmasAdq();
            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarAdvertenciaAdq(
                    "No fue posible actualizar la firma",
                    error.message
                );
            }
        }


        // =========================================================
        // ELIMINAR FIRMA
        // =========================================================

        async function eliminarFirmaUsuarioAdq(
            firmaId
        ) {

            const confirmado =
                await confirmarAccionAdq(
                    {
                        titulo:
                            "Eliminar firma",

                        mensaje:
                            "La firma dejará de estar disponible para nuevas aprobaciones. Las aprobaciones históricas conservarán su evidencia.",

                        textoConfirmar:
                            "Eliminar",

                        textoCancelar:
                            "Cancelar",

                        tipo:
                            "danger"
                    }
                );


            if (
                !confirmado
            ) {
                return;
            }


            try {

                const token =
                    obtenerTokenFirmaAdq();


                const respuesta =
                    await fetch(
                        `${window.location.pathname}?handler=EliminarFirma&firmaId=${encodeURIComponent(
                            firmaId
                        )}`,
                        {
                            method:
                                "POST",

                            headers:
                            {
                                "RequestVerificationToken":
                                    token,

                                "X-Requested-With":
                                    "XMLHttpRequest"
                            }
                        }
                    );


                const resultado =
                    await respuesta.json();


                if (
                    !respuesta.ok
                    ||
                    !resultado?.success
                ) {

                    throw new Error(
                        resultado?.message
                        ??
                        "No fue posible eliminar la firma."
                    );
                }


                await cargarMisFirmasAdq();


                mostrarAdvertenciaAdq(
                    "Firma eliminada",
                    resultado.message
                    ??
                    "La firma fue eliminada correctamente."
                );
            }
            catch (
            error
            ) {

                console.error(
                    error
                );


                mostrarAdvertenciaAdq(
                    "No fue posible eliminar la firma",
                    error.message
                    ??
                    "Ocurrió un error al eliminar la firma."
                );
            }
        }


        // =========================================================
        // REINICIAR CAPTURA DE FIRMA
        // =========================================================

        function reiniciarCapturaFirmaAdq() {

            tipoFirmaActualAdq =
                "Dibujada";


            firmaArchivoBase64Adq =
                "";


            firmaTipograficaBase64Adq =
                "";


            firmaCanvasTieneContenidoAdq =
                false;


            dibujandoFirmaAdq =
                false;


            if (
                nombreFirmaAdq
            ) {
                nombreFirmaAdq.value =
                    "";
            }


            if (
                archivoFirmaAdq
            ) {
                archivoFirmaAdq.value =
                    "";
            }


            if (
                imagenPreviewFirmaAdq
            ) {
                imagenPreviewFirmaAdq.src =
                    "";
            }


            previewArchivoFirmaAdq
                ?.classList
                .add(
                    "d-none"
                );


            if (
                firmaPredeterminadaAdq
            ) {
                firmaPredeterminadaAdq.checked =
                    false;
            }


            document.querySelectorAll(
                ".adq-signature-type-card"
            )
                .forEach(
                    boton => {

                        boton.classList.toggle(
                            "active",
                            boton.dataset.tipoFirma ===
                            "Dibujada"
                        );
                    }
                );


            panelFirmaDibujadaAdq
                ?.classList
                .remove(
                    "d-none"
                );


            panelFirmaArchivoAdq
                ?.classList
                .add(
                    "d-none"
                );


            panelFirmaTipograficaAdq
                ?.classList
                .add(
                    "d-none"
                );


            propuestasFirmaTipograficaAdq.innerHTML =
                `
            <div class="text-muted small">
                Las propuestas aparecerán aquí.
            </div>
        `;


            if (
                canvasFirmaAdq
                &&
                canvasFirmaContextoAdq
            ) {

                canvasFirmaContextoAdq.clearRect(
                    0,
                    0,
                    canvasFirmaAdq.width,
                    canvasFirmaAdq.height
                );
            }
        }

        // =========================================================
        // INICIALIZACIÓN
        // =========================================================

        renumerarProductosAdq();

        actualizarContadorProductosAdq();

        verificarListaProductosVaciaAdq();

        renderizarArchivosSeleccionadosAdq();

        actualizarEstadoEnviar();

        aplicarFiltros(
            true
        );

        aplicarFiltrosHistorialAdq(
            true
        );

        // =========================================================
        // ABRIR SOLICITUD / COTIZACIÓN DESDE URL
        // =========================================================

        const parametrosUrlAdq =
            new URLSearchParams(
                window.location.search
            );


        const solicitudAbrirIdAdq =
            Number(
                parametrosUrlAdq.get(
                    "openId"
                )
                ??
                0
            );


        const cotizacionAbrirIdAdq =
            Number(
                parametrosUrlAdq.get(
                    "openCotizacionId"
                )
                ??
                0
            );

        const aprobacionAbrirIdAdq =
            Number(
                parametrosUrlAdq.get(
                    "openAprobacionId"
                )
                ??
                0
            );


        // =========================================================
        // ABRIR DIRECTAMENTE APROBACIÓN PRESUPUESTAL
        // =========================================================

        if (
            aprobacionAbrirIdAdq >
            0
        ) {

            const botonAprobacionAdq =
                document.querySelector(
                    `.btnVerAprobacionPresupuestalAdq[data-solicitud-id="${aprobacionAbrirIdAdq}"]`
                );


            if (
                botonAprobacionAdq
            ) {

                setTimeout(
                    function() {

                        botonAprobacionAdq.click();

                    },
                    250
                );
            }
        }


        // =========================================================
        // ABRIR DIRECTAMENTE GESTIÓN DE COTIZACIONES
        // =========================================================

        else if (
            cotizacionAbrirIdAdq >
            0
        ) {

            const botonCotizacionAdq =
                document.querySelector(
                    `.btnGenerarCotizacionAdq[data-id="${cotizacionAbrirIdAdq}"]`
                );


            if (
                botonCotizacionAdq
            ) {

                setTimeout(
                    function() {

                        botonCotizacionAdq.click();

                    },
                    250
                );
            }
        }


        // =========================================================
        // ABRIR DETALLE NORMAL DE SOLICITUD
        // =========================================================

        else if (
            solicitudAbrirIdAdq >
            0
        ) {

            const botonSolicitudAdq =
                document.querySelector(
                    `.btnVerSolicitudAdq[data-id="${solicitudAbrirIdAdq}"]`
                );


            if (
                botonSolicitudAdq
            ) {

                setTimeout(
                    function() {

                        botonSolicitudAdq.click();

                    },
                    250
                );
            }
        }


        // =========================================================
        // HU#1 - SEGUIMIENTO DE PAGOS Y PARCIALIDADES
        // =========================================================
        const modalSeguimientoPagosAdq = document.getElementById("modalSeguimientoPagosAdq");
        const tablaSeguimientoPagosAdq = document.getElementById("tablaSeguimientoPagosAdq");
        const mensajeSeguimientoPagosAdq = document.getElementById("mensajeSeguimientoPagosAdq");
        const contenidoSeguimientoPagosAdq = document.getElementById("contenidoSeguimientoPagosAdq");
        const cargandoSeguimientoPagosAdq = document.getElementById("cargandoSeguimientoPagosAdq");
        const confirmacionPagoParcialidadAdq = document.getElementById("confirmacionPagoParcialidadAdq");
        const referenciaSeguimientoPagoAdq = document.getElementById("referenciaSeguimientoPagoAdq");
        const confirmarSeguimientoPagoAdq = document.getElementById("confirmarSeguimientoPagoAdq");
        let solicitudSeguimientoPagoActualAdq = 0;
        let parcialidadParaRegistrarAdq = null;

        function monedaSeguimientoPagoAdq(valor, moneda) {
            const monedaIso = moneda === "Dolares" || moneda === "Dólares" ? "USD" : "MXN";
            return new Intl.NumberFormat("es-MX", { style: "currency", currency: monedaIso }).format(Number(valor));
        }

        function errorSeguimientoPagoAdq(mensaje) {
            mensajeSeguimientoPagosAdq.textContent = mensaje;
            mensajeSeguimientoPagosAdq.classList.remove("d-none");
        }

        async function cargarSeguimientoPagosAdq() {
            if (!solicitudSeguimientoPagoActualAdq || !modalSeguimientoPagosAdq) return;
            mensajeSeguimientoPagosAdq.classList.add("d-none");
            contenidoSeguimientoPagosAdq.classList.add("d-none");
            cargandoSeguimientoPagosAdq.classList.remove("d-none");
            confirmacionPagoParcialidadAdq.classList.add("d-none");
            parcialidadParaRegistrarAdq = null;
            try {
                const respuesta = await fetch(`${window.location.pathname}?handler=SeguimientoParcialidades&solicitudId=${encodeURIComponent(solicitudSeguimientoPagoActualAdq)}`, {
                    method: "GET", headers: { "X-Requested-With": "XMLHttpRequest" }
                });
                const datos = await respuesta.json();
                if (!respuesta.ok || !datos.success) throw new Error(datos.message || "No fue posible consultar el seguimiento.");
                if (datos.distribucionValida !== true) throw new Error(datos.esHistoricaSinPlan
                    ? "Esta solicitud no cuenta con un plan de parcialidades registrado. No se modificará automáticamente."
                    : "El plan de pagos presenta inconsistencias; contacta al administrador antes de registrar pagos.");

                document.getElementById("totalSeguimientoPagosAdq").textContent = monedaSeguimientoPagoAdq(datos.total, datos.moneda);
                document.getElementById("pagadoSeguimientoPagosAdq").textContent = monedaSeguimientoPagoAdq(datos.importePagado, datos.moneda);
                document.getElementById("saldoSeguimientoPagosAdq").textContent = monedaSeguimientoPagoAdq(datos.saldoPendiente, datos.moneda);
                tablaSeguimientoPagosAdq.replaceChildren();
                const puedeRegistrar = modalSeguimientoPagosAdq.dataset.puedeRegistrar === "true" && datos.pdfGenerado === true;
                for (const parcialidad of datos.parcialidades || []) {
                    const fila = document.createElement("tr");
                    const celda = (valor, clase = "") => {
                        const td = document.createElement("td");
                        td.textContent = String(valor);
                        if (clase) td.className = clase;
                        fila.appendChild(td);
                        return td;
                    };
                    celda(`Pago ${parcialidad.numeroParcialidad}`);
                    celda(`${Number(parcialidad.porcentaje).toLocaleString("es-MX", { maximumFractionDigits: 4 })}%`);
                    celda(monedaSeguimientoPagoAdq(parcialidad.importe, datos.moneda), "text-end fw-semibold");
                    const estatus = celda(parcialidad.estatus);
                    estatus.className = parcialidad.estatus === "Pagada" ? "text-success fw-semibold" : "text-secondary";
                    celda(parcialidad.fechaPago ? new Date(parcialidad.fechaPago).toLocaleString("es-MX") : "—");
                    celda(parcialidad.referenciaPago || "—");
                    if (parcialidad.tieneComprobante === true) {
                        const refCell = fila.lastElementChild;
                        const enlace = document.createElement("a");
                        enlace.href = `${window.location.pathname}?handler=ComprobantePagoParcialidad&solicitudId=${encodeURIComponent(solicitudSeguimientoPagoActualAdq)}&parcialidadId=${encodeURIComponent(parcialidad.id)}`;
                        enlace.className = "d-block small";
                        enlace.textContent = "Ver comprobante";
                        enlace.target = "_blank";
                        enlace.rel = "noopener noreferrer";
                        refCell.appendChild(enlace);
                    }
                    const accion = celda("", "text-end");
                    if (puedeRegistrar && parcialidad.estatus === "Pendiente") {
                        const boton = document.createElement("button");
                        boton.type = "button";
                        boton.className = "btn btn-sm btn-outline-success";
                        boton.textContent = "Registrar pago";
                        boton.dataset.parcialidadId = String(parcialidad.id);
                        boton.dataset.numero = String(parcialidad.numeroParcialidad);
                        boton.dataset.importe = monedaSeguimientoPagoAdq(parcialidad.importe, datos.moneda);
                        accion.appendChild(boton);
                    }
                    tablaSeguimientoPagosAdq.appendChild(fila);
                }
                contenidoSeguimientoPagosAdq.classList.remove("d-none");
            } catch (error) {
                errorSeguimientoPagoAdq(error.message || "Ocurrió un error al consultar pagos.");
            } finally {
                cargandoSeguimientoPagosAdq.classList.add("d-none");
            }
        }

        document.addEventListener("click", async event => {
            const boton = event.target.closest(".btnSeguimientoPagosAdq");
            if (!boton || !modalSeguimientoPagosAdq) return;
            solicitudSeguimientoPagoActualAdq = Number(boton.dataset.solicitudId || 0);
            if (!solicitudSeguimientoPagoActualAdq) return;
            document.getElementById("folioSeguimientoPagosAdq").textContent = boton.dataset.folio || "—";
            bootstrap.Modal.getOrCreateInstance(modalSeguimientoPagosAdq).show();
            await cargarSeguimientoPagosAdq();
        });

        document.getElementById("actualizarSeguimientoPagosAdq")?.addEventListener("click", cargarSeguimientoPagosAdq);

        const comprobanteSeguimientoPagoAdq = document.getElementById("comprobanteSeguimientoPagoAdq");

        tablaSeguimientoPagosAdq?.addEventListener("click", event => {
            const boton = event.target.closest("button[data-parcialidad-id]");
            if (!boton) return;
            parcialidadParaRegistrarAdq = Number(boton.dataset.parcialidadId);
            referenciaSeguimientoPagoAdq.value = "";
            if (comprobanteSeguimientoPagoAdq) comprobanteSeguimientoPagoAdq.value = "";
            document.getElementById("textoConfirmacionPagoAdq").textContent =
                `Registrar pago ${boton.dataset.numero} por ${boton.dataset.importe}`;
            confirmacionPagoParcialidadAdq.classList.remove("d-none");
            referenciaSeguimientoPagoAdq.focus();
        });

        document.getElementById("cancelarSeguimientoPagoAdq")?.addEventListener("click", () => {
            parcialidadParaRegistrarAdq = null;
            confirmacionPagoParcialidadAdq.classList.add("d-none");
        });

        confirmarSeguimientoPagoAdq?.addEventListener("click", async () => {
            const referencia = referenciaSeguimientoPagoAdq.value.trim();
            if (!parcialidadParaRegistrarAdq || !solicitudSeguimientoPagoActualAdq || referencia.length < 3 || referencia.length > 250) {
                errorSeguimientoPagoAdq("Ingresa una referencia de pago de 3 a 250 caracteres.");
                return;
            }
            const archivo = comprobanteSeguimientoPagoAdq?.files?.[0];
            if (archivo && (archivo.size > 10 * 1024 * 1024 || !/\.(pdf|png|jpe?g)$/i.test(archivo.name))) {
                errorSeguimientoPagoAdq("El comprobante debe ser PDF, JPG o PNG y no superar 10 MB.");
                return;
            }
            const token = document.querySelector('input[name="__RequestVerificationToken"]')?.value || "";
            if (!token) {
                errorSeguimientoPagoAdq("No se encontró el token de seguridad. Actualiza la página.");
                return;
            }
            confirmarSeguimientoPagoAdq.disabled = true;
            mensajeSeguimientoPagosAdq.classList.add("d-none");
            try {
                const formData = new FormData();
                formData.append("SolicitudId", String(solicitudSeguimientoPagoActualAdq));
                formData.append("ParcialidadId", String(parcialidadParaRegistrarAdq));
                formData.append("ReferenciaPago", referencia);
                if (archivo) formData.append("Comprobante", archivo, archivo.name);
                const respuesta = await fetch(`${window.location.pathname}?handler=RegistrarPagoParcialidad`, {
                    method: "POST",
                    headers: {
                        "RequestVerificationToken": token,
                        "X-Requested-With": "XMLHttpRequest"
                    },
                    body: formData
                });
                const datos = await respuesta.json();
                if (!respuesta.ok || !datos.success) throw new Error(datos.message || "No fue posible registrar el pago.");
                await cargarSeguimientoPagosAdq();
            } catch (error) {
                errorSeguimientoPagoAdq(error.message || "Ocurrió un error al registrar el pago.");
            } finally {
                confirmarSeguimientoPagoAdq.disabled = false;
            }
        });

        modalSeguimientoPagosAdq?.addEventListener("hidden.bs.modal", () => {
            solicitudSeguimientoPagoActualAdq = 0;
            parcialidadParaRegistrarAdq = null;
            referenciaSeguimientoPagoAdq.value = "";
            if (comprobanteSeguimientoPagoAdq) comprobanteSeguimientoPagoAdq.value = "";
            confirmacionPagoParcialidadAdq.classList.add("d-none");
        });

        // =========================================================
        // INICIALIZAR TOOLTIPS
        // =========================================================

        document
            .querySelectorAll(
                '[data-bs-toggle="tooltip"]'
            )
            .forEach(
                function(
                    elemento
                ) {

                    bootstrap.Tooltip
                        .getOrCreateInstance(
                            elemento
                        );
                }
            );

        // =========================================================
        // LIMPIAR / RECUPERAR BORRADOR LOCAL - ADQUISICIONES
        // =========================================================

        if (
            window.adqLimpiarBorradorLocal ===
            true
        ) {

            // =====================================================
            // BORRADOR GENERAL DEL FORMULARIO
            // =====================================================

            if (
                window.IntranetDrafts &&
                typeof window.IntranetDrafts.clearById ===
                "function"
            ) {

                window.IntranetDrafts.clearById(
                    "formNuevaSolicitudAdq"
                );
            }


            // =====================================================
            // BORRADOR DINÁMICO DE PRODUCTOS
            // =====================================================

            eliminarBorradorProductosAdq();


            // Seguridad adicional por si el motor global
            // todavía dejó marcada la restauración.

            if (formulario) {

                delete formulario.dataset.draftRestored;
            }

        }
        else if (
            formulario &&
            formulario.dataset.draftRestored ===
            "true"
        ) {

            // =====================================================
            // RESTAURAR PRODUCTOS DINÁMICOS
            // =====================================================

            restaurarBorradorProductosAdq();


            // =====================================================
            // RECONSTRUIR INTERFAZ
            // =====================================================

            setTimeout(
                function() {

                    renumerarProductosAdq();

                    actualizarContadorProductosAdq();

                    verificarListaProductosVaciaAdq();

                    actualizarEstadoEnviar();

                },
                100
            );


            // =====================================================
            // MENSAJE
            // =====================================================

            if (
                typeof showSuccess ===
                "function"
            ) {

                showSuccess(
                    "Borrador recuperado",
                    "Se restauró la información de la solicitud de Adquisiciones que estabas capturando antes de que finalizara tu sesión."
                );
            }
        }
    }
);