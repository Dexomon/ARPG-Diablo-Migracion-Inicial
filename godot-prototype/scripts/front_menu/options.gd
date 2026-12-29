extends Control
signal action_requested(request:Dictionary)
const Style=preload("../ui/obsidian/menu.gd")
const Settings=preload("../ui/menu_settings.gd")
const GraphicsPanel=preload("../ui/graphics_panel.gd")
const PAGES:=["options","help","credits"]
var model:Dictionary={}
var draft:Dictionary={}
var panel:=PanelContainer.new()
var stack:=VBoxContainer.new()
var title:=Label.new()
var tabs:=TabContainer.new()
var foot:=HBoxContainer.new()
var note:=Label.new()
var operation:=""
var sent_revision:=-1
var volume:=HSlider.new()
var volume_label:=Label.new()
var fullscreen:=CheckBox.new()
var admin:=Button.new()
var maps := Button.new()
var world_v2:=Button.new()
var apply:=Button.new()
var defaults:=Button.new()
var back:=Button.new()
var confirm:=Button.new()
var cancel:=Button.new()

func _ready()->void:
	Style.Jade.mount(panel,18,true)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=24
	panel.offset_right=-24
	panel.offset_top=18
	panel.offset_bottom=-18
	panel.add_child(stack)
	stack.add_child(title)
	Style.Jade.plaque(title,32)
	Style.Jade.action(apply)
	Style.Jade.close(back)
	foot.alignment=BoxContainer.ALIGNMENT_CENTER
	stack.add_child(tabs)
	tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(note)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(foot)
	_button(back,"Volver",_back)
	_button(defaults,"Restaurar valores",_defaults)
	_button(apply,"Aplicar",_ask.bind("apply_options"))
	_button(cancel,"Cancelar",_dismiss)
	_button(confirm,"Confirmar",_send)
	volume.min_value=0
	volume.max_value=100
	volume.step=1
	volume.custom_minimum_size=Vector2(220,32)
	volume.focus_mode=Control.FOCUS_ALL
	volume.value_changed.connect(_volume_changed)
	fullscreen.text="Pantalla completa"
	fullscreen.toggled.connect(_fullscreen_changed)
	maps.text = "Admin · Mapas y niveles"
	maps.pressed.connect(_ask.bind("admin_maps"))
	admin.text="Admin · Partida normal…"
	admin.pressed.connect(_ask.bind("admin"))
	world_v2.text="Probar World V2 (temporal)…"
	world_v2.pressed.connect(_ask.bind("world_v2"))
	_render()

func _button(b:Button,text:String,fn:Callable)->void:
	foot.add_child(b)
	b.text=text
	b.pressed.connect(fn)

func configure(v:Dictionary)->bool:
	return refresh(v)

func refresh(v:Dictionary)->bool:
	if not model.is_empty() and v.get("revision") is int and v.revision<model.revision:return false
	var applied:bool=sent_revision==model.get("revision",-2) and v.get("status")=="ready" and v.get("page")=="options" and draft==v.get("options")
	var valid:=_valid(v)
	model=v.duplicate(true) if valid else {}
	draft.clear()
	if valid:
		for key in ["master","fullscreen","graphics"]:
			if _cap(key):draft[key]=model.options[key]
	operation=""
	if is_node_ready():
		_render()
		if applied and valid:note.text="Opciones guardadas en este dispositivo."
	return valid

func _valid(v:Dictionary)->bool:
	if not v.get("revision") is int or v.revision<0 or v.get("page") not in PAGES or not v.get("options") is Dictionary or not v.get("capabilities") is Dictionary or v.get("status") not in ["ready","loading","disabled","error"]:return false
	if v.has("errorMessage") and (not v.errorMessage is String or v.errorMessage.length()>200):return false
	for key in ["master","fullscreen","admin","worldV2","graphics"]:
		if not v.capabilities.get(key,false) is bool:return false
	if v.capabilities.get("graphics",false) and not Settings.valid_visual(v.options.get("graphics")):return false
	if v.capabilities.get("master",false):
		var value:Variant=v.options.get("master")
		if not value is int or value<0 or value>100:return false
	return not v.capabilities.get("fullscreen",false) or v.options.get("fullscreen") is bool

