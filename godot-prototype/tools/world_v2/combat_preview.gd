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
const NestedActivity=preload("res://scripts/integration/world_v2_nested_activity.gd")
const RiftPilot=preload("res://scripts/integration/world_v2_rift_pilot.gd")
const RiftProgress=preload("res://scripts/presentation_v2/v2_rift_progress_view/progress.gd")
const ActivityCatalog=preload("res://scripts/activities/activity_catalog.gd")
const PilotRewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Checkpoint=preload("res://scripts/integration/world_v2_character_checkpoint.gd")
const FullCheckpoint=preload("res://scripts/integration/world_v2_complete_checkpoint.gd")
var _new_appearance: Dictionary = {}
var checkpoint_directory:=Checkpoint.DIRECTORY
var _checkpoint:Checkpoint
var _checkpoint_allowed:=false
var _checkpoint_save:Button
var _checkpoint_resume:Button
var _checkpoint_notice:Label
var _checkpoint_confirm:ConfirmationDialog
const SkillAuthority=preload("res://scripts/integration/skill_authority.gd")
const SkillRuntime=preload("res://scripts/integration/skill_runtime.gd")
const SkillPanel=preload("res://scripts/ui/skill_panel.gd")
const SkillCatalog=preload("res://scripts/skill_core/skill_catalog.gd")
const SkillBar=preload("res://scripts/ui/world_v2_skill_bar.gd")
const Endgame=preload("res://scripts/integration/world_v2_endgame.gd")
const SeasonView=preload("res://scripts/presentation_v2/v2_season_journal_view/journal.gd")
const RebirthView=preload("res://scripts/presentation_v2/v2_rebirth_preview/preview.gd")
var _endgame:Endgame
var _journal_panel:PanelContainer
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
var _journal_button:Button
var _season_view:SeasonView
var _rebirth_view:RebirthView
var _journal_notice:Label
var _skill_mode:CheckButton
var _skill_panel:SkillPanel
var _skill_bar:SkillBar
const InventoryPanel=preload("res://scripts/loot_progression_v2/backpack.gd")
const HubServices=preload("res://scripts/loot_progression_v2/hub_services.gd")
var _services:HubServices
var _service_buttons:GridContainer
var _reward_mode:CheckButton
var _rewards:PilotRewards
var _inventory_panel:InventoryPanel
var _reward_status:Label
var _rift_progress:RiftProgress
var _rift_button:Button
var _extreme_button:Button
var _level70:CheckButton
var _torment_choice:OptionButton
var _rift_stones:=0
var _rift_serial:=0
var _rift_initial_stones:=0
var _rift_results:Dictionary={}
var _last_rift_result:Dictionary={}
const DungeonMap=preload("res://scripts/world/dungeon_minimap.gd")
const ContractBoard=preload("res://scripts/activities/contract_board.gd")
const ContractPanel=preload("res://scripts/ui/world_v2_contract_panel.gd")
var _contracts:ContractBoard
var _contract_panel:ContractPanel
var _contract_button:Button
var _contract_status:Label
var _dungeon:NestedActivity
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
var _reward_retry_left:=0.0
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
	_level70=CheckButton.new()
	_level70.text="Prueba Nv70 · dificultad (sólo Acto V)"
	stack.add_child(_level70)
	stack.move_child(_level70,3)
	_torment_choice=OptionButton.new()
	_torment_choice.add_item("Maestro (Nv70)",3)
	for tier in range(1,21):_torment_choice.add_item("Tormento %d · prueba"%tier,tier+3)
	stack.add_child(_torment_choice)
	stack.move_child(_torment_choice,4)
	_reward_mode=CheckButton.new()
	_reward_mode.text="Probar botín y XP (temporal; recargar región)"
	stack.add_child(_reward_mode)
	stack.move_child(_reward_mode,4)
	_skill_mode=CheckButton.new()
	_skill_mode.text="Probar 6 habilidades y runas (recargar región)"
	stack.add_child(_skill_mode)
	stack.move_child(_skill_mode,5)
	_reward_status=Label.new()
	stack.add_child(_reward_status)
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
	_service_buttons=GridContainer.new()
	_service_buttons.columns=3
	stack.add_child(_service_buttons)
	_journal_button=Button.new()
	_journal_button.text="Logros y temporada (temporal)"
	_journal_button.pressed.connect(_toggle_journal)
	stack.add_child(_journal_button)
	_rift_button=Button.new()
	_rift_button.text="Iniciar fisura normal (temporal)"
	_rift_button.pressed.connect(func():_start_rift(false))
	stack.add_child(_rift_button)
	_extreme_button=Button.new()
	_extreme_button.text="Iniciar fisura extrema T1 (1 piedra de prueba)"
	_extreme_button.pressed.connect(func():_start_rift(true))
	stack.add_child(_extreme_button)
	_rift_progress=RiftProgress.new()
	stack.add_child(_rift_progress)
	_contract_status=Label.new()
	stack.add_child(_contract_status)
	_checkpoint_allowed="--no-save" not in OS.get_cmdline_args() and "--no-save" not in OS.get_cmdline_user_args()
	_checkpoint=Checkpoint.new(checkpoint_directory)
	var checkpoint_actions:=HBoxContainer.new()
	stack.add_child(checkpoint_actions)
	_checkpoint_save=Button.new()
	_checkpoint_save.text="Guardar personaje V2"
	_checkpoint_save.pressed.connect(_save_character)
	checkpoint_actions.add_child(_checkpoint_save)
	_checkpoint_resume=Button.new()
	_checkpoint_resume.text="Cargar personaje V2"
	_checkpoint_resume.pressed.connect(_request_resume)
	checkpoint_actions.add_child(_checkpoint_resume)
	_checkpoint_notice=Label.new()
	_checkpoint_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_checkpoint_notice.custom_minimum_size.x=320
	_checkpoint_notice.text="Guardado V2 separado · cargar inicia una nueva expedición."
	stack.add_child(_checkpoint_notice)
	_checkpoint_confirm=ConfirmationDialog.new()
	_checkpoint_confirm.theme=Obsidian.theme(true)
	_checkpoint_confirm.title="Cargar personaje V2"
	_checkpoint_confirm.dialog_text="Se reemplazará esta expedición temporal. Se conserva el personaje guardado, pero se reinician mapas, enemigos, contratos y actividades. No se modifican los personajes de campaña."
	_checkpoint_confirm.confirmed.connect(_resume_character)
	add_child(_checkpoint_confirm)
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
	_build_journal()
	# Keep the entire QA console reachable on short displays.
	var console:=stack.get_parent() as PanelContainer
	var scroll:=ScrollContainer.new()
	scroll.follow_focus=true
	console.add_child(scroll)
	stack.reparent(scroll,false)
	var fit_console:=func():
		var room:=get_viewport().get_visible_rect().size
		scroll.custom_minimum_size=Vector2(minf(540,maxf(1,room.x-40)),maxf(1,room.y-48))
		console.reset_size()
	get_viewport().size_changed.connect(fit_console)
	fit_console.call()
	_skill_bar=SkillBar.new()
	_map.get_parent().add_child(_skill_bar)
	_skill_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_skill_bar.offset_left=-312
	_skill_bar.offset_right=312
	_skill_bar.offset_top=-86
	_skill_bar.offset_bottom=-12
	_skill_bar.hide()
	_contract_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_contract_panel.offset_left=-240
	_contract_panel.offset_right=240
	_contract_panel.offset_top=-180
	_contract_panel.accept_requested.connect(_accept_contract)
	_contract_panel.claim_requested.connect(_claim_contract)
	_contract_panel.close_requested.connect(_close_contracts)
	_refresh_contracts()
	_configure_map()
	_refresh_checkpoint_controls()

