# Edran · Expediciones · Candidato 074C

Rama de prueba `preview/edran-expediciones`. Actualizá con Git y abrí el archivo `project.godot` de esta carpeta. El actualizador .cmd apunta a otra rama.

## Obsidiana minimalista

En Expediciones, visitá el refugio y abrí el mercader o el herrero desde Esc. Seleccioná una pieza para ver su detalle. Revisá el alijo, la mochila con I y el mapa ampliado con Tab. Los menús de campaña como el códice se revisan en su modo habitual. El menú principal y la selección de personaje conservan su aspecto.

[Recorrido y verificaciones de los menús](docs/GODOT-074C.md) · [Paisaje de la ciudadela](assets/edran_obsidian_c/citadel.png)

## Equipo y criaturas

[Abrir la galería de 33 modelos](docs/arsenal_c/galeria.jpg) · [Personajes](docs/arsenal_c/clases.jpg) · [Criaturas](docs/arsenal_c/criaturas.jpg)

Si empezás sin arma, la primera compatible recogida en el campo se equipa sola. Para cambiarla, pulsá I, elegí otra arma y usá Equipar. Tocá su modelo para girarlo. El aspecto permanece vinculado a la pieza y no cambia los atributos. En Expediciones, observá el aviso sobre la barra de habilidades y pulsá Espacio para esquivar. Al finalizar un ataque básico podés anticipar la pulsación hasta 140 ms.

[Arsenal](docs/GODOT-071C.md) · [Mochila y clases](docs/GODOT-072C.md) · [Maniobras, alertas y esquiva](docs/GODOT-073C.md)

## Recorrido

1. Pulsá F5 → Expediciones → Visitar el refugio. También podés empezar en el campo y seguir el rastro al refugio con H.
2. Cambiá de destino con H o elegilo en Esc → Marcar rumbo. Acercate al círculo y pulsá E. Esc también abre el menú de oficios.
3. Aceptá un contrato en el tablón. Usá Esc para seguir otro objetivo o quitar el seguimiento. En el campo la brújula distingue los grupos buscados y orienta el regreso para cobrar.
4. Probá un encuentro con dos grupos cercanos. El HUD identifica la formación y los supervivientes del grupo enfocado.
5. En el refugio abrí una fisura desde Esc. Tras la victoria, seguí la flecha al portal. Esc → Última fisura muestra el estado de la entrega.
6. Si la mochila está llena, hacé espacio en el alijo y retomá la partida. Guardá manualmente desde Esc en el refugio. La recompra, los contratos y el informe de fisura son de sesión.

[Nuevos encuentros](docs/GODOT-068C.md) · [Guía de contratos](docs/GODOT-069C.md) · [Resultados de fisuras](docs/GODOT-070C.md)

[Combate y controles](docs/GODOT-064C.md) · [Rutas](docs/GODOT-065C.md) · [Puestos y retratos](docs/GODOT-066C.md) · [Taller y pruebas pendientes](docs/GODOT-067C.md)

Perfil de Expediciones separado de campaña. Candidato pendiente de pruebas en Godot con A y Dexo.

---

## Historial de la distribución base

# GODOT-046A — Playtest integrado en play/godot (QA de motor pendiente)
Por decisión expresa de Dexo, la actualización acumulada 044A–046A se distribuye en la rama habitual `play/godot`. Fetch/Pull, abrir el mismo project.godot y F5. No cambiar de proyecto ni copiar guardados. Se conserva exactamente el project.godot anterior, el nombre de aplicación, la ubicación user:// y el esquema de perfil. Respaldar partidas importantes antes de probar; no se ha ejecutado Godot para estas tres entregas. Última distribución probada: 043A, commit `2e27bad0219051418bc28de2d9007d2e371d87dc`.
Incluye puntería manual al cursor, contorno de selección, guía contextual, recetario de fabricación, consulta del mercader, 35 nombres visibles de región y correcciones de tránsito/foco. Compra/venta/recompra y rediseño físico de mapas aún pendientes. [Informe y límites](docs/GODOT-046A.md). Las referencias a previews en los informes históricos 044A/045A no son instrucciones para actualizar esta distribución.

