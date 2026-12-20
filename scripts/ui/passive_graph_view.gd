extends Control
## Single continuous map. Buttons keep keyboard activation and accessible
## names; the canvas paints the atlas without rectangular menu backgrounds.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Orbits = preload("res://scripts/ui/atlas_orbits.gd")
const GOLD := Color("#f9d484")
const MINT := Color("#83ffd7")
const LILAC := Color("#cfadff")
const INK := Color("#061311")
const HUES := ["dfa478","9cda85","96bdff","ffe49e","cd98ee","8cdbd9","f1a5ac","a5d9b8","83b4c9"]
const RADII := {"raíz":31,"clave":26,"maestría":23,"especialización":21,"engarce":20,"notable":19,"menor":13}
signal selected(id: String)
var details_provider
var _graph := {}
var _nodes := {}
var _positions := {}
var _buttons := {}
var _regions := {}
var _disciplines := {}
var _allocated := {}
var _planned := {}
var _route := {}
var _target := ""
var _hover := ""
var _bounds := Rect2()
var _zoom := 1.0
var _center := Vector2.ZERO
var _overview := true
var _pressed := false
var _start := Vector2.ZERO
var _anchor := Vector2.ZERO
var _dragged := false
var _focus := ""

func configure(graph: Dictionary) -> void:
	_graph = graph
	clip_contents = true
	mouse_filter = MOUSE_FILTER_STOP
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(120,110)
	resized.connect(_resize_map)
	for node in graph.nodes: _nodes[node.id] = node
	var extra := 0
	for region in graph.regions:
		var ids: Array = region.nodeIds.duplicate()
		ids.sort_custom(func(a,b): return _order(a) < _order(b))
		if ids.is_empty(): continue
		var has_root: bool = _nodes[ids[0]].has("root")
		var centroid := Vector2.ZERO
		for i in ids.size():
			var id: String = ids[i]
			var point := Orbits.point(region.id,i,has_root)
			if not point.is_finite():
				point = Orbits.extend_ring(extra)
				extra += 1
			_positions[id] = point
			_bounds = _bounds.expand(point)
			centroid += point
			var button := Button.new()
			button.text = _nodes[id].label
			button.clip_text = true
			button.modulate.a = 0
			button.mouse_filter = MOUSE_FILTER_IGNORE
			button.focus_mode = FOCUS_ALL
			button.pressed.connect(_activate.bind(id))
			button.focus_entered.connect(_focus_node.bind(id))
			button.focus_exited.connect(_blur)
			add_child(button)
			_buttons[id] = button
		_regions[region.id] = centroid/ids.size()
		_disciplines[region.id] = _nodes[ids[0]].discipline
	_bounds = _bounds.grow(58)
	fit_all()

func _order(id: String) -> int:
	return 0 if _nodes[id].has("root") else int(id.split("-")[-1])

func update_state(state: Dictionary, target: String, route: Array) -> void:
	_target = target
	_allocated = { _graph.roots.get(state.cls,""):true }
	_planned.clear()
	_route.clear()
	for id in state.allocated: _allocated[id] = true
	for id in state.plan: _planned[id] = true
	for id in route: _route[id] = true
	for id in _buttons:
		var n: Dictionary = _nodes[id]
		var hint := "%s · %s · %d puntos\n%s" % [n.label,n.kind,n.cost,"Asignado" if id in _allocated else ("Objetivo" if id in _planned else "No asignado")]
		if details_provider != null:
			var info: Dictionary = details_provider.describe(id)
			if not info.is_empty(): hint += "\n"+info.effects+"\n"+info.requirement
		_buttons[id].tooltip_text = hint
	queue_redraw()

func _screen(p: Vector2) -> Vector2:
	return (p-_center)*_zoom+size*.5

func _fit_scale() -> float:
	return maxf(.01,minf(size.x/_bounds.size.x,size.y/_bounds.size.y))

func fit_all() -> void:
	_overview = true
	_zoom = _fit_scale()
	_center = _bounds.get_center()
	_layout()

func _resize_map() -> void:
	if _overview: fit_all()
	else: _layout()

func _layout() -> void:
	_center = _center.clamp(_bounds.position,_bounds.end)
	for id in _positions:
		var button: Button = _buttons[id]
		button.size = Vector2(24,24)
		button.position = _screen(_positions[id])-button.size*.5
	queue_redraw()

func zoom_by(factor: float, pivot: Vector2 = Vector2.INF) -> void:
	if not pivot.is_finite(): pivot = size*.5
	var old := _zoom
	_zoom = clampf(old*factor,_fit_scale(),maxf(2.5,_fit_scale()))
	if _zoom <= _fit_scale(): fit_all(); return
	_overview = false
	_center += (pivot-size*.5)*(1.0/old-1.0/_zoom)
	_layout()

func center_on(point: Vector2) -> void:
	_overview = false
	_center = point
	_zoom = maxf(_zoom,1.0)
	_layout()

func _focus_node(id: String) -> void:
	_focus = id
	if not size.is_zero_approx() and not Rect2(Vector2.ZERO,size).grow(-32).has_point(_screen(_positions[id])):
		center_on(_positions[id])
	queue_redraw()

func _blur() -> void:
	_focus = ""
	queue_redraw()

func _activate(id: String) -> void:
	selected.emit(id)

func _hit(pos: Vector2) -> String:
	var best := INF
	var found := ""
	for id in _positions:
		var distance := pos.distance_to(_screen(_positions[id]))
		if distance < best and distance <= maxf(10.0,RADII.get(_nodes[id].kind,16)*_zoom+3):
			best = distance
			found = id
	return found

