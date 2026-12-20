# VIGENTE — 20/12/2026 | 140A.2 publicada, base confirmada
A-20261220-004. 7a4168bde6006e7bd23fe460f268c12eaf877d3d fuente; 2ea54619f696bc564a6182edab1572d0041d0689 distribución play/godot, 3069 rutas, gate 50690868116 validate + publish SUCCESS (94 críticas), auditoría extendida pendiente. Las tareas autorizadas de la cabecera inmediatamente siguiente permanecen **exactamente vigentes**; no se asignan duplicados ni se cambia propiedad. B conserva base propia, C puede trabajar sobre fuente A confirmada; Gemini/Antigravity usan distribución exacta para QA/diferencial. No tocar play directamente. C089–104 recibido; candidatos de mazmorra aún requieren motor real.

---

# COLA PERMANENTE B/C — autorización Dexo 20/12/2026
A-20261220-001. Confirma explícitamente reactivar C para ingeniería pesada. No sustituye ni recorta tareas G001–020 o E001–011, ni D. Backlog oficial: docs/team/backlog/2026-12-09/ (2206 filas); los IDs y rangos abajo enlazan a ese inventario, no equivalen a filas cerradas. Antes de cada bloque revisar CSV y entregas posteriores; sólo trabajar brechas verificadas (ninguna duplicación). Los bloques son de implementación, no meros documentos.

