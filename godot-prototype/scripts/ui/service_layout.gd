extends RefCounted
## Original Edran service skin; common layout vocabulary, not global theme.
const Base=preload("res://scripts/ui/secondary_menu_style.gd")
const ServiceSkin=preload("res://scripts/presentation_v2/service_skin/service_skin.gd")
static var _skin:ServiceSkin
static func _active()->bool:
	return "--service-skin-v2" in OS.get_cmdline_user_args()
static func _service_skin()->ServiceSkin:
	if _skin==null:
		_skin=ServiceSkin.new()
		_skin.warmup()
	return _skin
const TAB_ICONS={"Comprar":"buy","Vender":"sell","Recomprar":"buyback","Fabricar":"craft","Reciclar":"salvage","Mejorar":"upgrade","Engarzar":"insert","Combinar":"combine","Extraer":"remove","Añadir hueco":"socket"}
const GOLD=Color("#c7a36b")
const DARK=Color("#14110f")
const LEATHER=Color("#241c17")
const EDGE=Color("#69513b")
static func theme()->Theme:
	var t:=Base.theme()
	t.set_stylebox("panel","PanelContainer",Base.box(DARK,EDGE,14,2))
	t.set_stylebox("panel","ItemList",Base.box(LEATHER,EDGE,8))
	t.set_stylebox("selected","ItemList",Base.box(Color("#473626"),GOLD,4,2))
	t.set_stylebox("selected_focus","ItemList",Base.box(Color("#473626"),GOLD,4,2))
	for k in ["Button","OptionButton"]:
		t.set_stylebox("normal",k,Base.box(LEATHER,EDGE,8))
		t.set_stylebox("hover",k,Base.box(Color("#3d2e21"),GOLD,8))
		t.set_stylebox("pressed",k,Base.box(Color("#453729"),GOLD,8,2))
	t.set_constant("v_separation","ItemList",8)
	t.set_constant("h_separation","ItemList",6)
	if _active():
		var art:=_service_skin().theme()
		for type in ["Button","OptionButton","CheckButton"]:
			for state in ["normal","hover","pressed","disabled","focus"]:
				t.set_stylebox(state,type,art.get_stylebox(state,type))
		for type in ["PanelContainer","ItemList"]:
			t.set_stylebox("panel",type,art.get_stylebox("panel",type))
		for state in ["selected","selected_focus"]:
			t.set_stylebox(state,"ItemList",art.get_stylebox(state,"ItemList"))
	return t
static func tabs(parent:Control,titles:Array,changed:Callable)->Array[Button]:
	var row:=HBoxContainer.new()
	parent.add_child(row)
	var group:=ButtonGroup.new()
	var buttons:Array[Button]=[]
	for i in titles.size():
		var b:=Base.button(row,str(titles[i]),changed.bind(i))
		if _active():
			b.icon=_service_skin().icon(TAB_ICONS.get(str(titles[i]),""))
			b.add_theme_constant_override("icon_max_width",24)
		b.toggle_mode=true
		b.button_group=group
		b.set_pressed_no_signal(i==0)
		buttons.append(b)
	return buttons
static func select_tab(buttons:Array[Button],index:int)->void:
	for i in buttons.size(): buttons[i].set_pressed_no_signal(i==index)
static func grid(items:ItemList,columns:int=3,width:int=112)->void:
	items.max_columns=columns
	items.same_column_width=true
	items.fixed_column_width=width
	items.fixed_icon_size=Vector2i(48,48)
	items.icon_mode=ItemList.ICON_MODE_TOP
	items.max_text_lines=2
	items.custom_minimum_size=Vector2(columns*(width+8)+22,300)
	items.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	items.size_flags_vertical=Control.SIZE_EXPAND_FILL
	items.allow_reselect=true
