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

## GODOT-039A — listo: arte original de equipo y recursos
160 imágenes únicas, integración de inventario/taller/Cubo/HUD/botín, 2524/2524 QA. [Informe](../godot-prototype/docs/GODOT-039A.md). Siguen opciones, accesibilidad y tareas de B/C/D; C debe reutilizar API de arte unificada. Sin integración mapa v2.

## Prioridad actual — UX Edran (07/12/2026)
- A: GODOT-038A listo (glifos, selector y E contextual); [informe y QA](../godot-prototype/docs/GODOT-038A.md). Siguiente opciones de accesibilidad/control, mando y onboarding.
- B: 043B/044B variantes de actividad regional y objetivos; 040B–042B aprobados como contenido aislado, integración v2 diferida.
- C: 038C/039C favoritos, alijo, presets y protección transaccional.
- D: detener mapas 005D–007D, conservar trabajo; 008D/009D retratos originales y feedback UI audiovisual.
- Instrucciones y sincronización: rama coordination/edran docs/team/CHAT.md. No merge main ni publicar módulos aislados, no alterar perfiles antiguos.

## GODOT-035A — consolidación jugable
Integra D audio y B élites de campaña, Códice de sesión y decoración compatible. [Alcance/QA](../godot-prototype/docs/GODOT-035A.md). No fusionar en main web; distribución play/godot separada. Pendiente: narrativa/decisiones, actividades y transacciones, QA Windows.

# Backlog priorizado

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


## GODOT-010A — QA combate e interfaz

Rama feat/godot-010a-combat-ui desde QA #50 01a9256. Pausa real por modal, combate no interrumpido al daño no letal, HUD compacto y cuadrícula de inventario. Pruebas y límites: [GODOT-010A](../godot-prototype/docs/GODOT-010A.md). 010B de B conserva rutas exclusivas; 006D en cola. No merge a main.

## ARPG-008C2B.1 — Pipeline Blender 5.3 y Guerrero de referencia v3

- **Estado:** implementado en rama `feat/arpg-008c2b1-warrior-pipeline` desde `main@2d8f07a` para revisión visual y técnica; no activado en el juego.
- **Alcance:** pipeline modular `tools/blender-v3/`, Guerrero de Edran v3 (`15.814` tris, 37 huesos deformables, 4 IK, 8 sockets, 7 materiales PBR / 21 texturas originales, 6 animaciones NLA, `.blend` + `.glb`), cargador GLB nativo para Three.js r128 (`js/models-v2/glb-loader.mjs`) y comparativa `v3 vs v1` en `model-lab/`. Sin cambios en motor, guardados, balance, Loot 2.0, pasivas ni canon.
- **Aceptación:** 3 iteraciones visuales en Blender EEVEE, 19/19 pruebas `models-v2`, 163/163 pruebas generales, reducción de draw calls (`22` vs `48` de v1) y verificación WebGL en PC (`1280×800`) y móvil (`390×844`). [Detalle, capturas y métricas](ARPG-008C2B1.md).

## ARPG-008C2 — Colección 3D de jefes, enemigos y Tharun

- **Estado:** en revisión en PR #28 (`feat/arpg-008c2-enemy-models`), con correcciones de comparación semántica glTF, CRLF en Windows y encuadre/telemetría en `model-lab/`; no activado en el juego.
- **Alcance:** 5 jefes (`BOSSES`), 4 familias enemigas de `EN3` con 2 variantes por hábitat (8), 2 Tharun ~3× (`FAC-017`/`FAC-018`), 5 clips (`idle`, `walk`, `attack`, `hit`, `defeat`), glTF `creatures.gltf` y previsualización/banco de coste en `model-lab/`. Sin cambios de motor, balance, pasivas ni narrativa.
- **Aceptación:** 14/14 pruebas en `tests/models-v2/*.test.mjs`, 158/158 en la suite general, comparación glTF exacta salvo tolerancia `1e-14` en RGB (`baseColorFactor[0..2]`), e inspección visual + coste WebGL medido en PC (`1280×800`) y móvil (`390×844`). [Detalle y resultados](ARPG-008C2.md).

