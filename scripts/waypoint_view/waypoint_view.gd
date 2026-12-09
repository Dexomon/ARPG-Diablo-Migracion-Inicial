extends Control
## No runtime calls, save I/O, simulated success, or local timer.
signal action_requested(intent: Dictionary)
signal close_requested
const Model := preload("res://scripts/waypoint_core/destinations.gd")
const Catalog := preload("res://scripts/waypoint_core/catalog.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
const Graph := preload("route_graph.gd")
const BG := Color("#111b23")
const PANEL := Color("#1c2933")
const INK := Color("#f0ece0")
const MUTED := Color("#b4c6ce")
const GOLD := Color("#e5bf7d")
var _model:Dictionary={}
var _rows:Dictionary={}
var _selected:="waypoint/town"
var _act:=0
var _pending:=""
var _sent_revision:=-1
var _character:=""
var _max_revision:=-1
var _built:=false
var _graph:Control
var _scroll:ScrollContainer
var _buttons:Dictionary={}
var _act_choice:OptionButton
var _context:Label
var _count:Label
var _detail:Label
var _status:Label
var _travel:Button
var _return:Button
var _cancel:Button

func _style(fill:Color,border:Color,radius:int=6)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=fill;s.border_color=border
	s.set_border_width_all(1);s.set_corner_radius_all(radius)
	s.content_margin_left=8;s.content_margin_right=8;s.content_margin_top=4;s.content_margin_bottom=4
	return s

func _theme()->Theme:
	var t:=Theme.new()
	t.default_font_size=16
	t.set_color("font_color","Label",INK)
	for kind in ["Button","OptionButton"]:
		t.set_color("font_color",kind,INK)
		t.set_color("font_hover_color",kind,INK)
		t.set_color("font_pressed_color",kind,INK)
		t.set_color("font_disabled_color",kind,Color("#83909a"))
		t.set_stylebox("normal",kind,_style(Color("#233640"),Color("#526973")))
		t.set_stylebox("hover",kind,_style(Color("#354f59"),GOLD))
		t.set_stylebox("pressed",kind,_style(Color("#48533e"),GOLD))
		t.set_stylebox("disabled",kind,_style(Color("#202830"),Color("#3d4951")))
		var f:=_style(Color.TRANSPARENT,GOLD);f.set_border_width_all(2)
		t.set_stylebox("focus",kind,f)
	return t

func _label(parent:Node,id:String,value:String,size_px:int=16,color:Color=INK)->Label:
	var l:=Label.new();l.name=id;l.text=value
	l.add_theme_font_size_override("font_size",size_px);l.add_theme_color_override("font_color",color)
	parent.add_child(l);return l

func _button(parent:Node,id:String,value:String,cb:Callable)->Button:
	var b:=Button.new();b.name=id;b.text=value;b.custom_minimum_size.y=34
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(cb);parent.add_child(b);return b

func _panel(parent:Node,id:String)->VBoxContainer:
	var panel:=PanelContainer.new();panel.name=id
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",_style(PANEL,Color("#435965")))
	parent.add_child(panel)
	var box:=VBoxContainer.new();box.add_theme_constant_override("separation",6)
	panel.add_child(box);return box

func _ready()->void:
	_build()
	_render()

func _build()->void:
	if _built:return
	_built=true
	theme=_theme()
	var background:=ColorRect.new();background.color=BG;background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(background);background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin:=MarginContainer.new();margin.name="Layout";add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,16)
	var main:=VBoxContainer.new();main.add_theme_constant_override("separation",8);margin.add_child(main)
	var header:=HBoxContainer.new();main.add_child(header)
	var heading:=_label(header,"Title","PIEDRAS DE TRÁNSITO  /  EDRAN",24,GOLD);heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_button(header,"Close","Cerrar",func()->void:close_requested.emit())
	_context=_label(main,"Context","",15,MUTED)
	_context.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var body:=HBoxContainer.new();body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",10);main.add_child(body)
	var left:=_panel(body,"Atlas")
	var lh:=HBoxContainer.new();left.add_child(lh)
	var title:=_label(lh,"MapTitle","Atlas de rutas",18,GOLD);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_act_choice=OptionButton.new();_act_choice.name="Act"
	for i in range(5): _act_choice.add_item("Acto "+str(i+1),i)
	lh.add_child(_act_choice);_act_choice.item_selected.connect(_choose_act)
	_graph=Graph.new();_graph.name="RouteGraph";_graph.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_graph.custom_minimum_size=Vector2(360,174);left.add_child(_graph);_graph.waypoint_selected.connect(select_waypoint)
	var legend:=_label(left,"Legend","Rutas de puertas • No indica distancia real.",14,MUTED)
	legend.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var right:=_panel(body,"Directory")
	_count=_label(right,"Count","",18,GOLD)
	_scroll=ScrollContainer.new();_scroll.name="DestinationScroll";_scroll.follow_focus=true
	_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size=Vector2(330,90);right.add_child(_scroll)
	var list:=VBoxContainer.new();list.name="Rows";list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",4);_scroll.add_child(list)
	for m in Catalog.list_waypoints():
		var b:=_button(list,"Row_"+m.zoneId,m.zoneName,select_waypoint.bind(m.id))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT;b.toggle_mode=true;b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		_buttons[m.id]=b
	var footer:=_panel(main,"Actions");footer.get_parent().size_flags_vertical=Control.SIZE_FILL
	_detail=_label(footer,"Selection","",16,INK);_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_detail.custom_minimum_size.y=42
	_status=_label(footer,"Status","",15,MUTED);_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y=40
	var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",8);footer.add_child(actions)
	_travel=_button(actions,"Travel","Viajar",_request.bind("travel"));_travel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_return=_button(actions,"Return","Regresar al Refugio",_request.bind("return"));_return.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_cancel=_button(actions,"Cancel","Cancelar",_abort);_cancel.size_flags_horizontal=Control.SIZE_EXPAND_FILL

