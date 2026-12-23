extends Control
## Only mounted in the normal arena. Every action is consumed by the original
## gameplay owner. The artwork doubles as the hit geometry, in viewport units.
const Pad = preload("res://scripts/integration_c/encargo_touch_input.gd")
const Face = preload("res://assets/edran_obsidian_c/LiberationSans-Bold.ttf")
const Strike = preload("res://assets/edran_obsidian_c/hud/strike.svg")
const Elixir = preload("res://assets/edran_obsidian_c/hud/elixir.svg")
const Edge := Color("d7ac6b")
const Mint := Color("9be9cc")
const Paper := Color("ffedd0")
const Ink := Color("091b1af2")
const Press := Color("225c51f5")
const LABELS := {"inventory":"Bolsa","skills_menu":"Grimorio","close_menu":"Menú",
	"world_map":"Viajar","back":"Volver","refuge":"Refugio"}
var pad := Pad.new()
var _game
var _hud
var _last_mode := ""
var _refresh := 0.0
var _restore_back := false
var _mouse_test := false

static func enabled() -> bool:
	return OS.has_feature("android") or "--touch-controls" in OS.get_cmdline_user_args()

func mount(game) -> void:
	_game = game
	_hud = game.hud
	game.player.touch_pad = pad
	var overlay := CanvasLayer.new()
	overlay.layer = 100
	overlay.name = "MobileControls"
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	game.add_child(overlay)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_resize)
	_mouse_test = not OS.has_feature("android")
	_hud._legacy_action.hide()
	_hud.touch_layout = true
	_hud.menu_button.hide()
	_hud.return_button.hide()
	_hud._interaction_panel.modulate.a = 0
	_hud.notice.offset_left = -208
	_hud.notice.offset_right = 208
	_hud._ground_loot.offset_left = -208
	_hud._ground_loot.offset_right = 208
	if OS.has_feature("android"):
		_restore_back = get_tree().quit_on_go_back
		get_tree().quit_on_go_back = false
	_resize()

func _resize() -> void:
	pad.layout(Rect2(Vector2.ZERO,size))
	queue_redraw()

func _exit_tree() -> void:
	pad.reset()
	if OS.has_feature("android"):
		get_tree().quit_on_go_back = _restore_back

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		pad.reset()
		queue_redraw()
	elif what==NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree() and _mode()!="off":
		pad.begin(-2,"close_menu",Vector2.ZERO,Time.get_ticks_msec())
		pad.finish(-2)

func _mode() -> String:
	if not is_instance_valid(_game) or not is_instance_valid(_game.player) or _game._transitioning or _game._exiting or not _game.player.health.alive():
		return "off"
	if _game.player.inventory_open: return "menu"
	if get_tree().paused: return "off"
	if is_instance_valid(_game._village): return "village"
	if _game.in_refuge or _game.interior_view!=null: return "town"
	return "field"

func _buttons(mode: String) -> Array:
	if mode=="off": return []
	if mode=="menu": return ["back"]
	var result := ["move","close_menu","interact"]
	if _game.calibrated and not _game.admin_training: result.append("world_map")
	if mode=="village":
		result.append("refuge")
		return result
	result.append("inventory")
	if _game.skill_panel!=null: result.append("skills_menu")
	if mode=="field":
		if _hud.return_available: result.append("refuge")
		result.append_array(["attack","heal","dodge"])
		result.append_array(Pad.SKILLS if _game.player.skill_runtime!=null else Pad.SKILLS.slice(0,2))
	return result

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_finger(event.index,event.position,event.pressed,event.canceled)
	elif event is InputEventScreenDrag:
		_drag(event.index,event.position)
	elif _mouse_test and event.device!=InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			_finger(-1,event.position,event.pressed,false)
		elif event is InputEventMouseMotion and pad.contacts.has(-1):
			_drag(-1,event.position)

func _drag(index: int, point: Vector2) -> void:
	if not pad.contacts.has(index): return
	pad.drag(index,point)
	get_viewport().set_input_as_handled()
	queue_redraw()

func _finger(index: int, point: Vector2, down: bool, canceled: bool) -> void:
	if canceled or not down:
		if not pad.contacts.has(index): return
		pad.finish(index,canceled)
	else:
		var mode := _mode()
		if mode=="off": return
		var key := pad.hit(point,_buttons(mode))
		if key=="back": key="close_menu"
		if key.is_empty() and mode!="menu" and _hud._interaction_panel.visible and _prompt_rect().has_point(point):
			key="interact"
		if key.is_empty() and mode in ["town","field"]:
			if _hud.quest_label.get_parent().get_parent().get_global_rect().has_point(point) and _game.campaign_panel!=null:
				key = "campaign_journal"
			elif _hud.label.get_parent().get_parent().get_global_rect().has_point(point):
				key = "hud_details"
		if key.is_empty() and mode=="field":
			var map = _game.region_map
			if _vitals_rect().has_point(point): return
			if is_instance_valid(map) and map.visible and map.get_global_rect().has_point(point):
				key = "local_map"
			else:
				pad.aim_point = point
				pad.aim_until = Time.get_ticks_msec()+2500
				_game.player.clear_cursor_target()
				return
		if key.is_empty(): return
		pad.begin(index,key,point,Time.get_ticks_msec())
	get_viewport().set_input_as_handled()
	queue_redraw()

func _process(delta: float) -> void:
	var mode := _mode()
	if mode!=_last_mode:
		if mode=="off": pad.reset()
		_last_mode = mode
		_refresh = 0
	_refresh -= delta
	if _refresh<=0:
		_refresh = .08
		queue_redraw()

