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
const DungeonPilot=preload("res://scripts/integration/world_v2_dungeon_pilot.gd")
const DungeonMap=preload("res://scripts/world/dungeon_minimap.gd")
const ContractBoard=preload("res://scripts/activities/contract_board.gd")
const ContractPanel=preload("res://scripts/ui/world_v2_contract_panel.gd")
var _contracts:ContractBoard
var _contract_panel:ContractPanel
var _contract_button:Button
var _contract_status:Label
var _dungeon:DungeonPilot
var _dungeon_map:DungeonMap
var _return_region:Dictionary={}
var _dungeon_results:Dictionary={}
var _dungeon_prompt:Label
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
	_dungeon_prompt=Label.new()
	stack.add_child(_dungeon_prompt)
	_contract_button=Button.new()
	_contract_button.text="Tablero de contratos"
	_contract_button.pressed.connect(_toggle_contracts)
	stack.add_child(_contract_button)
	_contract_status=Label.new()
	stack.add_child(_contract_status)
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
	_contract_panel=ContractPanel.new()
	_map.get_parent().add_child(_contract_panel)
	_contract_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_contract_panel.offset_left=-240
	_contract_panel.offset_right=240
	_contract_panel.offset_top=-180
	_contract_panel.accept_requested.connect(_accept_contract)
	_contract_panel.close_requested.connect(_close_contracts)
	_refresh_contracts()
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
	if is_instance_valid(_dungeon):
		remove_child(_dungeon)
		_dungeon.queue_free()
		_dungeon=null
		_clear_dungeon_map()
	_return_region.clear()
	_dungeon_results.clear()
	_close_contracts()
	var previous:=_view
	super._load_region()
	if not is_instance_valid(_view) or _view==previous:return
	_population=null
	_journey=null
	_events=null
	_contracts=null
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
	_contracts=ContractBoard.new()
	if not _contracts.configure(int(projection.layout.seed),"pilot/"+str(projection.layout.seed),level):_contracts=null
	pop.defeat_recorded.connect(_record_contract_defeat)
	_refresh_contracts()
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
	pop.defeat_recorded.connect(_record_contract_defeat)
	_refresh_contracts()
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

func _entrance_site()->Dictionary:
	if not is_instance_valid(_view) or not is_instance_valid(_journey):return {}
	# Regional caves/mines already use ordinary gates. Only the existing
	# ornamental ruins threshold is explicitly enabled in this pilot.
	var zone:=_journey.current()
	if not zone.begins_with("r"):return {}
	for site in _view.projection_snapshot().sitePlacements:
		if site.kind=="entrance" and not _dungeon_results.has(site.siteId):return site
	return {}

func _near_dungeon()->Dictionary:
	var site:=_entrance_site()
	if site.is_empty() or not is_instance_valid(_actor) or _actor.global_position.distance_squared_to(_view.position_for(site))>2.0*2.0:return {}
	return site

func _hub_contracts_available()->bool:
	var p:=_actor as Player
	return is_instance_valid(_contracts) and is_instance_valid(_view) and is_instance_valid(_journey) and _journey.current().begins_with("hub/") and _view.context().zoneId==_journey.current() and not is_instance_valid(_dungeon) and p!=null and p.active and p.health.alive()

func _toggle_contracts()->void:
	if not is_instance_valid(_contract_panel):return
	if _contract_panel.visible:
		_close_contracts()
	elif _hub_contracts_available():
		_contract_panel.refresh(_contracts.snapshot(),true)
		_contract_panel.show()
		var p:=_actor as Player
		p.inventory_open=true

func _close_contracts()->void:
	if not is_instance_valid(_contract_panel) or not _contract_panel.visible:return
	_contract_panel.hide()
	var p:=_actor as Player
	if p!=null:
		p.inventory_open=false
		p.block_menu_click=true

func _accept_contract(id:String)->bool:
	if not _hub_contracts_available() or not is_instance_valid(_contract_panel) or not _contract_panel.visible or not _contracts.accept(id):return false
	_refresh_contracts()
	return true

func _record_contract_defeat(event:Dictionary)->void:
	if is_instance_valid(_contracts) and _contracts.record_defeat(event):_refresh_contracts()

func _refresh_contracts()->void:
	if not is_instance_valid(_contract_button):return
	var available:=_hub_contracts_available()
	_contract_button.visible=available
	if not available:_close_contracts()
	var snapshot:Dictionary=_contracts.snapshot() if is_instance_valid(_contracts) else {}
	if is_instance_valid(_contract_panel):_contract_panel.refresh(snapshot,available)
	var goals:Dictionary={}
	for offer in snapshot.get("offers",[]):goals[offer.id]=offer
	var lines:Array[String]=[]
	for entry in snapshot.get("active",[]):
		var offer:Dictionary=goals[entry.id]
		lines.append("%s %d/%d"%[offer.target,entry.progress,offer.goal])
	_contract_status.text="" if lines.is_empty() else "Contratos: "+" · ".join(lines)

func _busy(p:Player)->bool:
	return not p.active or not p.health.alive() or p.inventory_open or p.attack_timer>0 or p.skill_timer>0 or p.dodge_timer>0

