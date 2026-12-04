# GODOT-005B — Identidades y selección de personaje

Base gameplay PR #43 03dba0ae2c861a90e47622736948816c8b4b7e2a; core Codex 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Entrega acumulativa, no merge. Diseño original Edran.

## Qué se puede jugar
- Selector N en modo calibrado, siete personajes con identidad canónica. Dos confirmaciones para abandonar la expedición. Guarda primero (si está habilitado); si no puede guardar, no cambia clase. Al cargar no entrega nuevo kit. Con --no-save advierte que descarta sesión.
- Catálogo central de clases con atributo principal, alcance y forma del ataque básico; base de equipo inicial compatible mediante Loot 2.0. Balance resuelve estadísticas de cada clase; no se duplican curvas.
- 14 habilidades de entrenamiento (dos por clase). Barrido/Guardia existentes se conservan. Alcance provisional y daño calibrado con coeficiente igual a daño entrenamiento / 28. Distancia de ataque single = blanco vivo más cercano visible en arco; los ataques de arco/círculo pueden alcanzar varios; sin daño doble por referencias repetidas. Acción self usa Guardia.
- HUD e inventario toman la identidad real. Modelos de Guerrero/esqueletos se siguen cargando; seis clases usan cápsulas originales distinguidas por color. No se incluyeron nuevos binarios.
- Guardados edran-character-1 separados por clase, mismo root de Guerrero. Reconstrucción valida clase exacta, equipo, XP, taller e identidades de Cubo. No se alteran los archivos ajenos. Al reiniciar Godot el selector inicia en Guerrero (no persiste selección de última clase); para acceder a otro perfil N.

## API e instalación
Ver PARALLEL_API.md y INSTALL_ORDER.md. Ensamblador sin cambios de pin; integra archivos copiados con Git, no requiere nodos nuevos manualmente.
```sh
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot-Clases"
godot --headless --path ../Edran-Godot-Clases --editor --import --quit
godot --headless --path ../Edran-Godot-Clases --fixed-fps 60 --script tests/class_selection_smoke.gd -- --require-classes
godot --headless --path ../Edran-Godot-Clases --fixed-fps 60 --script tests/class_switch_smoke.gd -- --no-save
```

## Resultados repetidos en montaje real
Godot 4.7.2 Linux headless: editor sin errores. Montaje con los tres modelos publicados y núcleo fijado:
| Suite | Aprobadas |
|---|---:|
| class_selection_smoke (IDs, casts, aislamiento de 7 partidas, UI) | 140/140 |
| class_switch_smoke (N, doble confirmación, dos recargas reales) | 8/8 |
| calibrated_combat | 28/28 |
| character_profile | 24/24 |
| paragon_allocation | 15/15 |
| equipment_guard | 9/9 |
| resonance_gameplay | 46/46 |
| arena/demo | 34/34 |
| inventory | 30/30 |
| abilities | 24/24 |
| quest | 14/14 |
| progression | 35/35 |
| loot_odds | 497/497 |
| loot_integration (training) | 37/37 |
| gem_bridge (training) | 14/14 |
| workshop (training) | 39/39 |

Montaje sin modelos: mismos resultados salvo arena 21/21; selección y recarga reales también pasan. Node: 163/163 suite web. Código del núcleo fijado no modificado. No se probó visualmente en Windows, ni rendimiento gráfico.
## Pendientes honestos
Las 14 habilidades son ejercicios locales, no el catálogo original de habilidades, desbloqueos, estados, maná/ira/foco etc. No hay proyectiles, invocaciones, árboles de habilidad, equipamiento visible de otras clases o guardado en campaña plena. La UI no pausa enemigos. Selección no transfiere equipo entre clases. Próximo: 006B integra el núcleo de mazmorras publicado por B y después 005C migra habilidades canónicas. 
