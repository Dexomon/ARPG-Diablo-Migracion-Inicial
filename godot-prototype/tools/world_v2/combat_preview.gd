extends "res://tools/world_v2/physical_preview.gd"
## Optional combat sandbox, separate from Arena and every account checkpoint.
const Player=preload("res://scripts/player.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Inputs=preload("res://scripts/input_actions.gd")
const CombatBridge=preload("res://scripts/integration/combat_bridge.gd")
const BalanceBridge=preload("res://scripts/progression/balance_bridge.gd")
const Progression=preload("res://scripts/progression/progression.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const ExplorerMap=preload("res://scripts/ui/world_v2_explorer_map.gd")
const RegionalEvents=preload("res://scripts/integration/world_v2_regional_events.gd")
var _events:RegionalEvents
var _event_status:Label
var _map:ExplorerMap
var _explored_regions:Dictionary={}
var _journey:Journey
var _travel_prompt:Label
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
	_travel_prompt=Label.new()
	stack.add_child(_travel_prompt)
	_event_status=Label.new()
	stack.add_child(_event_status)
	_markers.button_pressed=false
	if is_instance_valid(_view):_view.set_member_preview(false)
	var hint:=Label.new()
	hint.text="WASD · F/click ataque · 1/2 habilidad · Q cura · Espacio esquiva · E viajar"
	stack.add_child(hint)
	var back:=Button.new()
	back.text="Volver al menú principal"
	back.pressed.connect(_return_to_title)
	stack.add_child(back)
	_map=ExplorerMap.new()
	stack.get_parent().get_parent().add_child(_map)
	_configure_map()

func _configure_map()->void:
	if not is_instance_valid(_map) or not is_instance_valid(_view) or not is_instance_valid(_actor):return
	var ctx:=_view.context()
	var allowed:Array=[]
	if is_instance_valid(_journey):
		for row in _regions:
			if _journey.allows(row.id):allowed.append(row.id)
	var name_text:=str(ctx.zoneId)
	for row in _regions:
		if row.id==ctx.zoneId:
			name_text=row.name
			break
	if _map.configure(_view.projection_snapshot(),_explored_regions.get(ctx.zoneId,{}),allowed,name_text):
		_map.update_marker(_view.cell_at(_actor.global_position))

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
	_journey=null
	_events=null
	_explored_regions.clear()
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
	_journey=Journey.new()
	if not _journey.configure(projection.layout.zoneId,projection.layout.seed,level,projection.layout.difficultyIndex):_journey=null
	_events=RegionalEvents.new()
	_events.bind(_view,pop,p)
	pop.tick()
	_view.set_member_preview(_markers.button_pressed)
	_configure_map()
	_update_camera()

func _travel_gate()->bool:
	var p:=_actor as Player
	if p==null or not is_instance_valid(_journey) or not is_instance_valid(_population) or not p.active or p.inventory_open or p.attack_timer>0 or p.skill_timer>0 or p.dodge_timer>0:return false
	var q:=_journey.quote(_view,p)
	if q.is_empty():return false
	var next:=View.new()
	if not next.configure_v2(_journey.layout_for(q.to),q.from):
		next.free()
		return false
	add_child(next)
	var pop:=Population.new()
	if not pop.configure(next,p,_battle,_journey.defeated_for(q.to),_journey.survivors_for(q.to)):
		pop.free()
		remove_child(next)
		next.queue_free()
		return false
	if not _journey.commit(q,_view,p,_population,next,pop):
		pop.free()
		remove_child(next)
		next.queue_free()
		return false
	# No physics frame between prepare and swap. Same player and progression.
	p.clear_basic_flights()
	if is_instance_valid(_events):_events.leave()
	if is_instance_valid(_map):_explored_regions[q.from]=_map.explored()
	remove_child(_view)
	_view.queue_free()
	_view=next
	_population=pop
	_view.add_child(pop)
	p.global_position=_view.arrival_position()
	p.velocity=Vector3.ZERO
	if is_instance_valid(_events):_events.bind(_view,pop,p)
	pop.tick()
	_view.set_member_preview(_markers.button_pressed)
	for i in range(_regions.size()):
		if _regions[i].id==q.to:
			_choice.select(i)
			break
	_status.text="%s · %d × %d m · Viaje confirmado"%[str(_regions[_choice.selected].name),int(_view.dimensions_m().x),int(_view.dimensions_m().y)]
	_configure_map()
	_update_camera()
	return true

func _physics_process(delta:float)->void:
	if not is_instance_valid(_view):return
	var p:=_actor as Player
	if p==null:
		super._physics_process(delta)
		return
	p.inventory_open=get_viewport().gui_get_focus_owner() is LineEdit
	if get_viewport().gui_get_hovered_control()!=null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):p.block_menu_click=true
	if not p.inventory_open and Input.is_action_just_pressed("interact"):
		if not _travel_gate() and is_instance_valid(_events):_events.start()
	if is_instance_valid(_events) and not get_tree().paused:
		_events.advance(delta)
		if is_instance_valid(_event_status):_event_status.text=_events.caption()
	if is_instance_valid(_map):
		_map.update_marker(_view.cell_at(p.global_position))
		if not p.inventory_open and Input.is_action_just_pressed("local_map"):_map.toggle_overview()
	if is_instance_valid(_travel_prompt):
		var gate:=_view.gate_near(p.global_position)
		var dest:=str(gate.get("toZone",""))
		_travel_prompt.text="" if dest.is_empty() else ("E · Viajar a "+dest if is_instance_valid(_journey) and _journey.allows(dest) else "Frontera o nivel no disponible")
	_update_camera()
	_status_left-=delta
	if _status_left<=0.0 and is_instance_valid(_combat_status) and is_instance_valid(_population):
		_status_left=.20
		var info:=_population.inspection()
		_combat_status.text="Nv %d · Vida %d/%d · Activos %d · Dormidos %d · Pendientes %d · Bajas %d"%[p.progression.snapshot().level,p.health.current,p.health.maximum,info.active,info.dormant,info.pending,info.dead]
		if not p.health.alive():_combat_status.text+=" · Cargá otra vez para reiniciar."
