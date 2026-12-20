extends RefCounted
## Advisory journal entries. Only DungeonRun can unlock or complete a visit.
const Registry = preload("res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd")
const Run = preload("res://scripts/dungeons/dungeon_run.gd")
const VERSION := "edran-dungeon-objectives-1"
# Kind, title, prompt, resolution. Each row is a distinct local objective.
const STORIES := {
	"dungeon-variant/0/crypt":["guardian","El vigía de corteza","Derrotá al guardián que custodia el osario de raíces.","Las raíces aflojan su abrazo sobre las lápidas."],
	"dungeon-variant/0/ruins":["clear","El último vado","Despejá las ruinas para que los caminantes crucen el vado.","Ya se oyen los carros del otro lado del río."],
	"dungeon-variant/0/caverns":["relic","El cuenco de lluvia","Buscá el cuenco que recoge el agua de las raíces.","Una hoja seca vuelve a abrirse en el agua."],
	"dungeon-variant/1/crypt":["relic","Nombres bajo la ceniza","Recuperá la tablilla con los nombres de los mineros.","La última línea conserva una huella de pulgar."],
	"dungeon-variant/1/ruins":["guardian","El capataz sin sombra","Vencé al guardián del patio de las fundiciones.","La cadena de la fragua cae por su propio peso."],
	"dungeon-variant/1/caverns":["clear","La veta roja","Eliminá a los ocupantes de las galerías de basalto.","Los mineros vuelven a responder con golpes en la roca."],
	"dungeon-variant/2/crypt":["clear","La guardia de invierno","Acabá con la guarnición que vigila los nichos helados.","Por fin se escucha el deshielo entre las losas."],
	"dungeon-variant/2/ruins":["relic","La aguja del norte","Encontrá la aguja del astrolabio entre los arcos de hielo.","El metal apunta hacia los pasos de montaña."],
	"dungeon-variant/2/caverns":["guardian","Debajo del lago","Derrotá al guardián de las aguas inmóviles.","Una primera burbuja se mueve bajo el hielo."],
	"dungeon-variant/3/crypt":["guardian","La deuda del centinela","Vencé al custodio del osario de la ciudadela.","El eco de sus botas deja de recorrer el muro."],
	"dungeon-variant/3/ruins":["clear","La ronda interrumpida","Despejá la plaza, las garitas y el patio de ronda.","Desde la muralla llega una señal de paso libre."],
	"dungeon-variant/3/caverns":["relic","El sello del aljibe","Recuperá el sello de bronce del antiguo aguador.","El bronce todavía huele a agua de pozo."],
	"dungeon-variant/4/crypt":["relic","La memoria de la sal","Buscá el espejo de sal que usaban los peregrinos.","En su superficie se refleja el camino de vuelta."],
	"dungeon-variant/4/ruins":["guardian","El dueño del eco","Silenciá al guardián del anfiteatro de obsidiana.","Ahora cada palabra regresa una sola vez."],
	"dungeon-variant/4/caverns":["clear","La última grieta","Eliminá a las criaturas que rondan la sima violeta.","El borde de la sima vuelve a quedar en calma."]
}

static func describe(id: String) -> Dictionary:
	if not STORIES.has(id):
		return {}
	var story: Array = STORIES[id]
	return {"version":VERSION,"variantId":id,"kind":story[0],"title":story[1],
		"prompt":story[2],"resolution":story[3],"supported":story[0]!="relic","runtimeEnabled":false}

## Internal review route. Never send the coordinates to the journal.
static func preview(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var entry := describe(id)
	if entry.is_empty():
		return {}
	var c := Registry.generate(id,seed,level,difficulty)
	if c.is_empty():
		return {}
	var m: Dictionary = c.layout
	var targets: Array[String] = []
	var stops: Array[Vector2i] = []
	for spawn in m.spawns:
		if entry.kind=="clear" or (entry.kind=="guardian" and spawn.boss):
			targets.append(spawn.id)
			stops.append(Vector2i(spawn.x,spawn.y))
	if entry.kind=="relic":
		# All branches are off the original floor and contain no spawn cells.
		var index: int = Registry.Layouts._rank(seed,id)%c.branches.size()
		var point: Dictionary = c.branches[index].cells.back()
		if c.base.layout.tiles[point.y][point.x]!=1:
			return {}
		stops.append(Vector2i(point.x,point.y))
	var start := Vector2i(m.entrance.x,m.entrance.y)
	var route: Array[Dictionary] = [m.entrance.duplicate(true)]
	for stop in stops:
		var leg := Registry.Layouts.Variants._path(m,start,stop)
		if leg.is_empty():
			return {}
		route.append_array(leg.slice(1))
		start = stop
	var back := route.duplicate(true)
	back.reverse()
	return {"entry":entry,"targets":targets,"route":route,"returnRoute":back,
		"returnZone":c.base.returnZone,"travelAllowed":false}

## Compute progress only for a V1 snapshot belonging to this visit. A guardian
## can be defeated with other enemies alive. That does not open the exit.
static func progress(id: String, seed: int, level: int, difficulty: int, run_id: String, snapshot: Dictionary) -> Dictionary:
	var entry := describe(id)
	if entry.is_empty() or not entry.supported or run_id.is_empty() or snapshot.get("runId")!=run_id:
		return {}
	var m := Registry.canonical(id,seed,level,difficulty)
	if m.is_empty() or not Registry._matches(m,snapshot.get("layout")):
		return {}
	var defeated: Variant = snapshot.get("defeatedSpawnIds")
	if typeof(defeated)!=TYPE_ARRAY or defeated.size()>m.spawns.size():
		return {}
	var replay := Run.new()
	if not replay.configure(m,run_id):
		return {}
	for key in defeated:
		if typeof(key)!=TYPE_STRING or not replay.record_defeat(key):
			return {}
	if snapshot.get("completed")==true and not replay.complete():
		return {}
	if not Registry._matches(replay.snapshot(),snapshot):
		return {}
	var done := 0
	var total := 0
	for spawn in m.spawns:
		if entry.kind=="clear" or spawn.boss:
			total += 1
			done += int(spawn.id in defeated)
	return {"title":entry.title,"kind":entry.kind,"current":done,"total":total,
		"text":entry.resolution if done==total else entry.prompt,"objectiveMet":done==total,
		"exitUnlocked":snapshot.exitUnlocked,"completed":snapshot.completed}
