# GODOT-038B — Recorrido visual piloto
Base #106. Referencias 032B (hitos + planner), 033B (kit + perfiles), 034B
(NPC/servicio; no instanciar), 035B (sectores), 029A #92 (escala y posición).
Originales: cresta de alisos, raíces erosionadas, postes de indicación, tejado
reparado, jarra de arcilla, dovelas, pilar quebrado y relieve bajo musgo.
Módulos ArrayMesh (extrusión y loft originales sobre helper 033B), siete
materiales mate de corteza/cobre/piedra/musgo; sin arte externo ni nuevos binarios.
La escena abre en refugio (kit 033B, no otro sistema de interiores), luego avanza
por aproximaciones visuales a los sitios, cresta y ruinas con Espacio. Terreno
demo MultiMesh con ruta BFS entre puertas existentes y vestíbulo; no transición
real. El secreto existe como relieve discreto y no marcado. Los mapas están
separados espacialmente sólo en la demo, no coordenadas de viaje reales.
9 m campos, 6 m secundarios. Toda decoración se limita a huellas validadas;
las piezas de sitios dejan cruz central libre. La vista acepta las reservas de A,
omite si hay conflicto, no genera nuevas colisiones/actores. No duplicar arte
ya montado: A selecciona representación y activa sectores opcionales.
## Reproducción
Godot 4.7.2 Linux:
- `godot --headless --editor --path godot-prototype --import --quit`
- `godot --headless --path godot-prototype --script tests/slice_landmark_view/smoke.gd`
- `godot --headless --path godot-prototype res://tests/slice_landmark_view/demo.tscn`
- Vista real interactiva: sin --headless; Espacio cambia cámara.
Demo headless semilla 42: 5 IDs f0 + 4 r0 montados, 11 vistas, cero omisiones.
No certifica GPU, sombras, FPS, oclusión en movimiento, estética ni QA física.
Smoke: 27.472/27.472 comprobaciones, 32 layouts (8 semillas × 2 dificultades × 2 zonas),
288 piezas, 9 IDs. Bounds, escala/transform, mallas sin colliders ni áreas,
BFS incluso excluyendo huellas de hitos, protección gate/spawn/prop/actor,
cruz libre, recursos reutilizados, rechazo de adulteración, reconstrucción y clear.
