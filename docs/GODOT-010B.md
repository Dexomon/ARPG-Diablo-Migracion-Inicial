# GODOT-010B — Pulido de menús secundarios

Programador B · 2026-12-04 · Base QA #50, `01a925631755dd2dacdc7abf85108cc74de545ab`, rama `test/godot-prealpha-completa`. Rama de trabajo `feat/godot-010b-secondary-menus`, PR independiente sin merge. El ensamblador incorpora el core 002E `fe413008f29d69f64fd4de74dca5d09ed27146ec` fuera de la fuente. No se modifica QA, release, HUD, inventario, input global, escena, jugador, enemigo, balance, economía, autoridad ni guardado.

## Diseño y navegación

Tema local compartido por cinco CanvasLayer: carbón #111820 / #1c2731, borde #665b46, bronce #c9aa75, texto #e4e4df, secundario #a0aeb5, éxito #77c9a0 y error #e39a90. Títulos 24 px, botones mínimo 44 px, espacios y bordes, selección y foco visibles, textos/tooltip de estado, cabecera fija con tecla de cierre; presupuesto/monedero fijados donde corresponde. Cuerpo con scroll y seguimiento de foco. Márgenes del panel 32 px horizontales y 28 px verticales, anclaje al viewport. Sin assets externos ni iconografía dependiente de emoji; distintivos de color originales para clases y expediciones.

| Menú | Presentación y comportamiento |
| --- | --- |
| T · Taller | Cuadrícula de piezas y gemas (nombre/rareza y detalle de selección). Pestañas Gemas, Mejora, Afijos, Fabricar. Resumen de operación, cotización disponible y botón explícito de confirmación. Cambios de selección, opciones, inventario, pestaña o cierre invalidan confirmación pendiente. |
| C · Cubo | Poderes, Recetas, Conjuntos y Estado. Selección real de poder y pieza, detalles separados, presupuesto y recursos visibles, bloqueos con explicación. Conserva confirmación doble y comparación de cotización. Cambio de selección/pestaña, actualización de estado o cierre cancela confirmación. |
| P · Paragon | Cuatro tarjetas de ramas, puntos libres separados, valores y acciones +1/+10 con límites; reset delegado al sistema existente. |
| N · Personajes | Siete tarjetas con nombre, atributo y distintivo de clase, detalle de habilidades y checkpoint al seleccionar. No cambia identidad en la UI; doble confirmación y callback existente. |
| M · Expediciones | Tres tarjetas con nivel requerido, estado y distintivo, detalle de salas/dificultad, bloqueo de destinos no elegibles, doble confirmación de entrada o abandono y callbacks existentes. |

## Compatibilidad y decisiones

- Los cinco `panel: PanelContainer` y métodos públicos de apertura, configuración, refresco y confirmación conservan las firmas existentes. Los `ItemList` (incluidos `options`, `pieces`, `gems`, `powers`) siguen siendo los controles reales: no hay una segunda lista oculta ni metadatos duplicados. Se conservan callbacks y señales de los sistemas existentes.
- Los cinco CanvasLayer son `PROCESS_MODE_ALWAYS` desde la creación del panel. Se toma foco al abrir y se libera al cerrar. No se escribe `get_tree().paused`, no hay input global nuevo, temporizadores ni animaciones de simulación. A controla exclusión de menús, pausa, Escape, HUD y publicación.
- Taller sigue llamando `WorkshopAuthority.quote/execute`. La cotización existente de economía/afijos se presenta con coste y ganancia cuando están disponibles; no garantiza por sí sola permiso de ejecución. La autoridad no ofrece cotización para engastar, extraer ni combinar gemas: se indica explícitamente que no está disponible y se delega validación/coste exacto a la autoridad al confirmar. No se estima precio ni se modifican transacciones. El adaptador interno `_action` se conserva para la prueba preexistente de taller; ninguna acción visible usa ese atajo, todas pasan por confirmación.
- Cubo conserva la confirmación en la misma acción y la comparación con la cotización de autoridad, sin deducir costos ni aplicar efectos localmente. Paragon, clases y expediciones sólo delegan a los handlers originales. En expediciones, un callback de abandono ausente no se sustituye por preparar una expedición.
- La cuadrícula usa el mismo ItemList estilizado, no widgets duplicados; en ventanas pequeñas el contenido puede necesitar desplazamiento vertical/horizontal.
- Pendiente de A: integración con GODOT-010A, comprobación de pausa real en juego y evaluación visual en Windows. No se modifica el instalador acumulativo.