func _cap(key:String)->bool:
	return model.get("capabilities",{}).get(key,false)==true

func _ready_for_edits()->bool:
	return model.get("page")=="options" and model.get("status")=="ready" and model.revision!=sent_revision

func _section(text:String)->VBoxContainer:
	var scroll:=ScrollContainer.new()
	scroll.name=text.replace("/"," · ")
	scroll.follow_focus=true
	tabs.add_child(scroll)
	var box:=VBoxContainer.new()
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	return box

func _label(parent:Control,text:String)->void:
	var label:=Label.new()
	label.text=text
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)

func _render()->void:
	var previous_tab:=tabs.current_tab
	for control in [volume,volume_label,fullscreen,admin,world_v2,maps]:
		if control.get_parent():control.get_parent().remove_child(control)
	for child in tabs.get_children():
		tabs.remove_child(child)
		child.queue_free()
	var page:String=model.get("page","options")
	title.text={"options":"Opciones","help":"Cómo jugar","credits":"Créditos"}[page]
	if page=="options":
		var sound:=_section("Sonido")
		sound.add_child(volume_label)
		sound.add_child(volume)
		volume.editable=_ready_for_edits() and _cap("master")
		volume.set_value_no_signal(draft.get("master",0))
		volume.visible=_cap("master")
		_volume_caption()
		_label(sound,"Música, ambiente y efectos por separado · No disponible")
		var display:=_section("Pantalla e interfaz")
		display.add_child(fullscreen)
		fullscreen.disabled=not _ready_for_edits() or not _cap("fullscreen")
		fullscreen.set_pressed_no_signal(draft.get("fullscreen",false))
		fullscreen.text="Pantalla completa" if _cap("fullscreen") else "Pantalla completa · No disponible"
		_label(display,"Escala de interfaz · No disponible")
		if _cap("graphics"):
			var graphics:=GraphicsPanel.new()
			_section("Gráficos").add_child(graphics)
			graphics.build(draft.graphics,_ready_for_edits(),Style)
			graphics.edited.connect(_graphics_changed)
		var controls:=_section("Controles")
		_label(controls,"Reasignación de teclas y configuración del mando · No disponible")
		var access:=_section("Accesibilidad")
		_label(access,"Movimiento reducido · No disponible")
		if _cap("graphics"):_label(access,"En Gráficos podés reducir los destellos de habilidades y el resplandor.")
		if _cap("admin") or _cap("worldV2"):
			var tools:=_section("Administración")
			if _cap("admin") and _cap("worldV2"): tools.add_child(maps)
			if _cap("admin"):tools.add_child(admin)
			if _cap("worldV2"):
				_label(tools,"World V2 · prueba mapas y combate sin cargar personajes ni guardar progreso.")
				tools.add_child(world_v2)
	elif page=="help":
		_label(_section("Combate"),"WASD  Moverte     Shift  Correr\nEspacio  Esquivar     F o clic izquierdo  Atacar\n1–6  Habilidades     Q  Poción")
		_label(_section("Exploración"),"E  Interactuar o recoger botín\nG  Mapa del mundo     Tab  Mapa local\nJ  Diario de campaña")
		_label(_section("Personaje"),"I  Inventario     K  Habilidades\nL  Atlas     P  Paragon\nEsc  Cerrar el menú")
	else:
		_label(_section("Edran"),"Proyecto Edran\nIlustración del Refugio, emblema y letras de portada creados para Edran.")
	if previous_tab>=0 and previous_tab<tabs.get_tab_count():tabs.current_tab=previous_tab
	note.text={"error":model.get("errorMessage","La autoridad rechazó la operación."),"loading":"Cargando…","disabled":"No disponible"}.get(model.get("status","disabled"),"")
	_footer()
	if is_visible_in_tree():back.grab_focus()

