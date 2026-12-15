# GODOT-114A — Advertencias de ruta regional en contratos de Expediciones

Base C exacta: #404, b8d76cd5645cb626394853dbca03dafc0da4a887, sobre A112A.
El control 113A de esa base completó las 69 suites en Godot 4.7.2 (Actions 49297559587), sin promoción.

## Cambio

El tablón de Expediciones puede incluir contratos que el rastreador regional no puede orientar al nivel actual (p. ej. élites al nivel 1). El panel ahora muestra una advertencia breve y un tooltip, únicamente mediante el proveedor opt-in de Expediciones. La proyección comparte el predicado de compatibilidad con el rastreador; usa una sola copia de access_snapshot por refresco.

No se impide aceptar un contrato ni se promete que todos los enemigos estén todavía vivos. La ausencia de destino regional no descarta otras actividades. No se cambian el generador canónico de ofertas, sus metas, las recompensas, la aceptación, los guardados, el balance ni la UI legacy sin proveedor.

## Comprobaciones

- Se amplió contract_tracker.gd: seis niveles, compatibilidad de criptas/ruinas/cavernas/élites/normales y acceso sin mutación.
- Nuevo contract_hint_panel.gd: diez comprobaciones de la UI y señal, tooltip, aceptación permitida, cobro conservado y limpieza de estado. Los snapshots de finalización son fixtures de presentación, no premios.
- Solicitar gate 114A sin promoción incluyendo las 69 suites anteriores, hub_trade (requiere --no-save, proporcionado por el gate) y el nuevo smoke de panel.
- El oráculo JS de gemas requiere JSONL como argumento; no es una suite directa del gate actual.
- Pendiente: ver resultado de Actions y validación de visual/foco/720p/1080p/FPS; no afirmar antes de ejecutar. No se modifica play/godot ni preview/edran-expediciones.