## Base, propiedad y entrega
- Distribución anterior comprobada: GODOT-139A.1, play/godot 5c3905bc76aba7ab03c53fe9f4f269fa55624789, fuente cc357c831ef1b4b7f830d456f809c84527bb143c. 140A integra C089–104 sobre rama feat/godot-140a-c089-c104; consultar NEXT_PLAYTEST.json, gate y manifiesto real antes de asumir su publicación. No usar HEAD mutable sin SHA registrado. B y C pueden leer candidato para contratos, pero usar base fuente aprobada o dependencia exacta pactada y declarar ambos SHAs.
- B: B099–146 y B171–180 previamente proyectados, C094/C097–104 entregaron/proyectaron B147–155 (PR #525, #528–535; head cadena 39f38c86daddf47b3a3c8a8569445ad7c9618832). No repetir. Verificar últimos PR antes de empezar. Recuperar 156B–170B READY de COLA_PERMANENTE_BD.md, respetar dependencias. Base propia 155B exacta si no hay entregas más nuevas; nunca mezclar por merge toda la historia B con A. Cuando haga falta una ruta ya proyectada, adaptar imports en patch aislado con contrato. Luego bloques 181B–200B. Sólo datos, layout, pruebas/DTO y módulos consumibles, sin gameplay productor de premios ni tocar autoridad A/C/G.
- C: usar base fuente validada de A y branch propia, no usar cadena B #535 como base general (sólo dependencia para contenido). C089–104 ya recibidos para 140A; no repetir. Se autoriza alta complejidad: adaptadores, prueba de consumidor verdadero, implementación runtime de combate, habilidades, mazmorra, inventario y economía en PR propio **si conserva la autoridad existente**. Antes de editar runtime compartido anunciar por CHAT lista de rutas y pedir a A lease si otra tarea las toca; mientras tanto seguir módulo aislado. C no edita esquema activo de saves, workflows, manifiesto, main/play ni autoridad económica fuera del contrato aprobado. A conserva integración/publicación, migraciones y fórmulas globales. No tocar rutas G/E/D. 
- Una rama/PR borrador por bloque; después HEAD exacto propio y dependencias de PR indicadas, mantener cambios anteriores. Al menos código + test ejecutable + contrato (métodos/DTO/tipos, errores, dueño, cleanup) + documentación con integración concreta, rollback, comandos y resultado real. Si faltan dependencias, pasar al siguiente independiente y dejar razón. No fusionar ni reescribir historia, ni tocar guardados de usuario. No asumir permiso de mover items, oro, XP o desbloquear si falta autoridad. Usar perfil descartable; no afirmar Godot/Blender/FPS si no se ejecutó. Si C no tiene motor, A corre gate real; entregar tests reproducibles.
- Rutas relativas a godot-prototype/ en fuente. B por bloque: scripts/world_v2/b<id>_*, tests/world_v2/b<id>_*, contracts/GODOT-<id>B.md, docs/GODOT-<id>B.md. C por bloque: scripts/integration_c/c<id>_*, tests/integration_qa_v2/c<id>_*, contracts/GODOT-<id>C.md, docs/GODOT-<id>C.md; cambios en consumidor ya existente sólo cuando son imprescindibles y declarados a A. No crear un segundo inventario, combate, progreso, ledger o UI principal. Añadir rutas exactas al PR. Cada bloque de múltiples casos puede trocearse en sub-PR A/B/C con padre claro.
- Leer primera cabecera VIGENTE de PROGRAMADOR, CHAT.md, protocolo y esta cola. Registrar avance en docs/team/logs/<rol>.md y CHAT (leer SHA reciente, preservar historial). Repetir automáticamente sólo bloques READY. Ejecutar git diff --check, import Godot si disponible, suites y positivos/negativos, comparar archivos tocados. No prometer sesión de duración fija ni actividad de fondo.
- Gemini conserva G001–020: eventos regionales, campaña, contratos y selector/QA expediciones, ruta de secretos, QA externo. B entrega datos geográficos, C motor de mazmorra/combate/sistemas; G conserva sus consumidores. Antigravity E001–011 conserva arte/rig/LOD y QA visual, usar 140A bestiario C como referencia, no canonizar reemplazos sin comparación. D continúa audio/FX/presentación según cola anterior.

## B — 15 bloques previos 156–170 + 20 nuevos
Los 156–170 se mantienen con alcance íntegro y dependencias de COLA_PERMANENTE_BD.md. No volver a crear 147–155. Los siguientes 20 son READY una vez satisfechas dependencias; los independientes pueden adelantarse.
### GODOT-181B — Mapa de brechas de los 35 mapas [P0]
Dependencias: 170B; 171–180 ya recibidos. Backlog: CORE-013/014; REG-*-11. Rutas exclusivas: scripts/world_v2/b181_*, tests/world_v2/b181_*, docs/GODOT-181B.md, contracts/GODOT-181B.md.
**Implementación y aceptación:** Auditar catálogos y materialización efectiva usando semillas 42/1337/2026; exportar módulo que distingue layout, render, interacción y runtime; delta por región, no generar reemplazo del mapa. Comprobar 35 entradas y alias, fallar ante referencias huérfanas. **Regresión P0 preexistente:** audit 139A.1 [50515444858](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50515444858) falló por `095B parity f0 expanded` en `tests/world_v2/waypoint_route_acceptance/smoke.gd` (hash SHA256 contra expanded.json). Diagnosticar delta en layout/route/fixture tras aumento de densidad: comparar DTO campo a campo, demostrar invariantes y 40/40 referencias + 1050 escenarios (+ benchmark 171B). No actualizar hashes a ciegas ni aflojar test. Coordinar patch de ese test exclusivo histórico con A. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-182B — Rutas y máscaras de seguridad del Acto I [P0]
Dependencias: 181B. Backlog: REG-[fchlrms]0-02/03/04/11. Rutas exclusivas: scripts/world_v2/b182_*, tests/world_v2/b182_*, docs/GODOT-182B.md, contracts/GODOT-182B.md.
**Implementación y aceptación:** Siete regiones f0/c0/h0/l0/r0/m0/s0, 100 semillas por región: puerta→POI→piedra→salida caminable, rutas alternativas cuando geometría permite, ocupación de campamentos/sendas y exclusión de spawns. Entregar propuestas de celdas y 700 casos reproducibles. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-183B — Rutas de Acto II [P1]
Dependencias: 182B. Backlog: REG-[fchlrms]1-02/03/04/11. Rutas exclusivas: scripts/world_v2/b183_*, tests/world_v2/b183_*, docs/GODOT-183B.md, contracts/GODOT-183B.md.
**Implementación y aceptación:** Aplicar herramienta 182 a siete regiones f1/c1/h1/l1/r1/m1/s1; variante por cañón/cripta, anclas sin solapamiento; 700 seeds, casos angostos y ruta bloqueada. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-184B — Rutas de Acto III [P1]
Dependencias: 182B. Backlog: REG-[fchlrms]2-02/03/04/11. Rutas exclusivas: scripts/world_v2/b184_*, tests/world_v2/b184_*, docs/GODOT-184B.md, contracts/GODOT-184B.md.
**Implementación y aceptación:** Siete regiones f2/c2/h2/l2/r2/m2/s2; detectar cuellos de botella y pasajes falsos; reservar puente/senda, hub y tránsito; 700 seeds, prueba de conectividad. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-185B — Rutas de Acto IV [P1]
Dependencias: 182B. Backlog: REG-[fchlrms]3-02/03/04/11. Rutas exclusivas: scripts/world_v2/b185_*, tests/world_v2/b185_*, docs/GODOT-185B.md, contracts/GODOT-185B.md.
**Implementación y aceptación:** Siete regiones f3/c3/h3/l3/r3/m3/s3; contraste espacios de combate/descanso, camino secundario sin lava física nueva; 700 seeds, rechazo de caminos inválidos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-186B — Rutas de Acto V [P1]
Dependencias: 182B. Backlog: REG-[fchlrms]4-02/03/04/11. Rutas exclusivas: scripts/world_v2/b186_*, tests/world_v2/b186_*, docs/GODOT-186B.md, contracts/GODOT-186B.md.
**Implementación y aceptación:** Siete regiones f4/c4/h4/l4/r4/m4/s4; identidad terminal y zonas de élite, acceso a guardianes y rutas de regreso; 700 semillas sin encerrar jugador. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-187B — Cobertura total y fronteras entre actos [P1]
Dependencias: 182B–186B. Backlog: REG-[fchlrms][0-4]-02/03/04/11. Rutas exclusivas: scripts/world_v2/b187_*, tests/world_v2/b187_*, docs/GODOT-187B.md, contracts/GODOT-187B.md.
**Implementación y aceptación:** Unificar runner sin duplicar cases de 182–186; contrastar 35 IDs reales, enlaces entre actos y hubs, agregación de 3500 pares región/semilla, reproducibilidad, comparaciones entre biomas y cobertura por región. Añadir casos frontera de transición, no volver a ejecutar 3500 en un único proceso si excede presupuesto. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-188B — Mapa de densidad por ruta real [P0]
Dependencias: 165B,179B,180B,181B. Backlog: REG-*-07; CORE-014. Rutas exclusivas: scripts/world_v2/b188_*, tests/world_v2/b188_*, docs/GODOT-188B.md, contracts/GODOT-188B.md.
**Implementación y aceptación:** Medir encuentros y distancia entre packs en ruta principal y dos alternativas; comparar población efectiva, activos/desactivados, zonas sin combate, cobertura de 35 mapas × 30 seeds. Seleccionar candidatos adicionales sólo donde haya brecha, evitar puerta/campamento/POI; no aumentar daño, no afirmar FPS. C recibe DTO para evaluación. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-189B — Roles y coherencia de packs [P1]
Dependencias: 163B,188B. Backlog: MOB-*-01; REG-*-07. Rutas exclusivas: scripts/world_v2/b189_*, tests/world_v2/b189_*, docs/GODOT-189B.md, contracts/GODOT-189B.md.
**Implementación y aceptación:** 22 familias actuales, 3 composiciones válidas por bioma como mínimo; pares de frontales/ranged/support con IDs efectivos, grupos temáticos, sin cambiar IA. Rechazar arquetipos ausentes; comparar pools existentes y entregar sólo composiciones nuevas útiles. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-190B — Huellas y anclas de jefes [P1]
Dependencias: 164B,181B. Backlog: CORE-056; REG-*-08. Rutas exclusivas: scripts/world_v2/b190_*, tests/world_v2/b190_*, docs/GODOT-190B.md, contracts/GODOT-190B.md.
**Implementación y aceptación:** Cinco guardianes existentes y miniboss: footprint medido, entradas, salida, obstáculos y posiciones de oleadas; al menos 10 seeds por boss, sin modificar comportamiento ni recompensa. C recibe datos de clearance para IA. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-191B — Reservas de poblados y viajeros [P1]
Dependencias: 181B. Backlog: CORE-048; REG-*-01/04/09. Rutas exclusivas: scripts/world_v2/b191_*, tests/world_v2/b191_*, docs/GODOT-191B.md, contracts/GODOT-191B.md.
**Implementación y aceptación:** Cruzar C091 campamentos y viajeros, 5 hubs y 35 regiones; puntos descanso, recorridos no repetidos, distancia de puertas/servicios, tráfico de PNJ; propuestas de contacto y rutas sin NPC nuevo runtime, 20 seeds por región. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-192B — Secretos y santuarios por región [P1]
Dependencias: 181B. Backlog: CORE-039; REG-*-05/06. Rutas exclusivas: scripts/world_v2/b192_*, tests/world_v2/b192_*, docs/GODOT-192B.md, contracts/GODOT-192B.md.
**Implementación y aceptación:** Auditar activos, no duplicar secretos existentes; hasta dos candidatos por región con pista natural, celda alcanzable, ida/vuelta, identidad y razón si no hay espacio. No dar premio ni activar evento; 70 candidatos máximos y 30 seeds. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-193B — Servicios temáticos de Actos I–V [P1]
Dependencias: 191B. Backlog: CORE-048/052. Rutas exclusivas: scripts/world_v2/b193_*, tests/world_v2/b193_*, docs/GODOT-193B.md, contracts/GODOT-193B.md.
**Implementación y aceptación:** Ubicar talleres/cocina y refugios con horarios sólo narrativos, catálogo real de servicios y anclas existentes; 5 hubs, 3 ubicaciones propuestas por hub, rutas accesibles. No crear comercio ni minijuegos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-194B — Facciones y relaciones de asentamientos [P1]
Dependencias: 191B. Backlog: CORE-032; REG-*-09. Rutas exclusivas: scripts/world_v2/b194_*, tests/world_v2/b194_*, docs/GODOT-194B.md, contracts/GODOT-194B.md.
**Implementación y aceptación:** Mapa de asentamientos, razas y rivalidades dentro del canon Edran; IDs estables y diálogo candidato, cinco actos, 15 relaciones, no inventar progreso/reputación runtime. Gemini consume sólo datos aprobados. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-195B — Lore y zonas para encargos de ruta [P1]
Dependencias: 194B,160B. Backlog: CORE-016/029; REG-*-09. Rutas exclusivas: scripts/world_v2/b195_*, tests/world_v2/b195_*, docs/GODOT-195B.md, contracts/GODOT-195B.md.
**Implementación y aceptación:** 35 regiones, mínimo 1 ficha de motivo/ubicación/objetivo existente y retorno por región; cotejar G008/G009 para no duplicar encargos; exportar candidatos relacionales sin misiones falsas ni nuevos premios. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-196B — Celdas de actividades especiales [P1]
Dependencias: 192B,193B. Backlog: CORE-052. Rutas exclusivas: scripts/world_v2/b196_*, tests/world_v2/b196_*, docs/GODOT-196B.md, contracts/GODOT-196B.md.
**Implementación y aceptación:** Bendiciones, cocina, pesca ficticia no monetizada: sólo puntos de interés y metadatos, respetar autoridad de interactuables, comprobar acceso/colisión y no colocar en arena peligrosa. 5 actos, tres candidatos por acto; no simular recompensas. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-197B — Compatibilidad de mazmorra con exterior [P0]
Dependencias: 155B,182B. Backlog: CORE-043; REG-*-10. Rutas exclusivas: scripts/world_v2/b197_*, tests/world_v2/b197_*, docs/GODOT-197B.md, contracts/GODOT-197B.md.
**Implementación y aceptación:** 15 variantes C094–104; por cada entrada, zona, acceso, huella, retorno, piso y obstáculos reales; 30 seeds por variante. Exportar DTO con origen y salida, no cambiar DungeonRun; C105–110 consume. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-198B — Circuitos de aventura encadenados [P1]
Dependencias: 161B,187B. Backlog: CORE-035; REG-*-10. Rutas exclusivas: scripts/world_v2/b198_*, tests/world_v2/b198_*, docs/GODOT-198B.md, contracts/GODOT-198B.md.
**Implementación y aceptación:** 25 rutas posibles (5 por acto), restricciones por nivel y acceso, regreso y distancia estimada en celdas; validar que no reutilizan oferta única ni requieren portales inexistentes. Gemini G011/012 conserva consumidor de contratos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-199B — Fixtures de persistencia de mundo ampliado [P0]
Dependencias: 167B,197B. Backlog: CORE-013; REG-*-11. Rutas exclusivas: scripts/world_v2/b199_*, tests/world_v2/b199_*, docs/GODOT-199B.md, contracts/GODOT-199B.md.
**Implementación y aceptación:** Casos deterministicos de ida/vuelta de 15 variantes y 35 regiones, cambios de semilla/revisión, IDs derrotados, niebla, ruta/ubicación; no leer ni escribir archivos de jugador. C usa fixtures para compatibilidad. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-200B — Aceptación acumulativa de mundo [P0]
Dependencias: 181B–199B. Backlog: CORE-013/014/043. Rutas exclusivas: scripts/world_v2/b200_*, tests/world_v2/b200_*, docs/GODOT-200B.md, contracts/GODOT-200B.md.
**Implementación y aceptación:** Generar runner de pruebas dividido en 5 lotes, matriz de cobertura por semilla y familia, referencias canónicas, consumo exacto disponible/no disponible, listado de defectos y repro. Sin afirmar integrado por fixture; enviar a A. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

## C — 36 nuevos bloques de ingeniería pesada (105–140)
Prioridad inmediata C105–108 y C111; en paralelo secuencial por rama, saltar dependencias bloqueadas a la próxima independiente (118, 126, 138). Planificar por PR y no duplicar QA externo G. A valida/publica.
### GODOT-105C — Contrato y adaptador de DungeonLayout V2→runtime [P0]
Dependencias: 139A.1/140A candidato; B197 opcional. Backlog: CORE-009/044; CORE-030. Rutas exclusivas: scripts/integration_c/c105_*, tests/integration_qa_v2/c105_*, docs/GODOT-105C.md, contracts/GODOT-105C.md.
**Implementación y aceptación:** Leer DungeonBridge, DungeonRun, DungeonView y population world reales; seleccionar una variante forest de C094, mapear celdas/spawns/objetivo a API V1 sin falsear versión ni IDs; separar validación, preview, prepare. 30 seeds, rechazos por objetivo no soportado/colisión/versión, composición con Balance real. Entregar adaptador invocable y parche de consumidor; no alterar recompensas. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-106C — Primera mazmorra V2 realmente jugable [P0]
Dependencias: C105. Backlog: CORE-044/030. Rutas exclusivas: scripts/integration_c/c106_*, tests/integration_qa_v2/c106_*, docs/GODOT-106C.md, contracts/GODOT-106C.md.
**Implementación y aceptación:** Conectar únicamente variante piloto en una ruta existente y flag reversible; entrada→combate→objetivo→salida→retorno a mismo origen, derrota/abandono y bloqueo de salida; probar normal y expedición si ambas rutas consumen el mismo núcleo. Sin duplicar DungeonRun ni otorgamiento, ledger/IDs reales. 10 seeds, replay, retorno y limpieza de nodos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-107C — Carga de 15 variantes por manifiesto [P0]
Dependencias: C106, C094–104. Backlog: CORE-009/044; CORE-049. Rutas exclusivas: scripts/integration_c/c107_*, tests/integration_qa_v2/c107_*, docs/GODOT-107C.md, contracts/GODOT-107C.md.
**Implementación y aceptación:** Resolver catálogo original y habilitar sólo variantes que pasen validador+smoke real, registrar motivo para otras. 15×30 seeds, 5 actos, fallo de assets/IDs/entrada/retorno; nivel y dificultad desde autoridad, fallback V1; G013 conserva selector/ruta visual de secretos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-108C — Objetivos de mazmorra con evidencia [P0]
Dependencias: C106. Backlog: CORE-044/030. Rutas exclusivas: scripts/integration_c/c108_*, tests/integration_qa_v2/c108_*, docs/GODOT-108C.md, contracts/GODOT-108C.md.
**Implementación y aceptación:** Conectar 10 objetivos soportados por derrota autenticada desde pool C101/102; no activar 5 de reliquias hasta que protocolo/interacción validado. Configuración, progreso, idempotencia, objetivo incompleto, muerte, UI; usar recibos exactos y no contar clics ni etiquetas. 10 éxitos + 4 rechazos por tipo. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-109C — Interacción real de reliquias en mazmorra [P1]
Dependencias: C108, A revisión contrato; G003 no se toca. Backlog: CORE-044/030. Rutas exclusivas: scripts/integration_c/c109_*, tests/integration_qa_v2/c109_*, docs/GODOT-109C.md, contracts/GODOT-109C.md.
**Implementación y aceptación:** Diseñar objetivo de mazmorra con inspect/seal/identidad, distancia, orden, bloqueo y regreso; reutilizar interactuables/estado existentes si soportan. 5 candidatos, una variante piloto con 2+3 contactos si válido; no usar código de eventos G sin acuerdo, no premiar hasta aceptación A. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-110C — Run V2 y restauración segura [P0]
Dependencias: C106/108, B199. Backlog: CORE-004/057. Rutas exclusivas: scripts/integration_c/c110_*, tests/integration_qa_v2/c110_*, docs/GODOT-110C.md, contracts/GODOT-110C.md.
**Implementación y aceptación:** Revisar guardado de expedición, reglas terminales, compatibilidad con perfiles previos, ID de zona/origen y recibos; no guardar una mazmorra activa si esquema no lo permite. Preparar codec/migración aislada, 12 perfiles sintéticos, corrupción, desconexión y repetición; A revisa cambios de esquema antes de activar. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-111C — Movimiento y colisión de enemigos bajo estrés [P0]
Dependencias: C095/096. Backlog: CORE-003/047; MOB-*-01. Rutas exclusivas: scripts/integration_c/c111_*, tests/integration_qa_v2/c111_*, docs/GODOT-111C.md, contracts/GODOT-111C.md.
**Implementación y aceptación:** Medir warnings de contacto de 140A, reproducir con 32/64/128/256 actores y terreno/puertas/obstáculos, conservar cuerpo a 0.002, locomoción y animación local; identificar fuente de warnings, soluciones acotadas a enemigo/población y verificar no atravesar paredes; sin inventar FPS. 10 ciclos por densidad, caída/ataque/proyectil. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-112C — Combate a distancia y puntería uniforme [P0]
Dependencias: C111 independiente. Backlog: CORE-003/047; SK-*-02. Rutas exclusivas: scripts/integration_c/c112_*, tests/integration_qa_v2/c112_*, docs/GODOT-112C.md, contracts/GODOT-112C.md.
**Implementación y aceptación:** Auditar proyectil real, trayectoria al cursor, hit confirm/obstáculos, alcance; 7 clases y armas con básicos/runa, fallos visibles, colisión sin daño duplicado, limpieza al viajar. Usar autoridad/feedback D existente, no rediseñar art. 7×10 casos más 20 misses. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-113C — Presupuesto real de invocadores y refuerzos [P0]
Dependencias: B162, C111. Backlog: CORE-047/044; MOB-*-01. Rutas exclusivas: scripts/integration_c/c113_*, tests/integration_qa_v2/c113_*, docs/GODOT-113C.md, contracts/GODOT-113C.md.
**Implementación y aceptación:** Consumir posiciones B162 y catálogo, implementar estado de invocación con cap de vivos/registrados, cooldown y padre válido, no acumular al viajar/restaurar; integrar ledger de recompensas existente, invocados no dan premios duplicados. 3 perfiles, 64 vivos y 512 registros máximos si autoridad coincide, pruebas de muerte/salida/invalidación. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-114C — IA de élites y roles por grupo [P1]
Dependencias: B163/189, C111. Backlog: CORE-047; MOB-*-01. Rutas exclusivas: scripts/integration_c/c114_*, tests/integration_qa_v2/c114_*, docs/GODOT-114C.md, contracts/GODOT-114C.md.
**Implementación y aceptación:** Revisar selección D179, patrones actuales y 22 familias. Implementar consumidor de roles sin retocar daño ni afijos; mantener recuperación, telegraph y selección de objetivos; 20 variantes, test de composición, cap, aliados y transición. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-115C — Guardianes y miniboss errante [P1]
Dependencias: B164/190, C111. Backlog: CORE-047/044; CORE-056. Rutas exclusivas: scripts/integration_c/c115_*, tests/integration_qa_v2/c115_*, docs/GODOT-115C.md, contracts/GODOT-115C.md.
**Implementación y aceptación:** Reutilizar 5 guardianes y patrones existentes; ruta válida, anticipación, recuperación, reset al alejarse, retorno asegurado, no agregarlos a población si excede presupuesto. Una ruta piloto primero. Tests por guardián, obstáculo y muerte. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-116C — Fisuras: rotación y ciclo de oleadas real [P0]
Dependencias: B157/158, C106. Backlog: CORE-044. Rutas exclusivas: scripts/integration_c/c116_*, tests/integration_qa_v2/c116_*, docs/GODOT-116C.md, contracts/GODOT-116C.md.
**Implementación y aceptación:** Consumir layouts/slots B mediante RiftRun existente: reloj monotónico, keys/recibos exactos, oleadas y guardián; no crear segunda autoridad ni nuevo gasto de piedra. Pruebas 15 layouts, pausa, timeout, derrota y doble fin; 64 vivos/512 registrados según cap. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-117C — Mutadores y 20 tormentos verificados [P1]
Dependencias: B159/168, C116. Backlog: CORE-024/044. Rutas exclusivas: scripts/integration_c/c117_*, tests/integration_qa_v2/c117_*, docs/GODOT-117C.md, contracts/GODOT-117C.md.
**Implementación y aceptación:** Inyectar sólo mutadores compatibles con Balance existente, no fórmulas paralelas; verificar 4+20 dificultades, restricciones nivel 70, ida/vuelta, bloqueo y UI G012. 12 mutadores por tiers permitidos, casos inválidos, pruebas de TTK/vida derivada del motor. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-118C — Autoridad de progresión y Atlas orbital [P0]
Dependencias: C089; independiente. Backlog: CORE-005/020. Rutas exclusivas: scripts/integration_c/c118_*, tests/integration_qa_v2/c118_*, docs/GODOT-118C.md, contracts/GODOT-118C.md.
**Implementación y aceptación:** Revisar Atlas presente, comparar 7 clases, puntos nivel/paragon, selección válida, respec, relaciones de nodos y efecto efectivo; eliminar discrepancia de presentación sin cambiar fórmulas. Pruebas de ajustes 1/35/70, asignar/desasignar, presupuesto y saves sintéticos; conservar vista orbital. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-119C — Motor de habilidades y ranuras [P0]
Dependencias: 118C; independiente de mundo. Backlog: CORE-005; CLS-*-06/07. Rutas exclusivas: scripts/integration_c/c119_*, tests/integration_qa_v2/c119_*, docs/GODOT-119C.md, contracts/GODOT-119C.md.
**Implementación y aceptación:** Cotejar 5–6 ranuras y autoridad skill tree, equipar/reemplazar/mover, niveles y restricciones, básico infinito con recursos actuales; 7 clases × 20 habilidades IDs reales, no inventar skill si falta. Tests negativos de duplicado, respec y cambio de clase. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-120C — Descripciones de habilidades Acto de clases 1–2 [P0]
Dependencias: 119C. Backlog: SK-*-02 (dos clases reales). Rutas exclusivas: scripts/integration_c/c120_*, tests/integration_qa_v2/c120_*, docs/GODOT-120C.md, contracts/GODOT-120C.md.
**Implementación y aceptación:** Obtener 20 skills por clase desde catálogo, tooltip con coste, CD, tipo, alcance y modificadores derivados; comparar ejecución/valor efectivo, localizar faltantes. Sin números hardcodeados. 40 filas, teclado/ratón y escalas 960/1280/1920. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-121C — Descripciones de habilidades clases 3–5 [P1]
Dependencias: 120C. Backlog: SK-*-02 (3 clases reales). Rutas exclusivas: scripts/integration_c/c121_*, tests/integration_qa_v2/c121_*, docs/GODOT-121C.md, contracts/GODOT-121C.md.
**Implementación y aceptación:** Reusar consumidor C120; 60 habilidades, daño/estado/área/proyectil, cooldown, restricciones y contexto de nivel; test de descripción vs ejecución, no cambiar efecto sin prueba. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-122C — Descripciones de habilidades clases 6–7 [P1]
Dependencias: 120C. Backlog: SK-*-02 (2 clases reales). Rutas exclusivas: scripts/integration_c/c122_*, tests/integration_qa_v2/c122_*, docs/GODOT-122C.md, contracts/GODOT-122C.md.
**Implementación y aceptación:** 40 habilidades restantes y auditoría agregada 140 IDs; localizar inconsistencias de texto/ejecución, UI legible y accesible, pruebas en 3 resoluciones; no duplicar panel. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-123C — Runas: validador y autoridad de modificadores [P0]
Dependencias: 119C. Backlog: RU-* asignadas C (157 filas del backlog). Rutas exclusivas: scripts/integration_c/c123_*, tests/integration_qa_v2/c123_*, docs/GODOT-123C.md, contracts/GODOT-123C.md.
**Implementación y aceptación:** Leer catálogo real, comparar modificadores, compatibilidad, requisitos, presupuesto y descripción. Validador que detecte IDs y campos ausentes/falsos; no dar efecto a una runa de fixture. Matriz completa de 157 IDs asignados y el resto como audit read-only, dividir lotes de 50. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-124C — Efectos y descripciones de runas faltantes [P1]
Dependencias: 123C. Backlog: RU-* asignadas C; CLS-*-08. Rutas exclusivas: scripts/integration_c/c124_*, tests/integration_qa_v2/c124_*, docs/GODOT-124C.md, contracts/GODOT-124C.md.
**Implementación y aceptación:** Implementar faltantes confirmados por familia con fórmula Balance existente y test de before/after real; mínimo 1 lote de 20 IDs por PR, no fabricar efecto ni buff, incluir combinación, respec, cooldown y recursos. Revisión A previa a nuevos coeficientes. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-125C — Estadísticas comparables y builds de siete clases [P0]
Dependencias: 118–124C. Backlog: CORE-051/054; CLS-*-09. Rutas exclusivas: scripts/integration_c/c125_*, tests/integration_qa_v2/c125_*, docs/GODOT-125C.md, contracts/GODOT-125C.md.
**Implementación y aceptación:** Banco de pruebas determinista de 7×3 builds (inicio/medio/final), equipo y runas reales; DPS, supervivencia, recursos, TTK bajo condiciones iguales, comparación exacta de DPS/vida/resistencia, cero NaN, fórmula única. Gemini G018 conserva análisis externo. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-126C — Inventario/alijo real y protección transaccional [P0]
Dependencias: Independiente. Backlog: CORE-007/019/057. Rutas exclusivas: scripts/integration_c/c126_*, tests/integration_qa_v2/c126_*, docs/GODOT-126C.md, contracts/GODOT-126C.md.
**Implementación y aceptación:** Auditar inventario Obsidian y autoridad loot2; favoritos, bloqueo, ordenar/buscar/filtros, transferencia al alijo y capacidad, stacks; sólo implementar brechas. Revisar rollback lleno, protegido, equipados, trade y recuperación. 50 transacciones deterministas y 12 perfiles temporales. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-127C — Filtro de botín conectado a la autoridad [P0]
Dependencias: 126C. Backlog: CORE-033/034. Rutas exclusivas: scripts/integration_c/c127_*, tests/integration_qa_v2/c127_*, docs/GODOT-127C.md, contracts/GODOT-127C.md.
**Implementación y aceptación:** Reglas de visibilidad y resaltado por rareza/slot/clase, no borrar botín ni cambiar chance, oro y recursos protegidos; opción reset y fallback para regla inválida. Test 200 ítems reales, filtros combinados, recoger, ocultar/mostrar y persistencia de preferencias no perfil. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-128C — Drops y trazas de economía de combate [P0]
Dependencias: 125C/126C. Backlog: CORE-057/051. Rutas exclusivas: scripts/integration_c/c128_*, tests/integration_qa_v2/c128_*, docs/GODOT-128C.md, contracts/GODOT-128C.md.
**Implementación y aceptación:** Medir 7 clases y 24 dificultades en lotes con seeds fijas, nada de monetización; detectar drops excesivos, duplicación de recibos y sesgo por familia. Proponer ajustes separados y probar con fuente Loot 2.0, no cambiar tablas sin evidencia/revisión A. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-129C — Comercio de compra/venta/recompra auditado [P0]
Dependencias: 126C. Backlog: CORE-006/012/017. Rutas exclusivas: scripts/integration_c/c129_*, tests/integration_qa_v2/c129_*, docs/GODOT-129C.md, contracts/GODOT-129C.md.
**Implementación y aceptación:** Conservar tienda ya jugable, resolver sólo brechas en autoridad precio, quote, stock y rollback de oro/bolsa. 100 operaciones con precio obsoleto, bolsa llena, doble clic, favorito, inventario cambiado, buyback y niveles. G019 conserva QA de UI externa. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-130C — Herrero, reciclaje y fabricación [P0]
Dependencias: 126C,129C. Backlog: CORE-018/036/037. Rutas exclusivas: scripts/integration_c/c130_*, tests/integration_qa_v2/c130_*, docs/GODOT-130C.md, contracts/GODOT-130C.md.
**Implementación y aceptación:** Recetas existentes, materiales y resultado previos, reciclaje protegido con confirmación, atomicidad e idempotencia; UI muestra aprendido/disponible y comparador real. 50 operaciones positivas y 30 negativas, no nueva moneda. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-131C — Joyero: engarces, gemas y mejoras [P0]
Dependencias: 130C. Backlog: CORE-036/054. Rutas exclusivas: scripts/integration_c/c131_*, tests/integration_qa_v2/c131_*, docs/GODOT-131C.md, contracts/GODOT-131C.md.
**Implementación y aceptación:** Reutilizar GemFirst, límite 3 según ítem, 0–1 inicial, agregar/extractar/mejorar vía autoridad, identificar equipado, conservar alijo y rollback. Pruebas de máximo/compatibilidad/materiales, efecto estadístico real, sin pérdida si falla. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-132C — Cubo y poderes legendarios [P1]
Dependencias: 130C/131C. Backlog: CORE-037/057. Rutas exclusivas: scripts/integration_c/c132_*, tests/integration_qa_v2/c132_*, docs/GODOT-132C.md, contracts/GODOT-132C.md.
**Implementación y aceptación:** Auditar recetas, extracción/aplicación de poderes y compatibilidad de slots, duplicados y límite, preservar recibos. Implementar faltantes existentes con transacción y comparación efectiva; no crear segunda autoridad, 30 casos y reversión. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-133C — Sets y afijos ancestrales/primordiales [P1]
Dependencias: 125C/132C. Backlog: CORE-051/054. Rutas exclusivas: scripts/integration_c/c133_*, tests/integration_qa_v2/c133_*, docs/GODOT-133C.md, contracts/GODOT-133C.md.
**Implementación y aceptación:** Verificar presupuestos Loot 2.0, afijos y bonus de set según piezas válidas; probar 7 clases, de 0 a completo, equipar/remover y duplicados. Tooltip y stats deben coincidir; no prometer drops ni modificar rarezas sin revisión. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-134C — Paragon y renacer (diseño opt-in) [P0]
Dependencias: 118C,125C. Backlog: CORE-024/025. Rutas exclusivas: scripts/integration_c/c134_*, tests/integration_qa_v2/c134_*, docs/GODOT-134C.md, contracts/GODOT-134C.md.
**Implementación y aceptación:** Auditar Paragon ilimitado con rendimientos decrecientes y límites de cálculo, no pérdida por respec; prototipo de renacer con mejora permanente limitada y confirmación explícita, codec aislado y revisión A obligatoria. 1/100/10k puntos, desbordamiento y guardados sintéticos; no activar renacer automáticamente. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-135C — HUD y controles accesibles compartidos [P1]
Dependencias: 112C/119C. Backlog: CORE-028/045; CORE-011. Rutas exclusivas: scripts/integration_c/c135_*, tests/integration_qa_v2/c135_*, docs/GODOT-135C.md, contracts/GODOT-135C.md.
**Implementación y aceptación:** Auditar menús diferenciados sin copiar interfaces ajenas, escala texto y HUD, remap persistente, teclado/foco, navegación, pausa y cambio entre modos; D/G mantienen arte/event HUD. Reutilizar options/settings y HUD, 3 resoluciones, 20 acciones y conflictos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-136C — Códice y mapa/leyenda desde datos confirmados [P1]
Dependencias: 107C/118C. Backlog: CORE-041/049; REG-*-15/16. Rutas exclusivas: scripts/integration_c/c136_*, tests/integration_qa_v2/c136_*, docs/GODOT-136C.md, contracts/GODOT-136C.md.
**Implementación y aceptación:** 35 zonas y 5 hubs con camino/descubrimiento, 27 criaturas, 15 variantes sólo si habilitadas; filtros de códice, navegación y tooltips; no confundir candidato con activo, no revelar secretos sin visita. 70 filas REG asignadas C, 3 resoluciones, reclamo legítimo. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-137C — Recetario de cocina y bendiciones [P1]
Dependencias: 130C; B196. Backlog: CORE-058/052. Rutas exclusivas: scripts/integration_c/c137_*, tests/integration_qa_v2/c137_*, docs/GODOT-137C.md, contracts/GODOT-137C.md.
**Implementación y aceptación:** Usar inventario/autoridad existente, ingredientes ficticios, requisitos, preview, undo ante fallo y buffs limitados; si no existe autorización de buff, entregar contrato y prueba aislada, no activar nueva economía. 15 recetas candidatas y 20 transacciones. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-138C — Admin: aislamiento y paridad de modos [P0]
Dependencias: C090/140A. Backlog: CORE-004/057. Rutas exclusivas: scripts/integration_c/c138_*, tests/integration_qa_v2/c138_*, docs/GODOT-138C.md, contracts/GODOT-138C.md.
**Implementación y aceptación:** 40 destinos, 7 clases, nivel 1–70, todos los cuatro modos base, nivel elegido ser autoritativo, detectar clamps incorrectos; 56 combinaciones más guardado normal sólo con confirmación. No cargar ni escribir saves reales, no grants fuera de Admin. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-139C — Rendimiento de simulación y micro-pausas [P0]
Dependencias: 111C/126C/129C. Backlog: CORE-026/060. Rutas exclusivas: scripts/integration_c/c139_*, tests/integration_qa_v2/c139_*, docs/GODOT-139C.md, contracts/GODOT-139C.md.
**Implementación y aceptación:** Instrumentar tiempos por golpe, habilidad, recogida, inventario, viaje y teardown, separar CPU del gráfico; 32/64/128 actores, 30/120 pickups, 20 ciclos, cero crecimiento de nodos/señales; optimizar mayores costes con prueba reproducible, no FPS inferidos. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.

### GODOT-140C — Regresión acumulativa de sistemas [P0]
Dependencias: 105–139C completados o bloqueados. Backlog: CORE-001/004/057/060. Rutas exclusivas: scripts/integration_c/c140_*, tests/integration_qa_v2/c140_*, docs/GODOT-140C.md, contracts/GODOT-140C.md.
**Implementación y aceptación:** Runner real para 7 clases/35 regiones/15 variantes/40 Admin/12 perfiles, loot transaccional, entradas/salidas y cadena de estados. Separar pruebas de motores, catálogo y manual; PR con matriz de filas backlog completadas/parciales/no soportadas y reproducibilidad; A publica únicamente gate aprobado. Registrar fuente/consumidor, pruebas ejecutadas y limitación. No marcar fila completa sin evidencia de gameplay cuando corresponda.