func _new_population()->Population:
	return Population.new()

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

func _checkpoint_can_save()->bool:
	var p:=_actor as Player
	if not _checkpoint_allowed or not is_instance_valid(_checkpoint) or not is_instance_valid(_rewards) or not _hub_contracts_available() or p==null or _busy(p):return false
	if _journey.combat_difficulty()>3:return false
	var ctx:=_rewards.checkpoint_context()
	return ctx.get("seed")==_view.context().seed and ctx.get("difficulty")==_journey.difficulty()

func _checkpoint_can_resume()->bool:
	if not _checkpoint_allowed or not is_instance_valid(_checkpoint) or not _checkpoint.has_files() or is_instance_valid(_dungeon):return false
	var p:=_actor as Player
	return is_instance_valid(_view) and (p==null or not p.health.alive() or not _busy(p))

func _refresh_checkpoint_controls()->void:
	if not is_instance_valid(_checkpoint_save):return
	_checkpoint_save.visible=_checkpoint_allowed
	_checkpoint_resume.visible=_checkpoint_allowed
	_checkpoint_notice.visible=_checkpoint_allowed
	_checkpoint_save.disabled=not _checkpoint_can_save()
	_checkpoint_resume.disabled=not _checkpoint_can_resume()

func _save_character()->bool:
	if not _checkpoint_can_save():return false
	_rewards.retry_pending()
	var ok:=_checkpoint.save_character(_rewards,_journey.current(),_battle)
	_checkpoint_notice.text="Personaje V2 guardado · nueva expedición al cargar." if ok else "Guardado rechazado: resolvé los recibos pendientes o revisá el checkpoint."
	_refresh_checkpoint_controls()
	return ok

