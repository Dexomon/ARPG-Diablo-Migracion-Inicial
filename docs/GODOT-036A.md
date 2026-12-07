# GODOT-036A — Primer pase UX posterior a prueba de Dexo (07/12/2026)

Base: GODOT-035A consolidada, PR #112, 5d7ceffa0d651c327aae3e378e54d07dc209dec5.
Objetivo: reducir texto repetido, hacer entendible la navegación y resolver el desplazamiento del contenido del grimorio; identidad visual original de Edran.

- Esc o botón Menú en HUD: acceso directo a inventario, habilidades, ficha, disciplinas, Paragon, progreso, mapa, mapa local (si región), diario, expediciones, códice, taller y Cubo; disponibilidad según estado. Volumen/pantalla y acciones de partida separadas. Mantiene pausa, confirmaciones y guardado previos.
- I: equipo de 7 ranuras, cuadrícula 6×4 de mochila con iconografía/rareza, detalle contextual y cuatro cambios con signo; conserva comparación canónica y precisión de tooltip, filtros y autoridad.
- K: barra 6 ranuras, lista de 20 habilidades con glifos de tipo, descripción/coste/recarga, 5 runas compactas con tooltips y efecto activo, acción fija. Anclajes centrados con márgenes explícitos y detalles desplazables.
- HUD: barra de combate iconográfica, nombre abreviado, recursos, cargas, enfriamiento y avisos relevantes. Se oculta mientras los paneles pausan la simulación; minimapas ajustan tamaño para no solapar barra.
- Menú principal → Opciones → Administración → Abrir laboratorio de combate: instancia dedicada, clase seleccionada, sin lectura/escritura de checkpoints, sin viaje a campaña; R reinicia, Esc permite volver al menú. Puerta física y marcador del Refugio retirados. Los escenarios técnicos directos existentes siguen disponibles para tests.
- B diseña mapas ampliados (040B–042B); D integra (005D–007D). C pausado. No se alteraron Balance, Loot, IA, reglas de habilidades, geometría regional, assets musicales ni esquema de perfiles.

## QA
Godot headless 4.7.2: 577/577 comprobaciones en 11 suites (UX_ADMIN 49/49, SKILL_GAMEPLAY 94/94, START_MENU 26/26, START_MENU_SAVE 9/9, SECONDARY_MENUS 157/157, CHARACTER_VIEWS 19/19, COMBAT_UI 24/24, REFUGE_EQUIPMENT 27/27, REGION_GAMEPLAY 45/45, ELITE_GAMEPLAY 79/79, AUDIOVISUAL_GAMEPLAY 48/48). Sin errores de script en dichas ejecuciones. Nuevo test con viewport real de 1280×720 y 960×540; comprueba encuadres, iconos, navegación y colisiones de HUD/minimapa. Guarda un personaje real en XDG aislado, inicia laboratorio, prueba guardado rechazado y retorno con checkpoint idéntico y XP exacta.

`XDG_DATA_HOME=$(mktemp -d /tmp/edran-ux-test-XXXXXX) godot --headless --path . --script tests/ui/ux_admin_smoke.gd -- --isolated-ux-test`

Límites: no se realizó inspección visual con GPU/monitor físico en esta sesión. Glyphs son de categorías originales, no ilustraciones definitivas individuales. Ficha, atlas, códice, diario, taller, Cubo y restantes paneles todavía requieren pase visual específico. Mapas nuevos no integrados todavía. Requiere feedback de Dexo en su PC.
