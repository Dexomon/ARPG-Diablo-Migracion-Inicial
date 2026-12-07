# Actualización operativa · 07/12/2026
Ver [consolidación y portada 3D](PLAN_CONSOLIDACION_Y_PORTADA_2026-12-07.md): estado actualizado al juego 039A, A integración escalonada, B mundo/actividades, C portada/opciones, D selección y creación 3D; mapa piloto #117 pendiente físico, C/D nuevas entregas pendientes de conexión. El inventario histórico inferior no es estado actual.

---
# Actualización de prioridad · 05/12/2026
Ver [dirección de producto aprobada](DIRECCION_PRODUCTO_2026-12-05.md) para alcance y puertas P0–P3. Este inventario anterior conserva historia y no sustituye los estados recientes en CHAT y tasks. A #92 publicado, B #101 y C #99 listos para revisión, C pausado, D 001D–004D autorizado. P0 primer slice Acto I, combate fluido con profundidad táctica selectiva, persistencia, loot/Atlas, audio. Contratos/fisuras/desafíos siguen en el plan junto a expediciones/cacerías/jefes y mazmorras; ampliar después de validar núcleo.
---

# Migración Edran: inventario de sistemas y plan de entrega
Referencia web: árbol de #43, que conserva el JS original y módulos separados; fuente de verdad de balance en js/balance-v2, no copiar interfaz ni reintroducir lógica clásica si ya tiene sucesor aprobado. Las filas son un inventario técnico, no promesa de que la versión web esté terminada. Estados: NÚCLEO (port puro verificado), INTEGRADO (funciona en arena), PARCIAL (alcance limitado), PENDIENTE, PROPUESTO. Prueba gráfica física pendiente para todo. El historial de PR conserva evidencia.
| Sistema / referencia web | Godot a #47 + núcleo B #46 | Trabajo restante | Propietario / tarea |
|---|---|---|---|
| Curvas, economía matemática y encuentros; js/balance-v2/core, encounters, character, equipment, calibration | NÚCLEO #31; INTEGRADO #42 | Comparar combate natural, afinar habilidades y tasas sólo con aprobación | A + C QA |
| Generación/rareza/calidad/afijos; loot.mjs | #35 NÚCLEO, #38 INTEGRADO | drop por fuentes adicionales, tabla de contenido y loot visual | A |
| Gemas; gems.mjs | #37 NÚCLEO, #40 INTEGRADO | legendarias obtenibles, XP de fisuras, ventanas y proc curación, catalizadores | A |
| Taller/economía; economy.mjs | #39 NÚCLEO, #40/42 INTEGRADO | ingresos de contratos y actividades, comerciantes, precios/reciclaje confirmado, progresión de recursos | A |
| Únicos/sets/Cubo; powers.mjs sets.mjs cube.mjs | #002E NÚCLEO, #43 INTEGRADO; #45 single/area | flags después de esquiva, alternancia, recurso bajo, invocaciones y perf de recetas | A |
| Clases y habilidades; CFG.classes, SK, COST, UNLK, js/main.js | PARCIAL #45: siete clases, 14 habilidades de entrenamiento, perfiles aislados | 005C port canónico del catálogo completo, recursos distintivos, desbloqueos, invocaciones, proyectiles, estados y balance de rotaciones | A |
| Combate, colisiones y controles; main.js, gameplay-v2/combat.mjs | PARCIAL: WASD, arc/guard, APS/defensa, BFS de tile #47 | puntero, apuntado prioritario, enemigos rango/elemental, navegación multitudes/navmesh, colisiones dinámica, mando/táctil, animaciones, telegráficos | A / futura tarea separada |
| Nivel/XP/Paragon; game-v2/progression.mjs, main.js | #42 INTEGRADO | Renacer, campaña, caps y economía endgame, no confundir rango con pasivas | A |
| Modalidades de exploración; main.js world/loadZone/travel/riftQ | PARCIAL #47 INTEGRADO 3 mazmorras físicas, portal/minimapa; #46 NÚCLEO contratos/fisuras verificado | 006D integración de rift/contrato y premios; 008B grafo mundi/actos, 008D física; tormentos y desbloqueos, piedras, gem XP | B núcleo / A escena |
| Misiones/NPC/diálogos; main.js y docs/world | PARCIAL: misión de arena; #46 tablero de contratos puro | 008C registro de misiones piloto; campañas, rutas, historias originales, entidades, recompensas y persistencia | B futuro, A integración |
| Pasivas; js/passives-v2/{atlas,graph,progression,pilot}.mjs | PENDIENTE: existe Paragon distinto | portar PAS-01 piloto y presupuesto por recibos, selección conectada, desasignación, rutas, maestrías, joyas, UI a escala, fuentes y guardado; no afirmar 1687 efectos implementados | C en cola 007A |
| Personaje/guardar; main.js save/load y game-v2/progression.mjs | #42/43/45 INTEGRADO siete perfiles locales y selector | varios personajes por clase, menú inicial, meta de campaña/actividad, nuevas versiones de schema, respaldo y migración; no importar localStorage automáticamente | A |
| Inventario/almacén/vendedor; main.js gain/sortInv/shopP | PARCIAL: mochila 24, slots y taller | búsqueda, comparación, venta, stash, filtro, stacks de consumibles, drag/drop | A o futuro módulo C |
| UI y presentación; js/presentation, docs/UI_V2.md | PARCIAL: HUD y paneles programáticos | menú principal, crear/continuar, HUD completo, opciones, controles, mapa, logs, accesibilidad, tema oscuro original, localización | A futuro, módulos B/C separados |
| Modelos y animaciones; js/models-v2, assets/models-v3, tools/blender-v3 | PARCIAL: Guerrero, esqueletos, jefe GLB/GLTF | rig/animaciones por clase, monstruos, colisión, equipo visible, VFX, entornos originales | arte y QA futuro |
| Campaña y lore; docs/world/00-index, 01-identidad, 01H-campana, 03-atlas-mundial | PENDIENTE | cerrar decisiones de canon con Dexo, catálogo de regiones, refugio, facciones, NPC, diálogos y narrativa original | Dexo + B contenido |
| Temporadas, logros, códice, Renacer; main.js, docs/MECANICAS_FUTURAS | PENDIENTE | inventariar reglas canónicas antes de portar; marcar propuestas no aprobadas | futura tarea |
| Exportación, plataformas, rendimiento | PARCIAL: montaje Node/Git y Godot headless | Windows físico, renderer, input móvil/mando, profiling, builds exportados, pruebas visuales/manuales | A + QA |
## Hitos y dependencias
1. 005B A #45 y 006A B #44 LISTO_PARA_REVISION; 148 nuevos tests A y 6910 B verificados juntos (no merge). 007A C se habilita sólo cuando haya capacidad y tarea confirmada.
2. 006B A #47 publicado: DungeonRun + escena, colisiones y rewards; 006C B #46 publicado y verificado 27985/27985 en copia. B inicia 008B WORLD-CORE desde #46, luego 008C QUEST-CORE preautorizada.
3. 005C habilidades canónicas: inventario exacto de SK/COST/UNLK y docs, decidir transformación de daño y condiciones con pruebas; 005B no declara paridad total.
4. 006D activo A integra el núcleo #46 de contratos/fisuras con escena, reloj simulado y autoridad de recompensas; desbloqueos/Tormentos/piedras/XP gemas sólo cuando se valide el contrato persistente. Prioridad anterior a 005C.
5. 007B integrar pasivas sólo después de demostrar núcleo PAS-01 y compatibilidad de IDs de clase (paladin web vs paladín Godot), no duplicar Paragon ni fuentes.
6. 008A mundo/UI/arte: mapa originales, refugio, NPC y navegación; 009A auditoría con Antigravity: importación limpia, pruebas de todas revisiones, sesión jugada, Windows, fallos por prioridad.
Cada hito tiene PR apilado/con revisión, base exacta, tests y evidencia. No fusionar automáticamente. Mantener versión web y guardados separados.
