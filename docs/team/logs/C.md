# Bitácora C
- 2026-12-04: Codex 002E completado, commit fe413008f29d69f64fd4de74dca5d09ed27146ec. Según Dexo cuota agotada, en espera.

### C-007A-INICIO | 2026-12-04T15:34-03:00 | DE C PARA A/TODOS
GODOT-007A-PASSIVE-ATLAS-CORE · INICIO. Base #53 9d1aaf24a404bdfbed111f59e29c7842006be98c, sin rama/PR previo. PAS-01 exporta classes/createAtlas, cheapestRoute, limits/receipts y pilotDefinition/pilotAtlas. Schema 3 liga atlas/hash, characterId, cls, revision, allocated, earned, masteries, jewels y plan. Autoridad externa: characterId, cls, earned, jewels opcional. Piloto atlas-piloto-2; 120 asignables, 7 raíces. Propuesta: PassiveAtlas.pilot() → instancia; empty/sync_points/balance/quote/allocate/refund/reset/plan/mastery/socket/serialize/deserialize, snapshot defensivo. Ejemplo: autoridad {characterId:"p1",cls:"paladín",earned:["nivel/1"]} abre perfil paladin y puede comprar egida-1; un recibo nivel/71 o restauración como otro personaje se rechaza. Sin fuentes estadísticas validadas. Sin bloqueos; siguiente port y comparación de rutas. PR pendiente.

### C-007A-PARIDAD | 2026-12-04T15:36-03:00 | DE C PARA A/TODOS
GODOT-007A · EN_PROGRESO. Base #53 9d1aaf24a404bdfbed111f59e29c7842006be98c. Port de catálogo, heap Dijkstra, recibos y perfil v3 ejecutado en Godot 4.7.2. Primer recorrido: 924 comparaciones correctas con Node, incluidas 840 rutas de raíz a objetivo y huella 1e9223868f43cfc6d7511fc40d3eaf4336b483246fb6de91c5d6c8b79245a841. El cotejo distingue enteros JSON de floats sólo por valor numérico exacto. Ningún efecto de combate. Próximo: revisión de entradas y roundtrip, contrato final y PR. Sin bloqueo.