## ARPG-008C1 — Taller de modelos y activos originales

- **Estado:** implementación en revisión, activación por defecto pendiente de aceptación visual en PC y móvil.
- **Alcance:** siete clases, armas y accesorios, animación visual, exportación glTF, visor independiente y puente opt-in. Sin cambios de motor o balance.
- **Aceptación:** catálogo compatible, geometría y animaciones reproducibles, pruebas de regresión, inspección visual y smoke real pendiente. [Detalle y resultados](ARPG-008C1.md).

El alcance de cada entrada delimita lo que se puede hacer cuando el propietario autoriza esa tarea. Las tareas propuestas esperan su autorización individual.

La secuencia estratégica y los trabajos propuestos desde ARPG-007 se mantienen en el [backlog maestro](MASTER_BACKLOG.md). Este registro conserva los contratos de aceptación de ARPG-000 a ARPG-006.

## ARPG-000 — Inicializar la documentación colaborativa

- **Descripción.** Inventariar el código y establecer instrucciones, entrega, decisiones y protocolo de pruebas compartidos.
- **Prioridad y estado.** P0, completada el 2026-12-01.
- **Dependencias.** Base local `main` en `78b5772` y alcance documental del propietario.
- **Alcance autorizado.** Las tres guías de agentes y los ocho archivos Markdown indicados en [HANDOFF](HANDOFF.md).
- **Riesgos.** Describir hipótesis como fallos reproducidos o confundir trabajo local con lo publicado.
- **Aceptación.** Documentación coherente, referencias al código y registro del estado real de Git, con el juego y el respaldo intactos.
- **Pruebas requeridas.** Estado y diff de Git antes y después, comprobación del contenido de los once Markdown y comparación de los ejecutables y el respaldo con la base.

## ARPG-001 — Establecer la línea base en navegador

