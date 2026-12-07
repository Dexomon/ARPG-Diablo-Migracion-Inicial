extends Control
## Technical atlas coordinates are A's presentation proposal, not game rules.
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
signal selected(id: String)
const CELL := Vector2(310,286)
const KINDS := {"raíz":"R","menor":"•","notable":"N","especialización":"E","engarce":"J","maestría":"M","clave":"K"}
var details_provider
var _graph: Dictionary = {}
var _nodes: Dictionary = {}
var _positions: Dictionary = {}
var _buttons: Dictionary = {}
var _regions: Dictionary = {}
var _disciplines: Dictionary = {}
var _state: Dictionary = {}
var _target := ""
var _route: Array = []

func configure(graph: Dictionary) -> void:
	_graph = graph.duplicate(true)
	custom_minimum_size = CELL*Vector2(3,3)
	for node in _graph.nodes: _nodes[node.id] = node
	for region in _graph.regions:
		var index: int = region.id-1
		var top := Vector2(index%3,index/3)*CELL
		_regions[region.id] = top
		var ids: Array = region.nodeIds.duplicate()
		ids.sort_custom(func(a,b): return _order(a) < _order(b))
		_disciplines[region.id] = _nodes[ids[0]].discipline
		for i in range(ids.size()):
			var id: String = ids[i]
			var row := i/5
			var col := i%5 if row%2==0 else 4-i%5
			var pos := top+Vector2(40+col*57,70+row*57)
			_positions[id] = pos
			var n: Dictionary = _nodes[id]
			var b := Button.new()
			b.text = KINDS.get(n.kind,"?") if n.has("root") else KINDS.get(n.kind,"?")
			b.tooltip_text = n.label+" · "+n.kind+" · "+str(n.cost)+" punto(s)"
			b.position = pos-Vector2(24,24)
			b.size = Vector2(48,48)
			b.toggle_mode = true
			b.add_theme_font_size_override("font_size",13)
			b.pressed.connect(func(): selected.emit(id))
			add_child(b)
			_buttons[id] = b
	queue_redraw()

func _order(id: String) -> int:
	return 0 if id.begins_with("raiz-") else int(id.split("-")[-1])

func update_state(state: Dictionary, target: String, route: Array) -> void:
	_state = state.duplicate(true)
	_target = target
	_route = route.duplicate()
	var root: String = _graph.roots.get(state.get("cls"),"")
	for id in _buttons:
		var node: Dictionary = _nodes[id]
		var button: Button = _buttons[id]
		var tint := Color("#2a343e")
		if id == root or id in state.allocated: tint = Color("#355f50")
		elif id in route: tint = Color("#695a38")
		elif id in state.plan: tint = Color("#433961")
		elif node.has("root"): tint = Color("#252929")
		button.set_pressed_no_signal(id == target)
		var glyph:String=KINDS.get(node.kind,"?")
		button.text=("✓ " if id==root or id in state.allocated else ("★ " if id in state.plan else ""))+glyph
		button.tooltip_text="%s · %s · %d puntos\n%s"%[node.label,node.kind,node.cost,"Asignado" if id==root or id in state.allocated else ("Objetivo" if id in state.plan else "No asignado")]
		if details_provider!=null:
			var info:Dictionary=details_provider.describe(id)
			if not info.is_empty():button.tooltip_text+="\n"+info.effects+"\n"+info.requirement
		button.add_theme_stylebox_override("normal",Style.box(tint,Style.ACCENT if id == target else Style.BORDER,2,2 if id == target else 1))
		button.add_theme_stylebox_override("pressed",Style.box(tint,Style.ACCENT,2,2))
	queue_redraw()

func _draw() -> void:
	if _graph.is_empty(): return
	draw_rect(Rect2(Vector2.ZERO,custom_minimum_size),Color("#10191f"))
	for region in _regions:
		var pos: Vector2 = _regions[region]
		draw_rect(Rect2(pos+Vector2(4,4),CELL-Vector2(8,8)),Color("#253039"))
		draw_rect(Rect2(pos+Vector2(4,4),CELL-Vector2(8,8)),Style.BORDER,false,1)
		draw_string(ThemeDB.fallback_font,pos+Vector2(16,26),_disciplines[region],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Style.ACCENT)
	for edge in _graph.edges:
		var a: String = edge[0]
		var b: String = edge[1]
		var root: String = _graph.roots.get(_state.get("cls"),"")
		var allocated: Array = _state.get("allocated",[])
		var active := (a == root or a in allocated) and (b == root or b in allocated)
		var path := (a in _route or b in _route) and (a in _route or a in allocated or a == root) and (b in _route or b in allocated or b == root)
		draw_line(_positions[a],_positions[b],Style.GOOD if active else (Style.ACCENT if path else Color("#75828b")),3 if active or path else 1.5,true)