func _request_resume()->void:
	if _checkpoint_can_resume():_checkpoint_confirm.popup_centered(Vector2i(520,220))

func _resume_character()->bool:
	if not _checkpoint_can_resume():return false
	var prepared:=_checkpoint.load_latest(_battle)
	if prepared.is_empty():
		_checkpoint_notice.text="No hay un checkpoint V2 válido. La expedición actual se conserva."
		return false
	return _install_prepared_checkpoint(prepared)

func _restored_appearance(cls:String, saved:Dictionary)->Dictionary:
	return saved.duplicate(true)

func _install_prepared_checkpoint(prepared:Dictionary,full:bool=false)->bool:
	var rewards:PilotRewards=prepared.rewards
	var level:int=rewards.inventory.level
	var cls:String=rewards.inventory.character_class
	var journey:Journey=prepared.journey if full else Journey.new()
	if not full and not journey.configure(prepared.hubId,prepared.seed,level,prepared.difficulty):return false
	var view:=View.new()
	if not view.configure_v2(journey.layout_for(prepared.hubId)):
		view.free()
		return false
	var contracts:ContractBoard=prepared.board if full else ContractBoard.new()
	if not full and not contracts.configure(prepared.seed,"pilot/"+str(prepared.seed),level):
		view.free()
		return false
	var events:=RegionalEvents.new()
	if full and not events.install_checkpoint(prepared.events):
		view.free()
		return false
	var journal:Endgame=prepared.journal if full else Endgame.new()
	if not full and not journal.configure():journal=null
	var stats:=rewards.preview()
	if stats.is_empty():
		view.free()
		return false
	var actor:=Player.new()
	actor.character_class=cls
	actor.appearance = _restored_appearance(cls,rewards.appearance)
	actor.calibrated=true
	actor.combat_bridge=_battle
	actor.progression=rewards.progression_authority()
	actor.position=view.arrival_position()
	add_child(view)
	add_child(actor)
	actor.stat_preview=stats
	if not actor.apply_calibrated_stats(true) or (full and not FullCheckpoint.apply_player(actor,prepared.player)):
		remove_child(actor)
		actor.queue_free()
		remove_child(view)
		view.queue_free()
		return false
	var pop:=_new_population()
	if not pop.configure(view,actor,_battle,journey.defeated_for(prepared.hubId),journey.survivors_for(prepared.hubId),journey.combat_difficulty()):
		pop.free()
		remove_child(actor)
		actor.queue_free()
		remove_child(view)
		view.queue_free()
		return false
	# All new authorities validated before replacing the live expedition.
	_close_contracts()
	_close_journal()
	_clear_reward_mode()
	_clear_skill_mode()
	if is_instance_valid(_actor):
		remove_child(_actor)
		_actor.queue_free()
	if is_instance_valid(_view):
		remove_child(_view)
		_view.queue_free()
	_actor=actor
	_view=view
	_population=pop
	_view.add_child(pop)
	_journey=journey
	_rewards=rewards
	_rewards.appearance=actor.appearance.duplicate(true)
	_contracts=contracts
	_return_region.clear()
	_dungeon_results.clear()
	_explored_regions.clear()
	_last_rift_result.clear()
	_rift_stones=0
	_rift_serial=0
	_rift_initial_stones=0
	_rift_results.clear()
	if full:
		_dungeon_results=prepared.activities.results.duplicate(true)
		_explored_regions=prepared.exploration.history.duplicate(true)
		_last_rift_result=prepared.activities.lastRift.duplicate(true)
		_rift_stones=prepared.activities.stones
		_rift_serial=prepared.activities.serial
		_rift_initial_stones=prepared.activities.initialStones
		_rift_results=prepared.activities.rifts.duplicate(true)
	_events=events
	_events.bind(view,pop,actor)
	_endgame=journal
	actor.progression.changed.connect(_record_endgame_level)
	pop.defeat_recorded.connect(_record_contract_defeat)
	pop.reward_confirmed.connect(_record_reward)
	for i in range(_regions.size()):
		if _regions[i].id==prepared.hubId:
			_choice.select(i)
			break
	_seed.value=prepared.seed
	_class_choice.select(Classes.IDS.find(cls))
	_reward_mode.button_pressed=true
	_skill_mode.button_pressed=true
	_level70.button_pressed=level==70 and prepared.difficulty==3
	_torment_choice.select(0)
	_bind_reward_mode(actor)
	_bind_skill_mode(actor,rewards.skills)
	_view.set_member_preview(_markers.button_pressed)
	_refresh_contracts()
	_configure_map()
	_update_camera()
	_status.text=("Expedición recuperada · " if full else "Nueva expedición V2 · ")+prepared.hubId
	_checkpoint_notice.text="Expedición completa restaurada." if full else "Personaje restaurado · mundo, diario, contratos y piedras reiniciados."
	_refresh_checkpoint_controls()
	return true