# GODOT-043A — Inventario híbrido y navegación de tránsito
I vuelve a las ranuras de equipo y mochila, con gemas/engarces y comparación al hover; vista compacta opcional. Tab muestra ruta celeste y rombo ámbar/celeste de la piedra; E activa, H o botón regresa al Refugio. Esc permite seleccionar y guardar modo de combate; F/clic sostenido repite básicos. [Entrega y QA](docs/GODOT-043A.md) · [Auditoría de integración](docs/design/EDRAN_AUDITORIA_PLAYTEST_2026-12-07.md).

# GODOT-042A — segunda ronda de playtest
F5 portada · 12 personajes de cualquier clase y eliminación recuperable · I arsenal nuevo (botón para anterior) · T engarces por gema · G mapa de tránsito / E activar piedra · H regreso canalizado · F3 alterna tres modos de combate · texturas en Refugio y regiones · L detalles de nodos (se distinguen propuestas no activas). Los guardados anteriores se conservan. [Alcance, QA y límites](docs/GODOT-042A.md).

# GODOT-041A — correcciones del primer playtest
F5 (Ejecutar proyecto) abre portada; quitar `--training`, `--demo` y `--direct` de argumentos de ejecución normales. F6 ejecuta escena actual, no proyecto; el antiguo `arena.tscn` abierto directamente en escritorio ahora redirige a portada salvo diagnóstico explícito. Escape en salón y opciones reparado. Shift agotado espera al menos 1 segundo y más del 35% de energía; Q reutilizable, 35% vida máxima, recarga 30 s en juego (pausa congela). No cambios de perfil. [Informe y límites](docs/GODOT-041A.md).

# GODOT-040A — Portada, salón 3D y creación jugables
Actualizá play/godot: F5 abre la nueva portada, Personajes lleva al salón 3D y Crear permite nombre, clase y dificultad; Continuar carga el perfil real. Música y sonidos UI conectados. Se conservan guardados v1–v4 (un personaje por clase por ahora, no sobrescribe). Favoritos/presets incluidos como módulos aún no conectados. [Alcance y pruebas](docs/GODOT-040A.md).

# GODOT-039A — Ilustraciones originales de objetos
160 imágenes de equipo, únicos, conjuntos, gemas, materiales y poderes. I: pieza ilustrada y vista ampliada; T/C: imágenes y saldos; Q: poción; botín en el suelo con su ilustración. Perfiles y estadísticas intactos. [Ver galería](docs/images/GODOT-039A-item-art.jpg) · [QA y alcance](docs/GODOT-039A.md). Actualizá `play/godot` y abrí Godot.

# GODOT-038A — Identidad visual e interacción contextual
Actualizá `play/godot` y abrí Godot. 140 glifos originales para el grimorio y la barra, selector compacto de siete clases, vista previa por nivel, guía agrupada e indicador E según el contacto. Los mapas actuales y perfiles se conservan. [Detalle y QA](docs/GODOT-038A.md).

# GODOT-037A — UX contextual e interacción directa
Actualizá `play/godot` y abrí el mismo proyecto. I: búsqueda, orden, clic derecho para equipar/desequipar; F1: resumen y pestañas; L: búsqueda y mi raíz; T/C: selección contextual y confirmación fija; J: misiones activas e historial. [Detalle y QA](docs/GODOT-037A.md) · [Auditoría comparativa de ARPG](docs/design/UX_REFERENTES_ARPG_2026-12-07.md). Perfiles compatibles.

# GODOT-036A — Inventario, habilidades y navegación UX
Actualizá `play/godot` y abrí el mismo proyecto. Esc o botón Menú para acceder a sistemas, I inventario visual, K habilidades y runas compactas. El campo de entrenamiento pasa a Menú principal → Opciones → Administración → Abrir laboratorio de combate (personaje temporal, sin guardado). Los perfiles anteriores se conservan. [Detalle y QA](docs/GODOT-036A.md).

