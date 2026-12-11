extends "res://tools/world_v2/physical_preview.gd"
## Optional combat sandbox, separate from Arena and every account checkpoint.
const Player=preload("res://scripts/player.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Inputs=preload("res://scripts/input_actions.gd")
const CombatBridge=preload("res://scripts/integration/combat_bridge.gd")
const BalanceBridge=preload("res://scripts/progression/balance_bridge.gd")
const Progression=preload("res://scripts/progression/progression.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
var _battle:=CombatBridge.new()
var _balance:=BalanceBridge.new()
var _population:Population
var _class_choice:OptionButton
var _combat_status:Label
var _ready_for_combat:=false
var _status_left:=0.0
var _returning:=false

func _ready()->void:
	Inputs.configure()
	_ready_for_combat=_battle.enable() and _balance.enable()
	super._ready()
	var stack:=_choice.get_parent()
	var title:=stack.get_child(0) as Label
	title.text="EDRAN · World V2 | Combate de prueba"
	_class_choice=OptionButton.new()
	for id in Classes.IDS:_class_choice.add_item(Classes.definition(id).name)
	stack.add_child(_class_choice)
	stack.move_child(_class_choice,2)
	_combat_status=Label.new()
	_combat_status.text="Sin recompensas ni guardados."
	stack.add_child(_combat_status)
	_markers.button_pressed=false
	if is_instance_valid(_view):_view.set_member_preview(false)
	var hint:=Label.new()
	hint.text="WASD · F/click ataque · 1/2 habilidad · Q cura · Espacio esquiva"
	stack.add_child(hint)
	var back:=Button.new()
	back.text="Volver al menú principal"
	back.pressed.connect(_return_to_title)
	stack.add_child(back)

func _return_to_title()->void:
	if _returning:return
	_returning=true
	ProjectSettings.set_setting("edran/title_from_game",true)
	if get_tree().change_scene_to_file("res://scenes/start_menu.tscn")!=OK:
		_returning=false
		ProjectSettings.set_setting("edran/title_from_game",false)
		_status.text="No se pudo regresar al menú."

func _load_region()->void:
	var previous:=_view
	super._load_region()
	if not is_instance_valid(_view) or _view==previous:return
	_population=null
	if not _ready_for_combat:
		_status.text+=" · Balance no disponible; combate desactivado."
		return
	var projection:=_view.projection_snapshot()
	var level:int=projection.layout.level
	var cls:String=Classes.DEFAULT if not is_instance_valid(_class_choice) else Classes.IDS[maxi(0,_class_choice.selected)]
	var p:=Player.new()
	p.character_class=cls
	p.calibrated=true
	p.combat_bridge=_battle
	p.progression=Progression.new(_balance.required)
	var total:=0.0
	for l in range(1,level):total+=_balance.required("level",l)
	if level>1 and p.progression.grant("sandbox/level",total).is_empty():
		p.free()
		_status.text+=" · Nivel de prueba rechazado."
		return
	var stats:=_balance.evaluate(cls,level,[],{},1.0)
	if stats.is_empty():
		p.free()
		_status.text+=" · Stats de prueba no disponibles."
		return
	remove_child(_actor)
	_actor.queue_free()
	_actor=p
	p.position=_view.arrival_position()
	add_child(p)
	p.stat_preview=stats
	if not p.apply_calibrated_stats(true):
		p.active=false
		_status.text+=" · Perfil de combate rechazado."
		return
	var pop:=Population.new()
	if not pop.configure(_view,p,_battle):
		pop.free()
		p.active=false
		_status.text+=" · Población rechazada."
		return
	_population=pop
	_view.add_child(pop)
	pop.tick()
	_view.set_member_preview(_markers.button_pressed)
	_update_camera()

func _physics_process(delta:float)->void:
	if not is_instance_valid(_view):return
	var p:=_actor as Player
	if p==null:
		super._physics_process(delta)
		return
	p.inventory_open=get_viewport().gui_get_focus_owner() is LineEdit
	if get_viewport().gui_get_hovered_control()!=null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):p.block_menu_click=true
	_update_camera()
	_status_left-=delta
	if _status_left<=0.0 and is_instance_valid(_combat_status) and is_instance_valid(_population):
		_status_left=.20
		var info:=_population.inspection()
		_combat_status.text="Nv %d · Vida %d/%d · Activos %d · Dormidos %d · Pendientes %d · Bajas %d"%[p.progression.snapshot().level,p.health.current,p.health.maximum,info.active,info.dormant,info.pending,info.dead]
		if not p.health.alive():_combat_status.text+=" · Cargá otra vez para reiniciar."