func _return_to_title()->void:
	if _returning:return
	_returning=true
	ProjectSettings.set_setting("edran/title_from_game",true)
	if get_tree().change_scene_to_file("res://scenes/start_menu.tscn")!=OK:
		_returning=false
		ProjectSettings.set_setting("edran/title_from_game",false)
		_status.text="No se pudo regresar al menú."

func preview_context(row:Dictionary)->Dictionary:
	if is_instance_valid(_level70) and _level70.button_pressed and row.actIndex==4:return {"level":70,"difficultyIndex":3}
	return super.preview_context(row)

func _load_region()->void:
	if is_instance_valid(_dungeon):
		remove_child(_dungeon)
		_dungeon.queue_free()
		_dungeon=null
		_clear_dungeon_map()
	_return_region.clear()
	_dungeon_results.clear()
	_rift_stones=0
	_rift_serial=0
	_rift_initial_stones=0
	_rift_results.clear()
	_last_rift_result.clear()
	_close_contracts()
	_clear_reward_mode()
	_clear_skill_mode()
	_close_journal()
	_endgame=null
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
	var selected_context:=preview_context(_regions[_choice.selected])
	var level:int=selected_context.level
	var combat_index:int=int(selected_context.difficultyIndex)
	if level==70 and is_instance_valid(_torment_choice):combat_index=_torment_choice.get_selected_id()
	var cls:String=Classes.DEFAULT if not is_instance_valid(_class_choice) else Classes.IDS[maxi(0,_class_choice.selected)]
	var p:=Player.new()
	p.character_class=cls
	if _new_appearance.get("cls")==cls: p.appearance = _new_appearance.duplicate(true)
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
	if combat_index>3 and is_instance_valid(_reward_status):_reward_status.text="Tormento de prueba · economía y guardado desactivados"
	if combat_index<=3 and is_instance_valid(_reward_mode) and _reward_mode.button_pressed:
		var rewards:=PilotRewards.new()
		if rewards.configure(p.progression,_battle,cls,int(projection.layout.seed),selected_context.difficultyIndex):
			_rewards=rewards
			rewards.appearance=p.appearance.duplicate(true)
			stats=rewards.preview()
		else:_reward_status.text="Economía no disponible; piloto sin botín."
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
	if is_instance_valid(_rewards):_bind_reward_mode(p)
	if is_instance_valid(_skill_mode) and _skill_mode.button_pressed:_bind_skill_mode(p)
	var pop:=_new_population()
	if not pop.configure(_view,p,_battle,[],{},combat_index):
		pop.free()
		p.active=false
		_status.text+=" · Población rechazada."
		return
	_population=pop
	_view.add_child(pop)
	_journey=Journey.new()
	if not _journey.configure(projection.layout.zoneId,projection.layout.seed,level,selected_context.difficultyIndex,combat_index):_journey=null
	_rift_stones=1 if level==70 and selected_context.difficultyIndex==3 else 0
	_rift_initial_stones=_rift_stones
	_events=RegionalEvents.new()
	_events.bind(_view,pop,p)
	_endgame=Endgame.new()
	if not _endgame.configure():_endgame=null
	p.progression.changed.connect(_record_endgame_level)
	_contracts=ContractBoard.new()
	if not _contracts.configure(int(projection.layout.seed),"pilot/"+str(projection.layout.seed),level):_contracts=null
	pop.defeat_recorded.connect(_record_contract_defeat)
	pop.reward_confirmed.connect(_record_reward)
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
	var pop:=_new_population()
	if not pop.configure(next,p,_battle,_journey.defeated_for(q.to),_journey.survivors_for(q.to),_journey.combat_difficulty()):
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
	if p.skill_runtime!=null:p.skill_runtime.clear_flights()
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
	pop.reward_confirmed.connect(_record_reward)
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
	if not is_instance_valid(_contract_panel) or _service_open():return
	if _contract_panel.visible:
		_close_contracts()
	elif _hub_contracts_available() and not _journal_open() and not (is_instance_valid(_skill_panel) and _skill_panel.panel.visible) and not (is_instance_valid(_inventory_panel) and _inventory_panel.panel.visible):
		_contract_panel.refresh(_contracts.snapshot(),true,is_instance_valid(_rewards))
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