func _label(rect: Rect2, caption: String, px: int, tint: Color = Paper) -> void:
	var height := maxi(11,roundi(px*pad.scale))
	var baseline := rect.get_center().y+(Face.get_ascent(height)-Face.get_descent(height))*.5
	draw_string(Face,Vector2(rect.position.x,baseline),caption,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,height,tint)

func _panel(rect: Rect2, pressed: bool = false) -> void:
	draw_rect(rect,Press if pressed else Ink)
	draw_rect(rect,Mint if pressed else Edge,false,1.6)
	for p in [rect.position,rect.end]:
		draw_circle(p,2.7,Edge,true,-1,true)

func _dial(center: Vector2, radius: float, pressed: bool) -> void:
	draw_circle(center,radius,Press if pressed else Ink,true,-1,true)
	draw_arc(center,radius,0,TAU,48,Mint if pressed else Edge,2.4,true)
	draw_arc(center,radius-5,0,TAU,48,Color("58756a"),1.1,true)

func _stick() -> void:
	var radius := pad.scale*Pad.STICK_RADIUS
	var center := pad.base
	draw_circle(center,radius,Color("071c1caa"),true,-1,true)
	draw_arc(center,radius,0,TAU,64,Mint if pad.sprint else Edge,2.2,true)
	for i in 8:
		var axis := Vector2.from_angle(TAU*i/8.0)
		draw_line(center+axis*radius*.8,center+axis*radius*.96,Edge,3,true)
	var thumb := center+pad.axis*radius*.73
	_dial(thumb,radius*.42,pad.held("move"))
	draw_circle(thumb,radius*.19,Mint if pad.sprint else Edge,true,-1,true)

func _prompt_rect() -> Rect2:
	return Rect2(Vector2(size.x*.5-210*pad.scale,size.y-250*pad.scale),Vector2(420,53)*pad.scale)

func _combat(key: String, rect: Rect2) -> void:
	var center := rect.get_center()
	var radius := rect.size.x*.5
	var active := pad.held(key)
	_dial(center,radius,active)
	var texture: Texture2D
	var caption := ""
	var factor := 1.0
	if key=="interact":
		_label(rect,"Usar",23,Mint if _hud._interaction_panel.visible else Paper)
		return
	if key=="dodge":
		_label(rect,"Esquiva",19,Mint if _game.player.stamina>=_game.player.DODGE_COST else Edge)
		return
	if key=="attack":
		texture = Strike
		caption = "Ataque"
		factor = _hud._skill_cooldown[0].value
	elif key=="heal":
		texture = Elixir
		caption = "Poción" if _game.player.potion_cooldown<=0 else "%ds"%ceili(_game.player.potion_cooldown)
		factor = _hud._skill_cooldown[7].value
	else:
		var slot := Pad.SKILLS.find(key)+1
		texture = _hud._icons[slot].texture
		caption = _hud._skill_status[slot].text
		if " · " in caption: caption = caption.get_slice(" · ",1)
		caption = caption.replace("Sin recurso","Coste").replace("Pendiente","Pronto").replace("Volver ","↩ ").replace("Recarga ","")
		if caption.is_empty(): caption = str(slot)
		factor = _hud._skill_cooldown[slot].value
	var extent := Vector2.ONE*radius*1.04
	if texture!=null:
		draw_texture_rect(texture,Rect2(center-extent*.5+Vector2.UP*radius*.21,extent),false)
	if factor<1:
		draw_arc(center,radius-3,-PI*.5,TAU*(1.0-factor)-PI*.5,36,Color("e58359"),4,true)
	_label(Rect2(center+Vector2(-radius*.92,radius*.12),Vector2(radius*1.84,radius*.72)),caption,15 if caption.length()>6 else 18)

func _vitals_rect() -> Rect2:
	return Rect2(Vector2(size.x*.5-210*pad.scale,size.y-115*pad.scale),Vector2(420,96)*pad.scale)

func _vitals() -> void:
	var rect := _vitals_rect()
	_panel(rect)
	var bars := [_hud.health_bar,_hud._resource_bar,_hud.stamina_bar,_hud.xp_bar]
	var colors := [Color("b84146"),Color("317c9c"),Color("ca9e53"),Mint]
	for i in bars.size():
		var bar: ProgressBar = bars[i]
		var line := Rect2(rect.position+Vector2(10,[8,36,66,80][i])*pad.scale,Vector2(400,23 if i<2 else 7)*pad.scale)
		draw_rect(line,Color("223a34"))
		draw_rect(Rect2(line.position,Vector2(line.size.x*bar.ratio,line.size.y)),colors[i])
		if i<2: _label(line,_hud._life.text if i==0 else _hud._resource.text,16)

func _draw() -> void:
	var mode := _mode()
	if mode=="off" or pad.scale<=0: return
	if mode=="field" and Time.get_ticks_msec()<=pad.aim_until:
		draw_arc(pad.aim_point,17*pad.scale,0,TAU,28,Ink,5,true)
		draw_arc(pad.aim_point,17*pad.scale,0,TAU,28,Mint,2,true)
		draw_circle(pad.aim_point,3*pad.scale,Mint)
	if mode!="menu":
		_stick()
		_vitals()
		if _hud._interaction_panel.visible:
			_panel(_prompt_rect(),pad.held("interact"))
			_label(_prompt_rect().grow(-5),_hud._interaction_text.text,17)
	for key in _buttons(mode):
		if key=="move": continue
		var rect: Rect2 = pad.buttons[key]
		if LABELS.has(key):
			_panel(rect,pad.held(key))
			var caption: String = LABELS[key]
			if key=="refuge":
				caption="Camino" if mode=="village" else ("Cancelar" if _game._return_time>0 else "Refugio")
			_label(rect,caption,19)
		else:
			_combat(key,rect)
