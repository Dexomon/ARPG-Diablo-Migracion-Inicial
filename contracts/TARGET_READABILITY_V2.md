# TARGET_READABILITY_V2 — GODOT-018D (QA candidata)
Base #155 ad8076e9e86e96e2f3abb4f001bf9589dbdce928. No modifica Visual/Enemy/arena/player/puntería/colisiones/daño. Dependencias CORE-001/003 sin evidencia completa, CORE-015 no cerrado. Uso exclusivo de QA hasta aprobación A.
## Comparación
Shader A #150: expansión 0.035 en espacio local, material overlay reversible. Una escala local acumulada 1/16 implica 0.0021875 m nominales; esto no prueba defecto visible. Candidato `outline_world.gdshader`: `world_vertex_coords`, normal normalizada, ancho configurable 0.015–0.10 m (default 0.055), paletas amber/cyan/dark, un material por controlador, depth test por defecto (no x-ray solicitado). No se ha compilado ni renderizado; comprobar normales, culling, skinned mesh y oclusión en GL Compatibility real.
## API
`scripts/presentation_v2/target_readability/outline_preview.gd` Node, sólo sobre copias de QA.
- configure(scope:Node3D)->bool exige scope en árbol; select sólo descendientes, no mundo entero.
- set_style(palette:String,width_m:float)->bool valida sin mutación inválida.
- set_target(target:Node3D)->bool selecciona uno; null limpia. refresh() actualiza hijos visibles y descarta eliminados; no polling automático.
- clear() restaura overlays originales sólo si todavía pertenecen a este controlador; si otro dueño cambia el overlay, lo conserva y no vuelve a tomarlo hasta nueva selección.
- inspection() contadores/copias, no referencias. tree_exiting limpia; no tocar MaterialOverride, hitboxes, datos de juego.
No usar ambos controladores simultáneamente. A debe decidir integración y probar puntería, alcance y paredes; nunca inferir selección real desde overlay. La propuesta de paletas no demuestra accesibilidad completa.
## Pruebas reales disponibles
Oracle JS ejecutado: 1122/1122 verificaciones estáticas/matemáticas de shader exacto, escalas uniformes y no uniformes, seis combinaciones de altura/tamaño ortográfico, 79 IDs/metadata. `node godot-prototype/tests/presentation_v2/target_readability/outline_oracle.mjs`. No rasterización, no shader compile. `godot --headless --path godot-prototype --script tests/presentation_v2/target_readability/outline_smoke.gd` escrito, no ejecutado. Demo `godot --path godot-prototype --script tools/target_readability_v2/outline_gallery.gd` (7 clases, 7 criaturas, fallback; flechas, 1 original/candidato, 2 paleta, 3 tamaño 13/18, 4 muro, Esc). Requiere import previa. Capturar comparativas 960×540, 1280×720, 1920×1080 con luz clara/oscura y pared: comprobar contorno continuo, no x-ray, visibilidad en movimiento, no overlay huérfano y legibilidad en horda. Horda smoke 32/64/128 fallback sintéticos para transiciones, no benchmark de render real. No afirmar FPS.
