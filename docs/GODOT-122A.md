# GODOT-122A — Guardar y continuar la expedición desde el menú
Base: 121A 872ca32f21fc0b45f43fe23b6b5a90b0729acd17. Gate conjunto 121A+122A desde 120A oficial.

- Menú real de Expediciones: Guardar expedición desde refugio estable, Continuar expedición desde portada interna y pausa; se usa journal íntegro aislado, no guardado parcial.
- Prepara viaje, economía, tablero, eventos, diario y jugador en objetos nuevos; construye vista, actor y población antes de sustituir escena viva. Instala niebla, historial de actividades, última fisura, piedras y serial. No reinicia debrief al reanudar.
- Si existe checkpoint integral se prioriza éste; si no existe, se puede recuperar personaje antiguo iniciando mundo nuevo. Si ambos existen, botón explícito de personaje anterior; no hay fallback silencioso a un mundo nuevo ante corrupción del checkpoint integral. El guardado antiguo no se sobrescribe.
- Respeta --no-save, bloqueo en combate/instancia/efectos/recargas, verificación semántica, fallback de slots. Mensajes de error conservan la expedición viva.
- Smoke aislado del menú real: antiguo guardado, viaje, baja, retorno, fisura abandonada, guardar, alterar jugador, cargar desde pausa, regreso al campo sin respawn, carga explícita de personaje anterior y conservación del slot integral.
- Validación de motor pendiente; no certificar publicación ni compatibilidad visual/FPS hasta resultados reales. Se mantiene el modo piloto Tormento sin economía fuera del guardado.
