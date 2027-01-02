extends SceneTree
## Standalone fixture. Arena integration remains covered by settlement_network_tour_a.
const TransitPanel = preload("res://scripts/ui/transit_panel.gd")
const Guide = preload("res://scripts/integration_c/c136_transit_guide.gd")
const Transit = preload("res://scripts/integration/settlement/transit_catalog.gd")
const Fixture = preload("res://tests/waypoint_view/fixture.gd")
var checks := 0
var failures := 0
var revision := 0
var admin := false
var reject := false
var sends: Array[Dictionary] = []
var trips: Array[Dictionary] = []

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_run")

func _network() -> Dictionary:
	revision += 1
	var stops: Array = []
	for act in 5:
		for row in Transit.stops(act,admin):
			var here: bool = row.id=="town"
			var active := Transit.unlocked(row.id,["f0"],["village/c0"],admin)
			stops.append(row.merged({"here":here,"unlocked":active,"allowed":active and not here,"reason":"QA"}))
	return {"act":0,"location":"Refugio","revision":revision,"allStops":admin,"stops":stops}

func _request(intent: Dictionary) -> Dictionary:
	sends.append(intent.duplicate())
	return {"ok":not reject,"message":"Solicitud vencida"}

# Independent all-pairs distances on the 36 destinations, including inter-act gates.
func _check_routes(source: Dictionary) -> void:
	var rows := source.duplicate(true)
	var ids: Array[String] = []
	var distance := {}
	for row in rows.values():
		row.discovered = true
		ids.append(row.waypoint.zoneId)
	check(ids.size()==36,"all world destinations")
	for a in ids:
		distance[a] = {}
		for b in ids:
			distance[a][b] = 0 if a==b else (99 if Guide.World.get_gate(a,b).is_empty() else 1)
	for via in ids:
		for a in ids:
			for b in ids:
				distance[a][b] = mini(distance[a][b],distance[a][via]+distance[via][b])
	for a in ids:
		for b in ids:
			var path := Guide.route(rows,a,b)
			var valid: bool = not path.is_empty() and path.front()==a and path.back()==b and path.size()==distance[a][b]+1
			for i in range(1,path.size()):
				if Guide.World.get_gate(path[i-1],path[i]).is_empty(): valid = false
			check(valid,"shortest path "+a+" / "+b)

func _run() -> void:
	var page := TransitPanel.new()
	page.snapshot = func(): return Fixture.authority(revision+1)
	page.request = func(intent: Dictionary): trips.append(intent)
	page.network_snapshot = _network
	page.network_request = _request
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	root.add_child(page)
	page.toggle()
	await process_frame
	var towns = page.network
	var routes = page.view
	check(towns._selected=="town" and towns._go.disabled,"current hub")
	check(towns._model.stops.size()==35 and not towns._regions.visible,"normal mode")
	towns._pick("village/h0")
	check(towns._go.disabled and not towns._detail.text.contains(Transit.Places.PLACES.h0.square),"undiscovered square")
	towns._pick("village/c0")
	check(not towns._go.disabled and towns._detail.text.contains(Transit.Places.PLACES.c0.square),"visited village")
	towns._locate.pressed.emit()
	check(towns._selected=="town" and sends.is_empty(),"locate only")
	towns._pick("f0")
	var first := revision
	towns._go.pressed.emit()
	towns._pick("f0")
	towns._go.pressed.emit()
	check(sends==[{"id":"f0","revision":first}],"no replay")
	page.refresh()
	reject = true
	towns._pick("f0")
	towns._go.pressed.emit()
	check(towns._go.disabled and towns._selected.is_empty() and towns._detail.text.contains("vencida"),"reject clears selection")
	reject = false
	admin = true
	page.refresh()
	check(towns._regions.visible and towns._model.stops.size()==65,"temporary Admin")
	for act in 5:
		towns.act.select(act)
		towns.act.item_selected.emit(act)
		towns._regions.button_pressed = true
		check(towns._atlas.rows.size()==7 and towns._atlas._edges.size()==6,"seven regions, six doors")
		for edge: Vector2i in towns._atlas._edges:
			var left: String = towns._atlas.rows[edge.x].id
			var right: String = towns._atlas.rows[edge.y].id
			check(not Guide.World.get_gate(left,right).is_empty(),"world gate "+left+" / "+right)
	for dims: Vector2i in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size = dims
		for regional in [true,false]:
			towns._regions.button_pressed = regional
			await process_frame
			await process_frame
			var boxes: Array[Rect2] = []
			for button: Button in towns._atlas.nodes:
				var rect := button.get_global_rect()
				check(towns._atlas.get_global_rect().grow(1).encloses(rect),"atlas bounds")
				for other in boxes: check(not other.intersects(rect),"no overlap")
				boxes.append(rect)
			check(Rect2(Vector2.ZERO,Vector2(dims)).encloses(towns._go.get_global_rect()),"footer "+str(dims))
	admin = false
	page.refresh()
	check(not towns._regions.visible and not towns._regions.button_pressed,"back to campaign")
	page.tabs.current_tab = 1
	await process_frame
	var old := sends.size()
	towns._pick("f0")
	towns._go.pressed.emit()
	check(sends.size()==old,"hidden tab cannot travel")
	routes.select_waypoint("waypoint/f1")
	routes._travel.pressed.emit()
	check(routes._pending=="travel","confirmation armed")
	page.tabs.current_tab = 0
	await process_frame
	page.tabs.current_tab = 1
	await process_frame
	check(routes._pending.is_empty() and trips.is_empty(),"switch cancels")
	routes._filter.select(3)
	routes._filter.item_selected.emit(3)
	for id in routes._buttons:
		check(routes._buttons[id].visible==routes._rows[id].discovered,"visited filter")
	routes._locate.pressed.emit()
	check(routes._selected=="waypoint/f0" and trips.is_empty(),"map locate")
	routes.select_waypoint("waypoint/c0")
	check(routes._travel.disabled and routes._detail.text.contains("no habilitado"),"route grants nothing")
	check(routes._graph._route==["f0","c0"],"known path")
	var rows: Dictionary = routes._rows.duplicate(true)
	rows["waypoint/m0"].discovered = true
	check(Guide.route(rows,"f0","m0")==["f0","c0","m0"],"mine via cave")
	rows["waypoint/c0"].discovered = false
	rows["waypoint/c0"].unlocked = false
	check(Guide.route(rows,"f0","m0").is_empty(),"no inferred cave")
	_check_routes(routes._rows)
	check(not routes.refresh({}) and routes._travel.disabled and routes._locate.disabled,"invalid routes")
	towns.snapshot = func(): return {}
	towns.refresh()
	check(towns._go.disabled and towns._locate.disabled and towns._atlas.rows.is_empty(),"invalid network")
	page.free()
	print("C136 transit ",checks," checks, ",failures," failures")
	quit(int(failures>0))
