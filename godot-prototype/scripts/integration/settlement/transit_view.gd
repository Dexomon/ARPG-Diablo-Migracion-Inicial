extends VBoxContainer
## View only: all reachability and application live in Arena.
const C=preload("transit_catalog.gd")
const Style=preload("res://scripts/ui/obsidian/menu.gd")

const Guide = preload("res://scripts/integration_c/c136_transit_guide.gd")

class Atlas extends Control:
	const Chart = preload("res://scripts/ui/obsidian/cartography.gd")
	const MapGuide = preload("res://scripts/integration_c/c136_transit_guide.gd")
	const REGIONAL = {"f":Vector2(.5,.14),"c":Vector2(.17,.44),"h":Vector2(.83,.44),
		"l":Vector2(.335,.83),"r":Vector2(.665,.83),"m":Vector2(.125,.83),"s":Vector2(.875,.83)}
	signal picked(id:String)
	const POINTS=[Vector2(.5,.12),Vector2(.5,.37),Vector2(.16,.37),Vector2(.17,.75),Vector2(.50,.75),Vector2(.83,.75),Vector2(.84,.37)]
	const LINKS=[[0,1],[1,2],[1,3],[1,4],[1,5],[1,6]]
	var nodes:Array[Button]=[]
	var rows:Array=[]
	var _regional := false
	var _points: Array[Vector2] = []
	var _edges: Array[Vector2i] = []
	var _act := 0
	func _ready()->void:
		custom_minimum_size=Vector2(0,235)
		size_flags_vertical=Control.SIZE_EXPAND_FILL
		resized.connect(_arrange)
		for i in range(7):
			var b:=Button.new()
			b.clip_text=true
			b.toggle_mode = true
			b.add_theme_font_size_override("font_size",13)
			b.add_theme_stylebox_override("pressed",Style.box(Style.Jade.SELECTED,Style.ACCENT,2,2))
			b.add_theme_stylebox_override("hover_pressed",Style.box(Style.Jade.SELECTED,Style.INK,2,2))
			b.add_theme_stylebox_override("focus",Style.box(Color.TRANSPARENT,Style.ACCENT,2,2))
			b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			b.pressed.connect(func():if i<rows.size():picked.emit(rows[i].id))
			add_child(b)
			nodes.append(b)
		_arrange()
	func render(data:Array,selected:String,regions:bool=false)->void:
		rows = data
		_regional = regions
		_act = int(rows[0].act) if not rows.is_empty() else 0
		_points.clear()
		_edges.clear()
		if regions:
			_edges = MapGuide.regional_links(rows)
		else:
			for pair in LINKS:
				if pair[1]<rows.size(): _edges.append(Vector2i(pair[0],pair[1]))
		for i in nodes.size():
			var b := nodes[i]
			b.visible = i<rows.size()
			if not b.visible: continue
			var row: Dictionary = rows[i]
			var key := str(row.id).left(1)
			_points.append(REGIONAL[key] if regions else POINTS[i])
			var title: String = MapGuide.World.display_name(row.id,true) if regions or row.kind=="field" else row.name
			b.text = title+"\n"+MapGuide.stop(row)
			b.tooltip_text = MapGuide.describe(row)
			b.set_pressed_no_signal(row.id==selected)
			b.add_theme_color_override("font_color",Style.GOOD if row.allowed else (Style.INK if row.unlocked else Style.MUTED))
			b.add_theme_stylebox_override("normal",Style.box(Style.CARD,Style.ACCENT if row.here else Style.BORDER,2,2))
		_arrange()
	func _arrange()->void:
		var w := minf(216.0,size.x*(.20 if _regional else .30))
		var h := minf(56.0,size.y*.21)
		for i in _points.size():
			nodes[i].size = Vector2(w,h)
			nodes[i].position = _points[i]*size-nodes[i].size*.5
		queue_redraw()
	func _draw()->void:
		Chart.engrave(self,_act)
		for edge in _edges:
			var a := _points[edge.x]*size
			var b := _points[edge.y]*size
			if rows[edge.x].unlocked and rows[edge.y].unlocked:
				draw_line(a,b,Chart.TINT[_act],2,true)
			else:
				draw_dashed_line(a,b,Style.MUTED,1.5,5.0)

var snapshot:Callable
var request:Callable
var act:=OptionButton.new()
var _atlas:=Atlas.new()
var _rows:=ItemList.new()
var _selected:=""
var _model:Dictionary={}
var _caption:Label
var _regions:=CheckButton.new()
var _detail:Label
var _go:Button
var _context:Label
var _locate := Button.new()
var _sent_revision := -1

