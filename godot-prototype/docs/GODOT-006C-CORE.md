# GODOT-006C-CORE — Núcleo puro de contratos y fisuras

**Responsable:** Programador B, 2026-12-04 (Argentina).
**Base exacta:** PR #44, rama feat/godot-006a-dungeon-layout,
`fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a`, checkout limpio.
**Entrega:** feat/godot-006c-activity-core, PR independiente sobre #44.
**Referencia de núcleo:** 002E `fe413008f29d69f64fd4de74dca5d09ed27146ec`
(sólo en montaje temporal); #45 `1e872ff2cfa96ba124a419074abf1bac48095637`
leído para integración, no incorporado.
**Contrato:** [ACTIVITY_API.md](../contracts/ACTIVITY_API.md).

A autorizó 006C en mensaje A-20261204-002, tras revisar #44; no hay
dependencia de la escena 006B que construye A. Leídos AGENTS/HANDOFF/
TASKS/TESTING, coordinación y PARALLEL_API de #45, fuentes JS de la base,
DUNGEON_API y especificación Balance V2. Sólo archivos nuevos en
scripts/activities/, tests/activities/, este informe y ACTIVITY_API.
No se modifica 006A, JS, balance/loot, instalador, personaje, escena ni
contratos previos. Los logs y CHAT se actualizan por separado en
coordination/edran, no en el PR de código.

## Referencia web y adaptación

| Referencia examinada | Comportamiento implementado | Límite / diferencia |
|---|---|---|
| main.js riftQ/grGo | Normal llena barra; extrema 15 min, una piedra, progreso normal/élite 2.5/8%, guardián al 100%, victoria por guardián. | Tiempo ms monotónico inyectado y deadline estricta. No replica oleadas de 10, spawn aleatorio de mundo, multiplicadores legacy, drop de botín, piedras ni oro. No hay reloj de sistema. |
| main.js dif/difHTML/dapply | Dificultad/nivel congelados al configurar, no cambiar durante run. | No se portan 100 Tormentos clásicos. V2 0–23; 4 básicas + 20 Tormentos, máximo 70. |
| main.js QT/offerQ/accQ | Cinco ofertas; tres plantillas; cantidades 5..30 paso 5, 2..12 paso 2, 10..40 paso 5 y cuatro intenciones de premio. | Especies y biomas legacy sustituidos por arquetipos Balance y mazmorras elegibles de 006A, IDs de tablero estables. Selección local determinista, no UI. |
| main.js qk/claimQ | Progreso por baja, sólo activos y coincidencia de objetivo; tope goal; dos fases de reclamo. | No copia goldFor, materiales, need(level) ni drop. Conserva IDs reclamados y recibos; nada se acredita desde B. |
| game-v2/progression.mjs createProgress/syncLevel | Nivel 1..70, clase fija, highestRift/unlockedTorment=0 antes del 70. | No crear perfil, desbloquear Tormento, ni syncLevel desde B. |
| game-v2/progression.mjs snapshotEncounter/eventContext/receiveReward | Contexto congelado, recibo único, arquetipo/fuente coherente, tier/inTime del resultado; A controla reintento. | No reemplaza lootContext, economyTransact ni verifyProgress. No introduce ledger de premios. No se afirma paridad completa de cantidades/recompensas. |
| balance-v2/loot.mjs lootContext, encounters.mjs enemy, BALANCE_V2_SPEC | Las siete clases Godot (paladín), siete arquetipos, nivel 1–70, index 0–23 y Tormento elegible. | Sólo arquetipo/perfil y dominio de entrada; no fórmulas nuevas. Core #002E aceptó contextos/cantidades de perfil probados. |
| balance-v2/economy.mjs incomeQuote y gems.mjs transact riftXp | Fuente contrato/fisura/fisura-extrema, identidad estable de premio, tier e inTime disponibles para A. | Economía, piedra, gem XP, autorizaciones, desbloqueo y persistencia no implementados. Ningún premio en los tests ni código B. |

## Archivos y decisiones

- `scripts/activities/activity_rules.gd`: helper privado para tipos,
  límites y ASCII seguro; LCG uint32 local.
- `scripts/activities/activity_catalog.gd`: lista de tres tipos y entrada
  citada (quote) sin débito; acceso contract/rift nivel 1 provisional,
  extrema nivel 70, Maestro o más y tier <= highestRift+1 (máximo 100).
  Límite piedras observadas 1.000.000. runId máximo 80.
- `scripts/activities/rift_run.gd`: FSM de una instancia, registro de
  actores con IDs, progreso entero 0..1000, reloj simulado monotónico,
  guardián, resultado estable. 64 vivos / 512 registrados conservadores;
  el progreso actual limita realmente a 104 registrados. Sólo se gana
  por derrota autorizada del guardián, no por llenar barra. Si sobreviven
  otros mobs, pueden morir antes de terminar; no se exige que todos caigan.
  Expiración en 900000ms (899999 admisible) no cuenta la baja desencadenante.
  No guardian con archetype "jefe"; guardian sólo "jefe". Los otros
  arquetipos aceptados son del catálogo Balance (elección de actores por A).