func _claim_contract(id:String)->bool:
	if not _hub_contracts_available() or not is_instance_valid(_contract_panel) or not _contract_panel.visible or not is_instance_valid(_rewards):return false
	var ok:=_rewards.record_contract(_contracts,id,_journey.difficulty())
	_refresh_contracts()
	_refresh_reward_stats()
	return ok

func _record_contract_defeat(event:Dictionary)->void:
	var p:=_actor as Player
	if is_instance_valid(_endgame) and p!=null:
		_endgame.defeat(event,int(p.progression.snapshot().level))
	if is_instance_valid(_contracts) and _contracts.record_defeat(event):
		if is_instance_valid(_endgame) and p!=null:
			for row in _contracts.snapshot().active:
				var quote:=_contracts.quote_claim(row.id)
				if not quote.is_empty():_endgame.contract(quote,int(p.progression.snapshot().level))
		_refresh_contracts()

func _refresh_contracts()->void:
	if not is_instance_valid(_contract_button):return
	var available:=_hub_contracts_available()
	_contract_button.visible=available
	_service_buttons.visible=available and is_instance_valid(_services)
	if not available and _service_open():_services.close()
	if is_instance_valid(_journal_button):_journal_button.visible=available
	if not available:_close_journal()
	if is_instance_valid(_rift_button):_rift_button.visible=available
	if is_instance_valid(_extreme_button):
		_extreme_button.visible=available
		_extreme_button.disabled=not available or _rift_stones<1 or _journey.difficulty()<3
	if not available:_close_contracts()
	var snapshot:Dictionary=_contracts.snapshot() if is_instance_valid(_contracts) else {}
	if is_instance_valid(_contract_panel):_contract_panel.refresh(snapshot,available,is_instance_valid(_rewards))
	var goals:Dictionary={}
	for offer in snapshot.get("offers",[]):goals[offer.id]=offer
	var lines:Array[String]=[]
	for entry in snapshot.get("active",[]):
		var offer:Dictionary=goals[entry.id]
		lines.append("%s %d/%d"%[offer.target,entry.progress,offer.goal])
	_contract_status.text="" if lines.is_empty() else "Contratos: "+" · ".join(lines)
	_refresh_checkpoint_controls()

func _service_open()->bool:
	return is_instance_valid(_services) and _services.opened()

func _service_allowed()->bool:
	var p:=_actor as Player
	return _hub_contracts_available() and not _busy(p) and not _journal_open() and not _contract_panel.visible and not _inventory_panel.panel.visible and not (is_instance_valid(_skill_panel) and _skill_panel.panel.visible)

func _clear_reward_mode()->void:
	if is_instance_valid(_services):
		_services.detach()
		remove_child(_services)
		_services.queue_free()
		_services=null
	if is_instance_valid(_inventory_panel):
		remove_child(_inventory_panel)
		_inventory_panel.queue_free()
	_inventory_panel=null
	_rewards=null
	if is_instance_valid(_reward_status):_reward_status.text=""

func _bind_reward_mode(p:Player)->void:
	_inventory_panel=InventoryPanel.new()
	_inventory_panel.inventory=_rewards.inventory
	_inventory_panel.workshop=_rewards.workshop
	_inventory_panel.compare_provider=_rewards.compare
	_inventory_panel.identity_provider=_rewards.workshop.identity
	if _rewards.workshop.ready():
		_services=HubServices.new()
		_services.player=p
		_services.rewards=_rewards
		_services.buttons=_service_buttons
		_services.can_open=_service_allowed
		_services.backpack=_inventory_panel
		_services.at_hub=_hub_contracts_available
		_inventory_panel.open_gem=_services.open_loose_gem
		_inventory_panel.inspect_selected=_services.inspect_piece
	add_child(_inventory_panel)
	if is_instance_valid(_services):add_child(_services)
	_rewards.workshop.changed.connect(_refresh_reward_stats)
	_rewards.paragon.changed.connect(_refresh_reward_stats)
	p.progression.changed.connect(func(_result):_refresh_reward_stats())
	_refresh_reward_stats()

