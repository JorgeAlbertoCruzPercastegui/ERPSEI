// wwwroot/js/saldo-vacaciones-perfil.js
// Requiere un elemento id="saldoVacacionesPerfil" en el layout o parcial del perfil.
(() => {
    let secuencia = 0;
    async function actualizarSaldoPerfil() {
        const elemento = document.getElementById("saldoVacacionesPerfil");
        if (!elemento) return;
        const solicitud = ++secuencia;
        try {
            const respuesta = await fetch(elemento.dataset.url || "/ERP/Vacaciones?handler=ObtenerDiasDisponibles", {
                credentials: "same-origin", cache: "no-store", headers: { Accept: "application/json" }
            });
            if (!respuesta.ok) throw new Error("HTTP " + respuesta.status);
            const saldo = await respuesta.json();
            if (typeof saldo !== "number" || !Number.isFinite(saldo)) throw new Error("Saldo inválido");
            if (solicitud === secuencia) elemento.textContent = `${saldo.toFixed(2)} día(s)`;
        } catch (error) {
            if (solicitud === secuencia) elemento.textContent = "No disponible";
            console.error("Saldo de vacaciones del perfil:", error);
        }
    }
    if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", actualizarSaldoPerfil, { once: true });
    else actualizarSaldoPerfil();
    document.getElementById("btnSidebar")?.addEventListener("click", actualizarSaldoPerfil);
    window.addEventListener("intranet:saldo-vacaciones-actualizado", actualizarSaldoPerfil);
    window.addEventListener("pageshow", e => { if (e.persisted) actualizarSaldoPerfil(); });
    document.addEventListener("visibilitychange", () => { if (!document.hidden) actualizarSaldoPerfil(); });
})();
