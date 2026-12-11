extends PanelContainer
## Read-only normalized boards. No quote, allocation, assignment or unlock authority.
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const ROOT="res://assets/edran_progression_art_v2/"
const BOARDS=["cube","paragon","atlas"]
const STATES={"locked":"Bloqueado","available":"Disponible","assigned":"Asignado","active":"Activo","inactive":"Inactivo","unknown":"Sin confirmar"}
const KINDS=["weapon","armor","jewelry","ofensiva","defensiva","utilidad","dominio","menor","notable","especializacion","engarce","maestria","clave","raiz"]
const ZOOMS=[0.75,1.0,1.25,1.5]
var _access:=Access.new()
var _model:Dictionary={}
var _board:="cube"
var _selected:=""
var _zoom:=1.0
var _cache:Dictionary={}
var _tabs:OptionButton
var _search:LineEdit
var _summary:Label
var _scroll:ScrollContainer
var _canvas:Control
var _detail:Label
var _buttons:Dictionary={}
static func _text(v:Variant,cap:int)->bool:
	return v is String and not v.strip_edges().is_empty() and v.length()<=cap and not v.contains("\n")
static func validate(m:Dictionary)->bool:
	if m.get("confirmed")!=true or not m.get("fixture") is bool or not m.get("revision") is int or m.revision<0 or not m.get("boards") is Array or m.boards.size()>3: return false
	var boards:Dictionary={}
	for b in m.boards:
		if not b is Dictionary or b.get("id") not in BOARDS or boards.has(b.id) or not _text(b.get("title"),100) or not _text(b.get("summary"),240) or not b.get("nodes") is Array or b.nodes.size()>256 or not b.get("edges") is Array or b.edges.size()>1024: return false
		boards[b.id]=true
		var ids:Dictionary={}
		for n in b.nodes:
			if not n is Dictionary or not _text(n.get("id"),128) or ids.has(n.id) or not _text(n.get("label"),180) or n.get("kind") not in KINDS or not STATES.has(n.get("status")) or not _text(n.get("detail"),1200) or not n.get("position") is Vector2 or not n.position.is_finite() or minf(n.position.x,n.position.y)<0 or maxf(n.position.x,n.position.y)>4096: return false
			ids[n.id]=true
		var edges:Dictionary={}
		for e in b.edges:
			if not e is Array or e.size()!=2 or not e[0] is String or not e[1] is String or not ids.has(e[0]) or not ids.has(e[1]) or e[0]==e[1]: return false
			var sorted:Array=e.duplicate()
			sorted.sort()
			var key:=JSON.stringify(sorted)
			if edges.has(key): return false
			edges[key]=true
	return true
func _ready()->void:
	theme=_access.service_theme()
	var frame:=VBoxContainer.new()
	add_child(frame)
	var header:=HBoxContainer.new()
	frame.add_child(header)
	_tabs=OptionButton.new()
	for t in ["Cubo","Paragon","Atlas"]: _tabs.add_item(t)
	header.add_child(_tabs)
	_tabs.item_selected.connect(func(i:int): choose(BOARDS[i]))
	_search=LineEdit.new()
	_search.placeholder_text="Buscar nodo o poder"
	_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(_search)
	_search.text_changed.connect(func(_s:String): _render())
	var zoom:=OptionButton.new()
	for z in ZOOMS: zoom.add_item("%d%%"%int(z*100))
	zoom.select(1)
	header.add_child(zoom)
	zoom.item_selected.connect(func(i:int): set_zoom(ZOOMS[i]))
	_summary=Label.new()
	_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(_summary)
	_scroll=ScrollContainer.new()
	_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_scroll.follow_focus=true
	frame.add_child(_scroll)
	_canvas=Control.new()
	_scroll.add_child(_canvas)
	_canvas.draw.connect(_draw_edges)
	_detail=Label.new()
	_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(_detail)
	_render()
func configure(m:Dictionary)->bool:
	if not is_node_ready() or not validate(m) or m.revision<_model.get("revision",-1): return false
	_model=m.duplicate(true)
	_render()
	return true
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	if is_node_ready(): _render()
	return true
func choose(id:String)->bool:
	if id not in BOARDS or not is_node_ready(): return false
	_board=id
	_selected=""
	_tabs.select(BOARDS.find(id))
	_render()
	return true
func set_zoom(value:float)->bool:
	if value not in ZOOMS: return false
	_zoom=value
	if is_node_ready(): _render()
	return true
func _current()->Dictionary:
	for b in _model.get("boards",[]):
		if b.id==_board: return b
	return {}
func _icon(kind:String)->Texture2D:
	if not _cache.has(kind):
		var path:=ROOT+kind+".svg"
		_cache[kind]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _cache[kind]
func _render()->void:
	for child in _canvas.get_children(): child.free()
	_buttons.clear()
	var b:=_current()
	var extent:=Vector2(240,160)
	var query:=_search.text.strip_edges().to_lower()
	_summary.text=b.get("title","Sin datos confirmados")+" · "+b.get("summary","")+(" · EJEMPLO" if _model.get("fixture",false) else "")
	for n in b.get("nodes",[]):
		if not query.is_empty() and not query in (n.label+" "+n.id).to_lower(): continue
		var button:=Button.new()
		button.text=n.label+"\n"+STATES[n.status]
		button.icon=_icon(n.kind)
		button.add_theme_constant_override("icon_max_width",32)
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.tooltip_text=n.label+" · "+STATES[n.status]+"\n"+n.detail
		button.position=n.position*_zoom
		button.custom_minimum_size=Vector2(220,78)*_zoom
		_canvas.add_child(button)
		button.size=button.custom_minimum_size
		button.pressed.connect(select.bind(n.id))
		_buttons[n.id]=button
		extent=extent.max(button.position+button.size+Vector2(16,16))
	_canvas.custom_minimum_size=extent
	if not _buttons.has(_selected): _selected=""
	_show_detail()
	_canvas.queue_redraw()
func _draw_edges()->void:
	for e in _current().get("edges",[]):
		if not _buttons.has(e[0]) or not _buttons.has(e[1]): continue
		var a:Button=_buttons[e[0]]
		var b:Button=_buttons[e[1]]
		_canvas.draw_line(a.position+a.size*.5,b.position+b.size*.5,Color("#b8a27c"),2.0,true)
func select(id:String)->bool:
	if not _buttons.has(id): return false
	_selected=id
	_buttons[id].grab_focus()
	_show_detail()
	return true
func _show_detail()->void:
	_detail.text="Elegí un nodo · sólo lectura"
	for n in _current().get("nodes",[]):
		if n.id==_selected:
			_detail.text=n.label+" · "+STATES[n.status]+"\n"+n.detail
			return
func inspection()->Dictionary:
	return {"board":_board,"selected":_selected,"visibleNodes":_buttons.size(),"zoom":_zoom,"cache":_cache.size(),"revision":_model.get("revision",-1)}
func clear()->void:
	_model={}
	_selected=""
	_cache.clear()
	if is_node_ready(): _render()
static func fixture()->Dictionary:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not raw is Dictionary: return {}
	var f:Dictionary=raw.fixtures
	f.revision=int(f.revision)
	for b in f.boards:
		for n in b.nodes: n.position=Vector2(n.position[0],n.position[1])
	return f