func _refresh_reward_stats()->void:
	var p:=_actor as Player
	if p==null or not is_instance_valid(_rewards):return
	_rewards.inventory.level=int(p.progression.snapshot().level)
	var stats:=_rewards.preview()
	if not stats.is_empty():
		p.stat_preview=stats
		p.apply_calibrated_stats(false)
	var info:=_rewards.inspection()
	_reward_status.text="I · Mochila %d/%d · Oro %d · Objetos pendientes %d · Recibos %d"%[info.bag,_rewards.inventory.capacity,info.gold,info.pending,info.queued]
	_sync_act_access()

func _sync_act_access()->void:
	var p:=_actor as Player
	if p==null or not is_instance_valid(_journey) or not is_instance_valid(_view) or not is_instance_valid(_population):return
	if not _journey.expand_access(p,_population,_view):return
	if is_instance_valid(_map):_explored_regions[_journey.current()]=_map.explored()
	_configure_map()
	_refresh_contracts()

func _record_reward(event:Dictionary,profile:Dictionary,difficulty:int)->void:
	if not is_instance_valid(_rewards):return
	if not _rewards.record(event,profile,difficulty):push_warning("Reward receipt pending: "+str(event.id))
	_refresh_reward_stats()

func _inventory_input(p:Player)->void:
	if not is_instance_valid(_inventory_panel):return
	var panel:=_inventory_panel.panel
	if Input.is_action_just_pressed("inventory") and not _journal_open() and not _contract_panel.visible and not (is_instance_valid(_skill_panel) and _skill_panel.panel.visible):
		if panel.visible or (p.active and p.health.alive() and p.attack_timer<=0 and p.skill_timer<=0 and p.dodge_timer<=0):
			_inventory_panel.toggle()
			if not panel.visible:_rewards.retry_pending()
	if panel.visible and Input.is_action_just_pressed("close_menu"):panel.hide()
	p.inventory_open=p.inventory_open or panel.visible

func _clear_skill_mode()->void:
	if is_instance_valid(_skill_panel):
		remove_child(_skill_panel)
		_skill_panel.queue_free()
	_skill_panel=null
	if is_instance_valid(_skill_bar):_skill_bar.hide()

func _bind_skill_mode(p:Player,restored:SkillAuthority=null)->void:
	var authority:=restored if restored!=null else SkillAuthority.new()
	if restored==null and not authority.configure(p.character_class,p.progression):return
	p.skill_authority=authority
	var runtime:=SkillRuntime.new()
	runtime.configure(p,authority)
	p.skill_runtime=runtime
	p.add_child(runtime)
	if is_instance_valid(_rewards):_rewards.skills=authority
	_skill_panel=SkillPanel.new()
	_skill_panel.authority=authority
	_skill_panel.can_edit=_skill_edit_allowed
	add_child(_skill_panel)
	if is_instance_valid(_skill_bar):_skill_bar.refresh(p)

func _skill_edit_allowed()->bool:
	var p:=_actor as Player
	return p!=null and p.active and p.health.alive() and is_instance_valid(_journey) and is_instance_valid(_view) and not is_instance_valid(_dungeon) and _journey.current().begins_with("hub/") and _view.context().zoneId==_journey.current()

func _skill_input(p:Player)->void:
	if not is_instance_valid(_skill_panel):return
	var panel:=_skill_panel.panel
	if Input.is_action_just_pressed("skills_menu") and not _journal_open() and not _contract_panel.visible and not (is_instance_valid(_inventory_panel) and _inventory_panel.panel.visible):
		if panel.visible or (p.active and p.health.alive() and p.attack_timer<=0 and p.skill_timer<=0 and p.dodge_timer<=0):
			_skill_panel.toggle()
	if panel.visible and Input.is_action_just_pressed("close_menu"):panel.hide()
	p.inventory_open=p.inventory_open or panel.visible
	if is_instance_valid(_skill_bar):_skill_bar.refresh(p)

func _record_endgame_level(result:Dictionary)->void:
	var p:=_actor as Player
	if is_instance_valid(_endgame) and p!=null:_endgame.level_up(result,int(p.progression.snapshot().level))

