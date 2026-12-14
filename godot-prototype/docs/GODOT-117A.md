# GODOT-117A — Checkpoint de recibos y contratos liquidados
Base: 116A 655bf222e2f0d482a33bae4b75acaebc2c93bde1.

## Implementación
- Payload edran-v2-reward-session-1: ID de expedición, semilla, dificultad, perfil de personaje, tablero canónico y recibos completamente liquidados en orden FIFO.
- Captura sólo cuando no hay objetos pendientes ni recibos en cola. Comprueba que el tablero corresponde a la expedición y que todas sus bajas/cobros coinciden con el ledger.
- Prepara nuevas autoridades de personaje, taller, progresión y tablero, preservando la identidad de sesión. Normaliza números JSON y regenera perfiles de combate y secuencia determinista de botín, sin insertar las piezas ni volver a otorgar oro o XP. Comprueba recibos de economía y progresión, contratos cobrados y resultados de fisuras. No confunde cargar personaje para nueva expedición (ID nuevo) con reanudar la misma.
- Verifica coincidencia exacta de recibos, cadencia de botín y tablero tras captura. Los premios previamente cobrados no vuelven a liquidarse al reproducir el evento.
- Prueba dedicada de JSON, replay, datos alterados y continuación determinista de botín; ampliación de la prueba de fisura real.

## Límites
No es un mecanismo antitrampas ni una autoridad que pueda emitir premios desde datos guardados. No escribe archivos ni cambia el comportamiento de carga de personaje existente. La integración en un guardado completo debe reunir este payload y el viaje 116A, más niebla, resultados de instancias, piedras, eventos, diario y posición/vida del personaje, con verificación cruzada y publicación atómica. Las pruebas de motor de 117A aún dependen del gate.
