# Actualización 024A: ver GODOT-024A.md para estado vigente.

# Auditoría Edran · 013D (4/12/2026)

Objetivo: recuperar las decisiones originales de Edran antes de aumentar contenido. Comparar principios de ARPG, no copiar nombres, arte, layouts ni balance ajenos. Fuentes examinadas: js/main.js (incluye reasignaciones hasta RUNQ y NFX), js/balance-v2, js/passives-v2, docs/UI_V2.md, y los núcleos Godot de B/C. Véase LEGACY_MIGRATION_MATRIX.md.

## Referentes y decisiones
- Diablo III, guía oficial de [habilidades](https://eu.diablo3.blizzard.com/en-gb/class/necromancer/active/) y [progresión](https://eu.diablo3.blizzard.com/en-us/class/barbarian/progression): elecciones activas, runas y pasivas desbloqueadas por nivel. Edran ya define cinco runas por habilidad, seis equipables y recursos por clase. Priorizar decisiones que cambien la forma de jugar; no añadir una segunda colección de habilidades ni copiar las de terceros.
- Last Epoch, [guía comunitaria histórica](https://forum.lastepoch.com/t/community-game-guide/26057): especialización, sinergias, tooltips y límites del DPS condicional. Edran conservará runas + Atlas de Disciplinas, evitando duplicar sistemas; mostrar contribuciones equipadas, condicionales y no aplicadas por separado.
- Patrón del género: explorar, combate legible, adquirir objeto, evaluar mejora, experimentar con build, superar encuentros más difíciles. Separar expresamente medidor defensivo vs vida real, alcance real vs tooltip, potencial vs daño observado. Las comparaciones de equipo existentes siguen siendo la referencia matemática; no crear otro motor de estadísticas.

## Inventario de sistemas y brechas
| Prioridad | Dominio | Estado y acción verificable |
|---|---|---|
| P0 | Activas/runas | 140/700 catalogadas, 108/534 adaptadas en piloto. Conectar zonas periódicas, buffs, channel, cargas, efectos especiales/mx y elementos por familia; sin costo para variantes pendientes. Comprobar cadenas, summons, cadáveres, procs, cargas, duración, cooldown y un solo pago. |
| P0 | Identidad por clase | Siete recursos etiquetados, siete modelos v2 exportados (Guerrero v3 activo), regen de controlador anterior; migrar generación/consumo contextual de RES y efectos del legacy, revisar animaciones dedicadas y orientación real. |
| P0 | UX | K pausa, 6 ranuras + F/Q, estados de coste/recarga, F1 ficha, I comparación; faltan iconos originales, filtros, tarjetas de habilidades por tipo, apuntado de ratón y mando, keybinds, contraste/tamaño, VFX y sonido por impacto. Validar 960x540 y 1280x720 no sustituye revisión visual. |
| P0 | Combate | Avisos y colisiones reales, daño recibido no cancela ataques; 108 skills de piloto, 21/79 criaturas con modelos asociados. Revisar límites de golpe por actor, alcance, aviso, cargas anti-exploit, élites/ataques de jefe, evitar hits detrás de muro; QA natural con builds. |
| P1 | Atlas | 120 nodos asignables + 7 raíces y maestrías, puntos y guardado; faltan magnitudes y efectos reales: A completó 120 propuestas (no activas), A integra sólo aprobada con fixtures; fuentes de puntos por hitos, joyas y notables. |
| P1 | Campaña/mundo | Refugio, cinco actos, 35 regiones conectadas y 3 mazmorras; B ya aporta 10 diálogos, 41 objetivos, 4 interiores y 16 servicios. Faltan diario en escena, entradas físicas, progreso persistente, NPC interactivos, entregas no duplicadas, descubrimientos, waypoint. |
| P1 | Loot/economía | Loot 2.0, equipo, gemas, taller, Cubo y Paragon jugables; alijo 100 candidato puro, filtros rareza/ranura en I, opción recoger, visual de loot, mercaderes/servicios, estadísticas por fuente, builds guardadas, prueba natural por clases. |
| P1 | Endgame | N 33 objetivos B + actividad pura C; integrar contratos, fisuras, grandes fisuras, objetivos/temporizador, tiers, recompensa única, finalización y retornos seguros. |
| P2 | Renacer | Cotización legacy pura; falta política Balance 2.0 aprobada. Sin reset automático; confirmar y preservar respaldo. |
| P2 | Colecciones/exploración | Bestiario, temporadas, títulos, cosméticos, eventos, monturas, pesca, recetas, archipiélagos: diseñar por B y conectar cuando campaña y endgame básicos sean sólidos. |
| P2 | Persistencia | v3 habilidades, v1/v2 migran. Alijo/diario/bestiario por perfil, múltiples personajes por clase, rollback/recuperación, modos separados. |
| P2 | Producción | Mapas diferenciados, navegación/evitación, arte y VFX originales, música/sonido, rendimiento en Windows, pruebas de partidas completas. |

## Hoja de ruta jugable (criterios de salida)
1. Completar una build funcional y variada por cada clase, seis ranuras y efectos realmente observables, no contar las filas de catálogo como ejecución.
2. Completar ciclo Refugio → región → NPC/quest → mazmorra → jefe → recompensa → retorno, con guardado y reanudación.
3. Conectar pasivas y mejoras equipadas a un único motor de daño/defensa; comparar builds sin sacrificar trazabilidad.
4. Endgame repetible sin explotación de recompensa, y mejores menús/filtros para un loop más rápido.
5. Expansión de contenido y polish sin duplicar autoridades.

B: 020B→023B (presentación regional, colecciones, jefes/élite, exploración). C: 020C→023C (specs de ejecución, propuesta pasivas, alijo/filtros, presets). A asigna contratos y adaptadores en ramas separadas, integra tras QA. Ningún agente edita legacy ni play/godot directamente.
