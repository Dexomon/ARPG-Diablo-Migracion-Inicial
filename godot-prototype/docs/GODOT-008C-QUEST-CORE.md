# GODOT-008C-QUEST-CORE — Piloto de misiones secuenciales

Programador B. Base estricta PR #48 GODOT-008B, commit
`6895d0ba875ca75737078e9caab1133083c449d7`, rama
`feat/godot-008b-world-core`. Rama independiente de esta entrega:
`feat/godot-008c-quest-core`. Preautorización A-20261204-004
satisfecha tras entrega y pruebas 008B B-20261204-005. Sin merge.

## Alcance y fuente de cada decisión

El núcleo de misiones es un piloto técnico que prepara interfaces y
permite probar progreso, no una adaptación definitiva de la historia
ni un reemplazo del journal de entrenamiento. Se usaron sólo IDs de
WORLD_API y tipos de Balance. Ver [QUEST_CORE_API](../contracts/QUEST_CORE_API.md)
para la tabla completa y los shapes públicos.

| Fuente revisada | Decisión en este lote | No portar todavía |
|---|---|---|
| js/main.js bounty (277; wrapper 557), world/travel (556–557) | Separar objetivos de viaje y derrota, verificar zona técnica | Generación de contratos, campamentos, dinero legacy, coordenadas y teleport |
| offerQ/qk/claimQ (644–646) | Conteos acotados, declaración de tipo/target, reclamo explícito | Contratos aleatorios (ya 006C), especies legacy, goldFor, XP y botín legacy |
| scripts/quests/catalog.gd, journal.gd, dialogue.gd, npc.gd | Objetivos secuenciales, registro de evento individual, diálogo/interacción bajo autoridad externa | arena_training y NPC instructor quedan intactos, sin mezclar sus IDs con los pilotos |
| WORLD_API y world_catalog.gd #48 | Visit/zoneId verificadas, rutas town/f0/c0/h0/i2/f1/r1/l0 | No abrir puertas ni inferir nuevas visitas por discovered; no crear escenas |
| balance/encounter.gd 002E | Siete arquetipos exactos, kill usa arquetipo y no especie | Daño, salud y XP; dependencia runtime de Balance |
| docs/world/01-decisiones.md, GUIA-AGENTES.md | Dirección H aprobada, pero aprobación de premisa no aprueba todas las escenas; no crear lore | Nombres/ubicaciones narrativas y nuevos libros |
| docs/world/01H-campana.md, 02-campana-y-guerra.md | Piloto de orientación, recorrido, recogida y regreso compatibles con inicio en Refugio; no asignar hechos definitivos | Prólogo, torre, guerra, restituciones, Veyr, archivo real, desbloqueo de actos, reconocimiento tardío |
| docs/world/06-bosses-y-revelaciones.md, 04-expedicion-y-destinos.md | Evitar equiparar derrota técnica con encuentro de campaña; no ligar a una clase | Jefes BO-001..005, recibos LNG-*, nombres y destinos propuestos, custodia del libro, campaña finita |

Los nombres de jefes legacy están inventariados en BOSSES (línea 199) y
WORLD-006, pero la misión piloto de guarida sólo exige arquetipo «jefe de
acto» en l0. No se atribuyen hechos a Rey Esqueleto u otros jefes, ni se
asignan REG/NPC/BO. La descripción literal «Piloto:» marca las ocho
definiciones. Ramas y niveles mínimos 1,1,3,3,5,7,7,10 son provisionales
de prueba, no curvas de campaña. Dos divergencias y uniones prueban DAG
y múltiples activos; todos los prerequisitos exigen claimed.

## Políticas de interfaz y autoridad

- Nuevas clases RefCounted: QuestCatalog (catálogo/versionado/copia)
  y QuestState (perfil único), sin nodos, reloj, RNG global ni guardado.
- Potencia, nivel real y recompensas pertenecen a A; no se generan
  cantidades. Cinco etiquetas de rewardKind y source "contrato" sólo
  cuando hay premio; none devuelve source="" y requiere confirmar
  igualmente, sin tocar dinero/XP. ClaimQuote es reproducible; A acredita
  por recibo y sólo entonces confirma mark_claimed.
- Eventos exactamente {id,kind,target,zoneId,level}, ID globalmente único
  por perfil. Consume todos los válidos (incluidos antes de aceptar, sin
  coincidencia, área incorrecta de un objetivo, etapa posterior), no
  retroactividad. Sólo el primer objetivo pendiente por misión puede
  avanzar con cada evento; el mismo evento puede afectar otras misiones
  activas. Visit exige target==zoneId. Target de kill es arquetipo real;
  interact/collect son cuatro tokens de prueba, no NPC ni ítems canónicos.
  A comprueba interacción/recogida/derrota real y no emite eventos de
  inventario fallidos o sintéticos.
- minLevel sólo filtra aceptación; event.level valida dominio de nivel
  oficial, no modifica misión ni aplica balance. No se bloquean zonas.
