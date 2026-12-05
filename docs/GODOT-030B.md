# GODOT-030B — descubrimiento y HUD de eventos

Depende de 028B y 029B. Sin cambios fuera de archivos exclusivos. Los marcadores originales usan primitivas low-poly agrupadas por forma y material: campamento, altar, atalaya, ruina, refugio, estandarte, portal y cristal. Paleta por bioma; pocas luces no proyectan sombras; sin enemigos, colisiones, navegación ni minimapa. El portal es solamente decorativo. La huella no ocupa la celda completa y la geometría queda baja. Las posiciones son locales al nodo; A controla montaje y contacto.

El HUD independiente muestra estado, nombre, fase, progreso y reloj provistos por A. Botones emiten intención solamente si el proveedor permite; no llaman progresión, guardado, recompensa ni combate. Si la autoridad rechaza, muestra mensaje sin modificar estado. Sin pausa global. Capas y posición son provisionales hasta montaje A; comprobar composición visual cuando se integre. Los límites de posiciones/remplazos son deliberadamente conservadores.

## Validación real

Godot 4.7.2 headless: `godot --headless --path godot-prototype --script tests/discovery_view/discovery_smoke.gd`: **10321/10321** comprobaciones; las 35 regiones, tiles 3/6/9, transformaciones locales, límites de cada malla, luces, recursos, ausencia de física, repetición, copias, entradas inválidas, teardown, visibilidad y señal; HUD a 960×540 y 1280×720, temporizador real, pausa, callbacks rechazados y repetidos. El backend dummy no lee transforms MultiMesh GPU; las AABB se calculan de las mismas transforms enviadas. No se afirma verificar píxeles en headless.

Integración: consultar DISCOVERY_VIEW_API; A decide dónde montar, cuándo llamar request_interaction/refresh y valida contacto/revisión/permiso. Sin modificar archivos A ni instalador, ni merge.