## One binding per view. On character change create a new view.
func configure(authority:Dictionary)->bool:
	if _character!="":return false
	var candidate:=Model.project(authority)
	if candidate.is_empty():return false
	_character=candidate.characterId
	_max_revision=candidate.revision
	var here:=Catalog.for_zone(candidate.currentZone)
	if not here.is_empty():
		_selected=here.id;_act=maxi(0,here.actIndex)
	_accept(candidate)
	return true

## An invalid/stale snapshot immediately disables all actions; fresh revision can recover.
func refresh(authority:Dictionary)->bool:
	if _character=="":return false
	var candidate:=Model.project(authority)
	if candidate.is_empty() or candidate.characterId!=_character or candidate.revision<_max_revision:
		_accept({});return false
	if candidate.revision==_max_revision:
		# Same revision cannot change permissions. Recreate only after a newer authoritative revision.
		if _model.is_empty():return false
		var previous:=_model.duplicate(true);var next:=candidate.duplicate(true)
		previous.erase("channelRemainingMs");next.erase("channelRemainingMs")
		if previous!=next or candidate.channelRemainingMs>_model.channelRemainingMs:
			_accept({});return false
		if candidate.channelRemainingMs!=_model.channelRemainingMs:
			_model.channelRemainingMs=candidate.channelRemainingMs
			if _built:_render()
		return true
	_max_revision=candidate.revision
	_accept(candidate)
	return true

func _accept(candidate:Dictionary)->void:
	_model=candidate;_pending="";_rows={}
	for row in candidate.get("destinations",[]): _rows[row.waypoint.id]=row
	if _built:_render()

func _choose_act(index:int)->void:
	_act=clampi(index,0,4);_pending=""
	_render()

func select_waypoint(id:String)->void:
	if not _rows.has(id):return
	_selected=id;_pending=""
	_act=maxi(0,_rows[id].waypoint.actIndex) if id!="waypoint/town" else _act
	if _built:
		_render()
		_scroll.ensure_control_visible(_buttons[id])