func _enter_dungeon()->bool:
	var p:=_actor as Player
	if p==null or _busy(p) or is_instance_valid(_dungeon) or not is_instance_valid(_population):return false
	var site:=_near_dungeon()
	if site.is_empty():return false
	var ctx:=_view.context()
	var next:=DungeonPilot.new()
	var seed:=int(ctx.seed)^0xD093
	var run_id:="pilot-dungeon/"+str(site.siteId)+"/"+str(seed)
	if not next.configure(seed,int(ctx.level),int(ctx.difficultyIndex),run_id,p,_battle):
		next.free()
		return false
	_return_region={"zone":ctx.zoneId,"siteId":site.siteId,"position":p.global_position,"defeated":_population.defeated_ids(),"survivors":_population.survivor_states()}
	if is_instance_valid(_events):_events.leave()
	p.clear_basic_flights()
	if is_instance_valid(_map):
		_explored_regions[ctx.zoneId]=_map.explored()
		_map.hide()
	remove_child(_view)
	_view.queue_free()
	_view=null
	_population=null
	_dungeon=next
	_dungeon.defeat_recorded.connect(_record_contract_defeat)
	add_child(next)
	_refresh_contracts()
	p.global_position=next.entrance()
	p.velocity=Vector3.ZERO
	_dungeon_map=DungeonMap.new()
	_map.get_parent().add_child(_dungeon_map)
	_dungeon_map.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_dungeon_map.offset_left=-236
	_dungeon_map.offset_right=-16
	_dungeon_map.offset_top=16
	_dungeon_map.offset_bottom=236
	_dungeon_map.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_dungeon_map.configure(next.layout_snapshot())
	_status.text="Expedición subterránea · temporal"
	_update_camera()
	return true

func _clear_dungeon_map()->void:
	if is_instance_valid(_dungeon_map):_dungeon_map.queue_free()
	_dungeon_map=null
	if is_instance_valid(_map):_map.show()

func _return_dungeon()->bool:
	var p:=_actor as Player
	if p==null or _busy(p) or not is_instance_valid(_dungeon) or not is_instance_valid(_journey) or _return_region.get("zone")!=_journey.current():return false
	var action:=_dungeon.interaction()
	if action not in ["complete","abandon"]:return false
	var next:=View.new()
	if not next.configure_v2(_journey.layout_for(_return_region.zone)):
		next.free()
		return false
	add_child(next)
	var pop:=Population.new()
	if not pop.configure(next,p,_battle,_return_region.defeated,_return_region.survivors) or not next.walkable(next.cell_at(_return_region.position)):
		pop.free()
		remove_child(next)
		next.queue_free()
		return false
	if not _dungeon.finish(action):
		pop.free()
		remove_child(next)
		next.queue_free()
		return false
	_dungeon_results[_return_region.siteId]="completed" if action=="complete" else "abandoned"
	p.clear_basic_flights()
	remove_child(_dungeon)
	_dungeon.queue_free()
	_dungeon=null
	_view=next
	_population=pop
	_view.add_child(pop)
	p.global_position=_return_region.position
	p.velocity=Vector3.ZERO
	_return_region.clear()
	if is_instance_valid(_events):_events.bind(_view,pop,p)
	pop.defeat_recorded.connect(_record_contract_defeat)
	_refresh_contracts()
	pop.tick()
	_view.set_member_preview(_markers.button_pressed)
	_clear_dungeon_map()
	_configure_map()
	_status.text="Expedición terminada · "+str(_journey.current())
	_update_camera()
	return true

func _tick_dungeon()->void:
	var p:=_actor as Player
	if p==null:return
	p.inventory_open=(is_instance_valid(_contract_panel) and _contract_panel.visible) or get_viewport().gui_get_focus_owner() is LineEdit
	if is_instance_valid(_contract_panel) and _contract_panel.visible and Input.is_action_just_pressed("close_menu"):_close_contracts()
	if get_viewport().gui_get_hovered_control()!=null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):p.block_menu_click=true
	if not p.inventory_open and Input.is_action_just_pressed("interact") and _return_dungeon():return
	var s:=_dungeon.snapshot()
	_combat_status.text="Vida %d/%d · Amenazas restantes %d"%[p.health.current,p.health.maximum,s.remaining]
	_travel_prompt.text=""
	_event_status.text=""
	var action:=_dungeon.interaction()
	_dungeon_prompt.text={"complete":"E · Completar y regresar","abandon":"E · Abandonar y regresar","locked":"Salida sellada · derrotá todas las amenazas"}.get(action,"Explorá la mazmorra")
	if not p.health.alive():_dungeon_prompt.text="Derrota · cargá una región para reiniciar"
	if is_instance_valid(_dungeon_map):_dungeon_map.update_marker(_dungeon.cell_at(p.global_position),s.exitUnlocked)
	_update_camera()

func _physics_process(delta:float)->void:
	if is_instance_valid(_dungeon):
		_tick_dungeon()
		return
	if not is_instance_valid(_view):return
	var p:=_actor as Player
	if p==null:
		super._physics_process(delta)
		return
	p.inventory_open=(is_instance_valid(_contract_panel) and _contract_panel.visible) or get_viewport().gui_get_focus_owner() is LineEdit
	if is_instance_valid(_contract_panel) and _contract_panel.visible and Input.is_action_just_pressed("close_menu"):_close_contracts()
	if get_viewport().gui_get_hovered_control()!=null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):p.block_menu_click=true
	if not p.inventory_open and Input.is_action_just_pressed("interact"):
		if not _travel_gate():
			if _enter_dungeon():return
			if is_instance_valid(_events):_events.start()
	if is_instance_valid(_dungeon_prompt):_dungeon_prompt.text="E · Entrar en expedición subterránea" if not _near_dungeon().is_empty() else ""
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
