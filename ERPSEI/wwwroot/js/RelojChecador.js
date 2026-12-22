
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
    let verificandoGps = false;
    let claveSolicitud = null;
    let lecturaMonotona = 0;
    let ultimaInteraccion = performance.now();
    let ultimoTick = performance.now();
    let ocupadoActividad = false;
    let estadoValido = false;
    let canalHO = null;
    let siguienteConsultaDia = 0;

    function diaVencido() {
        if (!estado?.finDiaUtc || !estado?.servidorUtc) return false;
        return Date.parse(estado.servidorUtc) +
            Math.max(0, performance.now() - lecturaMonotona) >= Date.parse(estado.finDiaUtc);
    }

    async function leerJson(respuesta, contexto) {
        if (respuesta.status === 401 || respuesta.status === 403 || respuesta.redirected) {
            estadoValido = false;
            actualizarBoton();
            throw new Error("Sesión expirada o acceso denegado. Vuelve a iniciar sesión.");
        }
        const contenido = await respuesta.text();
        try {
            const datos = JSON.parse(contenido);
            if (datos && typeof datos === "object" && !Array.isArray(datos)) return datos;
        } catch (_) { /* No exponer errores crudos del analizador. */ }
        throw new Error(contexto + " no devolvió una respuesta válida (HTTP " +
            respuesta.status + "). Actualiza el reloj e inténtalo nuevamente.");
    }

    async function solicitarVentana(proposito, clave = "00000000-0000-0000-0000-000000000000") {
        const inicio = performance.now();
        const datos = new FormData();
        datos.append("proposito", proposito);
        datos.append("clave", clave);
        const r = await fetch(`${baseUrl}?handler=VentanaUbicacion`, {
            method: "POST", credentials: "same-origin", cache: "no-store",
            headers: { "RequestVerificationToken": token(), "X-Requested-With": "XMLHttpRequest" },
            body: datos
        });
        const resultado = await leerJson(r, "El servidor de ubicación");
        if (!r.ok || !resultado.success || !resultado.token)
            throw new Error(resultado.message || "No fue posible iniciar la validación de ubicación.");
        const vigencia = Number(resultado.vigenciaSegundos ?? 60);
        const precisionMaxima = Number(resultado.precisionMaximaMetros ?? 1000);
        if (!Number.isFinite(vigencia) || vigencia <= 10 ||
            !Number.isFinite(precisionMaxima) || precisionMaxima <= 0)
            throw new Error("El servidor devolvió una configuración de ubicación inválida.");
        // Margen para enviar el POST. No usar el reloj de Windows ni GPS timestamp.
        return { token: resultado.token, precisionMaxima,
            limiteMonotono: inicio + (vigencia - 10) * 1000 };
    }

    function esHOAbierta() {
        return estadoValido && !diaVencido() && (estado?.colaborador?.relojAutorizado ?? estado?.colaborador?.homeOfficeAutorizado) === true &&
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
            const data = await leerJson(r, "El registro de actividad");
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
        if (error?.code === 2) return "No se pudo obtener la ubicación después de los intentos. Activa los servicios de ubicación del dispositivo y vuelve a intentar.";
        if (error?.code === 3) return "No se obtuvo la ubicación a tiempo. Comprueba tu conexión y los servicios de ubicación, y vuelve a intentar.";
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
        if (diaVencido()) return null;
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

        const botonGps = $("rcBtnGps");
        if (botonGps) botonGps.disabled = registrando || verificandoGps;

        boton.disabled =
            registrando || verificandoGps || ocupadoActividad || !estadoValido ||
            (estado?.colaborador?.relojAutorizado ?? estado?.colaborador?.homeOfficeAutorizado) !== true ||
            !codigo ||
            estado?.controlHO?.pausada ||
            (codigo === "Salida" && objetivoPendiente()) ||
            !fotoBlob ||
            performance.now() - fotoTomadaEn > 60000;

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
            const requiereFoto = ocupadoActividad || registrando || verificandoGps || !fotoBlob || performance.now() - fotoTomadaEn > 60000;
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
        $("rcTiempoDescripcion").textContent = diaVencido() ? "Nuevo día · actualizando jornada"
            : !estadoValido ? "Último estado consultado · actualiza el reloj"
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
        const data = await leerJson(respuesta, "La consulta de estado");

        if (!respuesta.ok || !data.success) {
            throw new Error(
                data.message || "No se pudo consultar el estado."
            );
        }

        const anteriorJornada = estado?.jornada?.id;
        const anteriorMovimiento = siguienteCodigo();
        const cambioDia = estado?.finDiaUtc && estado.finDiaUtc !== data.finDiaUtc;
        estado = data;
        estadoValido = true;
        lecturaMonotona = performance.now();
        movimientos = data.movimientos || [];
        if (fotoBlob && (cambioDia || anteriorJornada !== estado?.jornada?.id ||
            anteriorMovimiento !== siguienteCodigo())) limpiarFoto();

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

    function obtenerUbicacion(altaPrecision, timeout) {
        return new Promise((resolver, rechazar) => {
            navigator.geolocation.getCurrentPosition(resolver, rechazar, {
                enableHighAccuracy: altaPrecision,
                timeout,
                maximumAge: 0
            });
        });
    }

    function mostrarProgresoGps(mensaje) {
        badge("rcGpsBadge", "Verificando", false);
        $("rcGpsDetalle").textContent = mensaje;
        alerta(mensaje, "info");
    }

    function coordenadasValidas(posicion) {
        const c = posicion?.coords;
        return !!c && Number.isFinite(c.latitude) && c.latitude >= -90 && c.latitude <= 90 &&
            Number.isFinite(c.longitude) && c.longitude >= -180 && c.longitude <= 180 &&
            Number.isFinite(c.accuracy) && c.accuracy > 0;
    }

    // Intento estándar rápido, seguido de alta precisión si hiciera falta.
    // Cada intento solicita su propio token ANTES de pedir una posición sin caché.
    async function capturarUbicacion(proposito, clave, informar = mostrarProgresoGps) {
        if (window.isSecureContext === false)
            throw new Error("Abre la INTRANET mediante HTTPS para permitir la ubicación.");
        if (!navigator.geolocation)
            throw new Error("Este navegador no admite la geolocalización.");

        const intentos = [
            { alta: false, timeout: 8000, mensaje: "Obteniendo tu ubicación actual..." },
            { alta: true, timeout: 15000, mensaje: "Reintentando con mayor precisión..." }
        ];
        let mejorPrecision = Infinity;
        let maximo = 1000;
        let ultimoError = null;

        for (const intento of intentos) {
            informar(intento.mensaje);
            // No reutilizar una ventana si el permiso o la captura tardaron demasiado.
            // Un único intento adicional permite renovar tras un diálogo de permisos lento.
            for (let renovacion = 0; renovacion < 2; renovacion++) {
                const ventana = await solicitarVentana(proposito, clave);
                maximo = ventana.precisionMaxima;
                let posicion;
                try {
                    posicion = await obtenerUbicacion(intento.alta, intento.timeout);
                } catch (error) {
                    if (error?.code === 1) throw error; // Respetar la decisión del usuario.
                    if (error?.code !== 2 && error?.code !== 3) throw error;
                    ultimoError = error;
                    break;
                }
                if (performance.now() >= ventana.limiteMonotono) {
                    ultimoError = new Error("La solicitud de ubicación caducó. Inténtalo nuevamente.");
                    if (renovacion === 0) informar("Renovando la validación de ubicación...");
                    continue;
                }
                if (!coordenadasValidas(posicion)) {
                    ultimoError = new Error("El dispositivo no devolvió coordenadas válidas.");
                    break;
                }
                mejorPrecision = Math.min(mejorPrecision, posicion.coords.accuracy);
                if (posicion.coords.accuracy <= maximo)
                    return { posicion, token: ventana.token };
                break;
            }
        }

        if (Number.isFinite(mejorPrecision))
            throw new Error(`Precisión reportada: ${mejorPrecision.toFixed(1)} m. Máximo permitido: ${maximo} m. Activa la ubicación precisa o conecta el Wi-Fi e inténtalo nuevamente.`);
        throw ultimoError || new Error("No fue posible obtener tu ubicación.");
    }

    // Reintentar el POST solo si el servidor confirma explícitamente que la ventana
    // caducó. Nunca reenviar automáticamente una checada con resultado desconocido.
    async function enviarConUbicacion(proposito, clave, enviar) {
        for (let intento = 0; intento < 2; intento++) {
            const captura = await capturarUbicacion(proposito, clave);
            const respuesta = await enviar(captura);
            const resultado = await leerJson(respuesta, proposito === "registrar"
                ? "El registro de checada" : "La validación GPS");
            if (resultado.codigo === "UBICACION_CADUCADA" && !resultado.success && intento === 0) {
                mostrarProgresoGps("Renovando la ubicación para completar la solicitud...");
                continue;
            }
            return { respuesta, resultado, posicion: captura.posicion };
        }
        throw new Error("La solicitud de ubicación caducó. Inténtalo nuevamente.");
    }

    function agregarUbicacion(datos, captura) {
        datos.append("Latitud", String(captura.posicion.coords.latitude));
        datos.append("Longitud", String(captura.posicion.coords.longitude));
        datos.append("PrecisionMetros", String(captura.posicion.coords.accuracy));
        datos.append("TokenUbicacion", captura.token);
    }

    function token() {
        return document.querySelector(
            'input[name="__RequestVerificationToken"]'
        )?.value;
    }

    async function verificarGps() {
        if (verificandoGps || registrando) return;
        verificandoGps = true;
        actualizarBoton();
        try {
            const { respuesta, resultado, posicion } = await enviarConUbicacion("verificar", undefined, captura => {
                const datos = new FormData();
                agregarUbicacion(datos, captura);
                return fetch(`${baseUrl}?handler=ValidarUbicacion`, {
                    method: "POST", credentials: "same-origin", cache: "no-store",
                    headers: { "RequestVerificationToken": token(), "X-Requested-With": "XMLHttpRequest" },
                    body: datos
                });
            });
            const valido = respuesta.ok && resultado.success !== false && resultado.autorizado === true;
            badge("rcGpsBadge", valido ? "Validada" : "No validada", valido);
            $("rcGpsDetalle").textContent = `${resultado.message || "Sin resultado."} Precisión reportada: ${posicion.coords.accuracy.toFixed(1)} m.`;
            alerta(resultado.message || "Validación finalizada.", valido ? "success" : "warning");
        } catch (error) {
            badge("rcGpsBadge", "No validada", false);
            $("rcGpsDetalle").textContent = mensajeGPS(error);
            alerta(mensajeGPS(error), "warning");
        } finally {
            verificandoGps = false;
            actualizarBoton();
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
        if (registrando || ocupadoActividad) return;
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
        if (registrando || ocupadoActividad) return;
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
        fotoTomadaEn = performance.now();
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
        if (registrando || verificandoGps || ocupadoActividad || !fotoBlob || !estadoValido || diaVencido()) return;

        if (performance.now() - fotoTomadaEn > 60000) {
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

            // Mantener la misma fotografía y clave idempotente entre intentos.
            const claveRegistro = claveSolicitud;
            const fotoRegistro = fotoBlob;
            const momentoFoto = fotoTomadaEn;
            const { respuesta, resultado, posicion } = await enviarConUbicacion("registrar", claveRegistro, captura => {
                if (diaVencido()) throw new Error("Inició un nuevo día. Actualiza el reloj y captura otra fotografía.");
                if (!estadoValido || fotoBlob !== fotoRegistro || claveSolicitud !== claveRegistro)
                    throw new Error("El estado de tu jornada cambió. Actualiza el reloj y captura otra fotografía.");
                if (performance.now() - momentoFoto > 60000) {
                    limpiarFoto();
                    throw new Error("La fotografía expiró durante la validación. Captura una nueva.");
                }

                const datos = new FormData();
                datos.append("TipoMovimiento", codigo);
                if (anticipada) datos.append("TipoSalidaAnticipada", tipoAnticipada);
                if (tipoAnticipada === "Emergencia") datos.append("MotivoSalidaAnticipada", motivo);
                agregarUbicacion(datos, captura);
                datos.append("IdempotencyKey", claveRegistro);
                datos.append("Fotografia", fotoRegistro, "captura.jpg");
                alerta("Registrando movimiento...", "info");
                return fetch(`${baseUrl}?handler=RegistrarMovimiento`, {
                    method: "POST", credentials: "same-origin", cache: "no-store",
                    headers: { "RequestVerificationToken": token(), "X-Requested-With": "XMLHttpRequest" },
                    body: datos
                });
            });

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
            $("rcGpsDetalle").textContent = `Ubicación utilizada. Precisión reportada: ${posicion.coords.accuracy.toFixed(1)} m.`;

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
            // Una solicitud puede haberse guardado antes de perder su respuesta.
            // Consultar las marcas reales antes de permitir otro movimiento.
            if (estadoValido) {
                try { await cargarEstado(); }
                catch (_) { estadoValido = false; }
            }
            badge("rcGpsBadge", "No confirmada", false);
            $("rcGpsDetalle").textContent = mensajeGPS(error);
            alerta(mensajeGPS(error) + " Consulta tus movimientos antes de reintentar.", "danger");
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
            let consultando = false;
            const refrescar = async () => {
                ultimaInteraccion = ultimoTick = performance.now();
                if (document.visibilityState !== "visible" || registrando || ocupadoActividad || consultando) return;
                consultando = true;
                try { await cargarEstado(); }
                catch (e) { estadoValido = false; alerta(e.message, "warning"); }
                finally { consultando = false; }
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
                if (diaVencido() && !registrando && !ocupadoActividad &&
                    performance.now() >= siguienteConsultaDia) {
                    siguienteConsultaDia = performance.now() + 15000;
                    estadoValido = false;
                    if (fotoBlob) limpiarFoto();
                    void refrescar();
                }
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
