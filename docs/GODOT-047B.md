# GODOT-047B — Atlas de rutas y transportador
Padre exacto PR #141 9cd36bd6135be9182501dd3975936df5e0718110.
Vista original de Edran, paneles azul nocturno/verde mineral y oro, grafo
de puertas por acto y directorio con 36 puntos; texto de estado y motivo
legible al seleccionar una piedra bloqueada. Atlas no suplanta minimapa,
no representa distancias ni rutas autorizadas. Viaje y regreso tienen
confirmación en dos pasos y cancelación de intención. Directorio con scroll,
foco por teclado, elección por mouse y botones fijos. Estado de canal,
combate, daño y espera de confirmación provienen de A.

## Archivos y API
- scripts/waypoint_view/route_graph.gd: diagrama de topología original,
  botones reales, selección por acto.
- scripts/waypoint_view/waypoint_view.gd: Control, configure/refresh,
  select_waypoint, action_requested y close_requested; no llama al runtime.
- scenes/waypoint_view/waypoint_view.tscn: escena instanciable.
- scenes/qa/waypoint_demo.tscn y tests/waypoint_view/{fixture,demo,view_smoke}.gd:
  demo explícita de QA con snapshots sintéticos, pruebas de pantalla y flujo.
- Ampliación WAYPOINT_API.md, sin alterar las firmas núcleo de #141.

## Reproducción
Godot 4.7.2.stable.official.ed1daf0bf Linux headless, proyecto aislado.
Desde godot-prototype:
```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script tests/waypoint_view/view_smoke.gd
godot --headless --path . --script tests/waypoint_core/waypoint_smoke.gd
godot --path . res://scenes/qa/waypoint_demo.tscn
```
La última línea es la demo gráfica para A/Dexo, no el arranque del juego.
Import headless exit 0; tres arranques demo headless con --resolution y
--quit-after 15, exit 0. Regresión WAYPOINT_CORE 57 211/57 211, 700 layouts,
0 omisiones ni fallos, repetida sobre esta entrega.
Validado mediante tres SubViewport reales: 960x540, 1280x720, 1920x1080.
432/432 comprobaciones, 0 fallos: rects exactos dentro del viewport (incl.
footer demo), sin intersección de marcadores, scroll de 36 filas, rueda,
mouse pulsado/liberado, foco y Enter, selección de mapa/directorio, motivos,
confirmación/cancelación, intención exacta, replay/duplicados, bloqueos,
cambio de personaje, invalidación por revisión y desmontaje síncrono.
Canalización actualizada sólo por proveedor, ninguna simulación o movimiento.

## Integración y limitaciones
A conecta proveedor de estado, perfil/contacto real, viaje/carga transaccional,
ciclo de canal cancelable, cierre/modal y atajos. La vista nunca teletransporta,
descubre, concede recompensas ni persiste. WorldTravel v1 sólo hub/campos;
secundarias visibles, bloqueadas como destino. No se cambia el mapa HUD
ni la escena existente del Refugio. Las pruebas comprueban entrada GUI y
geometría de controles en headless, no calidad visual en GPU o PC de Dexo;
validación gráfica con ratón real y QA integrada quedan pendientes.