- Snapshot conserva active, claimed, eventIds, identidad y versión.
  Restore valida tipos, presencia de objetivos, prerequisitos reclamados
  y orden de progreso, disjunción, límites, coherencia mínima de conteos
  con recibos y normaliza JSON integral. No autentica historial; A debe
  usar datos confiables. No reenviar eventos antiguos ni hacer visitas
  retroactivas al restaurar. Si objetivo inicial town, A verifica la
  presencia nueva después de aceptación.
- Max activos 10 (8 pilotos); cap 4096 eventos sin purga, incluso los que
  no avanzaron. Se puede reclamar completado al cap; nuevas bajas/visitas
  no progresan hasta acordar migración externa que mantenga idempotencia.
- No modificar contratos anteriores. No narrativa nueva ni premios,
  no acceso a economía/loot; escena → autoridad → evento → quote →
  recompensa idempotente A → mark → persistencia A.

## Pruebas ejecutadas

Linux, Godot 4.7.2.stable.official.ed1daf0bf.
Se importó en editor headless una copia temporal de #48 + los nuevos
scripts, con XDG_DATA_HOME/XDG_CONFIG_HOME/XDG_CACHE_HOME aislados.
Sólo se copiaron los tres .gd.uid nuevos al árbol de trabajo.
También se repitieron las suites en otra copia con balance/loot
de core 002E congelado
`fe413008f29d69f64fd4de74dca5d09ed27146ec`.
No se instaló dependencia nueva ni se modificó el ensamblador.

```sh
P=godot-prototype
godot --headless --path "$P" --editor --import --quit
godot --headless --path "$P" --fixed-fps 60 --script tests/quest_core/quest_core_smoke.gd
godot --headless --path "$P" --fixed-fps 60 --script tests/world_core/world_smoke.gd
godot --headless --path "$P" --fixed-fps 60 --script tests/dungeons/dungeon_smoke.gd
godot --headless --path "$P" --fixed-fps 60 --script tests/activities/activity_smoke.gd
for t in smoke inventory_smoke abilities_smoke quest_smoke progression_smoke loot_odds_smoke; do
  godot --headless --path "$P" --fixed-fps 60 --script "tests/$t.gd" -- --demo --no-save
done
# En segunda copia temporal P con balance/loot del SHA 002E:
godot --headless --path "$P" --fixed-fps 60 --script tests/quest_core/quest_core_smoke.gd -- --require-balance
godot --headless --path "$P" --fixed-fps 60 --script tests/world_core/world_smoke.gd -- --with-core
godot --headless --path "$P" --fixed-fps 60 --script tests/dungeons/dungeon_smoke.gd -- --require-balance
godot --headless --path "$P" --fixed-fps 60 --script tests/activities/activity_smoke.gd -- --require-core
git diff --cached --check
```

| Suite | Aprobadas/total |
|---|---:|
| quest_core_smoke (standalone sobre WORLD_API) | 43244/43244 |
| world_smoke | 39044/39044 |
| dungeon_smoke | 6465/6465 |
| activity_smoke | 27109/27109 |
| smoke demo | 21/21 |
| inventory_smoke demo | 30/30 |
| abilities_smoke demo | 24/24 |
| quest_smoke demo (journal arena) | 14/14 |
| progression_smoke demo | 31/31 |
| loot_odds_smoke demo | 497/497 |
| quest_core_smoke con 002E | 43245/43245 |
| world_smoke con 002E presente | 39044/39044 |
| dungeon_smoke con 002E | 6910/6910 |
| activity_smoke con 002E | 27985/27985 |

Todos los procesos terminaron exit 0, cero fallos ni errores/advertencias
en los logs. Quest suite: 8 definiciones, DAG contrastado mediante
resolución topológica independiente frente al DFS, 200 recorridos completos
de ambas ramas, 6488 eventos simulados con RNG local y comprobación de RNG
global intacto, cap exacto, restore JSON periódico, copias defensivas,
orden, nivel, tipos/IDs/áreas, no retroactividad, doble mark/doble evento,
reintento de quote, restore adulterado incl. estructura cíclica, aislamiento
entre perfiles, receipts y 4 kinds/5 reward kinds. Huella fija
`eba1f3c6243f961c7b97930fd8acc6f8562e1418a416882804956ad6350ce03f`
SHA-256 del JSON.stringify(catálogo, "", true, true). --require-balance
agrega una comparación ejecutada de los siete arquetipos con TYPES del
script de 002E; no simula recompensas. --with-core de world sólo etiqueta
el montaje; no activa dependencias en 008B.

No se verificó Windows ni ejecución gráfica, integración acumulativa de
A, contacto real, inventario/recogida, premios o persistencia física
nuevos. Estos ocho pilotos no están aún en escena ni son misiones de
campaña jugables. La relación narrativa con mapas reales queda pendiente.
No comenzar 009B-ENDGAME sin autorización.

## Archivos exclusivos

Todos relativos a godot-prototype, sólo adiciones:
- scripts/quest_core/quest_catalog.gd y .gd.uid
- scripts/quest_core/quest_state.gd y .gd.uid
- tests/quest_core/quest_core_smoke.gd y .gd.uid
- contracts/QUEST_CORE_API.md
- docs/GODOT-008C-QUEST-CORE.md

Consultar PR y coordinación para el SHA final. Sin modificaciones a
scripts/quests/, scripts/world/, 006A/006C/008B, balance/loot o rutas A.
