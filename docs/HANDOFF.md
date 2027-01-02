## GODOT-160A.1 · A + C · Ingreso y plazas en Amigos

[Guía, cambio de protocolo y pruebas](../godot-prototype/docs/GODOT-160A.md). Usar `play/godot` en todas las PC y verificar la versión en Amigos. Pendiente la validación entre equipos físicos y del portapapeles en Windows.

## GODOT-159A.1 · A + C · Amigos y navegación

[Integración 136C y pruebas](../godot-prototype/docs/GODOT-159A.md). La distribución para PC siempre es `play/godot`. Verificar la versión en su manifiesto después de la validación automática. Queda pendiente jugar entre PC físicas.

## GODOT-043A — segunda iteración UX
Inventario híbrido, navegación visible de piedras, regreso con botón, configuración de combate y repetición básica, corrección ficha. [Entrega](../godot-prototype/docs/GODOT-043A.md) · [Auditoría](../godot-prototype/docs/design/EDRAN_AUDITORIA_PLAYTEST_2026-12-07.md). Próximos: Atlas efectivo, onboarding y ciclo de actividad; no ampliar sistemas aislados sin integración.

## GODOT-042A — integrado para playtest
B #128/129/131/141/142 · C #132/133/137/138/139 · D #134/135/140/143. A conectó 12 perfiles, inventario/engarces, regreso/piedras, texturas, modos de ataque básico y tooltips. [Alcance y QA](../godot-prototype/docs/GODOT-042A.md). Módulos de actividades y aspecto completo de equipo aún por conectar; no merge main.

## GODOT-041A — hotfix de playtest
Base #130. Escape corregido, portada F5 y guarda de escena antigua escritorio, sprint agotamiento >35% + 1s, poción reutilizable 30s/35% y HUD, 269/269 headless. [Informe](../godot-prototype/docs/GODOT-041A.md). Plan de 14 puntos en coordination/edran; 042A roster 12/archivo, 043A C interfaces, 044A B viaje, 045A combate/pasivas/texturas con D. B 046B/047B, C 044C–046C, D 014D/015D. #128–135 entregados, conservar; QA física y 58 warnings exactos pendientes. Sin merge main ni cambios de perfil.

## GODOT-040A — portada y salón 3D jugables
Entrega A desde #123 + 112 blobs exactos de C (#119/#120, #124/#125) y D (#121/#122, #126/#127); portada, creación real con nombre/dificultad, guardado v4 sin sobrescritura, audio UI y opciones activos. 4505/4505 headless, 27 suites. Un perfil por clase, múltiples pendientes; módulos de organización disponibles, no conectados, mapas B v2 pendientes. [Alcance](../godot-prototype/docs/GODOT-040A.md). Tareas activas B 043B–045B, C 042C/043C, D 012D/013D; A 041A–044A.

## GODOT-039A — ilustraciones de inventario
160 imágenes SVG originales, 17 bases, 40 variantes únicas, 60 piezas set, 12 gemas, 10 recursos, 21 poderes. UI I/T/C, HUD y botín 3D billboard conectados sin cambiar autoridad; 2524/2524 QA, 22 suites. [Galería e informe](../godot-prototype/docs/GODOT-039A.md). C usa `item_symbols.gd` y `WorkshopAuthority.identity` en alijo futuro. Mapas y tareas B/C/D sin cambios.

## GODOT-038A — selector, glifos y contacto contextual
Base PR #116 fbcf810a7a7080ee0723ea7f558c1a98b79d1caf. 140 iconos propios, selector corregido y contacto E según autoridad; 1574/1574 checks en 17 suites. [Informe](../godot-prototype/docs/GODOT-038A.md). Dexo suspende integración de mapas v2 de B #117. Nuevas tareas B 043B/044B, C 038C/039C, D 008D/009D en coordination/edran. A prepara remapeo, HUD y mando; QA física pendiente. Mantener perfiles v4 y play/godot independiente.

## GODOT-035A — consolidación jugable
Integra D audio y B élites de campaña, Códice de sesión y decoración compatible. [Alcance/QA](../godot-prototype/docs/GODOT-035A.md). No fusionar en main web; distribución play/godot separada. Pendiente: narrativa/decisiones, actividades y transacciones, QA Windows.

# Entrega entre agentes

## GODOT-032A — diario persistente y paneles C
Perfil v4 con migración v1–v3, ledger de campaña validado, fallback semántico a slot previo. F2 progresión e I comparación detallada desde evaluador real. 38 archivos C de #99 incorporados sin cambios, sólo 036C/037C conectadas. [QA y límites](../godot-prototype/docs/GODOT-032A.md). Próximo: overlay 036B, jefe/informe, Códice, transacciones y endgame. B/D activos. No merge main.

## GODOT-031A — campaña piloto y servicios

Base #91 y release 030A. J diario modal, cuatro interiores canónicos, nueve NPC, 10/13 objetivos de Acto I alcanzables mediante recibos reales. Bloqueo: el catálogo no genera élites Acto I; no falsear objetivos. Perfil v3 intacto, diario sólo sesión. 56/56 integración, 9/9 guardado y regresiones en [informe](../godot-prototype/docs/GODOT-031A.md). Siguiente: revisar contenido de élites con B, migración de campaña, transacciones C y actividades. Windows/GPU pendiente.

## GODOT-025A — completar ejecución de habilidades

