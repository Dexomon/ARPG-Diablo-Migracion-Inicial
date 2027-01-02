# GODOT-136C · Orientación en el teletransportador

Rama `feat/c-transit-atlas` sobre #610, `66adcdcb`, fuente de 158A.1 según el manifiesto de `play/godot` en `d29c4f87`. Esta entrega se puede revisar por separado de #611 y #612. A conserva la publicación y la validación dentro del juego.

## Qué cambia

- **Pueblos y refugios** selecciona la parada actual cuando figura en la red. «Mi ubicación» vuelve a su acto y diagrama. La lista y los botones muestran el mismo estado, región de referencia y motivo. El detalle de una plaza requiere una parada habilitada en la vista. La red normal contiene 25 pueblos, cinco refugios y cinco piedras de campo. Las líneas representan el esquema de tránsito, sin implicar que exista una puerta a pie.
- **Regiones de Admin** eleva el total de paradas a 65 al sumar 30 regiones laterales. Las cinco piedras de campo ya estaban contadas. Antes se dibujaban los mismos radios que en la red de pueblos. Ahora cada acto consulta las seis puertas entre sus siete regiones mediante `World.get_gate`. Por ejemplo, para llegar a Cantera de Niebla desde Sendero de las Raíces hay que pasar por Catacumbas de la Hiedra. Al quitar el acceso temporal desaparece la opción regional.
- **Rutas del mundo** usa el directorio original de 36 destinos. Prioriza la ubicación actual incluso en zonas sin viaje directo. «Visitadas» filtra el directorio y «Ubicarme» regresa a la zona actual si tiene ficha. La guía busca por anchura entre zonas descubiertas o activas, siguiendo el orden de `World.list_neighbors`. Las flechas indican los tramos visibles del acto seleccionado y el texto enumera los pasos restantes, incluidos los de otros actos. No se indica un atajo a través de una zona desconocida. Conocer el recorrido no habilita el traslado.
- **Solicitudes**. La vista de pueblos bloquea el reenvío de la misma revisión, vuelve a consultar el estado tras un rechazo y pide reseleccionar. Ocultar Rutas descarta la confirmación pendiente. Ambas vistas ignoran envíos ocultos. Arena conserva la última palabra sobre contacto, nivel, descubrimientos, combate, canalización y revisión. No se cambian guardados, red de Amigos, permisos, recompensas ni generación.

## Verificación externa

Linux, Python 3.12.14 y Node 24.22.3. Desde `godot-prototype/` pasaron seis comprobaciones en esta rama.

```sh
for t in c136_transit adventure obsidian_menus admin_destinations encargo_villages campaign_field_guide; do
  python3 -B tests/integration_qa_v2/$t.py || exit 1
done
```

La referencia Python de tránsito inspecciona catálogos y código, calcula 60 disposiciones geométricas teóricas y recorre 45.396 pares origen/destino en el grafo completo y retirando una zona cada vez. Es un modelo independiente. No ejecuta GDScript ni mide el dibujo de las fuentes.

En una copia temporal se aplicó el parche acumulado de #611 y #612 sin conflictos. Pasaron 14 comprobaciones Python (incluidas las seis anteriores) y tres oráculos Node. La combinación no se incorporó a la rama. Para repetir en una copia limpia de esta entrega con ambos commits disponibles, desde la raíz del repositorio y con Bash:

```bash
set -eo pipefail
git diff 5fccf88b ed7de623 | git apply
cd godot-prototype
for t in c136_transit c136_field_index c136_pose_view campaign_field_guide campaign_cast_bar c113_summon_guard c114_tactics c115_guardian_steps enemy_attacks enemy_grounding adventure obsidian_menus admin_destinations encargo_villages; do
  python3 -B tests/integration_qa_v2/$t.py
done
for t in collection_core/source_oracle encounter_ecology_v2/ecology_oracle presentation_v2/creature_motion/source_oracle; do
  node tests/$t.mjs
done
```

## Pendiente con A en Godot

No se ejecutó Godot. Desde `godot-prototype/`, con datos de usuario descartables y el proyecto importado, correr:

```sh
for t in integration_qa_v2/c136_transit waypoint_core/navigation_smoke waypoint_core/waypoint_smoke waypoint_view/view_smoke integration_qa_v2/settlement_transit_a integration_qa_v2/settlement_network_tour_a; do
  godot --headless --path . --script "res://tests/$t.gd" || exit 1
done
```

El nuevo caso usa proveedores de prueba y contrasta los 1.296 pares de destinos con distancias independientes. Los recorridos de A cubren Arena. Revisar también en PC a 960×540, 1280×720 y 1920×1080 con ratón, teclado y mando.

1. Abrir desde una piedra. Cambiar de acto, volver a la ubicación y comprobar foco, selección y pie de pantalla. La consulta no debe viajar.
2. Probar un pueblo sin activar y otro activo, doble pulsación y rechazo por revisión vencida. Verificar un único viaje y que la selección queda vacía tras el rechazo.
3. Armar el viaje en Rutas, alternar pestañas y comprobar que requiere confirmar de nuevo. Comparar la ruta a la Cantera antes y después de descubrir las Catacumbas.
4. Activar y desactivar Admin en una partida descartable. Revisar las cinco redes regionales y confirmar que el acceso temporal no agrega descubrimientos persistentes.