func _get_tooltip(at_position: Vector2) -> String:
	var id := _hit(at_position)
	return "" if id.is_empty() or _pressed else _buttons[id].tooltip_text

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_by(1.22 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.22,event.position)
		elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_MIDDLE]:
			if event.pressed:
				_start = event.position
				_anchor = _center
				_pressed = true
				_dragged = false
			elif _pressed:
				_pressed = false
				if not _dragged and event.button_index == MOUSE_BUTTON_LEFT:
					var id := _hit(event.position)
					if not id.is_empty(): _activate(id)
		accept_event()
	elif event is InputEventMouseMotion:
		if _pressed and event.position.distance_to(_start)>4: _dragged = true
		if _pressed and _dragged:
			_overview = false
			_center = _anchor-(event.position-_start)/_zoom
			_layout()
		var hit := "" if _pressed else _hit(event.position)
		mouse_default_cursor_shape = CURSOR_DRAG if _pressed else (CURSOR_POINTING_HAND if hit!="" else CURSOR_MOVE)
		if hit != _hover:
			_hover = hit
			queue_redraw()
	elif event is InputEventMagnifyGesture:
		zoom_by(event.factor,event.position)
		accept_event()
	elif event is InputEventPanGesture:
		_overview = false
		_center += event.delta*18.0/_zoom
		_layout()
		accept_event()

func _draw() -> void:
	if _graph.is_empty(): return
	var viewport_rect := Rect2(Vector2.ZERO,size)
	draw_rect(viewport_rect,INK)
	var origin := _screen(Vector2.ZERO)
	for radius in [104,167,263,376,566,766,780]:
		draw_arc(origin,radius*_zoom,0,TAU,144,Color("#234437"),1.0,true)
	for i in 56:
		var axis := Vector2.UP.rotated(i*TAU/56.0)
		draw_line(origin+axis*747*_zoom,origin+axis*(792 if i%7==0 else 772)*_zoom,Color("#786441"),1.2,true)
	for edge in _graph.edges:
		var a: String = edge[0]
		var b: String = edge[1]
		var start_point := _screen(_positions[a])
		var end_point := _screen(_positions[b])
		if not Rect2(start_point,end_point-start_point).abs().grow(5).intersects(viewport_rect): continue
		var active := a in _allocated and b in _allocated
		var path := (a in _route or b in _route) and (a in _route or a in _allocated) and (b in _route or b in _allocated)
		var width := clampf(_zoom*3.5,1.2,5.0)
		draw_line(start_point,end_point,INK,width+3,true)
		draw_line(start_point,end_point,MINT if active else (GOLD if path else Color("#68867b")),width,true)
	for id in _positions:
		var p := _screen(_positions[id])
		if viewport_rect.grow(100).has_point(p): _gem(id,p)
	if _zoom >= .6:
		for region in _regions:
			if region > 7: continue
			var pos := _screen(Vector2(0,-835).rotated((region-4)*PI/4.0))
			draw_string(Style.Jade.DISPLAY,pos-Vector2(126,0),_disciplines[region],HORIZONTAL_ALIGNMENT_CENTER,252,17,GOLD)

func _gem(id: String, p: Vector2) -> void:
	var node: Dictionary = _nodes[id]
	var kind: String = node.kind
	var radius := maxf(2.4,float(RADII.get(kind,16))*_zoom)
	var tone := Color(HUES[(node.region-1)%HUES.size()])
	var active := id in _allocated
	var color := MINT if active else (GOLD if id in _route else (LILAC if id in _planned else tone))
	var heavy := kind in ["raíz","maestría","clave"]
	var width := clampf(radius*.11,1.1,3.0)
	draw_circle(p,radius+width,INK,true,-1,true)
	draw_circle(p,radius,Color("#174c3e") if active else tone.darkened(.83),true,-1,true)
	draw_arc(p,radius,0,TAU,32,color,width,true)
	if heavy: draw_arc(p,radius*.79,0,TAU,32,GOLD,width*.65,true)
	if id==_target or id==_focus or id==_hover:
		draw_arc(p,radius+width+3,0,TAU,36,Color.WHITE if id==_focus else GOLD,1.6,true)
	if id in _planned:
		draw_circle(p+Vector2(.7,-.7)*radius,maxf(radius*.26,2.3),LILAC)
	if radius<5: return
	if active:
		_rune(p,radius,[[-.45,0],[-.12,.34],[.45,-.33]],MINT,width)
	elif kind=="menor":
		draw_circle(p,radius*.36,color,true,-1,true)
	elif kind=="engarce":
		draw_arc(p,radius*.51,0,TAU,6,color,width,true)
	elif kind=="raíz":
		_rune(p,radius,[[-.5,-.18],[-.32,.32],[.32,.32],[.5,-.18],[.2,.04],[0,-.46],[-.2,.04],[-.5,-.18]],color,width)
	elif kind=="clave":
		_rune(p,radius,[[0,.56],[0,.02],[-.26,-.26],[0,-.53],[.26,-.26],[0,.02]],color,width)
		_rune(p,radius,[[0,.36],[.26,.36]],color,width)
	elif kind=="especialización":
		_rune(p,radius,[[-.48,.3],[0,-.5],[.48,.3],[-.48,.3]],color,width)
	else:
		_rune(p,radius,[[0,-.57],[.5,0],[0,.57],[-.5,0],[0,-.57]],color,width)
		if kind=="maestría": draw_circle(p,radius*.17,GOLD)

func _rune(p: Vector2, radius: float, points: Array, color: Color, width: float) -> void:
	var line := PackedVector2Array()
	for pair in points: line.append(p+Vector2(pair[0],pair[1])*radius)
	draw_polyline(line,color,width,true)