- `scripts/activities/contract_catalog.gd`: cinco IDs distintos;
  objetivos/recompensas pueden repetirse por contenido. Plantillas y
  cantidades tomadas del precedente legacy, localización elegible 006A.
  Identidad boardId máxima 48, semilla uint32 y huella fijada.
- `scripts/activities/contract_board.gd`: aceptación única, matching,
  recibos aun sin coincidencia, límite 4096 por tablero sin podar, quote y
  mark en dos fases, snapshot y restauración canónica. No refresca solo.
  El snapshot admite restaurar JSON con enteros exactos tras validación;
  no tolera floats arbitrarios en otras API. Restauración estructural,
  no anti-cheat; no puede probar el matching histórico con IDs solos.
- `tests/activities/activity_smoke.gd` y seis UID generados por importación.
- `contracts/ACTIVITY_API.md`: firmas, shapes, estados, integración y
  límites. Este documento registra alcance y evidencia.

## Pruebas ejecutadas

Godot **4.7.2.stable.official.ed1daf0bf**, Linux headless; no instalar
dependencias. Se creó una copia temporal de `godot-prototype` exacto
de #44, con sólo archivos nuevos de 006C. XDG_DATA_HOME aislado para
regresiones de escena. Importación:

```sh
godot --headless --path godot-prototype --editor --import --quit
godot --headless --path godot-prototype --script tests/activities/activity_smoke.gd
godot --headless --path godot-prototype --script tests/dungeons/dungeon_smoke.gd
```

Importación exit 0 sin errores/avisos. Suite 006C standalone:
**27109/27109, 0 fallos, exit 0**. Se generaron 1554 catálogos de cinco
ofertas (259 semillas distintas, 0..255 y 0x80000000, 0xfffffffe, 0xffffffff,
por seis niveles 1,9,10,19,20,70; 7770 ofertas). Validación/determinismo,
variación, plantillas y dominios, copia y estado RNG global; todas clases
y 24 dificultades, desbloqueos 0..20, highestRift 0..100 y tiers de borde;
tipos inválidos, NaN/INF, contexto adulterado, receipt incorrecto,
guardián temprano/duplicado, registro y muertes únicas, reloj inválido,
normal sin tiempo, 899999/900000/900001, abandono, límite de 64 vivos,
oleadas, 4096 eventIds y restauración/cap, matching, rechazo de reclamo
prematuro, replay, restauración fallida atómica, JSON integral y ciclo.
No se alcanza el límite teórico de 512 registros de la fisura por API
legítima (objetivo se llena mucho antes); sí se probó límite real de vivos.

Huella ordenada de ofertas 713/board-A/70:
`f78f594dd238b48abfb7ef7062c1fefbf01f88af443fb8f4b8cd171f0825ed93`.

### Compatibilidad 002E

Otra copia temporal de #44 + 006C, sólo `balance/` y `loot/`
extraídos vía git archive del SHA exacto 002E; no se añaden a esta rama.
```sh
godot --headless --path <temporal>/godot-prototype --script tests/activities/activity_smoke.gd -- --require-core
godot --headless --path <temporal>/godot-prototype --script tests/dungeons/dungeon_smoke.gd -- --require-balance
```
**27985/27985, 0 fallos, exit 0** para 006C: incluye los 27109
standalone y 876 extra (verificar carga de ambos scripts, 336 perfiles
encounter.enemy: 7 arquetipos × 24 dificultades × niveles 1 y 70,
539 contextos elegibles de las siete clases y las tres fuentes contra
Loot.rarity_probabilities). No se generaron objetos ni premios.
006A **6910/6910**, 1236 layouts válidos (444 perfiles + carga API);
standalone **6465/6465**.

### Regresiones demo #44

Cada suite desde la raíz:
`godot --headless --path godot-prototype --fixed-fps 60 --script tests/<suite>.gd -- --demo --no-save`.
Copia sin modelos ni core, exit 0 en todas, sin errores/avisos.

| Suite | Resultado |
|---|---:|
| smoke | 21/21 |
| inventory_smoke | 30/30 |
| abilities_smoke | 24/24 |
| quest_smoke | 14/14 |
| progression_smoke | 31/31 |
| loot_odds_smoke | 497/497 |
| Total | 617/617 |

No se probó juego de fisuras/contratos integrado, UI física, Windows,
ensamblador de A ni persistencia de transacciones reales.
No se prueban fórmulas legacy ni se declara port completo del mundo.

## Dependencias y próxima entrega

A deberá decidir cómo congelar el contexto de premio del contrato de Board
(nivel de oferta no necesariamente válido para Tormento posterior), cómo
codificar run/spawn sin colisiones ni truncar 128 caracteres y cómo
persistir IDs de entrada/resultado, confirmación de premio y política de
rotación de tableros sin replays. Reconciliar fallo entre fases
aplicar premio/mark_claimed. Un quote no acredita pago ni victoria; no
exponer autoridad a UI. Tras 006B, A integra 006D; B espera nueva tarea.