Base #75 f00bd34b9195999d75593548e6c5e1ad5f9f32d1. 140/140 bases, 700/700 runas con adaptador piloto, 2 cargas de ranuras 1–2, canales, órbitas, marcas, búmeran, balizas, contagios, embestidas y definitivas. No tocar Balance/Loot ni perfil v3. 7 adaptaciones explícitas. B sigue 024B–027B, C pausado. [Informe](../godot-prototype/docs/GODOT-025A.md). Priorizar siguiente entrega jugable: campaña Acto I/contratos-fisuras, integrar vistas B y comprobar balance/arte de skills. No merge main.


## GODOT-024A — efectos, trabajo de C y B #74

Desde #70 + #74. A tomó 020C–023C: 140/700 specs, 108/534 runtime piloto, 120 propuestas pasivas no activas, reglas alijo/filtro y preset. Filtros I reales; sin cambio de perfil. B 024B–027B en marcha. QA y límites [GODOT-024A](../godot-prototype/docs/GODOT-024A.md); próximos efectos especiales restantes/escenas. No merge main.


## GODOT-013D — habilidades legacy

#61 + C #66 + B #69. Catálogo 140/700, piloto 23/18, K y seis slots, perfil v3; modelos v2, nuevos núcleos B/C. 94/94 integración y regresiones en [informe](../godot-prototype/docs/GODOT-013D.md). [Auditoría y prioridades](../godot-prototype/docs/ARPG_DESIGN_AUDIT.md). Próximas tandas B 020B–023B; C 020C–023C; A adaptadores e integración de campaña/endgame. No merge main.


## GODOT-012C — criaturas y estadísticas
Desde #58 + #59 B + #60 C, 79 variantes congeladas por visita, avisos de disco/arco/línea/círculo y daño real según Balance, F1 ficha 21 métricas, HUD de enemigo y estados de habilidades. 36/36 nuevas, 72424/72424 B y 25200/25200 pasos C, 742/742 regresiones. [Informe](../godot-prototype/docs/GODOT-012C.md), [matriz legacy](../godot-prototype/docs/LEGACY_MIGRATION_MATRIX.md). B 014B→015B→017B→009B y C 013C→018C→016C→019C autorizadas por tandas independientes en coordination/edran. A sigue 006D o arte/habilidades cuando haya PR y revisión. No merge main.

## GODOT-007D — Atlas de disciplinas

Rama feat/godot-007d-atlas-gameplay desde #57 + C #56, gráfico L y 120 nodos, 7 raíces, 151 conexiones. Puntos por nivel verificable, asignación/reembolso/plan/maestría, persistencia payload v2 con migración v1. Sin efectos de combate aún. 44/44 integración, 940/940 paridad y 489/489 regresión. [Informe](../godot-prototype/docs/GODOT-007D.md). C 007B y B 012B activas.


## GODOT-011C — Regiones físicas y Atlas

Rama feat/godot-011c-region-gameplay desde #54 + B #55. 35 regiones de cinco actos conectadas con entradas físicas, atlas G, minimapa, enemigos provisionales, XP/loot existente y sesión transitoria. 194/194 nuevas, 131324/131324 núcleo B con core y 421/421 regresiones. [Informe](../godot-prototype/docs/GODOT-011C.md). B 012B activa; C 007A activa. Próximo integración de criaturas/Atlas de pasivas o 006D.


## GODOT-013A — Inicio, pausa y perfiles

Rama feat/godot-013a-start-menu desde #53 (9d1aaf2), menú principal de 7 clases/perfiles verificados, opciones y guía de controles; Esc pausa y regreso seguro. 35/35 comprobaciones nuevas en Godot Linux. [Informe](../godot-prototype/docs/GODOT-013A.md). B 011B sigue generador de regiones; C 007A activo Atlas de disciplinas. No modificar núcleos ni main.


## GODOT-011A — Refugio inicial, equipo y menús

Rama feat/godot-011a-refuge-equipment, integra A #51 y B #52. 28/28 nuevas verificaciones, 570/570 regresiones integradas, 657/657 demo. [Informe](../godot-prototype/docs/GODOT-011A.md). Siguiente 011B (regiones de 5 actos) por B, 012B criaturas en cola, A integra las escenas posteriormente. Mantener main intacto.


## Entrega 010A

Rama feat/godot-010a-combat-ui desde QA #50 01a9256. Pausa real por modal, combate no interrumpido al daño no letal, HUD compacto y cuadrícula de inventario. Pruebas y límites: [GODOT-010A](../godot-prototype/docs/GODOT-010A.md). 010B de B conserva rutas exclusivas; 006D en cola. No merge a main.

## ARPG-008C2B.1 — Pipeline Blender 5.3 y Guerrero de referencia v3 (en revisión)

