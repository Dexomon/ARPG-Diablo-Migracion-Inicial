# Programador A — Coordinación e integración
TAREA ACTIVA: GODOT-005B · Clases de personaje.
Base exacta #43 03dba0ae2c861a90e47622736948816c8b4b7e2a; rama feat/godot-005b-character-classes. Core 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Leer AGENTS.md, HANDOFF y PARALLEL_API; conservar todos los controles y modos anteriores.
## Objetivo
Habilitar identidad de personaje de las siete clases canónicas (guerrero, cazador, arcanista, paladín, asesino, nigromante, monje) sin romper perfiles antiguos. El jugador debe elegir clase, obtener pieza inicial compatible, acceder a habilidades de clase y mantener la identidad al guardar/cargar. Los modelos de otras clases aún no existen: usar fallback original y diferenciar nombre/color, no duplicar assets existentes ni afirmar arte final.
## Rutas exclusivas
scripts/character/, scripts/player.gd, scripts/arena.gd, scripts/hud.gd, scripts/abilities/, scripts/integration/combat_bridge.gd, input_actions.gd, escenas necesarias, tests de clase, docs/HANDOFF.md y TASKS.md, contracts/PARALLEL_API.md, INSTALL_ORDER.md y ensamblador. No editar scripts/dungeons/, tests/dungeons/, DUNGEON_API ni docs/GODOT-006A, ni loot/, balance/, js/. C retiene dominio pasivas.
## Contrato y criterios
- IDs exactos de Balance con paladín acentuado; no alterar los IDs del catálogo de Loot. Retener Guerrero como valor por defecto y los dos IDs warrior_cleave/warrior_guard. Clase inmutable durante expedición; nuevo personaje mediante selector explícito, no cambiar la clase de una partida existente ni transferir equipo sin validación.
- Skill catalog: datos de clase, coste/recarga/alcance/forma/efecto y coeficiente. La migración completa de SK/COST/UNLK será 005C; no inventar fórmulas canónicas: habilidades de entrenamiento claramente provisionales. Si se usa perfil de ataque, resolver a través de Balance y respetar geometry/line-of-sight, snapshot stats, recurso y cooldown.
- Perfil: cls debe validarse antes de reconstruir inventario/taller; mantener edran-character-1 y compatibilidad #42/#43; aislar archivos si múltiples perfiles, no destruir ninguno. Si una carga falla proteger archivo. No conceder kit inicial al cargar.
- Menú y controles deben funcionar en modo calibrado, --demo/--training mantienen Guerrero y pruebas anteriores. Pruebas de siete clases, asignación de habilidades, rechazo de habilidad ajena, pieza inicial compatible, guardado/carga de clase, estados de UI y regresión. Reportar limitaciones de animaciones, kit, habilidades y aceptación física.
## En cola A
006B integración de mazmorra tras PR B. 005C habilidades canónicas y eventos de condiciones. 007B integración pasivas tras C. A no ocupa rutas B o C ni cambia contratos sin aviso. Cada trabajo se activa por edición de este archivo y mensaje con SHA.