- **Descripción.** Ejecutar [TESTING](TESTING.md) y registrar una referencia funcional de la base en 2D y 3D.
- **Prioridad y estado.** P0, en progreso. Fase A ejecutada en Cloud sobre `f534e8b`. El [informe](TEST_RESULTS.md) contiene los casos aprobados, los defectos reproducidos y las pruebas críticas pendientes para la continuación local.
- **Fase A2.** Verificados el contrato natural, su cobro único por interfaz, la persistencia del botín y los diez umbrales de temporada. La fisura llegó al Guardián en juego natural y se completó en condiciones controladas. Siguen pendientes la victoria natural y las comprobaciones críticas en GPU física. [Resultados A2](TEST_RESULTS.md#fase-a2--contratos-fisuras-y-temporadas-2026-12-01-utc)
- **Dependencias.** ARPG-000, navegador, servidor local y perfil descartable. Para 3D, acceso al CDN y WebGL.
- **Alcance previsto.** Ejecutar y documentar pruebas de la base. Los fallos se registran para una tarea propia.
- **Riesgos.** Crear un personaje puede reemplazar una partida local. La suite interna muta parte del estado y los drops dependen del azar.
- **Aceptación.** Cada caso del protocolo tiene resultado y entorno. Los bloqueos quedan acompañados de pasos de reproducción.
- **Pruebas requeridas.** Sintaxis, flujo de juego, consola y red, 2D/3D, pérdida o ausencia del CDN en una ejecución controlada y persistencia al recargar.

## Catálogo complementario de mecánicas futuras (propuesta)

[MECANICAS_FUTURAS.txt](MECANICAS_FUTURAS.txt) contiene fichas MEC independientes, prioridades, dependencias y aceptación. No asigna automáticamente nuevos tickets ARPG ni modifica la secuencia aprobada: los trabajos pasan a ejecución uno a uno tras la estabilización, revisión de dependencias y aprobación del propietario.

## ARPG-002 — Extraer una primera unidad de datos de balance

- **Descripción.** Mover un conjunto pequeño de tablas o fórmulas puras, preservando valores, nombres y orden.
- **Prioridad y estado.** P1, bloqueada hasta completar y registrar los casos críticos de la Fase B de ARPG-001.
- **Dependencias.** ARPG-001 con casos críticos reproducibles y fallos de base registrados.
- **Alcance previsto.** Extraer los umbrales de temporada `SPT` y la función `seaTier(p)` según el [plan de ARPG-002](ARPG-002_PLAN.md), una vez autorizada la implementación.
- **Riesgos.** Algunas tablas se amplían durante el arranque. Un cambio de orden puede alterar dificultad, drops o dependencias globales.
- **Aceptación.** Igualdad de datos y fórmulas, orden de arranque y comportamiento de los consumidores preservados.
- **Pruebas requeridas.** Comparación de datos o fórmulas seleccionados, sintaxis y regresión de arranque y de los consumidores afectados contra ARPG-001.

## ARPG-003 — Encapsular el guardado versionado

- **Descripción.** Delimitar la serialización y normalización del guardado y los datos que pasan desde el DOM.
- **Prioridad y estado.** P1, propuesta.
- **Dependencias.** ARPG-001 y revisión de los resultados de ARPG-002.
- **Alcance previsto.** Capa de persistencia y sus puntos de enlace. Se conservan claves, versión, formatos compatibles y momento de guardado.
- **Riesgos.** Pérdida de datos, conversión incompleta de `Set` y cambios accidentales del guardado disparado por interfaz o `pagehide`.
- **Aceptación.** La versión actual y una muestra compatible anterior cargan en un perfil descartable, y el respaldo se conserva donde corresponde.
- **Pruebas requeridas.** Sintaxis, inicio limpio, recarga tras progreso y equipamiento, restauración de pasivas y prueba de guardado anterior con copia descartable.

## ARPG-004 — Mostrar el informe completo de pruebas internas

- **Prioridad y estado.** P1, propuesta. En Fase A la suite terminó pero el jugador no pudo leer los resultados.
- **Reproducción.** En una partida descartable, abrir Esc → Opciones → Pruebas automáticas → Ejecutar. La última prueba abre el Códice. Al terminar hay 33 resultados en `#tres`, el panel activo es `cod` y el informe queda oculto.
- **Aceptación.** Al terminar, se pueden leer en pantalla todos los resultados y distinguir los casos aprobados y fallidos. La prueba del Códice sigue ejecutándose. Verificar en 2D y 3D.

## ARPG-005 — Evitar la espera de modelos 3D al entrar en modo seguro

- **Prioridad y estado.** P1, propuesta. La capa de carga intercepta los clics sobre el menú.
- **Reproducción.** Cambiar de 3D a 2D desde Opciones y observar el menú tras la recarga. Con `NO3D` y `__ready === 1`, la capa «Cargando modelos 3D…» seguía delante a los 161 ms y se había retirado a los 6141 ms en Fase A.
- **Aceptación.** En modo seguro el menú responde al terminar el arranque, sin capa de carga de modelos ni solicitud a Three.js. Volver a 3D y comprobar tanto la carga satisfactoria de r128 como la recuperación del menú ante un fallo del CDN.

## ARPG-006 — Resolver la advertencia de material de Three.js r128

- **Prioridad y estado.** P2, propuesta. El juego siguió funcionando; el impacto visual queda pendiente de comparación.
- **Reproducción.** Cargar r128, abrir el Refugio en 3D y observar la consola al construir la escena. `MT` y `P` pasan `flatShading` al material en `js/main.js` (664–665). Se repite `THREE.MeshLambertMaterial: 'flatShading' is not a property of this material.`
- **Aceptación.** El aviso desaparece al crear y reconstruir la escena. Comparar las mismas geometrías, iluminación y cámara en GPU física antes y después. Registrar versión y capturas que permitan verificar la apariencia de las superficies.

## ARPG-007A — Primer núcleo matemático de Balance 2.0

- **Estado.** Implementación aislada para revisión como primera entrega de ARPG-007. El laboratorio comparativo completo sigue pendiente.
- **Alcance.** Curvas candidatas de poder, dificultad, objetos, Paragon y experiencia. Pruebas matemáticas reproducibles en Node. Decisiones de Loot 2.0 registradas para desarrollo posterior.
- **Evidencia.** Ocho pruebas aprobadas; 69 ascensos y 899,995283 minutos a tasa de referencia con los umbrales redondeados. [Especificación](BALANCE_V2_SPEC.md)

## ARPG-007B — Simulador matemático de combate y encuentros

Implementado para revisión sobre 007A. Incluye impactos y defensa, generación de enemigos con contexto fijo, premios de XP y dos informes deterministas. Pasaron ocho pruebas nuevas y las ocho de 007A. Pendiente contrastar rotaciones, exposición y cadencia real con las bandas. ARPG-007 continúa en progreso. [Especificación y resultados](BALANCE_V2_SPEC.md#laboratorio-de-encuentros)

## ARPG-007C — Evaluador y presupuesto de equipamiento

Implementado en el laboratorio aislado y pendiente de revisión. Se calcularon 168 configuraciones con compras explícitas y 1 260 encuentros. Las pruebas cubren la contabilidad por fuente, límites, mejoras aisladas, pureza y regresión de 007A/B. Pendiente validar las decisiones candidatas con habilidades de clase. ARPG-007 continúa abierta. [Informe](BALANCE_V2_SPEC.md#arpg-007c--poder-de-un-personaje-equipado)

## ARPG-007C2 — Calibración del evaluador y equipamiento

Implementación aislada para revisión, dependiente de integrar PR #7. 32/32 pruebas aprobadas en Node 22.16.0, 11 340 filas de calibración y tres informes históricos idénticos. Parámetros candidatos; pendientes habilidades reales y calibración jugable. [Informe](ARPG-007C2.md). ARPG-007 sigue en progreso; 001B pendiente y 002 bloqueada. Próxima tarea propuesta: 007D tras revisar 007C2.

## ARPG-007D — Generador de objetos de Loot 2.0

Implementación aislada para revisión sobre PR #8 integrado. 42/42 pruebas (32 anteriores, 10 nuevas), 200.000 objetos en informe de frecuencias y 420 configuraciones equipadas. [Especificación](LOOT_V2_SPEC.md). No hay entrega persistente de recompensas ni poderes, sets o artesanía. ARPG-007 continúa abierta, 001B pendiente y 002 bloqueada. Siguiente propuesta: 007E, engarces y gemas.

## ARPG-007E — Engarces adicionales, catalizadores y gemas

Implementación aislada para revisión sobre PR #9 integrado. Taller puro, seis gemas ordinarias y seis legendarias, validación y simulación pareada. 53/53 pruebas (42 anteriores, 11 nuevas), 2520 escenarios. [Contrato, resultados y límites](ARPG-007E.md). ARPG-007 continúa abierta, 001B pendiente y 002 bloqueada. Siguiente propuesta: banco visual aislado y 007F economía.

## ARPG-007LAB — Interfaz independiente de Loot 2.0

Subentrega aislada antes de 007F sobre PR #10 integrado. Generación, equipo, inventario, comparación, gemas y estadísticas mediante módulos reales. 59/59 pruebas y tres recorridos de navegador offline. [Uso y evidencia](ARPG-007LAB.md). No modifica estado de ARPG-001B, ARPG-002 ni ARPG-007. Pendiente Live Server físico; próxima entrega propuesta 007F.

## ARPG-007F — Economía y fabricación 2.0

Implementación aislada para revisión sobre PR #11 integrado. Ingresos simulados, materiales, desmantelamiento, fabricación por ranura, estrellas, encantamiento y reforja; integrados al laboratorio visual. 66/66 pruebas, 168 ciclos de fabricación/desmantelamiento, tres recorridos Chromium offline. [Contrato y evidencia](ARPG-007F.md). ARPG-007 abierta, 001B pendiente y 002 bloqueada. Pendientes calibración temporal, recetas especiales, poderes, sets y Cubo.

## ARPG-007G1 — Poderes legendarios y únicos

Implementación aislada para revisión sobre PR #12 integrado. 21 únicos, asignación reproducible, presupuesto 100 puntos, condiciones explícitas, integración a laboratorio y composición con 007E/F. 73/73 pruebas, 40.000 objetos de informe, 420 equipos pareados y tres smoke offline. [Contrato y evidencia](ARPG-007G1.md). Sets y Cubo pendientes; ARPG-007 abierta, 001B pendiente y 002 bloqueada.

## ARPG-007G2 — Sets de Loot 2.0

Implementación aislada para revisión sobre PR #13 integrado: siete sets de clase y tres universales, 60 combinaciones set/ranura, umbrales acumulativos 2/4/6, identidad reproducible excluyente de únicos y reserva conjunta 100 puntos, integración a laboratorio. 81/81 pruebas, informe 40.000 objetos y 126 builds, smoke ampliado pendiente por Chromium ausente. [Contrato y evidencia](ARPG-007G2.md). ARPG-007 abierta, 001B pendiente, 002 bloqueada; Cubo 007G3 reservado, no implementado.

## ARPG-007G3 — Cubo de Loot 2.0

Implementación aislada para revisión sobre PR #14 integrado: extracción de 21 poderes, catálogo compartido, asignaciones por tres familias, ascensión de épicos, transmutación de sets, destilación, costes y recibos de economía, resolución conjunta 100 puntos e integración a laboratorio. 92/92 pruebas, 70 builds y 102 ciclos; contrato DOM aprobado, smoke real bloqueado por Chromium ausente. [Contrato y evidencia](ARPG-007G3.md). ARPG-007 abierta, ARPG-001B pendiente, ARPG-002 bloqueada. Siguiente propuesta: calibración integrada y plan de integración con autoridad/persistencia; no modificar motor sin nueva autorización.

## ARPG-007H — Auditoría integral de Balance/Loot 2.0

Implementación aislada para revisión sobre PR #15 integrado: 294 builds optimizadas locales y 56 dirigidas, 70 controles de campaña y 49 escenarios de economía. 98/98 pruebas, 350 filas validadas; propuesta de ancla 0,55 sólo nivel 70 (255 → 270/294 dentro de bandas, sin variar defensa). [Informe, método, discrepancias y reproducción](ARPG-007H.md). ARPG-007 abierta, ARPG-001B pendiente, ARPG-002 bloqueada. Próxima propuesta: plan de integración gradual y contraste jugable con telemetría; no modificar motor sin autorización.

## ARPG-007I1 — Integración jugable inicial de Loot 2.0

Perfil experimental separado y opt-in, recompensas reales de bajas regulares y fisuras ganadas, mochila/monedas/taller 2.0 persistentes, previsualización Balance 2.0. [Contrato, uso, pruebas y pendientes](ARPG-007I1.md). El combate, EXP, pasivas y economía clásicos no se sustituyen. ARPG-007I2 propuesto: revisar en navegador real y conectar estadística/encuentros sin doble escalado; ARPG-007 abierta.

## ARPG-008A — Renovación de presentación del juego

- **Estado:** presentación integrada por PR #18. Revisión correctiva sobre `8b0f7bf` aprobada en Cloud con WebGL por software. Aceptación en PC y Android físicos pendiente.
- **Alcance:** 3D normal, diagnóstico fuera de UI, transiciones, menús agrupados, estilo e iluminación/portales. Persistencia y mecánicas se conservan.
- **Aceptación:** 114/114 pruebas Node, smoke PC/móvil con WebGL real, flujo de combate y partidas clásico/experimental. No eliminar 2D residual hasta verificar 3D.
- **Contrato y siguientes entregas:** [ARPG-008A](ARPG-008A.md). [Brief narrativo](WORLD_BIBLE_BRIEF.md) para trabajo paralelo de concepto sin canon definitivo.

## ARPG-008B1 — Lectura de combate y controles

- **Estado:** implementado en rama de revisión; aceptación visual pendiente.
- **Alcance:** esquiva y disponibilidad real, guardias de entrada, objetivo actual y advertencias de área. Sin cambios en estadísticas, economía, motor original ni guardados.
- **Aceptación:** 125/125 pruebas Node; revisión de PC/móvil/mando, capacidad y reducción de movimiento, combate natural y regresión de 008A/007I1.
- **Contrato:** [ARPG-008B1](ARPG-008B1.md). Próximo 008B2: movilidad y colisiones, arquetipos de enemigo y encuentro de referencia.

ARPG-008B1 revisada sobre `99dd2ec`. Pasaron 125 pruebas y tres smoke tests con ambos perfiles. La aceptación con dispositivos físicos sigue pendiente. [Resultados y reproducción](ARPG-008B1.md#revisión-del-pr-20-sobre-99dd2ec)

PAS-01 en revisión. Núcleo aislado con siete raíces, 120 posiciones asignables y ensayo sintético de 1.680. El piloto está desactivado en ambos perfiles. Cotejado con el plan del propietario: nueve grupos piloto, presupuestos por recibos, rutas, planes, maestrías y referencias únicas de joya. [Contrato y reproducción](PAS-01.md)

Revisión correctiva PAS-01 en el PR #23. Esquema 3 ligado al personaje y clase autorizados, requisitos estrictos de maestría, topología inmutable y Dijkstra con cola de prioridad. [Pruebas y medición comparativa](PAS-01.md#revisión-correctiva-del-pr-23)

PAS-02 en revisión externa. Laboratorio aislado en `/atlas-lab/` sobre main `7e6ab43`. Pasaron 152 pruebas Node y los recorridos de Chromium de escritorio y móvil emulado con 1.687 nodos visibles. [Uso, métricas y pendientes físicos](PAS-02.md)

## GODOT-004A — Progresión del personaje
- **Estado:** implementado para revisión externa, apilado sobre #34; independiente de #31/#35.
- **Alcance:** nivel 1–70, XP y rango Paragon con recibos de sesión, perfiles de siete clases, vista previa en HUD, requisitos de inventario y frontera con Balance.
- **Pruebas:** 31/31 propias, 36/36 en copia combinada, regresiones de gameplay y 163/163 Node. Aceptación visual, persistencia, daño/vida reales, asignación canónica de puntos y XP real de encuentros pendientes.
- **Contrato:** [GODOT-004A](../godot-prototype/docs/GODOT-004A.md). Próxima propuesta: adaptador de inventario y recompensas de Loot 2.0 tras revisar #31/#35; no cambiar módulos de Codex.

## GODOT-002B-INTEGRATION — Loot real e inventario
- **Estado:** implementado para revisión sobre #36; se verifica #31/#35 sin merge.
- **Alcance:** puente de API, recibos de sesión, piezas canónicas, drops/cofre, equipamiento, estadísticas de vista previa, inspección, contrato para gemas y ensamblador.
- **Pruebas:** 38/38 combinadas (1.344 comparaciones de 28 builds con JS); 4/4 sin núcleo y regresiones demo. [Detalle y pendientes](../godot-prototype/docs/GODOT-002B-INTEGRATION.md).
- **Próximo:** 004B combate real y contrato 002C, tras definir conversión de vida/daño y validar API de Codex; aceptación física y persistencia pendientes.

Actualización #38: incorpora y prueba APIs publicadas #37 (Gemas); 15/15 puente de vista previa y 605 casos de paridad. Ensamblador incluye #31/#35/#37 y ambos oráculos. Codex siguiente 002D economía, especificación explícita de estado y parche de afijos; ChatGPT prepara autoridad de taller e integración de combate sin duplicar fuentes.

## GODOT-002C-WORKSHOP-GAMEPLAY — Taller interactivo
- **Estado:** implementado para revisión externa sobre #38, núcleo #39 fijado sin merge.
- **Alcance:** autoridad de taller en sesión, panel T, ocho familias de operaciones, cambios atómicos de inventario y economía, vista previa de afijos/gemas/estrellas y ensamblador acumulado.
- **Aceptación:** 40/40 pruebas nuevas con y sin modelos, 38/38 integración Loot, 15/15 gemas, regresiones demo y paridad de #31/#35/#37/#39 sin discrepancias. [Pruebas y límites](../godot-prototype/docs/GODOT-002C-WORKSHOP.md).
- **Siguiente:** núcleo 002E Codex poderes/sets/Cubo, luego integración UI; combate calibrado, ingreso de economía desde eventos canónicos y persistencia pendientes.

## GODOT-004B + GODOT-005A — Combate calibrado, personaje y Paragon
- **Estado:** implementado para revisión externa, apilado sobre #40, pin #39. No merge.
- **Alcance:** adaptador de ataques, mitigación, críticos, APS, vida, habilidades, recompensas canónicas; cuatro dificultades básicas y expediciones, persistencia de personaje con recuperación, asignación Paragon y validación de conjunto de gemas.
- **Pruebas:** 76/76 nuevas (28+24+15+9), regresiones de arena, botín, inventario, taller y paridad matemática 3971 casos. [Detalle](../godot-prototype/docs/GODOT-004B-005A.md).
- **Próximos:** integrar Codex 002E sin cambiar APIs de #39; UI poderes/sets, nuevos arquetipos y mapas, seleccionar clases, actividades y tormento, guardado de misión/escena si se decide. Validación Windows y combate natural pendientes.

## GODOT-002F — Resonancias integradas
- Estado: implementado sobre #42; núcleo Codex 002E fijado. Panel C, seis recetas, fuentes conjuntas, guardados compatibles, condiciones guard/area y pruebas de transacciones.
- Pruebas: 46/46 nuevas, regresiones anteriores, 4929 casos de núcleo y 163/163 JS. [Detalle](../godot-prototype/docs/GODOT-002F.md).
- Paralelo Chat B: 006A generación de mazmorras pura y estado de run; contrato y archivos exclusivos en PARALLEL_API. Chat A integra después; no merge.

## GODOT-005B — Siete clases y perfiles aislados
- Estado: implementado y probado en rama feat/godot-005b-character-classes, base #43, listo para revisión.
- N selecciona clase; 1/2 habilidades de entrenamiento; ataque básico y targeting por clase. Guardados independientes, misma compatibilidad previa para Guerrero. Modo demo/training intacto.
- Aceptación: 140/140 selección, 8/8 cambios reales de escena, regresiones con modelos reales y sin modelos, 163/163 browser. [Informe](../godot-prototype/docs/GODOT-005B.md).
- Pendiente: GODOT-006B (integrar PR #44), GODOT-005C (SK/COST/UNLK originales; mecánicas de proyectiles, invocaciones y efectos), modelos finales para las seis clases restantes. Coordinación separada en rama coordination/edran.

## GODOT-006B — Mazmorras físicas
- Estado: implementado, probado sobre #45 + #44 intacto, listo para revisión; sin merge.
- M selección, 3 actividades y 4 dificultades, minimapa, colisiones y BFS, jefe, loot/XP/ingreso Balance, portal físico, guardado y regreso a arena.
- Pruebas: 46+5/51, 6910 núcleo B, 994 regresiones y 163 web. [Detalle](../godot-prototype/docs/GODOT-006B.md).
- Próximo: 005C habilidades originales, 006D integrar contratos/fisuras cuando B entregue 006C; B 008B viaje lógico y regiones posterior. No modificar world_core, activities o dungeons de B.

## GODOT-029A — detalle de mapas y auditoría
- Estado: implementado y verificado headless en 05/12/2026, base #81. 11 GLB estáticos / 1 criatura con rig y clips, caminos procedurales y shader, arte de refugio, QA global.
- 161 scripts sin error de parse, 70 suites exitosas con modos/oráculos correctos; 4 fronteras Atlas documentadas, no ocultadas. [Informe](../godot-prototype/docs/GODOT-029A.md), [auditoría](../godot-prototype/docs/GODOT-029A-AUDIT.md).
- Próximo A: integrar sitios B y actividades, campaña, bestiario, boss scheduler; ampliar arte/LOD y probar shader/FPS en Windows. C 029C–032C trabaja vistas alijo/presets/actividades/auditoría; B 028B–031B sólo sus rutas.

- [x] GODOT-030A: montar B #82–#86, descubrir sitios, roads, umbrales reales y cuatro familias de encargos regionales en piloto; QA detallada en GODOT-030A.md.
- [ ] A: interiores i0–i3 físicamente visitables, diario y campaña, servicios; luego Códice, alijo/presets y actividades con autoridad C validada. Persistencia y recompensas de sitios después de esquema explícito.
