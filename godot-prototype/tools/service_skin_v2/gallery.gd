extends Control
## Visual fixture only, never creates gameplay actions or accesses inventory.
const ServiceSkin=preload("res://scripts/presentation_v2/service_skin/service_skin.gd")
const PAGES=[
	["Mercader",["Comprar","Vender","Recomprar"],["buy","sell","buyback"]],
	["Herrero",["Fabricar","Reciclar","Mejorar"],["craft","salvage","upgrade"]],
	["Joyero",["Engarzar","Combinar","Extraer","Añadir hueco"],["insert","combine","remove","socket"]],
	["Alijo",["Alijo"],["stash"]],
	["Cubo",["Cubo"],["cube"]]]
var skin:=ServiceSkin.new()
var scale_factor:=1.0
var pages:Array[Button]=[]
var tabs:Array[Button]=[]
var _operations:HBoxContainer
var _heading:Label
var _detail:Label
func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	skin.warmup()
	theme=skin.theme(scale_factor)
	var backdrop:=ColorRect.new()
	backdrop.color=Color("#100e0d")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var margin:=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,16)
	add_child(margin)
	var panel:=PanelContainer.new()
	margin.add_child(panel)
	var body:=VBoxContainer.new()
	panel.add_child(body)
	var title:=Label.new()
	title.text="EDRAN • Talleres del refugio — maqueta aislada"
	title.add_theme_font_size_override("font_size",roundi(24*scale_factor))
	body.add_child(title)
	var nav:=HBoxContainer.new()
	body.add_child(nav)
	var group:=ButtonGroup.new()
	for i in range(PAGES.size()):
		var b:=Button.new()
		b.text=PAGES[i][0]
		b.toggle_mode=true
		b.button_group=group
		b.custom_minimum_size.y=44*scale_factor
		b.size_flags_horizontal=SIZE_EXPAND_FILL
		b.pressed.connect(show_page.bind(i))
		nav.add_child(b)
		pages.append(b)
	_operations=HBoxContainer.new()
	body.add_child(_operations)
	var columns:=HBoxContainer.new()
	columns.size_flags_vertical=SIZE_EXPAND_FILL
	body.add_child(columns)
	var list:=PanelContainer.new()
	list.size_flags_horizontal=SIZE_EXPAND_FILL
	columns.add_child(list)
	var list_body:=VBoxContainer.new()
	list.add_child(list_body)
	_heading=Label.new()
	list_body.add_child(_heading)
	var grid:=GridContainer.new()
	grid.columns=3
	list_body.add_child(grid)
	for i in range(9):
		var cell:=Button.new()
		cell.custom_minimum_size=Vector2(108,64)*scale_factor
		cell.text="Muestra %d"%(i+1)
		cell.icon=skin.icon("rarity_%d"%(i%6))
		cell.expand_icon=true
		cell.disabled=i==8
		cell.pressed.connect(_select.bind(i))
		grid.add_child(cell)
	var right:=PanelContainer.new()
	right.size_flags_horizontal=SIZE_EXPAND_FILL
	columns.add_child(right)
	var details:=VBoxContainer.new()
	right.add_child(details)
	_detail=Label.new()
	_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_detail)
	for id in ["gold","dust","weapon","armor","jewelry","universal"]:
		var row:=HBoxContainer.new()
		details.add_child(row)
		var icon:=TextureRect.new()
		icon.texture=skin.icon(id)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.custom_minimum_size=Vector2(24,24)*scale_factor
		row.add_child(icon)
		var label:=Label.new()
		label.text={"gold":"Oro","dust":"Polvo","weapon":"Catalizador arma","armor":"Catalizador armadura","jewelry":"Catalizador joyería","universal":"Catalizador universal"}[id]+" — sin cotización"
		row.add_child(label)
	var blocked:=Button.new()
	blocked.text="Protegido • operación no disponible"
	blocked.icon=skin.icon("protected")
	blocked.disabled=true
	blocked.custom_minimum_size.y=44*scale_factor
	details.add_child(blocked)
	var note:=Label.new()
	note.text="Demostración visual. Sin compra, venta, receta, traslado ni coste real."
	body.add_child(note)
	show_page(0)
	pages[0].grab_focus()
func show_page(index:int)->void:
	if index<0 or index>=PAGES.size(): return
	for b in tabs:
		_operations.remove_child(b)
		b.queue_free()
	tabs.clear()
	pages[index].set_pressed_no_signal(true)
	_heading.text=PAGES[index][0]+" • catálogo de muestra"
	_detail.text="Elegí una muestra. La autoridad real no está conectada."
	var group:=ButtonGroup.new()
	for i in range(PAGES[index][1].size()):
		var b:=Button.new()
		b.text=PAGES[index][1][i]
		b.icon=skin.icon(PAGES[index][2][i])
		b.expand_icon=true
		b.toggle_mode=true
		b.button_group=group
		b.custom_minimum_size.y=44*scale_factor
		b.size_flags_horizontal=SIZE_EXPAND_FILL
		b.pressed.connect(_operation.bind(b.text))
		_operations.add_child(b)
		tabs.append(b)
	tabs[0].set_pressed_no_signal(true)
func _operation(value:String)->void:
	_detail.text=value+" • vista de muestra, sin ejecutar"
func _select(index:int)->void:
	_detail.text="Muestra %d • sin precio ni acción real"%(index+1)