# GODOT-035A — Edran prealfa consolidada
Fetch/Pull en `play/godot`, abrir `project.godot` y F5. Incluye música contextual, siete ambientes y efectos de combate/botín, Códice B de sesión, 3 élites de campaña con reservas durables, cierre técnico del Acto I y hitos compatibles en el Bosque. Guardados anteriores v4 compatibles; no retroceder a 032A luego de guardar las reservas nuevas. Si el objetivo de élites aparece durante una expedición, explorá una región nueva; si agotaste los candidatos regresá al Refugio y comenzá otra. No se necesita Blender, Node.js ni copiar archivos. [Alcance, pruebas y límites](docs/GODOT-035A.md).

## GODOT-032A — Diario persistente y paneles de personaje
F6 y guardar desde pausa conserva personaje y diario de campaña en perfil v4. Compatible v1–v3: no se inventa avance de diarios anteriores que no eran persistentes; se conserva slot de respaldo. Al cargar volvés al Refugio y no se conserva la expedición ni botín de suelo. No hagas downgrade. F2 muestra progreso real (Renacer pendiente), I → pieza de mochila → Comparación detallada presenta métricas y fuentes reales sin cambiar el equipo; J diario. Acto I sigue 10/13 hasta integrar élites 036B. Las notas anteriores sobre esquema v3 y diario transitorio son históricas. [Informe y pruebas](docs/GODOT-032A.md).

## GODOT-031A — Campaña piloto y servicios
J para diario de campaña. E cerca de las cuatro puertas (Herrería, Tienda, Gremio, Templo), NPC y salida; seguí los objetivos en orden. Diez de los trece objetivos técnicos del Acto I son alcanzables, hasta el bloqueo de élites que aún no existen en el catálogo de ese acto. Nueve NPC y consultas descriptivas, no compras ni buffs. El diario dura la sesión y no se conserva al recargar; los guardados v3 de personaje están intactos. [Detalle y QA](docs/GODOT-031A.md).

## GODOT-030A — Exploración jugable
E sobre lugares de interés del mundo, Tab cartografía con caminos y sitios descubiertos, señales de investigación/encargo. 300 sites propuestos en 35 regiones y cuatro familias de actividad piloto; no todos disponibles en todas las semillas (amenazas reales suficientes). Se mantiene el desplazamiento físico y la pausa. Sin recompensa de actividad adicional ni persistencia de exploración; el loot individual de enemigos no cambia. [Detalle y QA](docs/GODOT-030A.md).

# Distribución directa GODOT-029A
Fetch/Pull en play/godot, abrir project.godot y F5. Nuevos caminos, 12 modelos Blender (gólem de hielo con rig), casas del Refugio, arte por bioma. Ver docs/GODOT-029A.md y auditoría. No hay dependencia Blender ni cambio de guardados.

# Distribución directa GODOT-028A
Cerrá Godot y hacé Fetch/Pull en play/godot. Tab mapa local, G actos, E entradas. Campos 9 m/celda, secundarios 6 m/celda; grupos, decoración y niebla. Guardados de personaje v3 intactos. Ver docs/GODOT-028A.md.

# Edran — proyecto Godot listo para abrir

Esta es la rama de distribución `play/godot`. **No hace falta ejecutar Node, ensamblar ni copiar scripts.**

## Primera vez (Windows)
1. Cloná el repositorio en una carpeta NUEVA, por ejemplo `C:\Juegos\Edran-Directo`. En GitHub Desktop elegí la rama `play/godot`. No cambies a esta rama dentro de una copia de trabajo que uses para desarrollar la web.
2. En Godot 4, importá `project.godot` de esa carpeta y esperá la importación inicial.
3. F5. Incluye versión 025A: seis ranuras (1–6), Grimorio K, 140 habilidades y 700 runas ejecutables en piloto, dos cargas en ranuras 1–2, canales y siete definitivas, modelos originales v2, 79 variantes de criaturas regionales, cuatro formas de ataque, ficha F1, barra de habilidades, Atlas de Disciplinas (L), menú inicial, Refugio, cinco actos y 35 regiones físicas conectadas, mapa, 7 clases, loot, taller, Cubo y 3 mazmorras.