func _render()->void:
	var valid:=not _model.is_empty()
	var waiting:bool=valid and _sent_revision==_model.revision
	var current_name:String=World.display_name(_model.get("currentZone",""))
	_context.text=("Ubicación: "+current_name+"   •   "+("Transportador en contacto" if _model.atWaypointId!="" else "Sin contacto")) if valid else "Sin datos de autoridad válidos."
	_act_choice.select(_act)
	var unlocked:=0
	var supported:=0
	for meta in Catalog.list_waypoints():
		if not meta.destinationSupported: continue
		supported+=1
		if _rows.get(meta.id,{}).get("unlocked",false): unlocked+=1
	for id in _buttons:
		var b:Button=_buttons[id];var r:Dictionary=_rows.get(id,{})
		b.disabled=r.is_empty()
		if r.is_empty():b.text=World.display_name(Catalog.get_waypoint(id).zoneId)+"  |  Sin datos"
		else:
			var state:="Sin tránsito" if not r.waypoint.destinationSupported else ("Disponible" if r.allowed else ("Activado" if r.unlocked else ("Inactivo" if r.discovered else "Bloqueado")))
			b.text=World.display_name(r.waypoint.zoneId)+"  |  "+state
			b.tooltip_text=r.reason if not r.allowed else "Disponible para confirmar viaje"
		b.set_pressed_no_signal(id==_selected)
	_count.text="Piedras habilitadas: %d / %d activadas"%[unlocked,supported]
	_graph.render(_act,_rows,_selected)
	var row:Dictionary=_rows.get(_selected,{})
	_detail.text="Elegí un destino." if row.is_empty() else World.display_name(row.waypoint.zoneId)+" — "+("Disponible para viajar." if row.allowed else row.reason)
	_travel.disabled=not valid or waiting or not row.get("allowed",false) or _pending=="return"
	_return.disabled=not valid or waiting or not _model.get("returnAllowed",false) or _pending=="travel"
	_cancel.disabled=_pending==""
	_travel.text="Confirmar viaje" if _pending=="travel" else "Viajar al destino"
	_return.text="Confirmar regreso" if _pending=="return" else "Regresar al Refugio"
	_return.tooltip_text=_model.get("returnReason","Sin autorización")
	if not valid:_status.text="Esperando información válida del juego."
	elif _model.channelState=="channeling":
		_status.text="Regreso en canalización • %.1f s restantes"%(_model.channelRemainingMs/1000.0)
	elif waiting:_status.text="Intención enviada. Esperando confirmación del juego."
	elif _pending!="":_status.text="Confirmá la intención o cancelá. No se efectuó ningún traslado."
	elif _model.channelState=="cancelled":_status.text=_model.channelReason
	elif _model.inCombat:_status.text="Combate activo: viaje y regreso bloqueados."
	elif not _model.returnAllowed:_status.text="Regreso: "+_model.returnReason
	else:_status.text="Regreso rápido disponible; requiere canalización segura."

func _abort()->void:
	_pending="";_render()

func _request(kind:String)->void:
	if _model.is_empty() or _sent_revision==_model.revision:return
	var row:Dictionary=_rows.get(_selected,{})
	if kind=="travel" and not row.get("allowed",false):return
	if kind=="return" and not _model.returnAllowed:return
	if kind not in ["travel","return"] or (_pending!="" and _pending!=kind):return
	if _pending!=kind:
		_pending=kind;_render();return
	var target:String=_selected if kind=="travel" else Catalog.HUB_ID
	var intent:={"kind":kind,"characterId":_character,"revision":_model.revision,"waypointId":target,"zoneId":Catalog.get_waypoint(target).zoneId}
	_sent_revision=_model.revision;_pending="";_render()
	# No code after signal: the consumer may synchronously remove the view.
	action_requested.emit(intent)