func _build_journal()->void:
	_journal_panel=PanelContainer.new()
	Obsidian.mount(_journal_panel,14,true)
	_map.get_parent().add_child(_journal_panel)
	_journal_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_journal_panel.offset_left=-340
	_journal_panel.offset_right=340
	_journal_panel.offset_top=-280
	_journal_panel.offset_bottom=280
	var stack:=VBoxContainer.new()
	_journal_panel.add_child(stack)
	var header := HBoxContainer.new()
	stack.add_child(header)
	var title := Label.new()
	title.text = "Logros y temporada"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Obsidian.heading(title,30)
	header.add_child(title)
	var close:=Button.new()
	Obsidian.close(close)
	close.text="Cerrar · Esc"
	close.pressed.connect(_close_journal)
	header.add_child(close)
	_journal_notice=Label.new()
	_journal_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_journal_notice)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size=Vector2(620,420)
	stack.add_child(scroll)
	var content:=VBoxContainer.new()
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	_rebirth_view=RebirthView.new()
	content.add_child(_rebirth_view)
	content.add_child(HSeparator.new())
	_season_view=SeasonView.new()
	content.add_child(_season_view)
	_journal_panel.hide()

func _journal_open()->bool:
	return is_instance_valid(_journal_panel) and _journal_panel.visible

func _close_journal()->void:
	if not _journal_open():return
	_journal_panel.hide()
	var p:=_actor as Player
	if p!=null:
		p.inventory_open=false
		p.block_menu_click=true

func _toggle_journal()->void:
	if _journal_open():
		_close_journal()
		return
	var p:=_actor as Player
	if not _hub_contracts_available() or p==null or _busy(p) or not is_instance_valid(_endgame):return
	var ok:=_endgame.flush()
	var state:=_endgame.snapshot()
	_season_view.refresh(state,true,[])
	var progress:Dictionary=p.progression.snapshot()
	var identity:Dictionary={"characterId":state.characterId,"cls":p.character_class,"revision":int(progress.receiptCount),"level":int(progress.level),"paragonRank":int(progress.paragonRank),"rebirthCount":0,"ruleset":"legacy-v43"}
	_rebirth_view.refresh(identity,identity.duplicate(true),true)
	var info:=_endgame.inspection()
	_journal_notice.text="Diario local UTC · sin premios ni ejecución de renacer."
	if not ok or info.rejected>0:_journal_notice.text+=" · Registro limitado: %d pendientes, %d no admitidos."%[info.buffered,info.rejected]
	if info.expired:_journal_notice.text+=" · Período cerrado."
	_journal_panel.show()
	p.inventory_open=true

func _journal_input(p:Player)->void:
	if not _journal_open():return
	if Input.is_action_just_pressed("close_menu"):_close_journal()
	p.inventory_open=p.inventory_open or _journal_open()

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
	if not next.configure(seed,int(ctx.level),int(ctx.difficultyIndex),run_id,p,_battle,_journey.combat_difficulty()):
		next.free()
		return false
	return _begin_nested(next,site.siteId,"Expedición subterránea · temporal")

func _start_rift(extreme:bool)->bool:
	var p:=_actor as Player
	if p==null or _busy(p) or not _hub_contracts_available():return false
	var serial:=_rift_serial+1
	var seed:=(int(_view.context().seed)^0xF100^serial)&0xffffffff
	var context:Dictionary={"activityType":"extreme_rift" if extreme else "rift","cls":p.character_class,"level":int(p.progression.snapshot().level),"difficultyIndex":_journey.combat_difficulty(),"unlockedTorment":maxi(0,_journey.combat_difficulty()-3),"highestRift":0,"tier":1 if extreme else 0,"stones":_rift_stones,"seed":seed,"runId":"pilot-rift/"+str(serial)}
	var quote:=ActivityCatalog.entry_quote(context)
	if quote.is_empty():return false
	var next:=RiftPilot.new()
	if not next.configure(context,p,_battle):
		next.free()
		return false
	if not _begin_nested(next,context.runId,"Fisura extrema · T1 · temporal" if extreme else "Fisura normal · temporal"):return false
	_rift_serial=serial
	_rift_stones-=int(quote.stoneCost)
	return true

func _begin_nested(next:NestedActivity,site_id:String,name_text:String)->bool:
	var p:=_actor as Player
	var ctx:=_view.context()
	_return_region={"zone":ctx.zoneId,"siteId":site_id,"position":p.global_position,"defeated":_population.defeated_ids(),"survivors":_population.survivor_states()}
	if is_instance_valid(_events):_events.leave()
	p.clear_basic_flights()
	if p.skill_runtime!=null:p.skill_runtime.clear_flights()
	if is_instance_valid(_map):
		_explored_regions[ctx.zoneId]=_map.explored()
		_map.hide()
	remove_child(_view)
	_view.queue_free()
	_view=null
	_population=null
	_dungeon=next
	_dungeon.defeat_recorded.connect(_record_contract_defeat)
	_dungeon.reward_confirmed.connect(_record_reward)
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
	_status.text=name_text
	_update_camera()
	return true