func _ready()->void:
	_context=Style.label(self,"",Style.ACCENT,16)
	var bar:=HBoxContainer.new()
	add_child(bar)
	for i in range(5):act.add_item("Acto %d · %s"%[i+1,C.TERRITORIES[i]],i)
	act.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bar.add_child(act)
	_locate.text = "Mi ubicación"
	_locate.tooltip_text = "Mostrar tu destino actual sin iniciar un viaje"
	_locate.pressed.connect(_locate_here)
	bar.add_child(_locate)
	_regions.text="Regiones"
	_regions.tooltip_text="Alterná entre la red de pueblos y las siete regiones del acto."
	_regions.visible=false
	bar.add_child(_regions)
	_regions.toggled.connect(func(_on:bool):_selected="";_render())
	act.item_selected.connect(func(_i:int):_selected="";_render())
	_caption=Style.label(self,"Red de pueblos y refugios · esquema de conexiones",Style.MUTED,14)
	var content:=HBoxContainer.new()
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	add_child(content)
	_atlas.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_child(_atlas)
	_atlas.picked.connect(_pick)
	_rows.custom_minimum_size.x=245
	_rows.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_child(_rows)
	_rows.item_selected.connect(func(i:int):_pick(str(_rows.get_item_metadata(i))))
	_detail=Style.label(self,"",Style.INK,15)
	_go=Style.button(self,"Viajar",_dispatch)
	_go.disabled=true

func refresh(keep_selection:bool=false)->void:
	var previous := _selected if keep_selection else ""
	var previous_act := act.selected
	var previous_regions := _regions.button_pressed
	var fresh: Variant = snapshot.call() if snapshot.is_valid() else null
	if not fresh is Dictionary or not fresh.get("stops") is Array or not fresh.get("revision") is int:
		_model = {}
	else:
		_model = fresh.duplicate(true)
	_regions.visible=_model.get("allStops",false)
	_regions.set_pressed_no_signal(false)
	act.select(clampi(int(_model.get("act",0)),0,4))
	_selected=""
	_locate.disabled = true
	for row in _model.get("stops",[]):
		if row.here:
			_locate.disabled = false
			break
	if keep_selection and not _model.is_empty() and previous_act>=0:
		act.select(previous_act)
		_regions.set_pressed_no_signal(previous_regions and _regions.visible)
		for row in _model.stops:
			if row.id==previous and row.act==previous_act and (row.kind=="field" or (row.kind=="region")==_regions.button_pressed):
				_selected=previous
				break
		_render()
	elif not _locate.disabled:
		_locate_here()
	else:
		_render()

func _locate_here()->void:
	for row in _model.get("stops",[]):
		if not row.here: continue
		act.select(row.act)
		_regions.set_pressed_no_signal(_regions.visible and row.kind=="region")
		_pick(row.id)
		return

func _render()->void:
	_context.text="Ubicación · "+str(_model.get("location",""))+" · "+str(_model.get("notice","Sin datos de tránsito"))
	var regions:=_regions.button_pressed and _regions.visible
	_caption.text = "Admin temporal · Regiones y sus puertas" if regions else ("Admin temporal · Pueblos y refugios" if _regions.visible else "Red de pueblos y refugios")
	_caption.text += " · Continua = activada · Punteada = sin descubrir"
	var filtered:Array=[]
	_rows.clear()
	for row in _model.get("stops",[]):
		if row.act!=act.selected:continue
		if row.kind!="field" and (row.kind=="region")!=regions:continue
		filtered.append(row)
		_rows.add_item(row.name+" · "+Guide.stop(row))
		_rows.set_item_tooltip(_rows.item_count-1,Guide.describe(row))
		_rows.set_item_metadata(_rows.item_count-1,row.id)
		if row.id==_selected:_rows.select(_rows.item_count-1)
	if _rows.is_anything_selected(): _rows.ensure_current_is_visible()
	_atlas.render(filtered,_selected,regions)
	_detail.text="Seleccioná una región." if regions else "Seleccioná un pueblo, refugio o piedra."
	_detail.tooltip_text = ""
	_go.disabled=true
	for row in filtered:
		if row.id==_selected:
			_detail.text = Guide.describe(row)
			_detail.tooltip_text = _detail.text
			_go.disabled = not row.allowed or _sent_revision==_model.revision
			break

func _pick(id:String)->void:
	_selected=id
	_render()

func _dispatch()->void:
	if _go.disabled or not request.is_valid() or not is_visible_in_tree():return
	var revision: int = _model.get("revision",-1)
	if revision<0 or _sent_revision==revision: return
	_sent_revision = revision
	_go.disabled = true
	var answer: Dictionary = request.call({"revision":revision,"id":_selected})
	if not answer.get("ok",false) and is_inside_tree() and _model.get("revision")==revision:
		var previous_act := act.selected
		var was_regions := _regions.button_pressed
		refresh()
		act.select(previous_act)
		_regions.set_pressed_no_signal(was_regions and _regions.visible)
		_selected = ""
		_render()
		_detail.text = answer.get("message","Viaje rechazado.")