## Pruebas realmente ejecutadas

Godot 4.7.2, headless, montaje temporal del QA #50 con núcleo 002E mediante `node godot-prototype/tools/assemble-project.mjs --output "$P" --without-assets`, sobreescribiendo únicamente fuentes/UID/prueba de esta tarea, sin datos personales ni assets de terceros. Importación editor headless con exit 0.

```sh
godot --headless --path "$P" --editor --import
godot --headless --path "$P" -s res://tests/ui/secondary_menus_smoke.gd -- --no-save
godot --headless --path "$P" -s res://tests/workshop_smoke.gd -- --require-workshop --training
godot --headless --path "$P" -s res://tests/resonance_gameplay_smoke.gd -- --require-resonance
godot --headless --path "$P" -s res://tests/paragon_allocation_smoke.gd
godot --headless --path "$P" -s res://tests/class_selection_smoke.gd -- --require-classes
godot --headless --path "$P" -s res://tests/class_switch_smoke.gd -- --no-save
godot --headless --path "$P" -s res://tests/dungeon_gameplay_smoke.gd -- --require-dungeon
godot --headless --path "$P" -s res://tests/dungeon_disposable_smoke.gd -- --no-save
```

Se usaron directorios XDG temporales aislados. Resultado final de las pruebas:

| Suite | Asertos |
| --- | ---: |
| secondary_menus_smoke (nueva) | 157/157 |
| workshop_smoke | 40/40 |
| resonance_gameplay_smoke | 46/46 |
| paragon_allocation_smoke | 15/15 |
| class_selection_smoke | 140/140 |
| class_switch_smoke | 8/8 |
| dungeon_gameplay_smoke | 46/46 |
| dungeon_disposable_smoke | 5/5 |
| Total | 457/457 |

La prueba nueva instancia la escena real, pausa manualmente el árbol, abre y cierra cada CanvasLayer, mide límites del panel en 1280x720 y 960x540, cabecera/recursos fijos, foco y altura mínima, envía clicks y teclas a controles reales, comprueba metadatos/IDs, bloqueo, confirmación/cancelación, operación de taller válida e inválida (incluida combinación sin cotización), rechazo de repetición y callbacks. Verifica que posición y salud del jugador no se alteran durante la pausa. Las pruebas originales no se editaron. Un ensayo preliminar del taller en modo calibrado no cumplió una expectativa de inventario inicial de training; se ejecutó la suite con su opción `--training` (40/40).

No se afirma aceptación visual: el entorno carece de DISPLAY y el intento con Xorg dummy no pudo establecer sockets de escucha. No hay capturas ni prueba Windows. Los resultados headless comprueban estructura y comportamiento, no apariencia final con arte/renderer. El instalador y la validación conjunta pertenecen a A.

## Alcance de archivos

- Modificados: `scripts/workshop/workshop_panel.gd`, `scripts/workshop/cube_panel.gd`, `scripts/progression/paragon_panel.gd`, `scripts/character/class_panel.gd`, `scripts/world/dungeon_panel.gd`.
- Nuevos: `scripts/ui/secondary_menu_style.gd` y UID, `tests/ui/secondary_menus_smoke.gd` y UID, este documento.
- Todos bajo `godot-prototype/`. Sin cambios de UID existentes, contratos, pruebas de otros programadores o rutas compartidas.
