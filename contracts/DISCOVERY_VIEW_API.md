# DISCOVERY_VIEW_API — GODOT-030B

Vista local, no autoridad de juego. Godot 4.x. Preload por ruta; no autoload.

## `scripts/discovery_view/view.gd` (Node3D)
- `build(sites:Array,tile_size:float,origin:Vector3)->bool`: acepta placements de POI (exactamente siteId:String, x:int, y:int, sector:int), máximo 16, una misma zona, IDs conocidos y únicos, celdas x/y 1..62 y sector 0..8, distancia Manhattan mínima 3. Tamaño finito 0.5..16; origen finito de longitud <=100000. Crea únicamente hijos visuales propios; inválido conserva la vista anterior; vacío válido. Celdas a centro local `origin+Vector3((x+0.5)*tile_size,0,(y+0.5)*tile_size)`. A suministra placements validados por planner, no este renderer: la topología y acceso son externos.
- `inspection()->Dictionary`: copia profunda; vacío si no construido; sites:Array[Dictionary] (siteId:String,kind:String,sector:int,position:Vector3), zoneId:String, batches:int, lights:int, tileSize:float, origin:Vector3, bounds:Array[AABB] (límites locales calculados de las transformaciones realmente enviadas). Cap 4 luces; mallas agrupadas por forma/material. Escala y huella limitadas; no colisión, NPC, ni interacción física.
- `clear()->void`: libera inmediatamente contenido propio, conserva otros hijos.
- `request_interaction(site_id:String)->bool`: sólo para A tras comprobar proximidad/contacto real. Sólo IDs visibles conocidos dentro del árbol; emite `interact_requested(site_id:String)`; no ejecuta evento ni garantiza autorización. A valida identidad, zona y estado.

## `scripts/discovery_view/event_hud.gd` (CanvasLayer)
- `configure(provider:Callable,action:Callable)->void`: sustituye callbacks y reinicia deduplicación visual, refresca. Provider sin argumentos devuelve Dictionary con campos exactos:
  - eventId, visitId, siteId, status:String (status locked/active/success/failure; ID compatibles con catálogo y zona; visitId ASCII alfanumérico y :_/- hasta 80).
  - phaseIndex,progress,revision,deadlineMs,nowMs:int. Fase y progreso según catálogo; revisión 0..128, nowMs 0..9007199254620991; deadlineMs -1 fuera de fase activa. En activa, fecha límite no negativa, hasta nowMs+timeout de fase. Progreso acotado por targetCount, terminal exitoso alcanza último target; locked comienza en cero.
  - canAccept,canAbandon:bool, suministrados por autoridad A (sólo locked/active respectivamente); no infiere permisos por nivel. A proyecta estado real de GODOT-029B más reloj de sesión y permisos.
- `refresh()->void`: consulta provider, oculta panel si inválido; renderiza progreso, fase y tiempo real restante max(0,deadlineMs-nowMs). Llamar al cambiar estado/reloj y periódicamente desde A. No inicia reloj ni vence evento por sí sola; no pausa global.
- `panel:PanelContainer`, creado al entrar al árbol o configurar; anclaje superior derecho, layer 19; botones Accept/Abandon. No modificar HUD existente.
- Action recibe exactamente {kind:String ("accept"/"abandon"),eventId:String,visitId:String,siteId:String,revision:int} y retorna bool. True sólo si A aceptó intención; HUD deduplica la misma intención aceptada por identidad/revisión hasta reconfiguración (máximo 256, luego deshabilita); false permite reintento. No muta provider; callbacks no reentrantes. A sigue siendo autoridad sobre revisión, acceso, transiciones, objetivos y recompensas. Configurar de nuevo al iniciar otra sesión.