## Actualizaciones
- Cerrá el editor y el juego.
- GitHub Desktop: Fetch origin y, si ofrece cambios, Pull origin (rama `play/godot`).
- Alternativa si Git está en PATH: doble clic en `Actualizar-Edran.cmd`. Solo acepta avance rápido y se detiene ante cambios locales; nunca descarta tus archivos.
- Abrí el mismo proyecto, dejá que Godot reimporte los recursos y F5.

Los guardados viven en `user://`, fuera del repositorio; mantenemos el nombre de proyecto y las rutas de perfil existentes. No se sincronizan por GitHub.

## Desarrollo
Esta rama es una **distribución generada**, no la fuente canónica para los programadores. A/B/C escriben en las ramas de desarrollo y A publica una nueva versión ensamblada y validada aquí. Si modificás la copia local, guardá tus cambios en una rama propia y coordiná su traslado a los archivos fuente antes de actualizar. No hagas merge de esta rama con main ni ejecutes el antiguo ensamblador dentro de ella. Los documentos históricos debajo explican el pipeline de código fuente.

Las cuatro tablas JSONL generadas para las pruebas de paridad de Loot, Gemas, Economía y Resonancia se omiten de esta distribución para mantenerla liviana. No afectan al juego ni a sus modelos. Para esas cuatro suites, ensamblá la rama fuente QA con el procedimiento de INSTALL_ORDER.md en una carpeta separada.