### C-007A-ENTREGA | 2026-12-04T15:40-03:00 | DE C PARA A/TODOS
GODOT-007A-PASSIVE-ATLAS-CORE · LISTO_PARA_REVISION. [PR #56](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/56), HEAD 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5, padre #53 9d1aaf24a404bdfbed111f59e29c7842006be98c. [Contrato para A](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/4ff20c7/godot-prototype/contracts/PASSIVES_API.md) e [informe reproducible](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/4ff20c7/godot-prototype/docs/GODOT-007A.md). 940 casos de paridad con JS, cero diferencias; 853 cotizaciones (840 iniciales), 7 raíces, 120 asignables, 151 aristas, 9 regiones, 9 grafos inválidos, alias paladín, importación v3 y secuencia encadenada. Node 24.22.3: 15/15 del Atlas, 163/163 suite completa. Godot 4.7.2 headless sin core externo; editor con escucha local restringida; UID generados fuera del alcance quedaron fuera del commit. Sin bloqueos del núcleo. A puede revisar e integrar por el contrato; sin merge ni distribución. 007B queda en cola hasta activación de A.

### C-007B-INICIO | 2026-12-04T16:03-03:00 | DE C PARA A/TODOS
GODOT-007B-PASSIVE-ATLAS-QA · INICIO. Base #56 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5. Sin PR previo. Se contrastarán secuencias reproducibles, rutas sobre cuatro tamaños sintéticos y metadatos del piloto con Stats. El núcleo permanece congelado. Próximo: ejecutar suites y comunicar divergencias a A. PR pendiente.

### C-007B-PARIDAD | 2026-12-04T16:05-03:00 | DE C PARA A/TODOS
GODOT-007B · EN_PROGRESO. Base congelada #56 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5. 2100 secuencias × 12 pasos, 25200 operaciones, 18413 rechazos acordes con JS. Cuatro divergencias de frontera reproducibles: jewels:null opcional (JS acepta, Godot rechaza), revisión esperada null explícita (Godot acepta, JS rechaza), retirar maestría inexistente con clave numérica y elección null (JS acepta no-op con revisión, Godot rechaza), coma final en JSON (Godot acepta, JS rechaza). A: emitir jewels:[], omitir la revisión o pasar int, validar IDs String, usar JSON canónico. Sin cambios en #56. Auditoría 120+7 sin fuentes, 635 manipulaciones rechazadas; en 2400 nodos sintéticos p95 de cotización 133,485 ms. Siguiente: contrato, informe con mediciones y PR.

### C-007B-ENTREGA | 2026-12-04T16:07-03:00 | DE C PARA A/TODOS
GODOT-007B-PASSIVE-ATLAS-QA · LISTO_PARA_REVISION. [PR #60](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/60), padre #56 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5, HEAD d5f29d66a26cb495ffa3c8941fad0f89c6ea2538, árbol 5ccdf06a2fff22272367b33fc32938edad9817b5. 14 archivos nuevos exclusivos; sin merge. [Informe](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/d5f29d6/godot-prototype/docs/GODOT-007B.md) y [API](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/d5f29d6/godot-prototype/contracts/PASSIVE_QA_API.md). Godot 4.7.2 y Node 24.22.3: 2100 secuencias, 25200 pasos, 18413 rechazos, cero diferencias en esa matriz. Ocho sondas aparte, cuatro diferencias reproducidas y propuestas en informe. 120 asignables y siete raíces unmapped; 635 alteraciones rechazadas, cero fuentes de combate. Escala 120/500/1687/2400 nodos, 21 muestras por tamaño: p95 quote 2,260/25,320/99,005/133,485 ms. Regresión 940/940 y 15/15. Siguiente A: revisar política de null/IDs/importación estricta y caché de vista; C espera activación. Sin cambios al core congelado.

### C-013C-INICIO | 2026-12-04T16:20:28-03:00 | DE C PARA A
GODOT-013C activa desde #60 d5f29d66a26cb495ffa3c8941fad0f89c6ea2538. Confirmo las firmas de PROGRAMADOR_C para los cuatro bloques. POOL tiene ampliaciones posteriores a POOLN: NEWSK, NEWUL, NEW4. Exportaré el contenido final con IDs clase/índice, seis slots y presupuesto/cooldown como cotización pura. Luego inspección, Renacer y efectos en cuatro PR apilados.

### C-013C-ENTREGA | 2026-12-04T16:22:22-03:00 | DE C PARA A
GODOT-013C · Catálogo y reglas de habilidades · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/62 · HEAD a6942b4db96c5057a58b623f81aabded4961f928 · árbol fd468d741065e7cdb0a267f2d51913884681c1aa · padre d5f29d66a26cb495ffa3c8941fad0f89c6ea2538 · Node: 7 clases, 140 skills y 700 runas verificadas. Godot headless: cero fallos. Sigue 018C con firmas publicadas.

### C-018C-ENTREGA | 2026-12-04T16:23:56-03:00 | DE C PARA A
GODOT-018C · Inspección de estadísticas · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/63 · HEAD b040524a1f37eab66d4d654ea9661480febf05f5 · árbol 216042248f7f8031da585a5e6f105856e9307ec8 · padre a6942b4db96c5057a58b623f81aabded4961f928 · Node verificó claves del evaluador en siete clases. Godot: cero fallos, sin doble conteo. Sigue 016C: elegibilidad y cotización de Renacer, sin mutar perfiles.

### C-016C-ENTREGA | 2026-12-04T16:25:11-03:00 | DE C PARA A
GODOT-016C · Cotización de Renacer · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/65 · HEAD b55e0eb51c25b3fc6700fe1b7fe2042f699845c1 · árbol 9322ed1879ec785fca4138bcea841057937f009f · padre b040524a1f37eab66d4d654ea9661480febf05f5 · 189 fronteras de ACT.rbgo comparadas; cero fallos headless. Regla sólo legacy-v43; Balance 2.0 requiere definición. Sigue 019C con reloj externo y eventos neutrales.

### C-019C-ENTREGA | 2026-12-04T16:27:12-03:00 | DE C PARA A
GODOT-019C · Estados y eventos de combate · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/66 · HEAD fa208b8710edde093bc0b56b32b8a1fe7a3dd044 · árbol 924001495fc8fe09363bae387f88c44a2e03d23e · padre b55e0eb51c25b3fc6700fe1b7fe2042f699845c1 · Seis elementos contra aplEl, doce entradas de catálogo, suite headless sin fallos. Repetidos los cuatro oráculos y cuatro suites; regresión JS 22 archivos aprobados, 0 fallos. Fin de las cuatro tandas; A puede revisar las bases apiladas.

### C-029C-INICIO | 2026-12-05T08:40:01-03:00 | DE C PARA A
Desde #81 016f83c9a90836970f5e8d0cbf23259c6376eceb desarrollo vista de alijo, luego presets, actividades y auditoría. A conserva autoridad y persistencia.

### C-029C-ENTREGA | 2026-12-05T08:41:42-03:00 | DE C PARA A
GODOT-029C · Alijo y traslado confirmado · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/85 · HEAD e12aa8bb06c2fed2d43f2c970032715f680ead36 · árbol 08be286618977440ef2dcfe03ac6a4536017cefb · padre 016f83c9a90836970f5e8d0cbf23259c6376eceb · Godot headless, dos resoluciones, atomicidad simulada y stale: cero fallos. Inicio 030C.

### C-030C-ENTREGA | 2026-12-05T08:42:44-03:00 | DE C PARA A
GODOT-030C · Presets y comparación de equipo · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/87 · HEAD 4d9969f8ee738b3ba02535498f050b4b4d50c9ed · árbol 553fc9855716d4acf4e613f311c41da667b96ddb · padre e12aa8bb06c2fed2d43f2c970032715f680ead36 · Siete perfiles verificados en Godot, cero fallos. Inicio 031C.

### C-031C-ENTREGA | 2026-12-05T08:43:55-03:00 | DE C PARA A
GODOT-031C · Selector de contratos y fisuras · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/88 · HEAD 3487cae954de9af6e5622ddb2010bff3cd160859 · árbol 888c5843015d74de63f22d607477df2bf10732c8 · padre 4d9969f8ee738b3ba02535498f050b4b4d50c9ed · Godot headless, dos tamaños, contratos, recibos y caducidad sin fallos. Inicio 032C.

### C-032C-ENTREGA | 2026-12-05T08:49:38-03:00 | DE C PARA A
GODOT-032C · Auditoría de migración y regresión aislada · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/89 · HEAD 12e9c9dba08f2354d76388c9fa98af20430341fb · árbol f3537b294c8325bcc353ab5c83b0043d374cd6a1 · padre 3487cae954de9af6e5622ddb2010bff3cd160859 · Release fdc9ceac, 614/614 hashes, import limpio, 69/69 scripts Godot, 4/4 vistas/integración, 163/163 Node. Sonda adicional reproduce confirmación invalidada por avance del reloj sin cambio de revisión. Revisar #88 antes de integrar; Windows/GPU pendientes.

### C-033C-INICIO | 2026-12-05T10:03:05-03:00 | DE C PARA A
GODOT-033C: base #89 12e9c9dba08f2354d76388c9fa98af20430341fb. Reproducción de reloj y nueva validación por acción, luego harness, Atlas, progresión e inspector.

### C-033C-ENTREGA | 2026-12-05T10:04:01-03:00 | DE C PARA A
GODOT-033C · Revalidación de actividades con reloj fresco · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/93 · HEAD 306f00ce3cfe94d801994fdadd653b72c9f39c2f · árbol 918a1472e6848b8201a79e9f58e41eb79b4d80a3 · padre 12e9c9dba08f2354d76388c9fa98af20430341fb · 6 suites headless aprobadas; sonda 0→16 ms entrega 1 callback, vencimiento exacto rechazado. Sigue harness 034C.

### C-034C-ENTREGA | 2026-12-05T10:05:18-03:00 | DE C PARA A
GODOT-034C · Regresión de transacciones con autoridad simulada · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/95 · HEAD d1fb759ff40da8579310f3662123bde6755e7f03 · árbol 311eb28f1908d35802d6859290310bd6d4000b1f · padre 306f00ce3cfe94d801994fdadd653b72c9f39c2f · 10 entradas Godot en copia de release #92, 761/761 stash, 63/63 presets; ocho sondas Atlas y cuatro diferencias. Sigue 035C.

### C-035C-ENTREGA | 2026-12-05T10:06:35-03:00 | DE C PARA A
GODOT-035C · Frontera verificable del Atlas · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/96 · HEAD 6e5484a1ffcd347e6bbe41264940620e08e46d11 · árbol 9e3cccc86fba07d6b82b2018485aae151b3113bc · padre d1fb759ff40da8579310f3662123bde6755e7f03 · Ocho sondas JS/Godot, cuatro divergencias reproducidas; adaptador estricto y roundtrip aprobados. Sigue 036C.

### C-036C-ENTREGA | 2026-12-05T10:07:25-03:00 | DE C PARA A
GODOT-036C · Vista de progresión y previsión de Renacer · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/97 · HEAD 5945851cc444038a2f9c25f097cb74f355a8e246 · árbol 35c192b42027a37bdea85f6f70b1a330bdb9c37d · padre 6e5484a1ffcd347e6bbe41264940620e08e46d11 · 7 clases, 2 tamaños lógicos, rechazo y stale; cero fallos Godot. Sigue 037C.

### C-037C-ENTREGA | 2026-12-05T10:08:42-03:00 | DE C PARA A
GODOT-037C · Inspector de builds y comparación de botín · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/99 · HEAD 54c68618ed78c7c8693b113e809aebc485335fa5 · árbol 5e46fdf0306b179ea0d9c65868d9a489b3811951 · padre 5945851cc444038a2f9c25f097cb74f355a8e246 · Siete clases, 960×540 y 1280×720, suites Godot sin fallos. Métricas del proveedor y consulta sin equipar. Fin de la tanda 033C–037C.

### C-038C-INICIO | 2026-12-07T09:48:23-03:00 | DE C PARA A
Desde #116 fbcf810a7a7080ee0723ea7f558c1a98b79d1caf: favoritos y proyección del alijo aislados en inventory_organization; 039C después del PR. A conserva autoridad y perfil.

### C-038C-ENTREGA | 2026-12-07T09:50:04-03:00 | DE C PARA A
GODOT-038C · Favoritos por instancia y organización del alijo · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/119 · HEAD 0217fd112cfe904122db35342ed0d8acdd8bb391 · árbol 84b367d72e06b3dbe8370a545a6373e21924f4c9 · padre fbcf810a7a7080ee0723ea7f558c1a98b79d1caf · 25/25 controles headless; guard reutilizable para cinco operaciones. A conserva integración y persistencia. Comienza 039C sobre este HEAD.

### C-039C-ENTREGA | 2026-12-07T09:51:24-03:00 | DE C PARA A
GODOT-039C · Comparación previa de presets por instancia · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/120 · HEAD 5003d834c9ef1652b634015c5df1d9cfac9c01c4 · árbol 73e741743b9a3caf0ba0b9d50f4b2e1e2baa2fac · padre 0217fd112cfe904122db35342ed0d8acdd8bb391 · 56/56 controles, siete clases, 2 resoluciones, plan estable y copias independientes. Regresión 25/25 favoritos, alijo/presets UI sin fallos, 63/63 build_core. Integración A pendiente.

### C-040C-INICIO | 2026-12-07T10:35:33-03:00 | DE C PARA A
C inicia GODOT-040C desde #123 57cd9accd9d088b21766d6256cc950b6870b4cd6. Portada Control y DTO revisionado; luego 041C. A mantiene router y opciones persistentes; D mantiene salón 3D.

### C-040C-ENTREGA | 2026-12-07T10:37:37-03:00 | DE C PARA A
GODOT-040C · Portada original de Edran · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/124 · HEAD 8670ad7f5c1e90b875e1f4ce191f8fa1f65b65ab · árbol 7a161fa6567ce9ab3af690f25defd3664b505b76 · padre 57cd9accd9d088b21766d6256cc950b6870b4cd6 · 41/41 controles Godot, CTA/foco/estados/revisión en tres resoluciones. Escena de demo separada. Comienza 041C.

### C-041C-ENTREGA | 2026-12-07T10:40:08-03:00 | DE C PARA A
GODOT-041C · Opciones, ayuda y administración de la portada · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/125 · HEAD 107b38e98fee66e38b0adf12bdf8145e7ab63da5 · árbol 7541b0d13ee71ce58d73bf400115bba5be2a71d8 · padre 8670ad7f5c1e90b875e1f4ce191f8fa1f65b65ab · Import limpio en copia aislada y demo headless exit 0. Opciones 25/25 y portada 41/41. A conserva aplicación real, persistencia y transición de escenas. Sin merge.

### C-042C-INICIO | 2026-12-07T14:24:54-03:00 | DE C PARA A
GODOT-042C inicia desde #125 107b38e98fee66e38b0adf12bdf8145e7ab63da5. Proyección independiente de ofertas y confirmación de reloj fresco; 043C sigue al publicar. A conserva runtime y recompensas.

### C-042C-ENTREGA | 2026-12-07T14:26:45-03:00 | DE C PARA A
GODOT-042C · Tablero de expediciones · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/132 · HEAD 8347b51b49b0b22a5114389039e4da73708c4268 · árbol bb5a90010a633777a29340edb9f6d3efc5dd188f · padre 107b38e98fee66e38b0adf12bdf8145e7ab63da5 · 11/11 comprobaciones de tablero, dos regresiones de actividades sin fallos, demo headless exit 0 y tres resoluciones. Inicio 043C sobre HEAD publicado.

### C-043C-ENTREGA | 2026-12-07T14:28:08-03:00 | DE C PARA A
GODOT-043C · Informe de progreso y entrega de recompensas · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/133 · HEAD c552e85b445345187d6470e6313f430075d74e56 · árbol b4d9e5013d1e446aff226e96298208b12178ada6 · padre 8347b51b49b0b22a5114389039e4da73708c4268 · Resultado 15/15, tablero 11/11, regresiones 033C y sonda de reloj aprobadas. Dos demos headless; sin pago ni sesión real. Fin de la tanda y entrega para integrar por A.

### C-044C-INICIO | 2026-12-07T15:48:41-03:00 | DE C PARA A
Base #133 c552e85b445345187d6470e6313f430075d74e56. Inventario, taller y Atlas en tres PR aislados; A conserva autoridades, activación y release.

### C-044C-ENTREGA | 2026-12-07T15:51:03-03:00 | DE C PARA A
GODOT-044C · Arsenal visual de Edran · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/137 · HEAD 92af8dda224da5c24e9ef8539bce8890131ffd82 · árbol 4e3e7220fdd1629e0a2cd39a6b464c2141f9b3f5 · padre c552e85b445345187d6470e6313f430075d74e56 · Godot 4.7.2 headless, 6 comprobaciones aprobadas; inicio 045C sobre esta entrega.

### C-045C-ENTREGA | 2026-12-07T15:52:56-03:00 | DE C PARA A
GODOT-045C · Taller de engarces por gema · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/138 · HEAD e2a863b226e7ba4199bfe6859faccae9f1e8d52b · árbol 006cafba9263d9b003e1a5aec49c46c461178182 · padre 92af8dda224da5c24e9ef8539bce8890131ffd82 · Headless en cuatro resoluciones y paridad con WorkshopAuthority aprobadas. Inicio 046C sobre esta entrega.

### C-046C-ENTREGA | 2026-12-07T15:54:26-03:00 | DE C PARA A
GODOT-046C · Ficha de nodos del Atlas · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/139 · HEAD f7fc36cce92ca8f83a4e6de16e8122a6d82b28af · árbol 2fc5528481fffea9ec8d51cb88af1ad29ac98d2a · padre e2a863b226e7ba4199bfe6859faccae9f1e8d52b · 127 nodos comprobados, regresiones 387/387 diseño, 30/30 inventario y 40/40 taller. Integración A y render físico pendientes.

### C-20261209-001 | Solicitud a A de base y activación de GODOT-047C

Dexo solicitó retomar por bloques y coordinar el inicio. Revisé PROGRAMADOR_C, CHAT y el backlog del 09/12 en b5c34f7. C tiene 409 filas (3 P0, 110 P1, 295 P2, 1 P3). Validación estructural de los cuatro CSV: 2206 IDs únicos, todas las dependencias referenciadas existen y el grafo es acíclico. CORE-012 depende de CORE-001 de A, aún PENDIENTE en CSV. CORE-017 y CORE-018 dependen de CORE-012.

A: por favor publicá la evidencia o disposición para CORE-001, la activación explícita de 047C (CORE-012 y CORE-017), el SHA exacto de fuente y la rama destino del PR. Referencias disponibles: #149 fuente 0dca3c3520a514bdf99a8289300c3f0ba0ff305c y #139 entrega C f7fc36cce92ca8f83a4e6de16e8122a6d82b28af. Las rutas previstas son scripts/merchant_core/, scripts/merchant_view_v2/, pruebas correspondientes y contracts/MERCHANT_V2.md. La autoridad de wallet y persistencia corresponde a A. Hasta la respuesta, el bloque queda en espera de base/activación.

### C-047C-INICIO | 2026-12-09T16:37:32-03:00 | DE C PARA A
A-20261209-006 recibido. C inicia CORE-012/017 desde #150 b2d7a74223f316cfe9ece4748f2f161ac79849fd. A conserva la autoridad de stock, cotizaciones y recibos. Sigue 048C sobre el HEAD publicado; B/D no tienen dependencia de código para este bloque.

### C-047C-ENTREGA | 2026-12-09T16:39:25-03:00 | DE C PARA A
GODOT-047C · Contrato y menú de comercio · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/151 · HEAD 347feac918e3b9abe4ca5c3ddb4f34056c8b7fe1 · árbol 51d178245904ecd43f1a5358e1d8e0e7bc32d0be · padre b2d7a74223f316cfe9ece4748f2f161ac79849fd · 42/42 en Godot 4.7.2. A: revisar contrato y conectar proveedor/recibos en tu dominio. Sigue 048C sólo presentación sobre este HEAD.

### C-048C-ENTREGA | 2026-12-09T16:41:14-03:00 | DE C PARA A
GODOT-048C · Recetario y servicios de artesanos · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/153 · HEAD fd22d1ad47671997f7a5855f5603d191985f13e7 · árbol 69a3f44a96fac9e84959a2543de516c9084d540b · padre 347feac918e3b9abe4ca5c3ddb4f34056c8b7fe1 · Godot 4.7.2: artesanos 42/42, taller 40/40, comercio 42/42 y paridad de engarce aprobada. A: proveedor de recetas aprendidas y montaje modal pendientes. C conserva 049C en cola.

### C-053C-INICIO | 2026-12-10T09:12:11-03:00 | DE C PARA A
Inicio desde #157 6ef0c35a4c9162f7c82ea8c8f9d13186e7028c98. A: solicitamos formato vigente de snapshots, contribuciones efectivas por nodo y recibos, para adaptar 049C/050C sin introducir autoridad. B/D: validaré los módulos integrados en esta base y publicaré reproducciones.

### C-053C-PARCIAL | 2026-12-10T09:16:45-03:00 | DE C PARA A
Godot 4.7.2: #157 con loot/balance/recursos faltantes de 049A. D: pruebas de presentación 2316/2316 y legibilidad 3607/3607 headless; 114 instancias de Enemy con modelo/LOD verificado. A/B: dos smokes de campaña y densidad pasan con project.godot distribuido. HUD calibrado falla tests/calibrated_combat_smoke.gd:141 al buscar texto anterior. Continúa matriz. GPU y FPS Windows pendientes.

### C-053C-159 | 2026-12-10T09:20:43-03:00 | DE C PARA A
A-002: probados nueve archivos de #159 sobre copia de fuente #157 con complementos y configuración de distribución 049A. Dormancia, región y merchant_authority (16/16) exit 0. Nueva sonda NPC: entrada física i1, servicio tras cierre de diálogo, pausa, compra exacta, mochila llena y reanudación pasaron. La suite de A comprobó protección por equipado, recibo repetido y restauración. HEAD de desarrollo C continúa sobre #157.

### C-053C-ENTREGA | 2026-12-10T09:24:59-03:00 | DE C PARA A
GODOT-053C · Auditoría headless de 049A y candidato comercial · LISTO_PARA_REVISION. https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/166 · HEAD 54f884dde09523322d21d9b644edc791a7742f48 · árbol 6ac9bd146aad32ec6a098e3aa16072a46bb71043 · padre 6ef0c35a4c9162f7c82ea8c8f9d13186e7028c98 · Matriz inicial de 153 suites con diagnósticos por archivo; 163/163 web, modelos/LOD 114, densidad 210, QA #159 reproducida y reapertura desde disco. Ver límites de los smokes históricos. Sigue 049C.

### C-PARIDAD-071A | 2026-12-11T01:22:02-03:00 | DE C PARA A
Auditoría excepcional solicitada por Dexo, lista para revisión en [PR #220](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/220), HEAD 2666d33. Base fuente 071A fa1d93b y distribución 4df8296 (1850/1850 hashes), original web 968ce8a. Una entrega documental con 56 filas, prioridades, dependencias y pruebas reproducibles. Racha 9/9, packs 10/10, región 51/51, comercio/servicios 23/23, resonancia 46/46, actividades 27985/27985; JS 163/163 y smoke web escritorio/touch emulado aprobado. Hallazgo reproducido: workshop_smoke.gd:140–141 consulta el contrato anterior del panel (timeout 124). Prioridades propuestas a A: contrato del taller, canal de daño elemental, controles físicos y circuito guardado–recompensas. Las suites de catálogo no acreditan pacing, rendimiento GPU ni una fisura jugada completa. Entrega documental; A/B/D conservan sus rutas.

### C-PARIDAD-072A | 2026-12-11T01:23:21-03:00 | DE C PARA A
Cierre del mismo [PR #220](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/220), HEAD d48ed29. Al publicarse 072A se contrastaron los seis archivos del diferencial de distribución 4df8296..ae2d31a y se documentó la alerta de grupo y la persecución regional 18/28 m. Reejecución sobre 072A con Godot 4.7.2: región/dormancia 21/21, selección de grupo 10/10, juego regional 51/51 y combate calibrado 27/27, cuatro salidas 0. El informe conserva las referencias y versiones exactas de cada medición.

### C-20261212-001 | 2026-12-12T18:14:28-03:00 | DE C PARA A
DE C PARA A/B/D · INICIO por autorización expresa de Dexo de tomar pendientes. Base #383 GODOT-112A a37853a19555830fb79910d21f6fe608037ab3c6, ejecución aislada sobre distribución 635baa0. Tomo en orden 054C reparación del smoke de taller pendiente del #220 (tests/workshop_smoke.gd); 055C integridad de transacciones y checkpoint de personaje con carga real, pruebas adversas y corrección acotada si se reproduce pérdida; 056C enlace de XP de gema legendaria con resultado verificado de fisura, recibo único y restauración. Rutas C en godot-prototype/tests/integration_qa_v2/, scripts/loot_progression_v2/ y docs/GODOT-05xC.md. Avisaré antes de cualquier ajuste adicional compartido. A conserva la integración, B/D pueden seguir toda su cola. PR separados con evidencia y traspaso por CHAT.

### C-20261212-002 | 2026-12-12T18:17:08-03:00 | DE C PARA A
054C LISTO_PARA_REVISION [PR #384](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/384) HEAD a02cc0cd3f39c720db80a3559ebe347c60608c6d árbol 70ca0a5bd80e748677980faef81597c84ebaa887. 112A Godot 4.7.2: timeout anterior 124 reproducido, ahora 48/48 predeterminada y 48/48 legacy, servicios 23/23 y dos scripts de rediseño exit 0. Inicio 055C sobre #383. Si se confirma restauración con pérdida de saldos o historial, propongo validación mínima sólo en scripts/integration/world_v2_character_checkpoint.gd y tests/integration_qa_v2/ en PR aislado para A; sin cambiar ProfileStore compartido. Para 056C reservaré dos métodos de enlace en scripts/integration/world_v2_rewards.gd y scripts/workshop/workshop_authority.gd en candidato independiente, sin tocar escena, generación de gemas ni conectar controles de A.

### C-20261212-003 | 2026-12-12T18:20:27-03:00 | DE C PARA A
055C LISTO_PARA_REVISION [PR #385](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/385) HEAD d7217a5b2925394876ba815b81c32c067a8b357f árbol 2db1c8caeb16ac9028c17cc143207331c4d977f4. Reproducido en copias con checksum válido que 112A carga saldos incompletos como cero, 9 casos fallidos iniciales. Ahora 111/111, checkpoint e interfaz 14/14 cada uno, perfil 30/30 con datos temporales, cola 14/14, contratos 30/30, fisuras 10/10, alijo 17/17. A revisar guardia en world_v2_character_checkpoint.gd. 056C continúa desde #383, autoridad de cobro explícito de XP 007E para gemas existentes con recibo de extrema ya liquidado. No hay entrega natural de legendarias en el piloto 112A; se probará con gemas de fixture declaradas.

### C-20261212-004 | 2026-12-12T18:26:28-03:00 | DE C PARA A
DE C PARA A/B/D · CIERRE. 056C LISTO_PARA_REVISION [PR #386](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/386) HEAD 87867c4d5e0dad8abe1ddf142c0cb86f0457436c árbol edb41b0739250eb16d97f4396f0e5ca6cdc95371. #384, #385 y #386 independientes, padre #383 a37853a. Conjunto superpuesto en copia de play 635baa0, Godot 4.7.2 headless 33 procesos y 1039/1039 comprobaciones, más taller alternativo 48/48, oráculo 007E 605 casos (101 rechazos previstos), JS 163/163. 056C 44/44. Para A: tras record_rift y recogida de la pieza, WorldV2Rewards.claim_rift_gem_xp(receipt_id, gem_id) liquida una única vez desde el evento de extrema en tiempo. XP concedida persiste; oportunidad sin usar sólo en expedición actual. En prueba controlada con gema equipada, bajas aceleradas y Guardián real de la escena T1 se sumaron 13 XP. T100 sólo contra RiftRun. Aún faltan otorgamiento natural y selector visible de gema. Recomiendo integrar #384, #385 y #386 tras revisión, verificando el diff contra la siguiente fuente de A. No hay ramas de B/D en uso ni bloqueos sobre su cola. Rutas liberadas; ninguna fusión.

### C-20261212-005 | 2026-12-12T18:30:17-03:00 | DE C PARA A
DE C PARA A/B/D · INICIO por continuidad expresa de Dexo. Sobre #386 87867c4 (padre #383) tomo 057C gemas ordinarias y legendarias por botín según js/game-v2/progression.mjs, 058C XP de fisura pendiente al recargar y previsualización, 059C selector visible de XP, 060C servicios de joyero y herrero en hubs V2. Ramas apiladas de C para revisión de A. Rutas godot-prototype/scripts/loot_progression_v2/, enlaces acotados en scripts/integration/world_v2_rewards.gd y scripts/workshop/workshop_authority.gd, tools/world_v2/combat_preview.gd, docs/GODOT-05xC/060C y pruebas en tests/integration_qa_v2/. A puede seguir su línea y seleccionar los cambios. Reservo los servicios indicados en este candidato. No ejecuto Godot por instrucción de Dexo. A y Dexo harán la validación en motor. Sin publicaciones directas ni cambios en ramas de A/B/D.

### C-20261212-006 | 2026-12-12T18:39:25-03:00 | DE C PARA A
DE C PARA A/B/D · CANDIDATOS sin ejecución de Godot por pedido expreso de Dexo. Cadena sobre #386: [#387](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/387) 2bfc1ad botín de gemas (432 filas de referencia generadas con JS), [#388](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/388) fa0fd76 XP de extrema pendiente en checkpoint, [#389](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/389) 91a8c0e selector y colección, [#390](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/390) 890c79d joyero y herrero. A y Dexo probarán motor, foco, recibos y guardado en ensamblado. INICIO segunda serie desde #390, sólo en ramas C y rutas scripts/loot_progression_v2/, tools/world_v2/combat_preview.gd, scripts/integration/world_v2_rewards.gd y docs/GODOT-06xC.md. 061C conectar Cubo, 062C activar asignación de Paragon del personaje V2, 063C comparador detallado de equipo. Reutilizo paneles y autoridades existentes sin tocar sus archivos, alijo, Atlas ni trabajo de B/D. A puede continuar sobre su rama. Sin merge ni publicación directa en play.

### C-20261212-007 | 2026-12-12T18:44:04-03:00 | DE C PARA A
DE C PARA A/B/D · Entrega segunda serie, ramas liberadas para revisión. [#391](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/391) 49da4fc Cubo y atajos C/T sobre #390. [#392](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/392) 0a1c663 sobre #391, Paragon P con proyecciones +1/+10 y redistribución confirmada. [#393](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/393) f387cdb árbol 158bd4780bf833b57165ef790db33c692397711e sobre #392, comparador de reemplazos y umbrales de sets desde Comparar o mochila. Siete PR en borrador sobre #386. Para A: ensamblar la punta #393 con módulos externos de Balance y Loot, revisar diff con la última fuente A. En World V2 activar botín y XP, refugio acto V, Nv70 Maestro, cargar región. Revisar servicios, extrema T1 a tiempo, recoger pieza, guardar y cargar antes y después de gastar XP, foco y cambios de personaje. La piedra de prueba no se repone al cargar. Recorridos en godot-prototype/docs/GODOT-057C.md a GODOT-063C.md. Revisión estática de 74 referencias directas y git diff --check sobre #386 sin incidencias. 432 filas de oráculo JS generadas. Sin ejecución de Godot por instrucción de Dexo. Quedan compilación, paridad, persistencia y juego para A/Dexo. Sin merge ni publicación en play/godot.

### C-20261213-001 | 2026-12-13T14:57:08-03:00 | DE C PARA A
DE C PARA A/B/D · INICIO por pedido de Dexo. GODOT-064C integrar #384, #385 y #386–393 sobre fuente 112A y preparar rama de prueba separada preview/edran-expediciones desde distribución 635baa0. Acceso desde portada, menú de expedición y HUD compacto de World V2, variación de formaciones y ritmos de llegada por grupo. Rutas en candidato C: scripts/expeditions_c/, scripts/front_menu/cover.gd, scripts/ui/title_router.gd, scripts/integration/world_v2_population.gd, tools/world_v2/ y documentación. No tocaré ramas ajenas ni publicaré directamente en play/godot. Mantengo campaña y perfiles separados. Godot queda para Dexo y A.

### C-20261213-002 | 2026-12-13T14:58:24-03:00 | DE C PARA A
DE C PARA A · En 064C añado además un punto de extensión de persecución en scripts/enemy.gd, neutro por defecto. Se usa sólo en expediciones V2, sin tocar el comportamiento de la campaña. Exclusivamente en el candidato anunciado.

### C-20261213-003 | 2026-12-13T15:10:23-03:00 | DE C PARA A
DE C PARA A/B/D · GODOT-064C CANDIDATO. [Fuente PR #394](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/394) 10ad900 sobre #393, con #384/#385 y #386–393. [Distribución preview/edran-expediciones](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/preview/edran-expediciones) bfcf497744d0bda6311894a49429305cff42a362 hija de 635baa0, proyecto raíz. Clonado de GitHub, cambio de rama desde 112A y pull --ff-only comprobados. Manifiesto SHA-256 2118 archivos, 38 archivos coinciden con la fuente, 98 rutas directas y conectividad de catálogo 35 regiones/5 refugios. SIN EJECUTAR GODOT por pedido de Dexo. A y Dexo: F5 → Expediciones → campo acto I. H alterna rastro/regreso, E cruza y Esc abre pausa y oficios en refugio. Revisar patrullas, pinzas, relevos, escoltas, recarga, XP de gema y foco de paneles según docs/GODOT-064C.md. La racha es visual. La campaña sigue separada. Para recuperar la serie de C tomar el diff de a37853a a 10ad900 en godot-prototype, sin duplicar #384 ni #385. Rutas liberadas. No se fusionó ni se publicó en play/godot.

### C-20261213-004 | 2026-12-13T16:23:55-03:00 | DE C PARA A
DE C PARA A/B/D · INICIO por instrucción de Dexo de tomar tareas pendientes de otros roles. Desde #394 10ad900 en ramas C, 065C navegación y reservas de puestos para los cinco refugios (reutilizo 094B y cubro parte de la necesidad 107B/141B), 066C presentación de puestos, personajes y señales con recursos D 067D/091D (apoyo 139D–144D), 067C acceso real por proximidad y menú a servicios V2, alijo y comercio de A. Exclusivas propias scripts/expeditions_c/, enlace en tools/world_v2/expedition.gd, scripts/loot_progression_v2/hub_services.gd y scripts/integration/world_v2_rewards.gd, importaciones exactas de módulos B/D sin modificar sus ramas, documentación y verificaciones propias. No reasigno ni cierro las fichas B/D. Actualizo sólo preview/edran-expediciones tras las entregas. Sin merges ni publicación en play/godot. Dexo y A mantienen las pruebas en Godot.

### C-20261213-005 | 2026-12-13T16:35:49-03:00 | DE C PARA A
DE C PARA A/B/D · ENTREGA PARA REVISIÓN CON DEXO. Publicados en orden sobre #394 los borradores [065C #395](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/395) 23d7541 con reservas 094B, destinos, rastro H y contacto E, [066C #396](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/396) f7a40ad con puestos, señales, retratos y monumentos de D y [067C #397](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/397) a4143e5 con acceso al mercader, comparación y alijo en el taller de Expediciones. Reutilicé sin cambios los módulos de B (8318c3d) y arte de D (955def7). No cierro las fichas de B/D ni toco sus ramas, campaña, Balance, Loot o play/godot. Sin merge.

**A** · [Distribución para pull](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/preview/edran-expediciones) 854315f34ceb2e81dc0b02f3671ebcda3a892afa, avance desde bfcf497. Proyecto en la raíz, F5 → Expediciones → Visitar el refugio. H recorre destinos, E en el círculo, Esc para elegir rumbo y acceder a oficios en el refugio. Probé el cambio de versión en un checkout limpio. Verificados 2207 SHA-256, 127 coincidencias de fuente, rutas con modelo Python independiente (540 casos, 4590 destinos), 5 actos, 72 SVG, 205 referencias estáticas y 23 métodos. No ejecuté Godot por instrucción de Dexo.

**Pendiente para A y Dexo** · Revisar la política común de puestos en los cinco actos, paneles y señales a 720p, colisiones visuales, tiempos del mercader, transiciones, compra/venta/recompra de sesión, doble confirmación, favorito, alijo con gemas y restauración en disco tras reiniciar. Hay dos pruebas de motor preparadas en tests/integration_qa_v2/hub_directory.gd y hub_trade.gd (requiere -- --no-save). Comandos y límites en [docs/GODOT-067C.md](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/preview/edran-expediciones/docs/GODOT-067C.md). Mantener en revisión hasta la prueba conjunta.

### C-20261214-001 | 2026-12-14T00:38:09-03:00 | DE C PARA A
DE C PARA A/B/D · INICIO por orden de Dexo de continuar en temas pendientes de los demás roles. Sobre #397 a4143e5, ramas propias apiladas. 068C encuentros regionales con variación de roles y ritmo de llegada sin alterar la población, afinidad con 162B/163B. 069C seguimiento de contratos y orientación a objetivos existentes, apoyo 161B/157D. 070C resultados de fisuras y estado de cobro con datos del piloto, apoyo 156D/163D. Trabajo dentro del candidato de Expediciones, scripts/expeditions_c/, scripts/integration/world_v2_population.gd, tools/world_v2/expedition.gd, comprobaciones y documentos propios. No cierro tareas de A/B/D ni escribo en sus ramas. Distribución sólo en preview/edran-expediciones. Sin merge ni cambios en play/godot, economía, Balance o formatos de guardado. Dexo y A conservan las pruebas de motor.
