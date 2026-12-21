// Búsqueda dinámica de permisos digitales. Solo realiza solicitudes GET.
// Las acciones de habilitar/deshabilitar conservan sus formularios POST y antiforgery.
(() => {
    "use strict";

    function iniciar() {
        const formulario = document.getElementById("rcAccesosBusqueda");
        const entrada = document.getElementById("buscar");
        const limpiar = document.getElementById("rcAccesosLimpiar");
        const resultados = document.getElementById("rcAccesosResultados");
        const estado = document.getElementById("rcAccesosBusquedaEstado");

        if (!formulario || !entrada || !limpiar || !resultados || !estado) return;
        if (typeof fetch !== "function" || typeof AbortController !== "function") return;

        const demora = 300;
        let temporizador = null;
        let controlador = null;
        let secuencia = 0;
        let pendiente = false;
        let consultaMostrada = entrada.value.trim();

        function informar(mensaje, error = false, soloLectores = false) {
            estado.textContent = mensaje;
            estado.classList.toggle("text-danger", error);
            estado.classList.toggle("text-muted", !error);
            estado.classList.toggle("visually-hidden", soloLectores);
        }

        function bloquearMientrasCarga(valor) {
            pendiente = valor;
            resultados.setAttribute("aria-busy", String(valor));
            resultados.toggleAttribute("inert", valor);
        }

        function cancelarAnterior() {
            clearTimeout(temporizador);
            temporizador = null;
            if (controlador) controlador.abort();
            controlador = null;
            return ++secuencia;
        }

        function urlBusqueda() {
            const url = new URL(window.location.href);
            url.searchParams.delete("handler");
            url.searchParams.delete("pagina");
            const buscar = entrada.value.trim();
            if (buscar) url.searchParams.set("buscar", buscar);
            else url.searchParams.delete("buscar");
            url.hash = "";
            return url;
        }

        async function cargar(url, turno) {
            const solicitud = new AbortController();
            controlador = solicitud;
            try {
                const respuesta = await fetch(url, {
                    method: "GET",
                    credentials: "same-origin",
                    cache: "no-store",
                    headers: { "X-Requested-With": "XMLHttpRequest", "Accept": "text/html" },
                    signal: solicitud.signal
                });

                if (!respuesta.ok) {
                    if (respuesta.status === 401 || respuesta.status === 403) {
                        throw new Error("Tu sesión expiró o ya no tienes acceso. Recarga la página.");
                    }
                    throw new Error("No fue posible consultar los colaboradores. Intenta nuevamente.");
                }

                const html = await respuesta.text();
                if (turno !== secuencia || solicitud.signal.aborted) return;
                const documento = new DOMParser().parseFromString(html, "text/html");
                const nuevosResultados = documento.getElementById("rcAccesosResultados");
                if (!nuevosResultados) {
                    throw new Error("No se recibieron los resultados. Recarga la página y verifica tu sesión.");
                }

                // Los formularios y tokens los genera Razor; nunca construimos datos de
                // colaboradores con HTML interpolado en JavaScript.
                const contenido = [...nuevosResultados.childNodes]
                    .map(nodo => document.importNode(nodo, true));
                resultados.replaceChildren(...contenido);
                consultaMostrada = url.searchParams.get("buscar") || "";
                const conteo = resultados.querySelector("#rcAccesosConteo");
                informar(conteo?.textContent.trim() || "Resultados actualizados.", false, true);
                try {
                    window.history.replaceState(window.history.state, "", url);
                } catch {
                    // La búsqueda sigue funcionando si no se puede actualizar la URL.
                }
            } catch (error) {
                if (turno !== secuencia || solicitud.signal.aborted) return;
                informar(error.message || "No fue posible completar la búsqueda.", true);
            } finally {
                if (turno === secuencia) {
                    controlador = null;
                    bloquearMientrasCarga(false);
                    // No permitir operar sobre una lista antigua si el nuevo filtro falló.
                    if (entrada.value.trim() !== consultaMostrada) {
                        resultados.setAttribute("inert", "");
                    }
                }
            }
        }

        function programar(url, espera) {
            const turno = cancelarAnterior();
            bloquearMientrasCarga(true);
            informar("Buscando colaboradores...");
            if (espera) {
                temporizador = setTimeout(() => cargar(url, turno), espera);
            } else {
                void cargar(url, turno);
            }
        }

        entrada.addEventListener("input", evento => {
            if (!evento.isComposing) programar(urlBusqueda(), demora);
        });
        entrada.addEventListener("compositionend", () => programar(urlBusqueda(), demora));

        formulario.addEventListener("submit", evento => {
            evento.preventDefault();
            programar(urlBusqueda(), 0);
        });

        limpiar.addEventListener("click", evento => {
            if (evento.ctrlKey || evento.metaKey || evento.shiftKey || evento.altKey) return;
            evento.preventDefault();
            entrada.value = "";
            entrada.focus();
            programar(urlBusqueda(), 0);
        });

        resultados.addEventListener("click", evento => {
            if (pendiente || entrada.value.trim() !== consultaMostrada) {
                evento.preventDefault();
                return;
            }
            const enlace = evento.target.closest("#rcAccesosPaginacion a[href]");
            if (!enlace || evento.ctrlKey || evento.metaKey || evento.shiftKey || evento.altKey) return;
            const url = new URL(enlace.href, window.location.href);
            if (url.origin !== window.location.origin || url.pathname !== window.location.pathname) return;
            evento.preventDefault();
            programar(url, 0);
        });

        // Los permisos siguen enviándose al handler POST existente.
        resultados.addEventListener("submit", evento => {
            if (pendiente || entrada.value.trim() !== consultaMostrada) evento.preventDefault();
        });

        window.addEventListener("pagehide", () => cancelarAnterior());
        window.addEventListener("pageshow", evento => {
            if (evento.persisted) programar(urlBusqueda(), 0);
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", iniciar, { once: true });
    } else {
        iniciar();
    }
})();