Rama `feat/arpg-008c2b1-warrior-pipeline` desde `main@2d8f07a` (PR #26 y #28 integrados). Se construyó el pipeline modular reproducible en Blender 5.3 (`tools/blender-v3/`) y el personaje de referencia **Guerrero de Edran v3**: `15.814` triángulos, anatomía orgánica esculpida (rostro con iris/párpados/barba, manos de 5 dedos), armadura medieval multicapa, **37 huesos deformables** + 4 controles IK + 8 sockets modulares, **7 materiales PBR** (21 texturas PNG originales `BaseColor`/`Normal`/`ORM`), **6 animaciones esqueléticas NLA** (`idle`, `walk`, `run`, `attack`, `hit`, `defeat`), fuente editable `.blend` y `assets/models-v3/warrior_reference.glb` (`4,62 MB`). Se añadió cargador GLB sin dependencias para Three.js r128 (`js/models-v2/glb-loader.mjs`) y comparativa lado a lado `v3 vs v1` en `model-lab/` (con esqueleto, sockets, modos PBR/arcilla/normales, cámara lenta y equipo modular): **22 draw calls** frente a **48** de v1 (**-54%**). Motor, guardados, Balance/Loot 2.0, pasivas y modelos anteriores intactos. Node `v26.14.0`: **19/19** en `models-v2` y **163/163** en la suite general; visor WebGL verificado en `1280×800` y `390×844`. Pendiente aprobación del propietario antes de pasar a `008C2B.2`. Ver [informe ARPG-008C2B.1](ARPG-008C2B1.md).

## ARPG-008C2 — Colección 3D de jefes, enemigos y Tharun (PR #28 actualizado)

Rama `feat/arpg-008c2-enemy-models` desde `main@5b748e8`. Colección de 15 modelos articulados (5 jefes `BOSSES`, 4 familias `EN3` × 2 variantes = 8 enemigos, 2 gigantes Tharun ~3×), 5 clips (`idle`, `walk`, `attack`, `hit`, `defeat`), `assets/models-v2/creatures.gltf` (75 animaciones) y previsualización en `model-lab/`. Revisión correctiva sobre PR #28: comparación semántica glTF (`tests/models-v2/gltf-compare.mjs`, tolerancia `1e-14` exclusiva para canales RGB de `baseColorFactor` ante deriva `~3.47e-18` entre Node 24 y 26, exacta en el resto), normalización CRLF en Windows (`.gitattributes` + `readText`), corrección de recorte `cam.far` para Tharun/grillas y medición WebGL de coste de renderizado (`1`, `16` y `64` instancias). Motor, `js/main.js`, `legacy/`, `docs/world/`, Balance/Loot 2.0, pasivas y guardados intactos; modelos previos sin regenerar. Node `v26.14.0`: **14/14** en `models-v2` y **158/158** en la suite general; visor verificado en `1280×800` y `390×844`. Ver [informe y métricas ARPG-008C2](ARPG-008C2.md).

## ARPG-008C1 — Primera colección 3D (previsualización)

Rama `feat/arpg-008c-model-workshop` desde main `89369c0` (PR #19), independiente del trabajo de combate. Colección 22 modelos, 35 clips y visor externo. Puente visual opt-in `?models=1`; motor intacto. 122/122 pruebas Node y rasterización offline; smoke de navegador bloqueado por Chromium ausente. Revisar [informe, láminas y reproducción](ARPG-008C1.md) antes de activar por defecto.

## ARPG-008A — Revisión correctiva

Rama `fix/arpg-008a-review` desde `main@8b0f7bf`. Pasaron 114 pruebas Node y los recorridos WebGL en Chromium con Three.js r128 suministrado localmente. Se comprobó el paso de partidas de PR #17 a esta revisión, los siete personajes en ambos perfiles y la recuperación del contexto gráfico. La conexión directa al CDN falló por confianza TLS en Cloud. Se recomienda integrar las correcciones. Para cerrar la aceptación física, reproducir en PC y Android las pruebas de movimiento, combate, pausa, recarga y viaje descritas en el [informe](ARPG-008A.md#revisión-correctiva-del-pr-18).

## ARPG-007C — Revisión del equipo

Base verificada de main 59f2482 (PR #6), rama feat/arpg-007c-equipment. Se compararon 168 instantáneas y 1 260 encuentros. Revisar primero los costes de los afijos y contrastar la habilidad básica con rotaciones de clase. ARPG-001B pendiente, ARPG-002 bloqueada y ARPG-007 abierta. [Especificación y resultados](BALANCE_V2_SPEC.md#arpg-007c--poder-de-un-personaje-equipado)

## ARPG-007B — Encuentros en revisión

Rama `feat/arpg-007b-encounters` sobre `60b9c73` de 007A. Node v24.22.3 aprobó 16 pruebas. Revisar primero la comparación Normal/Maestro al mismo iLvl y luego los perfiles de equipo en Tormento. La siguiente medición que permitiría calibrar el modelo es el DPS sostenido por clase junto con el tiempo efectivo sobre el objetivo. ARPG-001B sigue pendiente, ARPG-002 bloqueada y ARPG-007 abierta. [Resultados y reproducción](BALANCE_V2_SPEC.md#laboratorio-de-encuentros)

## ARPG-007A — Núcleo candidato en revisión

Base `main` en `f364df0`, rama `feat/arpg-007a-balance-core`. El laboratorio ya puede consultar referencias, dificultad, presupuestos, Paragon y XP en Node. Las ocho pruebas de la [especificación](BALANCE_V2_SPEC.md) pasaron en v24.22.3. Próximo turno: revisar las curvas contra el comportamiento buscado y preparar fixtures comparativos de ARPG-007. Fase B local de ARPG-001 pendiente; ARPG-002 continúa bloqueada.

## ARPG-ROADMAP — Entrega de planificación

Base `main` en `9224c8f`, rama de revisión `docs/arpg-roadmap`. La auditoría sigue el código efectivo y distingue evidencia estática, reproducciones de A/A2 y mediciones pendientes. El próximo turno prioriza las comprobaciones locales de ARPG-001. Revisar con el propietario los objetivos de ritmo antes de fijar parámetros v2. Las propuestas nuevas comienzan en ARPG-007. [Hoja de ruta](MASTER_ROADMAP.md) · [Backlog maestro](MASTER_BACKLOG.md)

## Catálogo de mecánicas futuras — diseño documental

Base remota `89369c0` (PR #19); rama `docs/arpg-future-mechanics`. PR #20 y #21 abiertos al preparar el catálogo. [MECANICAS_FUTURAS.txt](MECANICAS_FUTURAS.txt) registra 128 fichas en 16 dominios, cinco propuestas de identidad y el contrato preliminar de Huellas de región (14 casos de aceptación pendientes de implementación). Se verificó estructura, unicidad de IDs, cobertura de dominios y presencia de criterios; no se ejecutaron mecánicas ni se modificó código. Es una propuesta de planificación, no reemplaza los tickets existentes ni fija canon. Siguiente: revisar PR #20/#21 y elegir un único corte vertical cuando el propietario apruebe.

## ARPG-001 · Entrega de Fase A2

Base ensayada `81c13d9`, rama documental `qa/arpg-001-fase-a2`. El informe conserva los valores antes y después del contrato, la recarga natural, ambos intentos de fisura y el control de temporada. Para el próximo turno, priorizar CDN directo, GPU física y comparación de cámara, selección y HUD. La victoria natural sobre el Guardián admite continuación en Cloud. ARPG-001 sigue en progreso y ARPG-002 continúa bloqueada. [Resultados y pasos pendientes](TEST_RESULTS.md#fase-a2--contratos-fisuras-y-temporadas-2026-12-01-utc)

## ARPG-002-PREP — Entrega para revisión

El análisis parte de `main` en `5362fdb`. La rama documental `docs/arpg-002-prep` propone extraer los umbrales de temporada y su cálculo de nivel. El [plan](ARPG-002_PLAN.md) compara tres candidatos y especifica el orden de carga y las pruebas de frontera. El [backlog](TASKS.md) separa los defectos de presentación de la suite, carga en modo seguro y materiales 3D en ARPG-004, ARPG-005 y ARPG-006.

**Próximo turno:** completar los casos críticos locales de ARPG-001 según [TEST_RESULTS](TEST_RESULTS.md), registrar las observaciones de GPU, controles, combate, recompensa y recarga, y revisar el bloqueo de ARPG-002 con el propietario antes de editar código.

## ARPG-001 en progreso · entrega de Fase A

Codex Cloud ensayó el juego publicado en `main` en `f534e8b` el 2026-12-01 UTC. El checkout inicial estaba limpio. La rama de revisión `qa/arpg-001-fase-a` contiene el informe nuevo y actualizaciones de estado, backlog, entrega e historial.

Canvas 2D con el CDN bloqueado y WebGL con r128 suministrado mediante Playwright permitieron crear personajes, moverse y contrastar el guardado real. La suite produjo 33 resultados satisfactorios por modo y ocultó su propio informe al abrir el Códice. El modo seguro mostró una capa de carga 3D. Los pasos de reproducción y las condiciones de combate, botín y progresión figuran en [TEST_RESULTS](TEST_RESULTS.md).

**Próximo turno.** Antigravity o Codex local debe seguir la sección de continuación del informe: CDN directo y GPU física, comparación de controles y HUD, encuentro natural y recompensa de actividad. ARPG-002 espera el cierre de la línea base.

## ARPG-000 completada

| Campo | Detalle |
|---|---|
| Agente | OpenAI Codex |
| Fecha | 2026-12-01, America/Buenos_Aires |
| Rama y commit de referencia | `main`, `78b5772` (`Initial commit - ARPG base funcional`) |
| Resumen | Revisión estática y documentación para desarrollo colaborativo. Se registraron sistemas, acoplamientos, riesgos, pruebas pendientes y próximas tareas. |
| Archivos creados | `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `docs/GAME_DESIGN.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`, `docs/CHANGELOG.md`, `docs/HANDOFF.md`, `docs/DECISIONS.md` y `docs/TESTING.md`. |
| Archivo actualizado | `docs/PROJECT_STATUS.md`. Conserva la descripción histórica de la base. |
| Decisiones | Preservar las tecnologías y scripts clásicos vigentes, mantener un solo editor por carpeta y establecer una línea base antes de la primera extracción. Véase [DECISIONS](DECISIONS.md). |
| Verificaciones y resultados | Git antes y después, lectura del código y diff de alcance, incluidos los Markdown nuevos. Se comparó el respaldo por SHA-256. Pendientes la sintaxis JavaScript en esta sesión y las pruebas en navegador. |
| Estado de Git | Base inicial limpia. Al cerrar, diez Markdown nuevos sin seguimiento y uno modificado, sin entradas preparadas. `HEAD` coincide con la referencia local `origin/main`. |
| Problemas pendientes | Validar el orden de arranque, modo 2D, 3D, persistencia y bucle de juego con el [protocolo](TESTING.md). Registrar fallos reproducibles antes de corregirlos. |
| Siguiente tarea | ARPG-001 para establecer la línea base. ARPG-002 es la primera extracción de código propuesta después de esa validación. |

Para continuar, abrí la carpeta que contiene `.git` e `index.html`. Está un nivel por debajo de la carpeta de trabajo inicial si abrís `E:\Proyectos\ARPG-Diablo-Migracion-Inicial`. En esta sesión de Windows, `git` estaba fuera de PATH; se usó el ejecutable de GitHub Desktop en `resources/app/git/cmd/git.exe`.

Para una revisión local, Antigravity debe comprobar el estado de Git y coordinar el turno de edición. Los cambios pendientes de ARPG-000 son la entrega que debe revisar si el propietario confirma ese encargo. Para una revisión remota, Claude debe identificar el SHA visible en GitHub y pedir al propietario el diff y el contenido de los diez archivos nuevos para poder comparar toda la entrega con `78b5772`. GitHub solo refleja contenido publicado.

## Plantilla de entrega

| Campo | Qué registrar |
|---|---|
| ID y estado | Identificador de tarea y estado actual |
| Agente y fecha | Responsable, fecha local y zona horaria |
| Rama y commit | Rama y revisión exacta de referencia |
| Archivos | Rutas creadas, modificadas o retiradas |
| Resumen | Trabajo realizado y alcance efectivo |
| Decisiones | Elecciones que afectan la continuidad y motivo |
| Verificaciones | Comando o pasos realizados, entorno y datos utilizados |
| Resultados | Resultado por caso y evidencia disponible |
| Pendientes | Fallos, hipótesis, bloqueos y verificaciones sin ejecutar |
| Git | Estado inicial y final, cambios preparados y publicados, si corresponde |
| Próxima tarea | ID, dependencias y contexto necesario para continuar |

## ARPG-007C2 — Entrega ChatGPT, 2026-12-01 (Argentina)

Base PR #7 `24f0cbb`, main `59f2482` al iniciar; no integrar este borrador antes de #7. Rama `feat/arpg-007c2-chatgpt-calibration`. Código y pruebas aislados; Node 22.16.0, 32/32, hashes históricos iguales. [Informe reproducible y limitaciones](ARPG-007C2.md). Mantener motor intacto; 007D debe consumir el evaluador calibrado y no el control histórico.

## ARPG-007D — Entrega ChatGPT, 2026-12-01 (Argentina)

Base main `2056861` con PR #8 integrado. Rama `feat/arpg-007d-loot-generator`. Nuevos loot.mjs, loot.test.mjs, loot-lab.mjs y LOOT_V2_SPEC.md. Snapshot de 13 archivos previos cotejado por SHA; Node 22.16.0, 42/42 pruebas, informes reproducibles. 20/420 configuraciones aleatorias dentro de bandas, 420/420 sobreviven el impacto estándar modelado; no recalibrar sin medir selección y gemas. Motor intacto. [Contrato y límites](LOOT_V2_SPEC.md). 007E debe distinguir validación de objeto de origen de modificaciones artesanales.

## ARPG-007E — Entrega ChatGPT, 2026-12-01 (Argentina)

Base main `abaa8812` con PR #9 integrado. Rama `feat/arpg-007e-gems-workshop`. Nuevos gems.mjs, gems.test.mjs, gems-lab.mjs y ARPG-007E.md. Node 22.16.0: 53/53 pruebas; 2520 escenarios pareados, control sin gemas reproduce las 420 configuraciones de 007D. Ofensivo completo 332/420 en bandas; efectos condicionales no son combate real. Motor intacto. No hay autoridad ni persistencia de transacciones aún. [Contrato y límites](ARPG-007E.md). Próximo: banco visual separado del juego y 007F.

## ARPG-007LAB — Cámara de pruebas visual, 2026-12-01 (Argentina)

Base main `6be4a778` con PR #10 integrado. Rama `feat/arpg-007lab-visual`. Página independiente `loot-lab/index.html` con módulos reales 007C2/D/E, sesión sin guardado, inventario, comparador y taller. Node 22.16.0: 59/59; smoke Chromium 144 offline: tres resoluciones aprobadas, HTTP local bloqueado por política del entorno. [Instrucciones, resultados y límites](ARPG-007LAB.md). Motor intacto. Siguiente: prueba física por propietario y 007F.

## ARPG-007F — Economía y fabricación

Base main `861977e`, PR #11 integrado. Rama `feat/arpg-007f-economy`. Nuevo economy.mjs y pruebas, controles en loot-lab, smoke ampliado. 66/66 Node 22.16.0, 168 ciclos sin ganancia y tres smoke Chromium offline. [Informe y límites](ARPG-007F.md). Preservar historial de mejoras separado del objeto original y usar evaluador económico. Motor intacto. Pendiente Live Server físico, tasas reales y siguiente subentrega de poderes/sets/Cubo.

## ARPG-007G1 — Poderes legendarios y únicos

Base main `b755a9a`, PR #12 integrado. Rama `feat/arpg-007g1-unique-powers`. Nuevo powers.mjs, powers.test.mjs, powers-lab.mjs, controles en loot-lab y smoke ampliado. Node 22.16.0: 73/73; 40.000 objetos y 420 equipos pareados; tres recorridos Chromium offline. [Contrato, resultados y límites](ARPG-007G1.md). El poder se deriva del objeto 007D y su versión, no del historial artesanal; prioridad de ranura y 100 puntos candidatos. No modificar motor. Siguiente: sets y después Cubo, presupuesto conjunto; prueba física pendiente.

## ARPG-007G2 — Sets de Loot 2.0

Base main `a7657fc`, PR #13 integrado. Rama `feat/arpg-007g2-sets`. Nuevo sets.mjs, sets.test.mjs, sets-lab.mjs; catálogo, muestras, filtro, inspección, progreso y comparador en loot-lab. 81/81 Node v24.22.3; 40.000 objetos de informe y 126 builds dirigidas, sin exceder 100 puntos únicos+sets. Snapshot cotejado por SHA, motor intacto. Smoke visual ampliado pero bloqueado por binario Chromium ausente y navegador remoto sin acceso localhost; comprobaciones estáticas aprobadas. [Contrato y evidencia](ARPG-007G2.md). Siguiente: Cubo 007G3 con presupuesto conjunto. Live Server físico pendiente.

## ARPG-007G3 — Cubo de resonancias

Base main `4465a5e`, PR #14 integrado. Rama `feat/arpg-007g3-cube`. Nuevo cube.mjs, cube.test.mjs, cube-ui.test.mjs, cube-lab.mjs, panel independiente y smoke ampliado. 92/92 Node v24.22.3; 21 identidades extraíbles, 70 builds dirigidas (210 evaluaciones), 102 ciclos de recetas con desmantelado sin ganancia; contrato DOM aprobado. Reserva única+set+Cubo de 100 puntos; prioridad G2 preservada, sin duplicación de identidad equipada. [Contrato y evidencia](ARPG-007G3.md). Smoke Chromium bloqueado por binario ausente (exit 127), prueba física pendiente. Motor intacto. Próximo: auditoría integral de Loot/Balance 2.0 y plan de integración; no cerrar 007 ni desbloquear 002 hasta validar dependencias.

## ARPG-007H — Auditoría integral

Base main `7aa5c5a39f2311efc21b8b7fa89dc0579ccc7406`, PR #15 integrado; rama `feat/arpg-007h-integrated-audit`. Nuevo audit.mjs, integrated-audit.mjs, audit.test.mjs y [ARPG-007H.md](ARPG-007H.md). 98/98 Node v24.22.3; 294 builds optimizadas, 56 dirigidas, 70 campaña y 49 escenarios económicos. Control G3 0,50 en paridad; candidato 0,55 para nivel 70 mejora ajuste y comprobación, perjudica perfil ofensivo y no se aplica a campaña ni al juego. Reserva máxima 100, 261 fisuras de XP hipotéticas para tres legendarias a R100; progresión jugable no medida. Motor y laboratorio visual intactos, sin nuevo smoke de navegador. Candidato no activo; preservar contratos y revisar tiempos de juego reales, adquisición y autoridad antes de integrar. ARPG-007 continúa abierta.

## ARPG-007I1 — Inicio de integración jugable

Base main `2e1122705064cfdd6dad06dd6d52ddda025afcd8` (PR #16 integrado); rama `feat/arpg-007i1-live-loot`. Nuevos módulos `js/game-v2/`, pruebas `tests/game-v2/` y [contrato y uso](ARPG-007I1.md). Perfil explícito `?loot2=1`, clave independiente, enganche final de bajas/fisuras y taller con progreso persistente, sin sustituir combate ni monedas clásicos. No sumar estadísticas 2.0 a las antiguas; preview únicamente. Siguiente 007I2: Codex/revisión independiente y pruebas físicas, contrato de combate/encuentros y medición de eventos. Preservar `legacy/`; ARPG-007 sigue abierta.

## ARPG-008A — Presentación 3D y nueva prioridad

Base main `928913b44e82c65d66ab8cebbeccc3c97adbb789` (PR #17 integrado); rama `feat/arpg-008a-3d-presentation`. Inicio de renovación autorizada del juego: 3D normal, 2D sólo diagnóstico explícito, carga/error recuperable, transiciones de llegada, agrupación de menús, navegación común y portales/iluminación. Sin cambios en daño, economía ni claves de guardado. **114/114 pruebas Node**; smoke WebGL bloqueado por binario Chromium ausente (127). [Contrato y revisión Codex](ARPG-008A.md), [brief narrativo](WORLD_BIBLE_BRIEF.md). Mantener revisión hasta comprobar arranque y gameplay físicos; luego vertical slice de combate 008B, arte original y mapas. 007I2 sigue pendiente.

## ARPG-008B1 — Primer corte de combate

Base main `89369c0d1f49ec1f29a540a1e77b7e73856347e3` (PR #19 integrado). Rama `feat/arpg-008b-combat-readability`. Nuevos módulos `js/gameplay-v2/`: esquiva con recarga real y pose corta, entradas liberadas en pausa/foco/escena, bloqueo de acciones fuera de juego, objetivo válido y áreas peligrosas legibles con temporizador real. Motor, guardados y balance intactos. 125/125 pruebas Node; navegador bloqueado por ausencia de Chromium (127), smoke preparado. [Contrato y pruebas para Codex](ARPG-008B1.md). Siguiente 008B2: movilidad/colisiones y encuentro de combate de referencia. ARPG-WORLD en espera de Antigravity, sin canon nuevo.

ARPG-008B1 revisada sobre `99dd2ec`. Pasaron 125 pruebas y tres smoke tests con ambos perfiles. La aceptación con dispositivos físicos sigue pendiente. [Resultados y reproducción](ARPG-008B1.md#revisión-del-pr-20-sobre-99dd2ec)

PAS-01 en revisión. Núcleo aislado con siete raíces, 120 posiciones asignables y ensayo sintético de 1.680. El piloto está desactivado en ambos perfiles. Cotejado con el plan del propietario: nueve grupos piloto, presupuestos por recibos, rutas, planes, maestrías y referencias únicas de joya. [Contrato y reproducción](PAS-01.md)

Revisión correctiva PAS-01 en el PR #23. Esquema 3 ligado al personaje y clase autorizados, requisitos estrictos de maestría, topología inmutable y Dijkstra con cola de prioridad. [Pruebas y medición comparativa](PAS-01.md#revisión-correctiva-del-pr-23)

PAS-02 en revisión externa. Laboratorio aislado en `/atlas-lab/` sobre main `7e6ab43`. Pasaron 152 pruebas Node y los recorridos de Chromium de escritorio y móvil emulado con 1.687 nodos visibles. [Uso, métricas y pendientes físicos](PAS-02.md)

## GODOT-004A — Entrega ChatGPT, 2026-12-04 (Argentina)
Base #34 `53c23c590b81015057fc2179923824f9548646d1`; rama `feat/godot-004a-character-progression`. Progresión de sesión nivel 1–70 y Paragon, recibos únicos de XP, umbrales del oráculo JS, estadísticas de referencia de siete clases, adaptación opcional a Balance de #31, HUD y requisito de nivel del inventario. Godot 4.7.2 headless: 31/31 nuevas, 21/21 arena, 30/30 inventario, 24/24 habilidades, 14/14 misiones, 497/497 rarezas; con copia temporal del núcleo #31, 36/36 nuevas y 490 perfiles ×14 estadísticas + 134 umbrales cotejados; Node 24.22.3 163/163. No se modifica JS, Balance o Loot ni se declara aceptación gráfica. [Contrato, reproducción y pendientes](../godot-prototype/docs/GODOT-004A.md). Próximo paso propuesto: revisar e integrar ramas de gameplay y núcleo #31/#35, luego puente de recompensas/inventario con Loot real, sin mezclar esquema demo ni activar combate calibrado sin decisión explícita.

## GODOT-002B-INTEGRATION — ChatGPT, 2026-12-04 (Argentina)
Rama `feat/godot-002b-gameplay-integration`, base PR #36 `e385739`. Adaptadores Loot/Balance con API de #35 `cd0330d`, inventario con modos exclusivos, generación por baja/cofre con recibos, tooltip, atributos reales en vista previa y ensamblador de snapshots a carpeta nueva. Pruebas 38/38 combinadas, 1.344 valores numéricos de 28 builds contra JS, 4/4 sin núcleo, regresiones demo. [Detalle y comandos](../godot-prototype/docs/GODOT-002B-INTEGRATION.md), [contrato de variables/APIs](../godot-prototype/contracts/PARALLEL_API.md), [instalación](../godot-prototype/INSTALL_ORDER.md). No cambia código de Codex ni motor web ni aplica daño/vida reales; no merge, gemas 002C en paralelo. Siguiente: contrato de combate calibrado, gemas e interfaz del taller después de revisión.

Ampliación del mismo PR #38: Codex publicó #37 `6aea1b3` durante la entrega. Se validó el API de Gemas, se añadió `gem_bridge.gd` (vista previa pura, sin doble suma), se actualizó el ensamblador para fijar #37 y se publicó contrato [para 002D](../godot-prototype/contracts/CODEX_002D_NEXT.md). Montaje con modelos: 38/38 Loot integración, 15/15 puente gemas, 605 casos de gemas sin discrepancias y regresiones de #31/#35. Taller jugable y autoridad persistente todavía pendientes.

## GODOT-002C-WORKSHOP-GAMEPLAY — ChatGPT, 2026-12-04 (Argentina)
Rama `feat/godot-002c-workshop-gameplay`, base exacta #38 `fafe9d35091e6189c7744283332be6932a78a39d`. Núcleo Codex #39 `7818be89b3db411dcccfb47e3ef5a78963009bed` sólo en ensamblado. Autoridad de sesión y panel T: gemas, huecos, combinación, estrellas, encantamiento, reforja, fabricación, reciclaje; confirmación conjunta mochila/estados, originales inmutables y vista previa sin doble suma. [Guía de instalación](../godot-prototype/INSTALL_ORDER.md), [contrato](../godot-prototype/contracts/PARALLEL_API.md), [próximo encargo Codex 002E](../godot-prototype/contracts/CODEX_002E_NEXT.md).
Godot 4.7.2 Linux headless: taller 40/40 con y sin modelos, Loot 38/38, puente gemas 15/15, arena 34/34 con modelos, inventario 30/30, habilidades 24/24, quests 14/14, progresión 35/35, rarezas 497/497, 583 filas economía (32 rechazos), 605 gemas, 1377 Loot y 1406 Balance sin discrepancias. Node 24.22.3: 98/98 pruebas balance-v2. [Reproducción](../godot-prototype/docs/GODOT-002C-WORKSHOP.md).
No merge ni edición JS/core, no persistencia, fondos provisionales separadas del oro de sesión, no aplicación a daño/vida. Próximo paso: revisión de #39 y luego integración de poderes/sets/Cubo cuando Codex termine; combate calibrado 004B requiere contrato y pruebas de encuentros.

## GODOT-004B + 005A — ChatGPT, 2026-12-04 (Argentina)
Rama `feat/godot-004b-combat-character-session`, base #40 `535dd3826f396c1112d93bb1611558aa80c59683`, mismo árbol local `48cca0be7bdd6c626c087c00f0701a6b80713168`. Núcleo #39 (7818be89) fijado sin merge. Combate real (normal y crítico, APS, defensa, max HP, recurso, cooldown) usa Balance; recompensas de XP/ingresos/Loot por perfil congelado al spawn; cuatro dificultades básicas para próxima expedición; guardado de personaje validado con dos slots, Paragon asignable y guardado, restricciones de gemas equipadas antes de transacción. El jefe de arena se modela como minijefe. Montaje activa modo real, --training y --demo preservan modo anterior. F6 guardar, F9 cargar, R nueva expedición (guarda), P Paragon, F7/F8 dificultad.
Godot 4.7.2 Linux headless con modelos: 28/28 combate, 24/24 perfiles, 15/15 Paragon, 9/9 guardia de equipo; 34/34 arena demo, 30/30 inventario, 24/24 habilidades, 14/14 quests, 35/35 progresión, 497/497 rarezas, 38/38 Loot, 15/15 gemas, 40/40 taller. 3971 casos del núcleo sin discrepancias. [Contrato](../godot-prototype/contracts/PARALLEL_API.md), [instalación](../godot-prototype/INSTALL_ORDER.md), [detalle](../godot-prototype/docs/GODOT-004B-005A.md).
No edita JS ni rutas Codex. No merge; proyecto jugable Guerrero; guardados locales del personaje, no estado de escena. Provisiones iniciales, coeficiente Barrido/Guardia y coste de redistribuir Paragon experimentales. No activar efectos condicionales ni curación por proc sin contrato temporal. Pendientes: #002E integración poderes/Cubo, selector de clases, arquetipos elementales, mazmorras/fisuras, progreso de tormentos, aceptación gráfica Windows y combate natural.

## GODOT-002F — Chat A, 2026-12-04 (Argentina)
Base #42 58c498efac0bbc6415beb33951df0c30c028db3b, núcleo Codex 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Rama feat/godot-002f-powers-gameplay. C abre Cubo (6 recetas), identidades derivadas, presupuesto único 100, guardia/área conectados; transacciones atómicas shop/economy/cube/inventory y migración de perfiles anteriores. [Contrato](../godot-prototype/contracts/PARALLEL_API.md), [detalle](../godot-prototype/docs/GODOT-002F.md).
Godot 4.7.2 Linux headless con modelos: 46/46 resonancias, todas las regresiones #42 (28,24,15,9,34,30,24,14,35,497,38,15,40), 4929 casos núcleo sin discrepancias, JS 163/163. No merge, no edición Codex. Efectos restantes y curación proc pendientes; no aceptación física. Chat B posee exclusivamente scripts/dungeons/, tests/dungeons/, docs/GODOT-006A.md y contracts/DUNGEON_API.md desde #42; comunicación mediante GitHub, no editar rutas ajenas. Chat A integrará mapa/escena e instalador después de verificación de su PR.

## GODOT-005B — Chat A, 2026-12-04 (Argentina)
Base #43 03dba0ae2c861a90e47622736948816c8b4b7e2a, core 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Rama feat/godot-005b-character-classes. N selector, siete clases y perfiles independientes, 14 habilidades provisionales, ataque básico con alcance/forma por clase, selección de blanco único determinista y HUD dinámico. Guerrero conserva sus checkpoints anteriores y modelo; demás clases usan fallback; sin proyección física ni migración completa de SK. 140/140 selección y kit + 8/8 reload real; 846/846 regresiones de juego (ver detalle), 163/163 JS. No se tocaron rutas de B. Próxima integración: PR #44 (mazmorras) en 006B. [Informe](../godot-prototype/docs/GODOT-005B.md) · [Contrato](../godot-prototype/contracts/PARALLEL_API.md).

## GODOT-006B — Chat A, 2026-12-04 (Argentina)
Base #45 1e872ff2cfa96ba124a419074abf1bac48095637; importa 12 blobs intactos #44 fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a. Core 002E fe413008. Rama feat/godot-006b-dungeon-gameplay. M selector de 3 mazmorras, terrain/collision, minimapa, BFS, enemigos/arquetipos y rewards reales, portal contactado tras objetivos, retorno/abandono sin cambiar instancia de personaje, guardados de #45 compatibles. 46/46 integración, 5/5 salida sin checkpoint, núcleo B 6910/6910 y 1236 layouts, regresiones 994/994 y Node 163/163. Demo/training/standalone sin actividad, Windows/GPU pendiente. [Informe](../godot-prototype/docs/GODOT-006B.md) [Instalación](../godot-prototype/INSTALL_ORDER.md). B continúa 006C-CORE, nuevo encargo 008B en cola; A no modifica sus rutas. Pendiente 005C catálogo de habilidades y 006D actividad/recompensa cuando B termine.

## GODOT-028A — A
Escala de proyección 9m campos / 6m secundarias, población por miembros, niebla y Tab, biomas B en escena. 35 regiones recorridas; 45/45, 159/159, 36/36 pruebas de gameplay. [Informe](../godot-prototype/docs/GODOT-028A.md), [API](../godot-prototype/contracts/REGION_EXPANSION_API.md). B 028B–031B desarrolla sitios y eventos por contrato, no editar sus carpetas. A integra tras verificar.

## GODOT-029A — A, 05/12/2026
Base #81. Mapa visual con caminos deterministas y shader de terreno, 11 mallas estáticas originales + 1 gólem rigged, Refugio con casas y árboles, tests y previews Blender. 161 scripts parseados; 69 suites correctas + guardian 11/11. 45.419/45.419 art kit, 70 layouts; sin alterar colisión ni Balance. [Informe](../godot-prototype/docs/GODOT-029A.md), [auditoría](../godot-prototype/docs/GODOT-029A-AUDIT.md). C activo 029C–032C, B 028B–031B. GPU/Windows, contenido conectado y calidad final pendientes.

## GODOT-030A — A
Padres #90 y #86 (35 archivos B intactos). 300 sitios integrados, 73 entradas regionales y caminos en mundo/minimapa. Cuatro familias de encargos con contacto, actores y recibos reales; transitorio, no XP extra ni guardado. 740/740 mundo + 68/68 investigación + 30/30 campamento + 24/24 enclave/atalaya, regresiones en [informe](../godot-prototype/docs/GODOT-030A.md). No campaña final ni rescate. B 032B–035B y C 033C–037C coordinados; A siguiente integra interiores y diario, C transacciones, conservar perfil.
