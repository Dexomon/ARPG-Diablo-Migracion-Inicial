# 146A · Primera etapa de actividades normales

Base funcional 145A.1 #560. En scripts/integration/regional/offer_run_a.gd, una instancia por oferta de tipo proposal. Las cinco familias respaldadas por eventos siguen usando EventState. No habilitar capacidades por la mera presencia del script.

## Contrato para Arena

1. Construir el contexto real de Offers.select con revisión vigente, visita única, nivel, sitios colocados y accesibles, sitios ocupados o completados excluidos y spawns vivos disponibles por sitio. Publicar sólo las capacidades con consumidor físico conectado. No reservar al abrir el mapa.
2. Al aceptar, regenerar la disponibilidad, verificar que siga libre y construir targets por ID de fase. Cada valor es una lista con exactamente los IDs requeridos. interact usa el sitio original, inspect marcadores distintos, rescue identidades de civiles, defeat bases de spawn elegibles. No sacar esos IDs de la UI. Pasar a start(layout, authority, selection, offer_id, targets, limit) con el límite original. Sólo confirmar reservas si start acepta y la operación es atómica. No ejecutar la validación por frame.
3. Usar set_paused al abrir/cerrar paneles y advance_ms con delta simulado acumulado en milisegundos antes de enviar eventos. En el límite exacto vence. record(visit, revision, offer, phase, kind, id) sólo desde una interacción en rango, llegada física de un civil o baja confirmada. Las fases avanzan una vez. snapshot devuelve datos de presentación y nunca paga.
4. Cancelar por death, travel, exit, abandon o invalidated y soltar reservas también en timeout y completed. La autoridad de Arena deberá conciliar el resultado con el recibo persistente por personaje antes de entregar premios. No cambiar perfiles, Admin o Expedición.

## Evidencia

Godot 4.8 headless en copia reducida con generador, planner, catálogo y selector de la distribución. Ejecutar desde la raíz del proyecto con `godot --headless --path . --script res://tests/regional_gameplay/offer_run_a.gd`. Resultado local 652 comprobaciones, 0 errores. 35 regiones × 4 dificultades, semilla 713, sin capacidades se suprimen ofertas. Un recorrido positivo y negativos por cada una de siete plantillas en el primer contexto elegible. Los contactos y disponibilidad son datos de prueba. No demuestra navegación, escolta, combate real, persistencia, recompensas ni interfaz. Queda pendiente conectar esos consumidores en partida normal. No se activa contenido en play con este bloque.
