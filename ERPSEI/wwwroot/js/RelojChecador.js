
(() => {
    "use strict";

    const $ = id => document.getElementById(id);
    const baseUrl = window.location.pathname;

    const tipos = [
        ["Entrada", "Entrada"],
        ["SalidaComer", "Salida a comer"],
        ["RegresoComer", "Regreso de comer"],
        ["Salida", "Salida laboral"]
    ];

    let estado = null;
    let movimientos = [];
    let stream = null;
    let fotoBlob = null;
    let fotoTomadaEn = 0;
    let registrando = false;
    let claveSolicitud = null;
    let lecturaMonotona = 0;
    let ultimaInteraccion = performance.now();
    let ultimoTick = performance.now();
    let ocupadoActividad = false;
    let estadoValido = false;
    let canalHO = null;

    function esHOAbierta() {
        return estadoValido && (estado?.colaborador?.relojAutorizado ?? estado?.colaborador?.homeOfficeAutorizado) === true &&
            estado?.jornada?.estado === "Abierta" && estado?.jornada?.modalidad === "Remoto";
    }

    function segundosEfectivos() {
        const c = estado?.controlHO;
        if (!c) return 0;
        const avanzando = esHOAbierta() && !c.pausada && !c.comida;
        return Math.max(0, Number(c.segundosEfectivos) +
            (avanzando ? Math.max(0, performance.now() - lecturaMonotona) / 1000 : 0));
    }

    function objetivoPendiente() {
        return !!estado?.controlHO?.validarObjetivo &&
            segundosEfectivos() < Math.max(1, Number(estado?.jornada?.objetivoMinutos) || 480) * 60;
    }

    function crearControlesHO() {
        if ($("rcControlHO")) return;
        const tarjeta = $("rcCronometro").closest(".rc-timer-card");
        if (!tarjeta) return;
        const panel = document.createElement("section");
        panel.id = "rcControlHO";
        panel.className = "card rc-card mb-4";
        panel.hidden = true;
        panel.innerHTML = `<div class="card-body">
            <h5>Control de jornada Home Office</h5>
            <div class="row g-2 text-center mb-3">
              <div class="col-4"><div class="border rounded p-2"><small>Transcurrido</small><strong class="d-block" id="rcTotalHO">00:00:00</strong></div></div>
              <div class="col-4"><div class="border rounded p-2"><small>Comida</small><strong class="d-block" id="rcComidaHO">00:00:00</strong></div></div>
              <div class="col-4"><div class="border rounded p-2"><small>Pausas</small><strong class="d-block" id="rcPausaHO">00:00:00</strong></div></div>
            </div>
            <div class="d-grid gap-2">
              <button type="button" class="btn btn-outline-primary" id="rcBtnPausaHO">Iniciar pausa personal</button>
              <button type="button" class="btn btn-outline-primary" id="rcBtnReanudarHO" hidden>Reanudar jornada</button>
              <a class="btn btn-outline-primary" href="/ERP/RelojChecador/SalidasAnticipadas">Solicitudes de salida anticipada</a>
              <button type="button" class="btn btn-outline-secondary" id="rcActualizarSalidaHO">Actualizar autorización</button>
              <p id="rcEstadoSalidaHO" class="small text-muted mb-0" role="status"></p>
              <button type="button" class="btn btn-outline-success" id="rcBtnAnticipadaHO" hidden>Registrar salida autorizada</button>
              <button type="button" class="btn btn-outline-danger" id="rcBtnEmergenciaHO">Registrar salida por emergencia</button>
            </div>
            <div id="rcAvisoHO" class="alert alert-warning mt-3 mb-0" role="status" hidden>
              <strong>Confirma tu actividad</strong>
              <p class="small mb-2">Se detectó falta de interacción en el reloj. Si estabas trabajando en otra aplicación, reunión o llamada, confirma trabajo. Si el tramo previo al aviso fue una pausa personal, confírmala; se descontará únicamente ese tramo. Si aún estás en pausa, inicia una pausa personal.</p>
              <div class="d-grid gap-2">
                <button type="button" class="btn btn-outline-success" id="rcTrabajoHO">Estaba trabajando</button>
                <button type="button" class="btn btn-outline-warning" id="rcConfirmarPausaHO">Confirmar pausa del tramo observado</button>
              </div>
            </div>
            <small class="text-muted d-block mt-2">Cerrar sesión o trabajar fuera de esta página no pausa tu jornada.</small>
        </div>`;
        tarjeta.insertAdjacentElement("afterend", panel);
        $("rcBtnPausaHO").addEventListener("click", () => actividadHO("pausar"));
        $("rcBtnReanudarHO").addEventListener("click", () => actividadHO("reanudar"));
        $("rcTrabajoHO").addEventListener("click", () => actividadHO("trabajo"));
        $("rcConfirmarPausaHO").addEventListener("click", () => {
            if (window.confirm("¿Confirmas que el tramo anterior al aviso fue una pausa personal?"))
                actividadHO("confirmarPausa");
        });
        $("rcBtnAnticipadaHO").addEventListener("click", () => registrarMovimiento("Autorizada"));
        $("rcBtnEmergenciaHO").addEventListener("click", () => registrarMovimiento("Emergencia"));
        $("rcActualizarSalidaHO").addEventListener("click", async () => {
            if (registrando || ocupadoActividad) return;
            try { await cargarEstado(); } catch (e) { alerta(e.message, "warning"); }
        });
    }

    async function actividadHO(accion) {
        if (!esHOAbierta() || ocupadoActividad || registrando) return;
        ocupadoActividad = true;
        actualizarBoton();
        try {
            const body = new FormData();
            body.append("jornadaId", String(estado.jornada.id));
            body.append("accion", accion);
            const r = await fetch(`${baseUrl}?handler=ActividadHO`, {
                method: "POST", credentials: "same-origin",
                headers: { "RequestVerificationToken": token(), "X-Requested-With": "XMLHttpRequest" }, body
            });
            if (r.status === 401 || r.status === 403) {
                estadoValido = false;
                throw new Error("Sesión expirada o autorización no vigente. Inicia sesión nuevamente; tu jornada no se ha pausado.");
            }
            const data = await r.json();
            if (!r.ok || !data.success) throw new Error(data.message || "No fue posible registrar la actividad.");
            await cargarEstado();
            canalHO?.postMessage("actualizar");
            if (accion !== "avisar") alerta(data.message, "success");
        } catch (e) {
            alerta(e.message || "No fue posible registrar la actividad.", "warning");
        } finally {
            ocupadoActividad = false;
            ultimaInteraccion = performance.now();
            actualizarBoton();
        }
    }

    function revisarInactividad() {
        const ahora = performance.now();
        // Solo se considera observación continua de la página visible y enfocada.
        // No se interpreta suspensión, cierre o cambio de aplicación como pausa.
        if (document.visibilityState !== "visible" || !document.hasFocus() ||
            ahora - ultimoTick > 5000 || !esHOAbierta() || !estado?.controlHO?.detectar ||
            estado.controlHO.pausada || estado.controlHO.comida || estado.controlHO.pendiente ||
            ocupadoActividad || registrando) {
            ultimaInteraccion = ahora;
        } else if (ahora - ultimaInteraccion >= Number(estado.controlHO.tolerancia || 20) * 60000) {
            ultimaInteraccion = ahora;
            actividadHO("avisar");
        }
        ultimoTick = ahora;
    }

    function mensajeGPS(error) {
        if (error?.code === 1) return "Permiso de ubicación denegado. Permite la ubicación del sitio en el navegador y sistema operativo y vuelve a intentar.";
        if (error?.code === 2) return "No se pudo obtener la posición. Verifica la ubicación del dispositivo.";
        if (error?.code === 3) return "La ubicación tardó demasiado. Inténtalo nuevamente.";
        return error?.message || "No se pudo obtener la ubicación.";
    }


    function alerta(texto, tipo = "info") {
        const elemento = $("rcAlerta");
        elemento.className = `alert alert-${tipo}`;
        elemento.textContent = texto;
    }

    function badge(id, texto, valido) {
        const elemento = $(id);
        elemento.className = valido
            ? "badge bg-success"
            : "badge bg-secondary";
        elemento.textContent = texto;
    }

    function horaLocal(fechaUtc) {
        return new Date(fechaUtc).toLocaleTimeString(
            "es-MX",
            {
                timeZone: "America/Mexico_City",
                hour: "2-digit",
                minute: "2-digit",
                hour12: false
            }
        );
    }


    function siguienteCodigo() {
        // Una jornada cerrada no permite
        // registrar más movimientos.
        if (estado?.jornada?.estado === "Cerrada") {
            return null;
        }

        const existentes = new Set(
            movimientos.map(x => x.tipo)
        );

        for (const [codigo] of tipos) {
            if (!existentes.has(codigo)) {
                return codigo;
            }
        }

        return null;
    }


    function nombreMovimiento(codigo) {
        return tipos.find(x => x[0] === codigo)?.[1]
            || "Movimiento";
    }

    function puedeSalidaAutorizada() {
        const s = estado?.salidaAnticipada;
        const horaServidor = Date.parse(estado?.servidorUtc) + Math.max(0, performance.now() - lecturaMonotona);
        return esHOAbierta() && s?.estado === "Aprobada" &&
            horaServidor >= Date.parse(s.horaPrevistaUtc);
    }

    function actualizarBoton() {
        const boton = $("rcBtnRegistrar");
        if (!boton) return;

        const codigo = siguienteCodigo();

        boton.disabled =
            registrando || ocupadoActividad || !estadoValido ||
            (estado?.colaborador?.relojAutorizado ?? estado?.colaborador?.homeOfficeAutorizado) !== true ||
            !codigo ||
            estado?.controlHO?.pausada ||
            (codigo === "Salida" && objetivoPendiente()) ||
            !fotoBlob ||
            Date.now() - fotoTomadaEn > 60000;

        boton.textContent =
            estado?.jornada?.estado === "Cerrada"
                ? "Jornada finalizada hoy"
                : codigo
                    ? `Registrar ${nombreMovimiento(codigo).toLowerCase()}`
                    : "Jornada finalizada";
        if (codigo === "Salida" && objetivoPendiente())
            boton.textContent = "Salida ordinaria: objetivo pendiente";
        if (estado?.controlHO?.pausada)
            boton.textContent = "Reanuda la pausa para continuar";
        const c = estado?.controlHO;
        const panel = $("rcControlHO");
        if (panel) {
            panel.hidden = !esHOAbierta();
            $("rcBtnPausaHO").hidden = !!c?.pausada;
            $("rcBtnPausaHO").disabled = ocupadoActividad || registrando || !!c?.comida;
            $("rcBtnReanudarHO").hidden = !c?.pausada;
            $("rcBtnReanudarHO").disabled = ocupadoActividad || registrando;
            const salida = estado?.salidaAnticipada;
            const aprobada = salida?.estado === "Aprobada";
            const lista = puedeSalidaAutorizada();
            const requiereFoto = ocupadoActividad || registrando || !fotoBlob || Date.now() - fotoTomadaEn > 60000;
            $("rcBtnAnticipadaHO").hidden = !aprobada;
            $("rcBtnAnticipadaHO").disabled = requiereFoto || !lista;
            $("rcBtnEmergenciaHO").disabled = requiereFoto;
            $("rcEstadoSalidaHO").textContent = salida?.estado === "Pendiente"
                ? "Salida anticipada pendiente de autorización."
                : aprobada ? (lista ? "Salida autorizada: captura fotografía y registra el movimiento."
                    : "Salida aprobada para las " + horaLocal(salida.horaPrevistaUtc) + ".")
                    : "Sin solicitud de salida anticipada activa.";
            $("rcAvisoHO").hidden = !c?.pendiente;
            $("rcTrabajoHO").disabled = ocupadoActividad || registrando;
            $("rcConfirmarPausaHO").disabled = ocupadoActividad || registrando || !!c?.comida || !!c?.pausada;
        }
    }

    function pintarMovimientos() {
        const contenedor = $("rcMovimientos");
        contenedor.replaceChildren();

        for (const [codigo, nombre] of tipos) {
            const registro = movimientos.find(
                x => x.tipo === codigo
            );

            const fila = document.createElement("div");
            fila.className = "rc-movement";

            const icono = document.createElement("i");
            icono.className = registro
                ? "bi bi-check-circle-fill text-success"
                : "bi bi-circle text-secondary";

            const titulo = document.createElement("span");
            titulo.textContent = nombre;

            const hora = document.createElement("strong");
            hora.textContent = registro
                ? horaLocal(registro.fechaHoraUtc)
                : "—";

            fila.append(icono, titulo, hora);
            contenedor.appendChild(fila);
        }

        $("rcSiguiente").textContent = nombreMovimiento(
            siguienteCodigo() || "Finalizada"
        );

        actualizarBoton();
    }

    function formatoTiempo(totalSegundos) {
        const total = Math.max(
            0, Math.floor(totalSegundos)
        );

        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        const s = total % 60;

        return [h, m, s]
            .map(x => String(x).padStart(2, "0"))
            .join(":");
    }

    
    function actualizarCronometro() {
        const j = estado?.jornada, c = estado?.controlHO;
        const crono = $("rcCronometro");
        if (!j || !c) {
            crono.textContent = "00:00:00";
            $("rcBarra").style.width = "0%";
            $("rcTiempoDescripcion").textContent = "Sin jornada activa";
            $("rcMeta").textContent = `Meta: ${formatoTiempo((estado?.configHO?.objetivo || 480) * 60)} efectivas`;
            return;
        }
        const delta = esHOAbierta() ? Math.max(0, performance.now() - lecturaMonotona) / 1000 : 0;
        const efectivos = segundosEfectivos();
        const objetivo = Math.max(1, Number(j.objetivoMinutos) || 480) * 60;
        crono.textContent = formatoTiempo(efectivos);
        $("rcBarra").style.width = `${Math.min(100, efectivos / objetivo * 100)}%`;
        $("rcMeta").textContent = `Meta: ${formatoTiempo(objetivo)} · Restante: ${formatoTiempo(Math.max(0, objetivo - efectivos))}`;
        $("rcTiempoDescripcion").textContent = !estadoValido ? "Último estado consultado · vuelve a iniciar sesión"
            : j.estado === "Cerrada" ? (j.requiereRevision ? "Jornada finalizada · Por revisar" : "Jornada finalizada")
                : c.pausada ? "Pausa personal · Cronómetro pausado"
                    : c.comida ? "Comida · Cronómetro pausado"
                        : c.pendiente ? "Confirma actividad · Tiempo en curso"
                            : "Jornada activa · Tiempo efectivo";
        if ($("rcTotalHO")) {
            $("rcTotalHO").textContent = formatoTiempo(Number(c.segundosTotales) + delta);
            $("rcComidaHO").textContent = formatoTiempo(Number(c.segundosComida) + (c.comida ? delta : 0));
            $("rcPausaHO").textContent = formatoTiempo(Number(c.segundosPausa) + (c.pausada ? delta : 0));
        }
    }

    async function cargarEstado() {
        const respuesta = await fetch(
            `${baseUrl}?handler=Estado`,
            {
                credentials: "same-origin",
                cache: "no-store", headers: { "X-Requested-With": "XMLHttpRequest" }
            }
        );

        if (respuesta.status === 401 || respuesta.status === 403 || respuesta.redirected) {
            estadoValido = false;
            actualizarBoton();
            throw new Error("Sesión expirada o autorización no vigente. Vuelve a iniciar sesión.");
        }
        const data = await respuesta.json();

        if (!respuesta.ok || !data.success) {
            throw new Error(
                data.message || "No se pudo consultar el estado."
            );
        }

        estado = data;
        estadoValido = true;
        lecturaMonotona = performance.now();
        movimientos = data.movimientos || [];

        $("rcNombre").textContent =
            data.colaborador?.nombre || "—";

        $("rcOficina").textContent =
            data.colaborador?.accesoPermanente === true
                ? "Acceso digital permanente autorizado"
                : (data.colaborador?.relojAutorizado ?? data.colaborador?.homeOfficeAutorizado) === true
                    ? "Home Office autorizado"
                    : "Sin autorización vigente";

        $("rcEstadoJornada").textContent =
            data.jornada?.estado === "Cerrada"
                ? "Jornada finalizada hoy"
                : data.jornada?.estado === "Abierta"
                    ? "Jornada abierta"
                    : "Sin jornada abierta";

        pintarMovimientos();
        actualizarCronometro();
    }

    function obtenerUbicacion() {
        return new Promise((resolver, rechazar) => {
            if (!navigator.geolocation) {
                rechazar(new Error(
                    "Este navegador no admite ubicación."
                ));
                return;
            }

            navigator.geolocation.getCurrentPosition(
                resolver,
                rechazar,
                {
                    enableHighAccuracy: true,
                    timeout: 20000,
                    maximumAge: 0
                }
            );
        });
    }

    function token() {
        return document.querySelector(
            'input[name="__RequestVerificationToken"]'
        )?.value;
    }

    async function verificarGps() {
        $("rcBtnGps").disabled = true;

        try {
            const posicion = await obtenerUbicacion();

            const datos = new FormData();

            datos.append(
                "Latitud",
                String(posicion.coords.latitude)
            );

            datos.append(
                "Longitud",
                String(posicion.coords.longitude)
            );

            datos.append(
                "PrecisionMetros",
                String(posicion.coords.accuracy)
            );

            datos.append(
                "CapturadaUtc",
                new Date(posicion.timestamp).toISOString()
            );

            const respuesta = await fetch(
                `${baseUrl}?handler=ValidarUbicacion`,
                {
                    method: "POST",
                    credentials: "same-origin",
                    headers: {
                        "RequestVerificationToken": token(), "X-Requested-With": "XMLHttpRequest"
                    },
                    body: datos
                }
            );

            if (respuesta.status === 401 || respuesta.status === 403 || respuesta.redirected) {
                estadoValido = false;
                actualizarBoton();
                throw new Error("Sesión expirada o acceso denegado. Inicia sesión nuevamente.");
            }
            const resultado = await respuesta.json();

            const valido =
                resultado.autorizado === true;

            badge(
                "rcGpsBadge",
                valido ? "Validada" : "No validada",
                valido
            );

            $("rcGpsDetalle").textContent =
                `${resultado.message || "Sin resultado."} ` +
                `Precisión reportada: ` +
                `${posicion.coords.accuracy.toFixed(1)} m.`;

            alerta(
                resultado.message || "Validación finalizada.",
                valido ? "success" : "warning"
            );
        } catch (error) {
            badge("rcGpsBadge", "No validada", false);

            $("rcGpsDetalle").textContent =
                mensajeGPS(error);

            alerta(
                mensajeGPS(error),
                "warning"
            );
        } finally {
            $("rcBtnGps").disabled = false;
        }
    }

    function detenerCamara() {
        stream?.getTracks().forEach(
            pista => pista.stop()
        );

        stream = null;

        if ($("rcVideo"))
            $("rcVideo").srcObject = null;
    }

    function limpiarFoto() {
        fotoBlob = null;
        fotoTomadaEn = 0;
        claveSolicitud = null;

        $("rcVistaFoto").hidden = true;
        $("rcVistaFoto").removeAttribute("src");

        badge("rcCamaraBadge", "Pendiente", false);
        actualizarBoton();
    }

    async function activarCamara() {
        $("rcBtnCamara").disabled = true;

        try {
            detenerCamara();
            limpiarFoto();

            stream = await navigator.mediaDevices
                .getUserMedia({
                    video: {
                        facingMode: "user",
                        width: { ideal: 640 },
                        height: { ideal: 480 }
                    },
                    audio: false
                });

            const video = $("rcVideo");
            video.srcObject = stream;

            $("rcCamaraContenedor").hidden = false;
            video.hidden = false;

            $("rcCamaraDetalle").textContent =
                "Cámara activa. Captura una fotografía.";
        } catch (error) {
            detenerCamara();

            alerta(
                "No se pudo activar la cámara. Revisa los permisos.",
                "warning"
            );
        } finally {
            $("rcBtnCamara").disabled = false;
        }
    }

    async function capturarFoto() {
        if (!stream) return;

        const video = $("rcVideo");
        const canvas = $("rcCanvas");

        if (!video.videoWidth || !video.videoHeight) {
            alerta("La cámara no está lista.", "warning");
            return;
        }

        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;

        const contexto = canvas.getContext("2d");
        if (!contexto) return;

        contexto.drawImage(
            video, 0, 0,
            canvas.width, canvas.height
        );

        const blob = await new Promise(
            resolver => canvas.toBlob(
                resolver, "image/jpeg", 0.85
            )
        );

        if (!blob) {
            alerta("No se pudo capturar la fotografía.", "danger");
            return;
        }

        fotoBlob = blob;
        fotoTomadaEn = Date.now();
        claveSolicitud = crypto.randomUUID();

        const imagen = $("rcVistaFoto");

        imagen.src = URL.createObjectURL(blob);
        imagen.onload = () =>
            URL.revokeObjectURL(imagen.src);

        imagen.hidden = false;
        video.hidden = true;

        detenerCamara();

        badge("rcCamaraBadge", "Capturada", true);

        $("rcCamaraDetalle").textContent =
            "Fotografía lista para registrar el movimiento.";

        actualizarBoton();

        alerta(
            "Fotografía capturada. Puedes registrar el siguiente movimiento.",
            "success"
        );
    }

    async function registrarMovimiento(tipoAnticipada = null) {
        const anticipada = tipoAnticipada === "Autorizada" || tipoAnticipada === "Emergencia";
        if (registrando || ocupadoActividad || !fotoBlob || !estadoValido) return;

        if (Date.now() - fotoTomadaEn > 60000) {
            alerta(
                "La fotografía expiró. Captura una nueva.",
                "warning"
            );
            limpiarFoto();
            return;
        }

        let motivo = "";
        if (anticipada && !esHOAbierta()) return;
        if (tipoAnticipada === "Autorizada" && !puedeSalidaAutorizada()) {
            alerta("La autorización aún no permite registrar la salida.", "warning");
            return;
        }
        if (tipoAnticipada === "Emergencia") {
            if (!window.confirm("Esta acción cerrará tu jornada con la hora real y la enviará a revisión. ¿Confirmas la salida por emergencia?")) return;
            motivo = (window.prompt("Motivo de emergencia (máximo 180 caracteres):") || "").trim();
            if (!motivo) return;
            if (motivo.length > 180) { alerta("El motivo admite máximo 180 caracteres.", "warning"); return; }
        }
        const codigo = anticipada ? "Salida" : siguienteCodigo();
        if (!codigo || !estadoValido) return;
        if (!anticipada && (estado?.controlHO?.pausada || (codigo === "Salida" && objetivoPendiente()))) return;

        registrando = true;
        actualizarBoton();

        try {
            alerta("Obteniendo ubicación actual...", "info");

            // No reutilizar la ubicación de una
            // verificación previa.
            const posicion = await obtenerUbicacion();

            const datos = new FormData();

            datos.append("TipoMovimiento", codigo);
            if (anticipada) datos.append("TipoSalidaAnticipada", tipoAnticipada);
            if (tipoAnticipada === "Emergencia") datos.append("MotivoSalidaAnticipada", motivo);
            datos.append(
                "Latitud",
                String(posicion.coords.latitude)
            );
            datos.append(
                "Longitud",
                String(posicion.coords.longitude)
            );
            datos.append(
                "PrecisionMetros",
                String(posicion.coords.accuracy)
            );
            datos.append(
                "CapturadaUtc",
                new Date(posicion.timestamp).toISOString()
            );
            datos.append(
                "IdempotencyKey",
                claveSolicitud
            );

            datos.append(
                "Fotografia",
                fotoBlob,
                "captura.jpg"
            );

            alerta("Registrando movimiento...", "info");

            const respuesta = await fetch(
                `${baseUrl}?handler=RegistrarMovimiento`,
                {
                    method: "POST",
                    credentials: "same-origin",
                    headers: {
                        "RequestVerificationToken": token(), "X-Requested-With": "XMLHttpRequest"
                    },
                    body: datos
                }
            );

            if (respuesta.status === 401 || respuesta.status === 403 || respuesta.redirected) {
                estadoValido = false;
                actualizarBoton();
                throw new Error("Sesión expirada o acceso denegado. Inicia sesión nuevamente.");
            }
            const resultado = await respuesta.json();

            if (!respuesta.ok || !resultado.success) {
                throw new Error(
                    resultado.message ||
                    "No se pudo registrar el movimiento."
                );
            }

            // El servidor confirmó el movimiento. Avisar a la pantalla de
            // analítica abierta en otra pestaña del mismo navegador.
            // No se transmiten datos del colaborador ni de la evidencia.
            if (typeof BroadcastChannel === "function") {
                try {
                    const canal = new BroadcastChannel("intranet-asistencia");
                    canal.postMessage("checadas-actualizadas");
                    canal.close();
                } catch (errorCanal) {
                    console.debug("Canal local no disponible.", errorCanal);
                }
            }

            limpiarFoto();

            await cargarEstado();
            canalHO?.postMessage("actualizar");

            badge(
                "rcGpsBadge",
                "Ubicación utilizada",
                true
            );

            if (resultado.requiereRevision) {
                alerta(
                    "Salida registrada. La jornada quedó pendiente de revisión por TH.",
                    "warning"
                );
            } else {
                alerta(
                    "Movimiento registrado correctamente.",
                    "success"
                );
            }

            $("rcCamaraDetalle").textContent =
                "Captura nuevamente para el siguiente movimiento.";

        } catch (error) {
            alerta(
                mensajeGPS(error) ||
                "No fue posible registrar la checada.",
                "danger"
            );
        } finally {
            registrando = false;
            actualizarBoton();
        }
    }

    document.addEventListener(
        "DOMContentLoaded",
        async () => {
            if (!$("rcCronometro")) return;

            $("rcBtnGps").addEventListener(
                "click", verificarGps
            );

            $("rcBtnCamara").addEventListener(
                "click", activarCamara
            );

            $("rcBtnFoto").addEventListener(
                "click", capturarFoto
            );

            $("rcBtnRegistrar").addEventListener("click", () => registrarMovimiento());
            crearControlesHO();
            const etiqueta = $("rcCronometro").closest(".rc-timer-card")?.querySelector(":scope > span");
            if (etiqueta) etiqueta.textContent = "Tiempo efectivo de jornada";
            for (const tipo of ["pointerdown", "pointermove", "keydown", "touchstart", "scroll"]) {
                document.addEventListener(tipo, e => {
                    if (e.isTrusted && document.visibilityState === "visible" && document.hasFocus())
                        ultimaInteraccion = performance.now();
                }, { passive: true });
            }
            const refrescar = async () => {
                ultimaInteraccion = ultimoTick = performance.now();
                if (document.visibilityState !== "visible" || registrando || ocupadoActividad) return;
                try { await cargarEstado(); }
                catch (e) { alerta(e.message, "warning"); }
            };
            if (typeof BroadcastChannel === "function") {
                try {
                    canalHO = new BroadcastChannel("intranet-reloj-ho");
                    canalHO.onmessage = () => refrescar();
                    window.addEventListener("pagehide", () => { canalHO?.close(); canalHO = null; });
                } catch (_) { canalHO = null; }
            }
            document.addEventListener("visibilitychange", refrescar);
            window.addEventListener("focus", refrescar);
            window.addEventListener("blur", () => { ultimaInteraccion = ultimoTick = performance.now(); });

            try {
                await cargarEstado();
                alerta(
                    "Información cargada. Captura una fotografía para comenzar.",
                    "success"
                );
            } catch (error) {
                alerta(error.message, "danger");
            }

            window.setInterval(() => {
                actualizarCronometro();
                actualizarBoton();
                revisarInactividad();
            }, 1000);

            window.addEventListener(
                "pagehide", detenerCamara
            );
        }
    );
})();