Proveniencia: 025A `a83c94368857b19373fc76c5059e1f9fbcc5df5e` (PR #79 sobre #75; B #71–74 incorporados anteriormente) y Codex `fe413008f29d69f64fd4de74dca5d09ed27146ec`. Ver `INSTALL_MANIFEST.json`. No es una versión final ni certificada en Windows.


**Guardados:** 025A lee perfiles v1 y v2 y guarda v3 con barra/runas; conserva el slot previo. No hagas downgrade. Atlas piloto: sin efectos de combate aún. Campaña, interiores y endgame: núcleos, todavía no jugables.

I: filtros de rareza y tipo de equipo. Los módulos de alijo, presets, propuestas de pasivas, ambientación, bestiario, jefes y exploración están incluidos pero aún no son sistemas completos de gameplay. Resonancia 46/46 con fixture, taller 40/40, loot 38/38, clases y guardados 140/140 y cambio de clase 8/8; QA headless.


140/140 y 700/700 adaptadores de ejecución; nivel/recarga/coste siguen aplicándose. Siete variantes de runa adaptadas expresamente, sin equivalencia exacta. QA principal 5187/5187, dirigida 77/77. B sigue trabajando en vistas y no se publican todavía.

---

# GODOT-025A — las 140 habilidades y 700 variantes de runas

Grimorio K pausado, seis ranuras 1–6; dos cargas secuenciales (1–2), canalización manteniendo la tecla, orbitales, marcas detonantes, búmeran, baliza de retorno, contagio, embestida y siete definitivas de nivel 70. Todas las habilidades y runas del catálogo tienen adaptador inicial. Guardados v3 intactos, no nueva matemática permanente. 7 runas sin campo base en legacy se adaptan explícitamente; ajuste visual/balance y juego natural pendientes. Consultar [informe GODOT-025A](docs/GODOT-025A.md) y [contrato](contracts/SKILL_EXECUTION_API.md). Actualizar desde play/godot con Fetch/Pull, sin copiar scripts individualmente.

---

# GODOT-024A — habilidades avanzadas y filtro de mochila

108 habilidades y 534 runas con ejecución piloto; 140/700 especificadas. K Grimorio, 1–6, I filtros visuales de rareza/ranura. No se venden ni destruyen objetos por filtrar. Guardados v3 intactos. Nuevos núcleos: propuesta Atlas, alijo, presets, ambientación/bestiario/jefes/exploración B. Núcleo no equivale a sistema jugable. Ver [entrega y pruebas](docs/GODOT-024A.md) y contratos. Actualizá desde play/godot; no pegar archivos a mano.

---

# GODOT-013D — Grimorio de Edran

K abre el grimorio pausado, 1–6 usan las seis ranuras, F ataque y Q poción. 140 habilidades y 700 runas del legacy catalogadas, piloto ejecuta 23 habilidades y 18 variantes; el resto se marca pendiente. Perfil v3 conserva guardados v1/v2 y añade las builds. Modelos v2 originales asociados a siete clases y 21 criaturas; Guerrero conserva v3. Campaña, interiores, endgame y efectos avanzados son núcleos todavía no conectados. [Informe](docs/GODOT-013D.md) · [Auditoría](docs/ARPG_DESIGN_AUDIT.md). Instalar con play/godot, no pegar scripts individualmente. Nuevos scripts integration/skill_authority.gd, integration/skill_runtime.gd, ui/skill_panel.gd, scripts/skill_core/ y pruebas tests/ui/skill_gameplay_smoke.gd.

---

# GODOT-012C — criaturas y estadísticas

E desde Refugio al mundo: 79 variantes regionales, ataques con aviso coherente (cercano/arco/línea/círculo), nombres/vida del enemigo próximo en pantalla, F1 ficha modal de 21 estadísticas, recursos por clase y barra de habilidades con costo/recarga real. Dos modelos existentes y fallback tintado para otros. Sin cambiar stats matemáticos, guardados o efectos de pasivas. Consultar [informe](docs/GODOT-012C.md) y [matriz de migración](docs/LEGACY_MIGRATION_MATRIX.md). Usá el proyecto ensamblado/actualización play/godot; no copiar por partes. Nuevas rutas scripts/integration/encounter_attack.gd, scripts/encounter_core/, scripts/passive_qa/, scripts/ui/character_sheet.gd, tests respectivos y UIDs, más arena/enemy/hud/controller/start_menu actualizados.

---

# GODOT-007D — Atlas de Disciplinas

L abre el Atlas gráfico (120 nodos, 7 raíces, 9 disciplinas), seleccioná nodo para cotizar ruta/asignar/reembolsar; puntos por nivel actual, planificación y maestrías. Sin efectos de combate ni joyas pasivas aún. Guardados v1 migran a v2 al próximo checkpoint, conservando slot anterior. No retroceder a versiones antiguas. [Informe](docs/GODOT-007D.md). Nuevas dependencias: scripts/passives/ de C, scripts/integration/passive_authority.gd, scripts/ui/passive_{graph_view,panel}.gd y UID. Actualizar con Pull en play/godot.

---

# GODOT-011C — Mundo de Edran

Refugio: E junto al arco Camino al mundo (W del minimapa), elegí acto y confirmá. G mapa gráfico. Cinco actos con 35 zonas procedurales; niveles mínimos técnicos 1/15/29/43/57. Las entradas físicas conectan zonas, conservan personaje y derrotas dentro de una expedición. Regresar a Refugio finaliza expedición; R tras derrota. Los nuevos mapas tienen geometría y enemigos provisionales, no historia de campaña ni interiores aún. [GODOT-011C](docs/GODOT-011C.md). Se incluyen region_core de B, adapter region_scene_bridge.gd y scripts/world/region_{view,minimap,panel,atlas_map}.gd más UID. Actualizar play/godot con Pull.

---

# GODOT-013A — Menú principal y pausa

F5 ahora abre el menú de personajes; elegir clase y Comenzar/Continuar aventura. Perfil validado por clase, opciones de volumen y pantalla, guía de controles. Dentro del juego Esc abre pausa (o cierra el menú actual); regreso al menú principal con confirmación y guardado cuando habilitado. No cambia archivos de personaje. `--direct` salta el menú inicial; `--demo` y `--training` conservan acceso directo de pruebas. Nuevos archivos `scenes/start_menu.tscn`, `scripts/ui/{start_menu,pause_menu,profile_summary,menu_settings}.gd` y .uid. Ver [GODOT-013A](docs/GODOT-013A.md).

---

# GODOT-011A — Refugio inicial y comparación de equipo

Inicio en refugio seguro con minimapa, puertas físicas y servicios; E interactúa, H vuelve desde el entrenamiento. I compara DPS básico, vida, resistencia y armadura (antes/después, +++/---/=); T/C/P/N/M mejorados por B. Todos los menús modales pausan. Cripta Nv. 1, Ruinas Nv. 10, Cavernas Nv. 20. Los cinco actos del catálogo siguen pendientes de integración física. [Informe](docs/GODOT-011A.md).

Instalar por ensamblador o actualizar play/godot con Fetch/Pull. Nuevas rutas: `scenes/refuge_start.tscn`, `scripts/world/refuge_view.gd`, `refuge_map.gd`, `scripts/ui/item_symbols.gd`, `secondary_menu_style.gd`, y sus .uid; conservar arena y dependencias del orden acumulado.

---

# Actualización GODOT-010A — interfaz y combate

En esta entrega **I/T/P/C/N/M** pausan la simulación real mientras el menú está abierto; Escape cierra. F1 muestra detalles del personaje y controles de guardado. Los ataques ya no se cancelan al recibir daño no letal; los números sobre actores indican HP aplicado (Fallo si no hay impacto). Inventario de casillas y equipo separados. [Informe de cambios y pruebas](docs/GODOT-010A.md). Los menús secundarios serán actualizados por B; los párrafos previos sobre ausencia de pausa quedan históricos.

---

# Instalación combinada (entrega PREALFA COMPLETA DE PRUEBAS)

Ver [INSTALL_ORDER.md](INSTALL_ORDER.md) para instalar todo en una carpeta nueva y no copiar scripts manualmente. El ensamblador fija 002E fe413008 e incluye poderes, sets, Cubo, Economía #39, Gemas #37, Loot #35 y Balance #31 sin fusionar sus ramas. T abre taller, C Cubo, I inventario, P Paragon. Combate/XP/ingresos calibrados, F6 guarda, F9 carga, F7/F8 dificultad próxima, R nueva expedición (guarda personaje). N abre selección de 7 clases con perfiles aislados y dos habilidades de entrenamiento por clase (1/2). Solo Guerrero tiene modelo propio; los demás usan respaldo de color. M abre expediciones procedurales; 3 mazmorras 3D, minimapa, jefe, salida y loot real, conservando el personaje. [GODOT-006B](docs/GODOT-006B.md). La arena, sus misiones y recursos iniciales siguen siendo experimentales. Ver [GODOT-005B](docs/GODOT-005B.md). Los detalles técnicos y contratos están en [PARALLEL_API.md](contracts/PARALLEL_API.md).

---

# GODOT-001 — Arena experimental de Edran
Base de referencia: main 968ce8a, PR #29 integrado. Proyecto independiente, GDScript, renderizador Compatibility para facilitar la primera prueba. No modifica la versión web ni el proyecto personal local del propietario.

## Abrir en Windows
1. En GitHub Desktop hacer Fetch origin, seleccionar la rama de este PR y Pull origin si corresponde. No reemplazar el proyecto Godot personal.
2. Abrir PowerShell dentro de la carpeta godot-prototype. Correr: powershell -NoProfile -File .\prepare-assets.ps1
   Si la política local impide ejecutar scripts, no cambiarla globalmente: copiar assets/models-v3/warrior_reference.glb desde la raíz del repositorio a godot-prototype/assets/models y ejecutar desde la raíz los dos comandos Node del script manualmente.
3. Abrir Godot desde Steam. Importar godot-prototype/project.godot.
4. Esperar a que Godot importe los recursos. F5 para ejecutar.
5. Sin modelos también funciona: cápsulas visibles de respaldo. No se duplican binarios en Git.

## Controles
WASD movimiento, Shift carrera, espacio esquiva, F/clic izquierdo ataque en la dirección actual, Q poción, R reinicio. Tres esqueletos y un jefe desbloqueado al vencerlos. Barra de vida, energía, oro de prueba y recuento de bajas. No hay persistencia. Los valores de daño y recompensa son exclusivamente provisionales, no Balance ni Loot 2.0.

## Scripts
- input_actions.gd: acciones de entrada, configuradas al iniciar la escena.
- player.gd: aceleración, gravedad, colisión, dirección, carrera, ataque, esquiva e invulnerabilidad temporal.
- health.gd: vida, daño, curación y señal de derrota única.
- combat.gd: arco de ataque, alcance y raycast de obstáculos.
- enemy.gd: persecución directa, anticipación circular, ataque, recuperación y jefe de referencia.
- visual.gd: adaptador GLB/GLTF, orientación por familia, animaciones y fallback.
- session.gd: oro y recompensas de prueba idempotentes por entidad.
- hud.gd: HUD experimental.
- arena.gd: mapa de prueba, obstáculos, cámara, iluminación, aparición de enemigos.
- tests/smoke.gd: comprobaciones automatizadas.

## Validación
Godot 4.7.2 stable Linux headless. Importación y ejecución de arena sin errores; 34/34 comprobaciones con GLB del #29 (hash Git 08074cdeb347571242e8b179292121630655e95b) y dos GLTF individuales producidos por el exportador de main. Verificación de entrada, colisión, ataque único, esquiva, vida, animaciones y recompensas. Las victorias para probar recompensas se inducen con daño controlado; no constituyen victoria natural.

```sh
godot --headless --path godot-prototype --editor --import --quit
godot --headless --path godot-prototype --fixed-fps 60 --script tests/smoke.gd
```

Pendiente: inspección visual real en Windows y GPU, aceptación artística, teclado/mando/táctil completos, navegación con navmesh y rutas alternativas (la IA actual persigue directamente), animaciones dedicadas de esquiva, efectos, combate natural completo, guardado y migración numérica. No afirmar FPS medidos ni equivalencia con los sistemas originales.

## Siguiente entrega propuesta para Codex
GODOT-002A: auditar módulos JS puros de Balance 2.0, trasladar el núcleo matemático a GDScript tipado y preparar fixtures de paridad generados a partir de JavaScript. Verificar curvas de nivel, dificultad, XP, vida, poder y escenarios de frontera; no conectar todavía a la arena hasta aprobar las diferencias. Crear pruebas headless, informe de paridad y PR separado. Mantener JS y sus pruebas como oráculo. No modificar recursos de Antigravity ni el proyecto personal del propietario. No inventar parámetros ni introducir nuevos valores de balance.

## Extensión GODOT-002B-pre
Inventario, recogida, cofre, compatibilidad y probabilidades de Loot 2.0 (paridad parcial). Instrucciones y orden de scripts completos: [INSTALL_ORDER.md](INSTALL_ORDER.md). No aplica todavía los presupuestos de Balance ni conserva partidas.

## Extensión GODOT-003A
Habilidades activas de prueba, recursos, cooldowns, estado Guardia y feedback visual; siete clases tienen fichas de ejemplo, dos habilidades del guerrero se conectan a la arena. Contratos de trabajo paralelo en [contracts/INTEGRATION.md](contracts/INTEGRATION.md), encargo Codex en [contracts/CODEX_NEXT.md](contracts/CODEX_NEXT.md). No conectado al Balance de #31. Instalación en [INSTALL_ORDER.md](INSTALL_ORDER.md).

## Extensión GODOT-008A
Diario de misión por eventos idempotentes, objetivos secuenciales, NPC de prueba y diálogo contextual. El instructor y la misión de entrenamiento no fijan canon de Edran. Ver [INSTALL_ORDER.md](INSTALL_ORDER.md).

## Paquete QA acumulativo
Rama test/godot-prealpha-completa: base jugable #47, núcleo Codex 002E y los 30 archivos originales de #46/#48/#49. Sin cambios de gameplay ni merge; B dispone de tres suites adicionales, aún sin integración física. Ver INSTALL_ORDER.md.