func _clear_dungeon_map()->void:
	if is_instance_valid(_rift_progress):_rift_progress.hide()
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
	var pop:=_new_population()
	if not pop.configure(next,p,_battle,_return_region.defeated,_return_region.survivors,_journey.combat_difficulty()) or not next.walkable(next.cell_at(_return_region.position)):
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
	if _dungeon is RiftPilot:
		_last_rift_result=_dungeon.snapshot().result.duplicate(true)
		_rift_results[_return_region.siteId]=_last_rift_result.duplicate(true)
		if action=="complete":
			if is_instance_valid(_endgame):_endgame.rift(_last_rift_result,int(p.progression.snapshot().level))
			if is_instance_valid(_rewards) and not _rewards.record_rift(_dungeon._run):push_warning("Activity reward pending: "+str(_last_rift_result.receiptId))
	p.clear_basic_flights()
	if p.skill_runtime!=null:p.skill_runtime.clear_flights()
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
	pop.reward_confirmed.connect(_record_reward)
	_refresh_contracts()
	pop.tick()
	_view.set_member_preview(_markers.button_pressed)
	_clear_dungeon_map()
	_sync_act_access()
	_configure_map()
	_status.text="Expedición terminada · "+str(_journey.current())
	if not _last_rift_result.is_empty() and is_instance_valid(_rewards):
		var receipt:=_rewards.activity_receipt(str(_last_rift_result.get("receiptId","")))
		if not receipt.is_empty():_status.text+=" · Premio de fisura "+("registrado" if receipt.complete else "pendiente")
	_update_camera()
	return true

func _tick_dungeon(delta:float)->void:
	var p:=_actor as Player
	if p==null:return
	p.inventory_open=(is_instance_valid(_contract_panel) and _contract_panel.visible) or get_viewport().gui_get_focus_owner() is LineEdit
	_inventory_input(p)
	_skill_input(p)
	_journal_input(p)
	if is_instance_valid(_contract_panel) and _contract_panel.visible and Input.is_action_just_pressed("close_menu"):_close_contracts()
	if get_viewport().gui_get_hovered_control()!=null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):p.block_menu_click=true
	if not p.inventory_open and Input.is_action_just_pressed("interact") and _return_dungeon():return
	_dungeon.advance(delta)
	var s:=_dungeon.snapshot()
	if _dungeon is RiftPilot:_rift_progress.refresh(s,true)
	_combat_status.text="Vida %d/%d · Amenazas restantes %d"%[p.health.current,p.health.maximum,s.remaining]
	_travel_prompt.text=""
	_event_status.text=""
	var action:=_dungeon.interaction()
	_dungeon_prompt.text={"complete":"E · Completar y regresar","abandon":"E · Abandonar y regresar","locked":"Salida sellada · derrotá todas las amenazas"}.get(action,"Explorá la mazmorra")
	if not p.health.alive():_dungeon_prompt.text="Derrota · cargá una región para reiniciar"
	if is_instance_valid(_dungeon_map):_dungeon_map.update_marker(_dungeon.cell_at(p.global_position),s.exitUnlocked)
	_update_camera()

func _physics_process(delta:float)->void:
	if is_instance_valid(_services) and _services.shortcut():return
	if _service_open():
		if Input.is_action_just_pressed("close_menu"):_services.close()
		return
	_reward_retry_left-=delta
	if _reward_retry_left<=0.0:
		_reward_retry_left=.5
		_refresh_checkpoint_controls()
		if is_instance_valid(_rewards):
			var before:=_rewards.inspection()
			if before.queued>0 or before.pending>0:
				_rewards.retry_pending()
				if _rewards.inspection()!=before:
					_refresh_reward_stats()
					_refresh_contracts()
	if is_instance_valid(_dungeon):
		_tick_dungeon(delta)
		return
	if not is_instance_valid(_view):return
	var p:=_actor as Player
	if p==null:
		super._physics_process(delta)
		return
	p.inventory_open=(is_instance_valid(_contract_panel) and _contract_panel.visible) or get_viewport().gui_get_focus_owner() is LineEdit
	_inventory_input(p)
	_skill_input(p)
	_journal_input(p)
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
