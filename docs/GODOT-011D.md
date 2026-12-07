# GODOT-011D · Taller del Juramento
Base #126 fbc9c2f46bf50dea6559d335364cfb4a7b5931aa. Extiende el mismo Control, mode create. Original Edran: alcoba de juramento, anillo de bronce y sello SVG propio original, dos luces escultóricas laterales, cámara de cuerpo completo con leve ángulo hacia suelo para mostrar plinto. No replica escenario externo. Se previsualiza una clase a la vez (7 opciones reales), modelos existentes con idle, giro manual 45° y arrastre, descripción/rol/primeras 2 habilidades con niveles reales de skill_core (14 muestras, sin alterar skills), fallback retrato, lista scroll/foco, reduced motion. Geometría procedural Godot; modelo previo de colección no es arte definitivo.
Borrador local de nombre (1–32 Unicode tras trim), dificultad real 0–3 cuando proveedor anuncia indices, apariencia base {} (sin falsa personalización). Revisión explícita, edición/escape, cancelar, confirmación exacta de intención, respuesta error de proveedor y retry bajo permiso real. Sin éxito local, IDs, guardado, cambios de partida, cambio de escena, economía, AudioServer/InputMap/ProjectSettings. Legacy bloquea clase ocupada incluso con allowlist: sólo A habilita multiPerClass + allowlist tras aislamiento real. Si no anuncia dificultad, Normal; A decide disponibilidad. Contrato CHARACTER_LOBBY_VIEW_API v1.1. Se conserva #126: mejora click en cuerpo/plinto por AABB de mallas pose actual, réplica de snapshot idéntico no es recibo, actual foco/Enter verificado.
## Pruebas reproducibles
Godot 4.7.2 Linux headless, copia aislada de dependencias exactas #122/#126, #123 lectura; no checkout completo, project.godot mínimo sólo local compatibility. Import exit 0 sin ERROR. Desde godot-prototype:
```sh
godot --headless --editor --import --quit
godot --headless -s tests/character_lobby/test_creation.gd
godot --headless -s tests/character_lobby/test_lobby.gd
godot --headless -s tests/class_presentation/test_class_presentation.gd
godot --headless -s tests/ui_feedback_view/test_ui_feedback.gd
# Repetir con 960x540, 1280x720, 1920x1080
godot --headless --resolution 960x540 --quit-after 25 res://scenes/qa/character_lobby_creation_demo.tscn
godot --headless --resolution 960x540 --quit-after 25 res://scenes/qa/character_lobby_demo.tscn
```
| Suite (pasada final) | Aprobadas |
|---|---:|
| CHARACTER_CREATION: 7 clases, 3 resoluciones, pre-ready, cap, nombre, dificultad, skills, modelo real, giro, reduced, confirmación/cancelación, rechazo, multi fixture, stale/idéntico, layout y cleanup | 438/438 |
| CHARACTER_LOBBY: 7 cuerpos/plintos y vacíos, clic, Enter real (SubViewport.push_input), bloqueadas, páginas/duplicados, errores, fallback, cleanup | 453/453 |
| Modelo ausente (copia descartable sin class-monje.gltf, limpia de imports previos; reimport y test_missing_model.gd) · salón + taller | 13/13 |
| CLASS_PRESENTATION (modelos/35 clips y arte) | 240/240 |
| UI_FEEDBACK | 1248/1248 |
| **Total pasada final sin sumar pasadas previas** | **2392/2392** |

Ambas demos en tres resoluciones exit 0. Fixture claramente rotulado; no creación de perfil ni salida a juego, demo rechaza explícitamente confirmación (sin autoridad). Los test verifican emisión exacta e incorporación sólo al recibir roster de prueba. El layout utiliza SubViewport con tamaño real y rects de CTA/campos, cuerpos dentro de proyección; no screenshot/render físico.
### Medición puntual CPU headless (no FPS/GPU)
| Resolución | Altura de cuerpo Arcanista proyectada px | Cambio select→create + 3 frames | Nodos totales | Memoria estática proceso |
|---|---:|---:|---:|---:|
| 960×540 | 165 | 20.297 ms | 247 | 36,076,047 B |
| 1280×720 | 290 | 20.622 ms | 247 | 36,338,795 B |
| 1920×1080 | 538 | 20.465 ms | 247 | 36,348,147 B |
Salón con 7 modelos (pasada final 011D, panel taller montado pero oculto y geometría adicional): 686 nodos, 37.41–37.76 MB memoria estática proceso, 34.98–47.83 ms construcción+3 frames. CPU no es GPU/render real, no VRAM/picos; limpieza de nodos vuelve al baseline. Import/GLTF y clips reales, geometría/materiales/rects verificados. No display compatible en entorno para screenshots ni escucha física; QA Windows, legibilidad/gráfica, FPS y navegación hardware pendientes de A/Dexo. Módulos de entrega 008D/009D y restantes A/B/C sin modificaciones. A incorpora router, autoridad de roster/perfil, cap 16 y opciones; no merge, play/godot ni distribución por D.
