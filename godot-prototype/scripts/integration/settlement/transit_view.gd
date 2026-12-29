extends VBoxContainer
## View only: all reachability and application live in Arena.
const C=preload("transit_catalog.gd")
const Style=preload("res://scripts/ui/obsidian/menu.gd")

class Atlas extends Control:
	signal picked(id:String)
	const POINTS=[Vector2(.5,.12),Vector2(.5,.37),Vector2(.16,.37),Vector2(.17,.75),Vector2(.50,.75),Vector2(.83,.75),Vector2(.84,.37)]
	const LINKS=[[0,1],[1,2],[1,3],[1,4],[1,5],[1,6]]
	var nodes:Array[Button]=[]
	var rows:Array=[]
	func _ready()->void:
		custom_minimum_size=Vector2(0,235)
		size_flags_vertical=Control.SIZE_EXPAND_FILL
		resized.connect(_arrange)
		for i in range(7):
			var b:=Button.new()
			b.clip_text=true
			b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			b.pressed.connect(func():if i<rows.size():picked.emit(rows[i].id))
			add_child(b)
			nodes.append(b)
		_arrange()
	func render(data:Array,selected:String)->void:
		rows=data
		for i in range(nodes.size()):
			var b:=nodes[i]
			b.visible=i<rows.size()
			if not b.visible:continue
			var row:Dictionary=rows[i]
			b.text=row.name+"\n"+("Aquí" if row.here else ("Activado" if row.unlocked else "Sin descubrir"))
			b.tooltip_text=row.name+" · "+row.reason
			b.add_theme_color_override("font_color",Style.GOOD if row.allowed else (Style.INK if row.unlocked else Style.MUTED))
			b.add_theme_stylebox_override("normal",Style.box(Style.CARD,Style.ACCENT if row.id==selected else Style.BORDER,2,2))
		queue_redraw()
	func _arrange()->void:
		var w:=minf(216.,size.x*.30)
		var h:=minf(59.,size.y*.22)
		for i in range(nodes.size()):
			nodes[i].size=Vector2(w,h)
			nodes[i].position=POINTS[i]*size-Vector2(w,h)*.5
		queue_redraw()
	func _draw()->void:
		for pair in LINKS:
			var a:Vector2=POINTS[pair[0]]*size
			var b:Vector2=POINTS[pair[1]]*size
			draw_line(a,b,Style.BORDER,2,true)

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

func _ready()->void:
	_context=Style.label(self,"",Style.ACCENT,16)
	var bar:=HBoxContainer.new()
	add_child(bar)
	for i in range(5):act.add_item("Acto %d · %s"%[i+1,C.TERRITORIES[i]],i)
	act.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bar.add_child(act)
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

func refresh()->void:
	if not snapshot.is_valid():return
	_model=snapshot.call()
	_regions.visible=_model.get("allStops",false)
	_regions.set_pressed_no_signal(false)
	act.select(clampi(int(_model.get("act",0)),0,4))
	_selected=""
	_render()

func _render()->void:
	_context.text="Ubicación: "+str(_model.get("location",""))+" · "+str(_model.get("notice",""))
	var regions:=_regions.button_pressed and _regions.visible
	_caption.text="Regiones del acto · llegada a la entrada o piedra principal" if regions else ("Pueblos y refugios · activá Regiones para ver otras zonas" if _regions.visible else "Red de pueblos y refugios · esquema de conexiones")
	var filtered:Array=[]
	_rows.clear()
	for row in _model.get("stops",[]):
		if row.act!=act.selected:continue
		if row.kind!="field" and (row.kind=="region")!=regions:continue
		filtered.append(row)
		_rows.add_item(row.name+(" · Aquí" if row.here else (" · Activo" if row.unlocked else " · Cerrado")))
		_rows.set_item_metadata(_rows.item_count-1,row.id)
		if row.id==_selected:_rows.select(_rows.item_count-1)
	_atlas.render(filtered,_selected)
	_detail.text="Seleccioná una región." if regions else "Seleccioná un pueblo, refugio o piedra."
	_go.disabled=true
	for row in filtered:
		if row.id==_selected:
			_detail.text=row.name+" · "+row.reason
			_go.disabled=not row.allowed
			break

func _pick(id:String)->void:
	_selected=id
	_render()

func _dispatch()->void:
	if _go.disabled or not request.is_valid():return
	var answer:Dictionary=request.call({"revision":_model.get("revision",-1),"id":_selected})
	if not answer.get("ok",false):_detail.text=answer.get("message","Viaje rechazado.")
