# Edran — matriz de migración legacy → Godot (032A)

Referencia: código web original js/main.js (incluye reasignaciones posteriores), módulos js/balance-v2, js/gameplay-v2, js/game-v2, js/passives-v2, js/models-v2 y docs/UI_V2.md. No modificar legacy. Estado de Godot en 032A; una mecánica pura sin escena se considera NÚCLEO, no jugable. P = piloto parcial, J = jugable con reglas actuales, N = núcleo sin integración, F = falta. No se declara paridad con fórmulas legacy cuando se adoptó Balance 2.0.

| Dominio legacy | Estado Godot | Entrega pendiente / responsable |
|---|---|---|
| Crear, continuar, selector 7 clases, configuración básica | J, un perfil por clase; menú 013A | A: múltiples personajes por clase y slots, migración explícita |
| Movimiento, esquiva, ataques, feedback, telegraph | J/P, combate Balance, 4 formas regionales | A: input remapeable, acciones de ratón/mando, respuesta/QA visual |
| Recursos RES y barra 1-6, POOL/POOLN, RLIB/RUNQ | P: 140/140 bases y 700/700 variantes con ejecución piloto; K, 6 slots, 2 cargas, 3 canales, definitivas; guardado v4 | A: balance, animaciones individuales, rotaciones y recursos por clase |
| Atributos y calc(), DPS/vida/resistencia, comparaciones | J/P Balance 2.0 y ficha F1 21 métricas, comparación I y detalle real 037C; F2 progreso 036C | A completar UX y balance |
| Buffs EF, elementos, estados, proc, invocaciones | P escudo, slow, shock, mark debuff/detonación, DOT, zona, buff, summons, eco, todos MX en piloto; contagio, orbitales y búmeran | A: sinergias, procs no integrados, VFX, control de objetivos y balance |
| Loot, rarezas, afijos, gemas, poderes/sets/Cubo | J 002E, implementación Balance/Loot 2.0 | A: filtro I rareza/ranura activo; autopickup configurable, tooltip ampliado (desglose C), botín visual |
| Taller: desguace, reforja, materiales, engarces, etc. | J/P 002E, T/C e I | C 029C interfaz de alijo, A transacción real y mercader |
| Paragon + XP, dificultad | J/P bandas/calibración, 4 dificultades; revisar Tormento legacy | A: integrar actividades/tier con seguros de recompensa |
| Atlas SVG, pasivas, maestrías, joyas | P 120 asignables, 7 raíces, efectos sin magnitudes (127 unmapped), joyas y recibos extra no integrados | A: 120 propuestas cuantitativas 021C no activas, probar y aprobar; no confundir grafos sintéticos con contenido |
| Renacer/ascendencia (reset explícito) | P: F2 muestra progreso, Renacer desactivado | A validación y transacción futura, sin borrado automático |
| Refugio, mapa 5 actos, 35 regiones, entradas recíprocas | J/P escala semiabierta 9/6 m por celda, niebla, caminos a sitios, 300 POI, 73 umbrales y arte 029A/030A; niveles técnicos, no historia final | A: descubrimientos persistentes, viaje rápido autorizado y escenarios interiores con B |
| Bestiario BIO/ZR, jefes BOSSES y patrones | J/P 79 variantes/5 jefes, 4 formas de impacto; 21/79 asociaciones artísticas, 15 modelos previos + gólem de hielo 029A, fallback restante; support fallback melee | B 022B y A mecánicas de apoyo |
| Actos, capítulos, NPC y diálogos | P: diario J, 10/13 Acto I alcanzables, conserva progreso v4 | B 036B overlay élites; A jefe/informe y recompensas |
| Interiores, casa, sótano, cueva, mina, servicios NPCM | P regiones y 3 mazmorras, cuatro interiores y 16 servicios como núcleo | B 017B; A entradas físicas y conexión servicios/economía |
| Contratos, fisuras, grandes fisuras, tier y piedras | N 006C activity core y B 33 objetivos, mazmorras normales jugables | C 031C selector; A 006D temporizador, objetivos, salida/recompensa/idempotencia |
| Temporada/Códice, logros, objetivos diarios/semanales | F/N según catálogo; sin reloj/cobro real | B 009B; A interfaz y reclamos explícitos |
| Colecciones, apariencia, bestiario, títulos | N B 153 entradas, vista 026B instalada y probada aislada, sin recibos reales | B 026B; A integra |
| Monturas, barcos, archipiélago, pesca, cocina, bendiciones | N B 7 features/6 peces/5 recetas | A integra servicios/exploración después de campaña |
| Opciones, pausa, reanudación, guardado y recuperación | J/P: volumen/pantalla, pausa real de menús, dos slots de perfil v4 (lee v1/v2/v3) | A: remapeo, gráficos, escalado UI, FX/reducción efectos, export/import seguro, accesibilidad |
| Muerte/reinicio/Hardcore | J/P derrota y regreso; hardcore legacy no portado | A/C auditar modo y confirmación independiente; sin borrar partida actual |
| Admin/laboratorio/estadísticas simuladas | P suites fuera del juego; no comandos privilegiados en release | A: mantener herramientas de QA separadas, no exponer bypass ni alterar guardado |

Pipeline: un PR por bloque, contratos nuevos exclusivos B/C, A integra en la cadena de gameplay (no main), publicación ensamblada a play/godot y manifest de archivos reales. Las pruebas headless no sustituyen aceptación visual/jugabilidad Windows. Ver docs/team/tasks/PROGRAMADOR_{A,B,C}.md en coordination/edran para trabajo autorizado y estado.

**Auditoría 029A:** 161 scripts parseados y 70 suites ejecutadas, incluida prueba de art kit y rig, con modos y oráculos correctos. [Estado y resultados por suite](GODOT-029A-AUDIT.md). B 028B–031B se integra en 030A: 300 sitios, 73 enlaces regionales, cuatro familias de eventos piloto con objetivos físicos, sin premio extra ni persistencia. C reactivado 029C alijo, 030C presets, 031C actividades y 032C QA.
