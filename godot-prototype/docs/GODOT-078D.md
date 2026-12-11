# GODOT-078D
Parent #284 66a548d943bf388ca54e543ab8841a759ee8886c. # 078D — baseline de distribución 086A
Referencia exacta [086A](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/d204a1d0848d52ea08b05a66562616bf5c7d29c7), nunca base de desarrollo. 34 comprobaciones reales de presencia de blobs y marcadores sobre 12 archivos del release mediante GitHub/V8. No se ejecutó motor.
## Matriz
- **ranged**: Disparo básico: trayectoria visible, acierto/fallo confirmado, desaparición y cambio de zona. Fuente `scripts/integration/basic_ranged_flights.gd` (fc229680d111885c914fa4392f7ca8f9fb06a56a), líneas 23.
- **streak**: Racha, objetivo y legibilidad en tres resoluciones; pausa y reinicio. Fuente `scripts/hud.gd` (e9659dfe8537b11fb066d6ed0e7d53f61b8c9b28), líneas 53, 431, 415.
- **packs**: Grupos, invocadores, distancia de activación y limpieza. Fuente `scripts/arena.gd` (079d6dea580676294eb91e7a0bc2e4227d4919e9), líneas 108, 109, 1436.
- **enemy**: Anticipación, élite/guardián; no asumir que fases 087A estén publicadas. Fuente `scripts/enemy.gd` (158ae25a5c65789679e8b5341991907437d7ba15), líneas 305, 315.
- **merchant**: Filtro por slot, comparación, compra rechazada y navegación. Fuente `scripts/ui/merchant_panel.gd` (5f0b1d606ba5dc7bdf47461f72c6a166539df9c0), líneas 14.
- **inventory**: Equipo, espacio, soltar, comparación y pausa. Fuente `scripts/items/inventory_panel.gd` (a15e68983508b19e078951b9de343251f6020c12), líneas 54.
- **socket**: Equipo visible, gemas y engarces. Fuente `scripts/ui/socket_panel.gd` (a04c0860929a60b53fc3537c9fa9cb8dbf2da94c), líneas 18.
- **stash**: Alijo, favoritos, estado y navegación. Fuente `scripts/ui/stash_panel.gd` (22f191502e9e429c8bc7555fddbd11d7631aa672), líneas 17.
- **loot**: Botín, recogida, densidad y tirones. Fuente `scripts/arena.gd` (079d6dea580676294eb91e7a0bc2e4227d4919e9), líneas 1937.
- **travel**: Exploración, puertas, minimapa, transición y retorno. Fuente `scripts/world/region_view.gd` (97611158d1e5c55b8efcbd6bf3e56bb21930c720), líneas 42.
- **configuration**: 1280×720 por defecto, GL Compatibility; verificar otras resoluciones. Fuente `project.godot` (d2ff5899a374cd030c275d82f89bd3962af5684a), líneas 10, 11, 15.
- **release**: Flags opt-in; no confundir existencia de archivos con activación. Fuente `docs/PLAYTEST_GODOT-086A.md` (fd242f306107b19a4c973a822fecda6866a60f1a), líneas 3, 4, 4, 4.
## Protocolo
Usar checkout desechable, usuario de prueba separado; no leer/copiar partidas existentes. F5 con los ajustes por defecto primero; luego 960×540, 1280×720, 1920×1080 y cada flag opt-in por separado. Anotar sólo estado enumerado por caso, versión de Godot y renderer; no nombres de jugador, paths locales, capturas con datos privados, logs brutos ni saves. No medir FPS por percepción; 087D añadirá captura opt-in separada. Comparar con referencia fijada, no con rama móvil.
Prueba de motor escrita: godot --headless --path godot-prototype --script tests/presentation_v2/live_playtest_baseline/smoke.gd. Pendiente. El oracle de Node revisa estructura, no reaudita código remoto.

