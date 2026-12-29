# Backlog maestro Edran — 2026-12-09

## Estado al 29 de diciembre de 2026

La [revisión de 148A](../2026-12-29/REVISION_148A.md) cuenta 2.216 filas tras las diez incorporaciones de 145A. Hay 21 referencias P0, 610 P1, 1.581 P2 y cuatro P3. Algunas tareas históricas con estado pendiente ya tienen entregas. Contrastar los PR, las pruebas y la cabecera vigente de cada rol antes de repetir trabajo. El recuento se puede verificar con [revisar_cola.py](../revisar_cola.py).

## Registro original del 9 de diciembre

**2206 tareas propuestas, 140 habilidades, 700 runas, 35 zonas, 22 familias de criaturas.** Todas pendientes; no se autoriza ejecutar masivamente. Son unidades de implementación/arte/QA por entidad, no 2206 sistemas nuevos. Base: GODOT-043A estable + PR #146/#147 draft.
## Reparto y prioridad
- A: 869 tareas (docs/team/backlog/2026-12-09/BACKLOG_A.csv)
- C: 409 tareas (docs/team/backlog/2026-12-09/BACKLOG_C.csv)
- B: 418 tareas (docs/team/backlog/2026-12-09/BACKLOG_B.csv)
- D: 510 tareas (docs/team/backlog/2026-12-09/BACKLOG_D.csv)
- P0: 19
- P1: 605
- P2: 1578
- P3: 4
P0 bloqueo/seguridad/compatibilidad; P1 circuito alfa; P2 profundidad y expansión; P3 pulido o aspiracional. M0 validar motor y contratos; M1 servicios y progresión; M2 vertical Acto I; M3 expansión; M4 balance/endgame. CSV UTF-8 BOM, separador punto y coma. ID único; dependencia por ID; no equivale a autorización ni estimación de tiempo. Paths son propuestas de dominio; confirmar exclusividad en los archivos de cada programador. Las tareas por habilidad/runa se basan en catalog.json exacto, no se inventan habilidades; las tareas por zona son diseño nuevo y conservan IDs legacy hasta migración aprobada. Agrupar 8–30 filas relacionadas por PR; terminar P0 antes de expansión. No tocar main ni play/godot; A integra tras pruebas. No crear modelos comerciales copiados.
## Diseño de los cinco actos (propuesta, no canon publicado)
### Acto 1: Bosque Maldito — asentamiento Refugio del Alba
Evento: rescate de viajeros y corrupción de raíces. Grafo interior propuesto (aristas recíprocas; conectar hub a entrada, validar niveles y transiciones interacto): f0↔h0, f0↔r0, h0↔c0, c0↔m0, r0↔m0, h0↔s0, s0↔l0, m0↔l0.

| ID legacy | Nombre propuesto | Layout |
|---|---|---|
| f0 | Sendero de las Raíces | bosque de bucles con tres cruces y río |
| c0 | Catacumbas de la Hiedra | galerías circulares con accesos laterales |
| h0 | Aldea de los Sauces | calles cortas, casas y huertos |
| l0 | Santuario del Rey Sepulto | procesión de patios y arena de jefe |
| r0 | Pantano de los Faroles | pasarelas y charcas con atajos |
| m0 | Cantera de Niebla | terrazas descendentes y túneles |
| s0 | Cripta de los Juramentos | cámaras de llaves y salida alternativa |

### Acto 2: Desierto de Ceniza — asentamiento Oasis de Sahran
Evento: caravanas perdidas y tormentas de arena. Grafo interior propuesto (aristas recíprocas; conectar hub a entrada, validar niveles y transiciones interacto): f1↔h1, f1↔c1, f1↔r1, c1↔m1, m1↔l1, h1↔r1, r1↔s1, s1↔l1.