func _volume_caption()->void:
	volume_label.text="Volumen maestro · %d%%" % draft.master if draft.has("master") else "Volumen maestro · No disponible"

func _volume_changed(value:float)->void:
	if _ready_for_edits() and _cap("master") and operation.is_empty():
		draft.master=int(value)
		_volume_caption()
		_footer()

func _graphics_changed(values:Dictionary)->void:
	if _ready_for_edits() and _cap("graphics") and operation.is_empty():
		draft.graphics=values
		_footer()

func _fullscreen_changed(value:bool)->void:
	if _ready_for_edits() and _cap("fullscreen") and operation.is_empty():
		draft.fullscreen=value
		_footer()

func _footer()->void:
	var editing:bool=model.get("page")=="options" and operation.is_empty()
	for b in [apply,defaults]:b.visible=editing
	apply.disabled=not _ready_for_edits() or draft.is_empty()
	if not apply.disabled:
		apply.disabled=true
		for key in draft:
			if draft[key]!=model.options[key]:apply.disabled=false
	defaults.disabled=not _ready_for_edits() or draft.is_empty()
	maps.disabled=not _ready_for_edits()
	admin.disabled=not _ready_for_edits()
	world_v2.disabled=not _ready_for_edits() or not _cap("worldV2")
	tabs.visible=operation.is_empty()
	back.visible=operation.is_empty()
	confirm.visible=not operation.is_empty()
	cancel.visible=not operation.is_empty()

func _defaults()->void:
	if not _ready_for_edits() or not operation.is_empty():return
	if draft.has("graphics"):draft.graphics=Settings.visual_defaults()
	if draft.has("master"):draft.master=Settings.DEFAULTS.volume
	if draft.has("fullscreen"):draft.fullscreen=Settings.DEFAULTS.fullscreen
	_render()
	if not apply.disabled:_ask("apply_options")

func _ask(kind:String)->void:
	if not _ready_for_edits() or not operation.is_empty():return
	if kind not in ["admin","admin_maps","world_v2","apply_options"]:return
	if kind=="admin_maps" and not (_cap("admin") and _cap("worldV2")):return
	if kind=="admin" and not _cap("admin"):return
	if kind=="world_v2" and not _cap("worldV2"):return
	if kind=="apply_options" and apply.disabled:return
	operation=kind
	match kind:
		"admin_maps":note.text="¿Probar los cinco actos con un personaje temporal? No se cargan ni se guardan partidas."
		"admin":note.text="¿Entrar con tu personaje y abrir Admin en la partida normal? Las modificaciones de prueba no se guardan."
		"world_v2":note.text="¿Abrir World V2? No se cargarán personajes ni se guardará el progreso."
		_:note.text="¿Aplicar y guardar estos ajustes en este dispositivo?"
	_footer()
	cancel.grab_focus()

func _dismiss()->void:
	var previous:=operation
	operation=""
	note.text=""
	_footer()
	if previous=="admin_maps":maps.grab_focus()
	elif previous=="admin":admin.grab_focus()
	elif previous=="world_v2":world_v2.grab_focus()
	elif not apply.disabled:apply.grab_focus()
	else:back.grab_focus()

func _send()->void:
	if not _ready_for_edits() or operation.is_empty():return
	var request:={"kind":operation,"revision":model.revision}
	if operation=="apply_options":request.values=draft.duplicate(true)
	sent_revision=model.revision
	operation=""
	note.text="Esperando respuesta…"
	_footer()
	back.grab_focus()
	action_requested.emit(request)

func _back()->void:
	if not operation.is_empty():_dismiss()
	elif not model.is_empty():
		action_requested.emit({"kind":"back","revision":model.revision})

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel") and is_visible_in_tree():
		var viewport := get_viewport()
		if viewport == null: return
		viewport.set_input_as_handled()
		_back()

func _exit_tree()->void:
	for control in [volume,volume_label,fullscreen,admin,world_v2,maps]:
		if not control.get_parent():control.free()
