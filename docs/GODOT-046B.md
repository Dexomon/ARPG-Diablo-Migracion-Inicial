# GODOT-046B — Piedras de tránsito
Base exacta #131 fe65a76a413e95141ed1ced61c57faea7df9ae24.
36 IDs estables: Refugio y las 35 regiones v1. Catálogo, proyección geométrica y
modelo de autorización separados. Ver WAYPOINT_API.md para firma, límites y
handoff. No se modificó la integración ni #117.

## Pruebas ejecutadas
Godot 4.7.2.stable.official.ed1daf0bf (Linux headless, copia aislada del
proyecto; sin archivos del jugador). Desde godot-prototype:
```sh
godot --headless --path . --script tests/waypoint_core/waypoint_smoke.gd
godot --headless --path . --script tests/world_core/world_smoke.gd
godot --headless --path . --script tests/region_core/region_smoke.gd
godot --headless --path . --script tests/exploration_core/exploration_smoke.gd
godot --headless --path . --script tests/landmark_core/landmark_smoke.gd
godot --headless --path . --script tests/open_world_content/content_smoke.gd
```
- WAYPOINT: 57 211/57 211, 700 layouts (35 regiones × 5 semillas × 4 dificultades,
  extremos de nivel por dificultad), 0 omitidos, 3 fallback compacto,
  698 próximos a POI visible, 35 con huellas de hitos reservadas,
  distancia máxima a camino 4 celdas, 0 fallos. Prueba física del centro de
  Refugio v1 con esfera de 0,85 m a y=1 sobre la escena real.
- WORLD 39 044/39 044, REGION 130 147/130 147, EXPLORATION 13 642/13 642,
  LANDMARK 94 248/94 248 (2 omisiones legítimas de hitos anteriores),
  OPEN_WORLD_CONTENT 258 833/258 833.
- Datos inválidos, aislamiento de copias, orden de entrada, límites, contacto,
  combate, bloqueo, canal, campaña y restricción de WorldTravel v1.

## Pendientes de integración (A)
La proyección no es una prueba física regional: exigir reserva de huellas
reales del runtime y verificar colisión/navmesh y llegada en cada escena.
No se activa por cercanía calculada en este módulo. No se usa el ID local
como recibo: autoridad/perfil proveen desbloqueados y disponibles. Sólo hub/campos
son destinos de traslado v1, incluso si existen marcadores en secundarias.
Regreso rápido sólo desde campo y autorizado por A; propuesta canal de 3 s
de tiempo de simulación cancelable por daño, combate, bloqueo o cambio de
contexto. No hay temporizador ni recompensa aquí. Puente v2 posterior, con
adaptador de layout y escala real y mismos IDs, sin editar piloto.