| ID legacy | Nombre propuesto | Layout |
|---|---|---|
| f1 | Mar de Cenizas | dunas abiertas con oasis visibles a distancia |
| c1 | Cañón de los Ecos | garganta ramificada y arcos de piedra |
| h1 | Caravasar de las Tres Lunas | mercado, caravanas y patios interiores |
| l1 | Necrópolis del Sol Partido | calzada monumental, tumbas y cámara final |
| r1 | Acueducto Sepultado | canales secos y cruces elevados |
| m1 | Galerías de Sal Roja | laberinto de pozos y túneles salinos |
| s1 | Biblioteca de Vidrio | salas excavadas con accesos por ruinas |

### Acto 3: Cumbres Heladas — asentamiento Bastión del Paso Blanco
Evento: refugios aislados y avalanchas ambientales. Grafo interior propuesto (aristas recíprocas; conectar hub a entrada, validar niveles y transiciones interacto): f2↔r2, r2↔h2, h2↔c2, c2↔m2, h2↔s2, s2↔l2, m2↔l2.

| ID legacy | Nombre propuesto | Layout |
|---|---|---|
| f2 | Paso de los Vientos | ruta de montaña con refugios y puentes |
| c2 | Glaciar de los Susurros | fisuras de hielo y galerías cruzadas |
| h2 | Fortaleza del Viento Norte | murallas, patio y torres |
| l2 | Corona de Cristal | ascenso escalonado y cima amplia |
| r2 | Viaducto de Escarcha | puentes angostos y miradores |
| m2 | Forja de la Montaña Hueca | rampas mineras y cámaras calientes |
| s2 | Observatorio del Invierno | plataformas altas y anillos de acceso |

### Acto 4: Ciudadela Caída — asentamiento Barrio de la Última Guardia
Evento: reconquista de distritos y supervivientes. Grafo interior propuesto (aristas recíprocas; conectar hub a entrada, validar niveles y transiciones interacto): f3↔h3, f3↔c3, h3↔r3, h3↔m3, c3↔m3, c3↔s3, r3↔s3, r3↔l3, s3↔l3, m3↔l3.

| ID legacy | Nombre propuesto | Layout |
|---|---|---|
| f3 | Distrito de las Cenizas | red urbana de calles y patios |
| c3 | Cisternas de los Exiliados | alcantarillas y esclusas |
| h3 | Mercado de las Máscaras | plazas conectadas y comercios |
| l3 | Palacio del Trono Vacío | salones ceremoniales con rutas convergentes |
| r3 | Archivo de los Sellos | biblioteca y patios interiores |
| m3 | Fundición del Bastión | naves industriales y hornos |
| s3 | Cripta de la Catedral | naves, capillas y catacumbas |

### Acto 5: Abismo Infernal — asentamiento Umbral de los Cuatro
Evento: sellos, portales y memorias de los dioses. Grafo interior propuesto (aristas recíprocas; conectar hub a entrada, validar niveles y transiciones interacto): f4↔r4, r4↔c4, r4↔h4, c4↔m4, m4↔s4, h4↔s4, h4↔l4, s4↔l4.

| ID legacy | Nombre propuesto | Layout |
|---|---|---|
| f4 | Umbral de los Fragmentos | islas conectadas por portales |
| c4 | Laberinto de la Penumbra | cámaras radiales con retornos señalizados |
| h4 | Santuario del Pacto Roto | patios flotantes y altares |
| l4 | Trono de la Ruptura | arena de fases con acceso convergente |
| r4 | Archipiélago de Obsidiana | islas de formas distintas y conexiones cambiantes controladas |
| m4 | Venas del Vacío | túneles orgánicos y cámaras de energía |
| s4 | Memoria de los Titanes | secuencia de monolitos y cámaras de visión |
## Criterio de aceptación global
Un sistema se cuenta jugable solamente si tiene autoridad real, interfaz, persistencia si aplica, cancelación, pruebas integradas y aceptación física. No contabilizar demos como integradas. Las 35 fichas son regiones propuestas sobre los mismos IDs; no fijar nombres como canon sin aprobación. Si cambia topología actualizar validadores de mundo, rutas, diario, gate IDs, semillas, spawn y migración; asegurar que perfil antiguo no pierde progreso. El hub por acto no se publica hasta definir sus IDs y migración.
