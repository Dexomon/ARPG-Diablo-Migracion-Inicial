# GODOT-010A — Primer ajuste de combate e interfaz tras QA de Dexo

Base QA inmutable #50 01a925631755dd2dacdc7abf85108cc74de545ab, núcleo 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Windows: Dexo confirmó arranque de la distribución play/godot; detectó HUD invasivo, listas y golpes interrumpidos por daño entrante.

## Cambios
- Player.receive_hit ya no modifica temporizador, snapshot, hit flag, habilidad ni animación al recibir daño no letal. La muerte sí cancela. Se conserva la regla de alcance, arco, línea de visión y único impacto por objetivo; no se promete daño contra objetivo inexistente o bloqueado. Visual.play acepta duración opcional; sincroniza duración del clip con ciclo APS sin modificar recursos importados ni fórmulas. No se elimina el clip del asset.
- Feedback de daño: números 3D transitorios y acotados a cinco por actor, representan HP realmente descontado; dorado para enemigo, rojo suave para jugador. Fallo si el ataque no aplica daño. No concede daño ni recompensa por sí mismo.
- Arena concentra pausa por visibilidad de los seis paneles. PROCESS_MODE_ALWAYS para la orquestación y UI; PAUSABLE para Player y cada mundo (arena/mazmorra), temporizador de eliminación de enemigo también pausable. Si pausa ya pertenecía a otro sistema, no la libera; salida/cambio de personaje libera sólo pausa propia. I/T/P/C/N/M abren, alternan o cierran; Escape cierra; acciones del mundo quedan bloqueadas mientras hay modal. Se preservan APIs de B y las autoridades.
- HUD compacto: vida/recurso/energía, habilidades/pociones y acceso a menús abajo; clase y oro/objetivos en esquinas. F1 revela estadísticas, XP, dificultades, controles de guardado y últimos eventos; no mostrar datos técnicos permanentemente. Minimap conserva su ubicación. No se quitan sistemas.
- Inventario: siete slots de equipo, 24 casillas de mochila, panel de inspección desplazable, colores según rareza, equipar/desequipar mediante autoridad previa. Modelos ItemList internos se mantienen por compatibilidad; no son visibles. Sin arrastrar/soltar aún. Tipografías y marcos originales simples, no arte final.
- B trabaja en cinco menús secundarios en tarea 010B, que se integrará independientemente. 006D queda pospuesta. Sin modificaciones de web, Balance/Loot, schema/perfil, núcleos B ni escenas.

## Reproducción
Godot 4.7.2 Linux headless. Ensamblar en carpeta nueva con tools/assemble-project.mjs como en INSTALL_ORDER. Usar XDG_DATA_HOME temporal y no probar sobre partidas reales.
- tests/combat_ui_smoke.gd: 23/23 demo ( -- --demo), 24/24 calibrado. Ataque pendiente preservado por daño/pausa, timer enemigo, un solo hit, miss, grid, propiedad, datos ocultos, modal exclusividad, muerte.
- Demo: smoke 21, inventory 30, abilities 24, quest 14, progression 31, loot_odds 497: todas exitosas.
- Montaje completo: calibrated_combat 28, class_selection 139, class_switch 8 (-- --no-save), dungeon_gameplay 46, dungeon_disposable 5 (-- --no-save), workshop 39 (-- --training), resonance_gameplay 46, loot_integration 37 (-- --training), paragon_allocation 15, character_profile 24: todas exitosas. Editor import exit 0. No capturas gráficas ni prueba Windows de esta corrección.
- El protocolo play/godot conserva nombre de proyecto, perfiles en user://, los modelos y todos los archivos runtime; no tocar main ni cambiar #50.
