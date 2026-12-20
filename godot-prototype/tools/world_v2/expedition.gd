extends "res://tools/world_v2/combat_preview.gd"
## Player-facing route. The QA scene remains independently accessible.
const RiftReport = preload("res://scripts/expeditions_c/rift_report.gd")
const ExitGuide = preload("res://scripts/expeditions_c/exit_guide.gd")
const Menu = preload("res://scripts/expeditions_c/expedition_menu.gd")
const HubArt = preload("res://scripts/expeditions_c/hub_presentation.gd")
const HubDialogue = preload("res://scripts/expeditions_c/hub_dialogue.gd")
const EventHUD = preload("res://scripts/presentation_v2/v2_confirmed_event_hud/projection.gd")
const FieldHUD = preload("res://scripts/expeditions_c/field_hud.gd")
const Trail = preload("res://scripts/expeditions_c/trail.gd")
const ContractTracker = preload("res://scripts/expeditions_c/contract_tracker.gd")
const Feedback = preload("res://scripts/integration/audiovisual_session.gd")
const EnemyActor = preload("res://scripts/enemy.gd")
var full_checkpoint_directory := FullCheckpoint.DIRECTORY
var _full_checkpoint: FullCheckpoint
var _hub_art: HubArt
var _feedback := Feedback.new()
var _zone_key := "town"
var _biome := "refuge"
var _menu := Menu.new()
var _display := FieldHUD.new()
var _trail := Trail.new()
var _site_view_id := 0
var _site := {}
var _fog_revision := -1
var _threshold_seen := false
var _exit_guide := ExitGuide.new()
var _debrief_pending := false
@export var admin_exploration := false
var _trial := {}
var _started := false
var _initializing := true
var _stage: Node
var _travelers := {}
var _region_title := ""
var _hud_elapsed := 0.0
var _last_stash := 0
var _last_weapon_id := ""
var _last_bag := 0
var _last_gold := 0
var _prize := ""
var _prize_time := 0.0
var _dead_menu := false

func _ready() -> void:
	super._ready()
	if admin_exploration:
		_checkpoint_allowed = false
		_refresh_checkpoint_controls()
	_menu.temporary = admin_exploration
	_menu.show_admin = _admin_options
	_initializing = false
	_contract_panel.regional_hint_provider = _contract_regional_hints
	add_child(_feedback)
	get_tree().node_added.connect(_attach_enemy_feedback)
	# The hidden laboratory controls remain the parent's configuration
	# inputs. Never enable the marker mesh, raw console or manual seed here.
	var stack := _choice.get_parent() as VBoxContainer
	var console := stack.get_parent().get_parent() as PanelContainer
	console.hide()
	_skill_bar.queue_free()
	_skill_bar = null
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	layer.add_child(_display)
	_rift_progress.reparent(_display.rift_mount,false)
	_display.menu_requested.connect(_pause)
	_display.hide()
	_menu.embark.connect(_embark)
	_menu.command.connect(_command)
	add_child(_menu)
	_full_checkpoint = FullCheckpoint.new(full_checkpoint_directory)
	if admin_exploration: _menu.choose(false,false,false)
	else: _menu.choose(_checkpoint_can_resume(),_legacy_load_available(),_full_save_exists())

func _attach_enemy_feedback(node: Node) -> void:
	if node is EnemyActor and is_ancestor_of(node):
		node.presentation_event.connect(_feedback.emit_event)
		node.defeated.connect(_enemy_fell)

func _enemy_fell(enemy: Node3D) -> void:
	_feedback.emit_event("death",enemy.global_position)

func _on_player_event(kind: String, pos: Vector3, direction: Vector3) -> void:
	_feedback.emit_event(kind,pos,direction)
	if kind in ["impact","critical"]:
		_display.streak.record_hit()

func _load_region() -> void:
	# Skip the automatic disposable scene built by PhysicalPreview. Only
	# construct a world after a valid class and destination are selected.
	if not _initializing:
		super._load_region()

func _new_population() -> Population:
	var pop := Population.new()
	pop.tactics_enabled = true
	pop.encounter_started.connect(_display.announce)
	pop.encounter_cleared.connect(_display.cleared)
	pop.defeat_recorded.connect(_display.kill)
	return pop

func _restored_appearance(cls:String,saved:Dictionary)->Dictionary:
	return Menu.Editor.Look.defaults(cls) if saved.is_empty() else saved.duplicate(true)

func _full_save_exists() -> bool:
	return not admin_exploration and is_instance_valid(_full_checkpoint) and _full_checkpoint.has_files()

func _resume_available(has_files: bool) -> bool:
	if _initializing or not _checkpoint_allowed or not has_files or is_instance_valid(_dungeon):
		return false
	if not _started:
		return true
	var p := _actor as Player
	return is_instance_valid(_view) and (p == null or not p.health.alive() or not _busy(p))

func _legacy_load_available() -> bool:
	return not admin_exploration and _resume_available(is_instance_valid(_checkpoint) and _checkpoint.has_files())

func _checkpoint_can_resume() -> bool:
	return _resume_available(_full_save_exists()) or _legacy_load_available()

func _checkpoint_can_save() -> bool:
	return super._checkpoint_can_save() and is_instance_valid(_full_checkpoint) and FullCheckpoint.player_settled(_actor as Player)

func _save_expedition() -> bool:
	if not _checkpoint_can_save():
		return false
	_rewards.retry_pending()
	_refresh_reward_stats()
	var payload := FullCheckpoint.capture(self)
	return not payload.is_empty() and _full_checkpoint.save(payload,_battle)

func _load_expedition(legacy: bool = false) -> bool:
	if legacy or not _full_save_exists():
		return _legacy_load_available() and _resume_character()
	if not _resume_available(true):
		return false
	var prepared := _full_checkpoint.load_latest(_battle)
	return not prepared.is_empty() and _install_prepared_checkpoint(prepared,true)

func preview_context(row: Dictionary) -> Dictionary:
	if not admin_exploration or _trial.is_empty(): return super.preview_context(row)
	var meta := Menu.AdminMaps.Regions.get_region(row.get("entryZone",row.id))
	return {"level":clampi(_trial.level,meta.minLevel,meta.maxLevel),"difficultyIndex":_trial.difficulty}

func _admin_options(page: Menu.Options) -> void:
	if admin_exploration:
		var line := HBoxContainer.new()
		page.add_child(line)
		var target := SpinBox.new()
		target.min_value = _rewards.inventory.level
		target.max_value = 70
		target.value = mini(70,_rewards.inventory.level+1)
		target.prefix = "Nivel"
		line.add_child(target)
		var raise_button := Menu.Interior.button(line,"Admin · Subir nivel",func():
			target.apply()
			var hero := _actor as Player
			if is_instance_valid(hero) and hero.health.alive() and not is_instance_valid(_dungeon) and Menu.AdminMaps.raise_level(hero.progression,int(target.value)):
				_pause())
		raise_button.disabled = is_instance_valid(_dungeon) or _rewards.inventory.level>=70
	page.admin_action(_open_trial,"Descartar esta prueba y elegir otro mapa" if admin_exploration else ("Guardar la expedición en un refugio y abrir una prueba temporal" if _checkpoint_allowed else "Descartar la expedición temporal y abrir Admin"))

func _open_trial() -> bool:
	if not _menu.visible or not _started: return false
	if _checkpoint_allowed and not _save_expedition(): return false
	if get_tree().change_scene_to_file(Menu.AdminMaps.SCENE) != OK: return false
	get_tree().paused = false
	return true

func _embark(index: int, destination: String) -> void:
	if _started or index < 0 or index >= Classes.IDS.size():
		return
	if admin_exploration:
		if _checkpoint_allowed or not is_instance_valid(_menu.admin_maps): return
		_trial = _menu.admin_maps.request()
		if destination != _trial.zone: return
	var master := destination == "master"
	var zone := "hub/act-4" if master else destination
	var selected := -1
	for i in _regions.size():
		if _regions[i].id == zone:
			selected = i
			break
	if selected < 0 or not _ready_for_combat:
		_menu.notice("Falta la región o el núcleo de combate de esta distribución.")
		return
	_choice.select(selected)
	_class_choice.select(index)
	_new_appearance = _menu.appearance_for(Classes.IDS[index])
	_level70.button_pressed = master
	_torment_choice.select(0)
	if admin_exploration and _trial.difficulty < 3:
		if _torment_choice.get_item_index(_trial.difficulty)<0:
			_torment_choice.add_item("Prueba "+str(_trial.difficulty),_trial.difficulty)
		_torment_choice.select(_torment_choice.get_item_index(_trial.difficulty))
	_reward_mode.button_pressed = true
	_skill_mode.button_pressed = true
	_seed.value = _trial.seed if admin_exploration else Crypto.new().generate_random_bytes(4).decode_u32(0)
	_load_region()
	if not is_instance_valid(_journey) or not is_instance_valid(_population) or not is_instance_valid(_rewards) or not is_instance_valid(_skill_panel):
		_menu.notice("No se pudo preparar la expedición. Revisá los módulos de juego. " + _status.text)
		return
	if admin_exploration:
		var hero := _actor as Player
		if hero.progression.snapshot().level < _trial.level and not Menu.AdminMaps.raise_level(hero.progression,_trial.level):
			_menu.notice("No se pudo validar el nivel de prueba.")
			return
		_sync_act_access()
	_start_session()

func _service_unavailable() -> void:
	_prize_time = 3.0
	_prize = "Servicio no disponible · Volvé a intentarlo"

func _start_session() -> void:
	_travelers.clear()
	_started = true
	_debrief_pending = false
	_trail = Trail.new()
	if is_instance_valid(_contracts):
		_trail.tracker.sync(_contracts.snapshot())
	var hero := _actor as Player
	hero.bind_equipment(_rewards.inventory, func() -> bool:
		return _started and not _dead_menu and not _menu.visible and not _has_panel())
	hero.presentation_event.connect(_on_player_event)
	hero.strike.connect(func(count: int):
		if count > 0: _display.streak.record_hit())
	var listener := AudioListener3D.new()
	hero.add_child(listener)
	listener.make_current()
	_dead_menu = false
	_last_stash = _rewards.inventory.stash_count()
	_last_bag = _rewards.inventory.bag_count()
	_last_weapon_id = hero.equipment_actor.weapon_id
	_last_gold = _rewards.workshop.wallet_gold()
	_prize_time = 0
	if is_instance_valid(_services):
		_services.unavailable.connect(_service_unavailable)
		if not _services.enable_trade():
			_service_unavailable()
	_stage = null
	_stage_changed()
	_close_menu()
	_render_hud(0)

func _stage_changed() -> void:
	_hub_art = null
	_display.reset_stage()
	_feedback.clear_world()
	if is_instance_valid(_dungeon):
		_stage = _dungeon
		var layout := _dungeon.layout_snapshot()
		_zone_key = layout.activityId
		_exit_guide.bind(layout)
		_biome = "interior"
		_region_title = "Fisura" if _dungeon is RiftPilot else "Mazmorra"
		_dungeon.defeat_recorded.connect(_display.kill)
	else:
		_stage = _view
		if is_instance_valid(_view.encounters):
			_view.encounters.bind_session(_actor as Node3D,_travelers,_camp_left)
			_view.encounters.attach_map(_map)
		_exit_guide.bind({})
		_region_title = str(_regions[_choice.selected].name)
		var enabled := ["tablon-quests", "mapa-routes"]
		if is_instance_valid(_services):
			enabled.append_array(_services.station_ids())
		_trail.bind(_view,enabled,_objective_context)
		if not _trail.directory.posts.is_empty():
			_hub_art = HubArt.new()
			_hub_art.install(_view, _trail.directory)
		var region := World.get_region(_journey.current())
		_zone_key = str(region.get("id","town"))
		_biome = str(region.get("biome","refuge"))

# Each projected ruin has one immutable entrance. Keep its placement
# locally rather than duplicating the layout on every physics tick.
func _entrance_site() -> Dictionary:
	if not is_instance_valid(_view) or not is_instance_valid(_journey):
		return {}
	if _site_view_id != _view.get_instance_id():
		_site_view_id = _view.get_instance_id()
		_site = super._entrance_site()
		_fog_revision = -1
		_threshold_seen = false
	if _site.is_empty() or _dungeon_results.has(_site.siteId):
		return {}
	return _site.duplicate()

func _objective_context(row: Dictionary) -> Dictionary:
	var entrance := {}
	if row.type == "activity" and not row.ready:
		entrance = _entrance_site()
		if not entrance.is_empty() and not _threshold_seen:
			var revision: int = _map.inspection().updates
			if _fog_revision != revision:
				_fog_revision = revision
				_threshold_seen = _map.explored().has(Vector2i(entrance.x,entrance.y))
	return {"access":_journey.access_snapshot(),"entrance":entrance,"seen":_threshold_seen}

func _contract_regional_hints(offers: Array) -> Dictionary:
	if not is_instance_valid(_journey):
		return {}
	return ContractTracker.regional_hints(offers,_journey.access_snapshot())

func _refresh_contracts() -> void:
	super._refresh_contracts()
	if not _started or _trail.tracker.rows.is_empty() or not is_instance_valid(_contracts):
		return
	var previous := _trail.tracker.current()
	_trail.tracker.sync(_contracts.snapshot())
	var active := _trail.tracker.current()
	if previous.get("id","") != active.get("id","") or previous.get("ready",false) != active.get("ready",false):
		_trail.aim_contract()

func _accept_contract(id: String) -> bool:
	if not super._accept_contract(id):
		return false
	if not _trail.tracker.rows.has(id):
		_trail.tracker.sync(_contracts.snapshot())
	if _trail.tracker.pin(id):
		_trail.aim_contract()
	return true

func _has_panel() -> bool:
	return _service_open() or _journal_open() or _contract_panel.visible or (is_instance_valid(_inventory_panel) and _inventory_panel.panel.visible) or (is_instance_valid(_skill_panel) and _skill_panel.panel.visible)

func _return_dungeon() -> bool:
	var was_rift := _dungeon is RiftPilot
	if not super._return_dungeon():
		return false
	_debrief_pending = was_rift and not _last_rift_result.is_empty()
	return true

func _last_report() -> Dictionary:
	if _last_rift_result.is_empty() or not is_instance_valid(_rewards):
		return {}
	var id: String = _last_rift_result.get("receiptId","")
	return RiftReport.describe(_last_rift_result,_rewards.activity_receipt(id))

func _show_result() -> void:
	var report := _last_report()
	if report.is_empty() or not _hub_contracts_available() or _has_panel():
		return
	_display.hide()
	_feedback.tick(0.0,true,_zone_key,_biome,_actor as Player,_stage as Node3D)
	_menu.rift_result(report,_rewards.pending_rift_gems().size(),_rewards.inspection())

func _near_dialogue() -> Dictionary:
	if not _started or not _hub_contracts_available() or _has_panel() or _view != _stage:
		return {}
	var p := _actor as Player
	if p == null or _busy(p):
		return {}
	return HubDialogue.project(_trail.directory,_view,p.global_position)

func _pause() -> void:
	if not _started or _has_panel():
		return
	var p := _actor as Player
	var names := []
	for button in _service_buttons.get_children():
		names.append(button.text)
	_display.hide()
	var loss := {}
	if not p.health.alive() and _dungeon is RiftPilot:
		var terminal := _dungeon.snapshot()
		if terminal.state == "failed":
			loss = RiftReport.describe(terminal.result,{})
	_feedback.tick(0.0,true,_zone_key,_biome,p,_stage as Node3D)
	_menu.pause_menu({"dead":not p.health.alive(), "region":("ADMIN · Sin guardado · " if admin_exploration else "")+_region_title,
		"hero":Classes.definition(p.character_class).name, "level":_rewards.inventory.level,
		"stored":_rewards.inventory.stash_count(),
		"gold":_rewards.workshop.wallet_gold(), "bag":_rewards.inventory.bag_count(),
		"capacity":_rewards.inventory.capacity, "idle":not _busy(p), "services":names,
		"hub":_hub_contracts_available(), "nested":is_instance_valid(_dungeon),
		"extreme":not _extreme_button.disabled, "save":_checkpoint_can_save(),
		"report":not _last_report().is_empty(), "loss":loss, "stones":_rift_stones,
		"ledger":_rewards.inspection(),
		"worldProgress":_journey.world_progress(_view,p,_population,_return_region) if is_instance_valid(_journey) else {},
		"objectives":_trail.tracker.rows.duplicate(true), "pinned":_trail.tracker.selected,
		"destinations":_trail.directory.destinations,"destination":_trail.directory.current,
		"dialogue":_near_dialogue(),
		"load":_checkpoint_can_resume(), "fullAvailable":_full_save_exists(), "legacyLoad":_legacy_load_available()})

func _close_menu() -> void:
	_menu.close()
	var p := _actor as Player
	if p != null:
		_feedback.tick(0.0,false,_zone_key,_biome,p,_stage as Node3D)
		p.block_menu_click = true
	_display.visible = _started and not _has_panel()

func _command(action: String) -> void:
	if action.begins_with("contact/"):
		# Recheck the original post and use the same authority as E.
		var speaker := _near_dialogue()
		if _menu.visible and not speaker.is_empty() and action == "contact/"+str(speaker.post):
			_close_menu()
			if not _use_post():
				_pause()
		return
	if action.begins_with("ask_"):
		_menu.ask(action.trim_prefix("ask_"))
		return
	match action:
		"talk":
			var dialogue := _near_dialogue()
			if not dialogue.is_empty() and _menu.visible:
				_menu.ambient_dialogue(dialogue)
		"result":
			_show_result()
		"preview_extreme":
			if _hub_contracts_available() and not _extreme_button.disabled:
				_menu.confirm_extreme(_rift_stones,ActivityCatalog.EXTREME_LIMIT_MS)
		"title":
			_menu.close()
			_return_to_title()
		"new":
			_menu.close()
			if get_tree().reload_current_scene() != OK:
				_pause()
				_menu.notice("No se pudo reiniciar la expedición.")
		"load", "load_character":
			if _load_expedition(action == "load_character"):
				_start_session()
			else:
				_menu.notice("No se pudo recuperar el guardado. El estado actual se conserva.")
		"save":
			_menu.notice("Expedición completa guardada." if _save_expedition() else "No se guardó. Cerrá los servicios, dejá terminar efectos y recargas y resolvé el botín pendiente.")
		"pause":
			_pause()
		"close":
			_close_menu()
		_:
			_dispatch(action)

func _dispatch(action: String) -> void:
	var p := _actor as Player
	if not _started or p == null or _has_panel():
		return
	if action != "map" and _busy(p):
		return
	_close_menu()
	match action:
		"map":
			if not is_instance_valid(_dungeon): _map.toggle_overview()
		"bag":
			_inventory_panel.toggle()
			p.inventory_open = true
		"skills":
			_skill_panel.toggle()
			p.inventory_open = true
		"journal": _toggle_journal()
		"contracts": _toggle_contracts()
		"rift", "extreme":
			if not _start_rift(action == "extreme"):
				_pause()
				_menu.notice("No se pudo abrir la fisura. Revisá nivel, dificultad y piedra.")
		_:
			if action.begins_with("track/"):
				if _trail.tracker.pin(action.trim_prefix("track/")):
					_trail.aim_contract()
			elif _hub_contracts_available() and action.begins_with("guide/"):
				_trail.select_post(action.trim_prefix("guide/"))
			elif _hub_contracts_available() and action.begins_with("service/"):
				var index := action.get_slice("/",1).to_int()
				if index >= 0 and index < _service_buttons.get_child_count():
					var button := _service_buttons.get_child(index) as Button
					if button != null and not button.disabled:
						button.pressed.emit()
	_display.visible = not _menu.visible and not _has_panel()

func _unhandled_input(event: InputEvent) -> void:
	if not _started or _menu.visible or _has_panel() or _dead_menu:
		return
	if event.is_action_pressed("close_menu"):
		get_viewport().set_input_as_handled()
		_pause()
	elif event.is_action_pressed("refuge") and not is_instance_valid(_dungeon):
		_trail.flip()

func _camp_left(ids: Array) -> int:
	if not is_instance_valid(_population): return ids.size()
	var dead := _population.defeated_ids()
	var left := ids.size()
	for id in ids:
		if id in dead: left -= 1
	return left

func _use_traveler() -> bool:
	if _has_panel() or not is_instance_valid(_view) or _stage!=_view or is_instance_valid(_dungeon):
		return false
	var p := _actor as Player
	if p==null or _busy(p) or not is_instance_valid(_view.encounters): return false
	if not _view.gate_near(p.global_position).is_empty() or not _near_dungeon().is_empty(): return false
	var visit := _view.encounters.interact()
	if visit.is_empty(): return false
	if visit.has("message"):
		_prize = visit.message
		_prize_time = 3.0
	else:
		_display.hide()
		_feedback.tick(0.0,true,_zone_key,_biome,p,_stage as Node3D)
		_menu.traveler(visit)
	return true

func _use_post() -> bool:
	if _has_panel() or not _hub_contracts_available() or _view != _stage:
		return false
	var p := _actor as Player
	if _busy(p):
		return false
	var id := _trail.directory.contact(_view,p.global_position)
	match id:
		"": return false
		"tablon-quests": _toggle_contracts()
		"mapa-routes": _map.toggle_overview()
		_:
			if not is_instance_valid(_services) or not _services.open_station(id):
				_service_unavailable()
	_display.visible = not _has_panel()
	return true

func _physics_process(delta: float) -> void:
	if not _started or _menu.visible:
		return
	if Input.is_action_just_pressed("interact") and (_use_post() or _use_traveler()):
		return
	super._physics_process(delta)
	var p := _actor as Player
	if p == null:
		return
	if not p.health.alive() and not _dead_menu:
		if _inventory_panel.panel.visible: _inventory_panel.panel.hide()
		if _skill_panel.panel.visible: _skill_panel.panel.hide()
		_dead_menu = true
		_pause()
		return
	var current: Node = _dungeon if is_instance_valid(_dungeon) else _view
	if current != _stage:
		_stage_changed()
	if _debrief_pending:
		_debrief_pending = false
		_show_result()
		if _menu.visible:
			return
	_feedback.tick(delta,false,_zone_key,_biome,p,current as Node3D)
	_display.visible = not _has_panel()
	_hud_elapsed += delta
	if _hud_elapsed >= 0.10:
		_render_hud(_hud_elapsed)
		_hud_elapsed = 0

func _regional_event_caption() -> String:
	if is_instance_valid(_dungeon) or not is_instance_valid(_events) or not is_instance_valid(_map):
		return ""
	var discovered: bool = _map.is_revealed(_events.site_cell())
	var near: bool = _events.near_site()
	var state: Dictionary = _events.snapshot()
	var row := EventHUD.project(state,str(state.get("visitId","")),discovered or near,near,[])
	if row.is_empty():
		return ""
	if state.status == "locked":
		return "E · "+str(row.caption)
	if row.clockMs != null:
		return "%s · %d/%d · %d s" % [row.caption,row.progress,row.targetCount,ceili(float(row.clockMs)/1000.0)]
	return str(row.caption)+" · Sin recompensa en este piloto"

func _render_hud(elapsed: float) -> void:
	var p := _actor as Player
	var nested := is_instance_valid(_dungeon)
	var region := _region_title
	var hint := _dungeon_prompt.text
	_display.station = {}
	_display.objective = {} if _dungeon is RiftPilot else _trail.tracker.current()
	var direction := "Explorá la instancia"
	var event_hint := _regional_event_caption()
	if not nested:
		direction = _trail.guidance(p.global_position, _population, elapsed)
		if _hub_contracts_available():
			hint = "H · Cambiar destino     Esc · Oficios, contratos y guardado"
			if p.equipment_actor.weapon_id.is_empty():
				hint = "H · Cambiar destino     Esc · Herrero     I · Equipar"
			var post := _trail.directory.contact(_view,p.global_position)
			if is_instance_valid(_hub_art):
				_hub_art.select(_trail.directory.current)
				_display.station = _hub_art.cards.get(post,{}).duplicate()
				if not _display.station.is_empty() and not _near_dialogue().is_empty():
					_display.station.detail = "E · Servicio     Esc · Conversar"
			if not post.is_empty():
				hint = "E · " + str(_trail.directory.destinations[post].label)
		elif not _display.objective.is_empty() and _display.objective.ready and hint.is_empty():
			hint = "Objetivo cumplido · Volvé al tablón para cobrar"
		elif not event_hint.is_empty():
			hint = event_hint
		elif hint.is_empty():
			hint = "H · Cambiar rumbo     Tab · Mapa     I · Mochila     K · Habilidades"
		if is_instance_valid(_view.encounters):
			var visitor := _view.encounters.contact()
			if not visitor.is_empty(): hint = "E · "+visitor.text
		if not _travel_prompt.text.is_empty():
			hint = _travel_prompt.text
			var gate := _view.gate_near(p.global_position)
			var dest: String = gate.get("toZone","")
			if _journey.allows(dest):
				var title: String = World.get_region(dest).get("name",World.get_hub(dest).get("name",dest))
				hint = "E · Viajar a " + title
	else:
		var state := _dungeon.snapshot()
		direction = "Amenazas restantes · %d" % state.remaining
		if state.get("exitUnlocked",false):
			direction = _exit_guide.caption(_dungeon.cell_at(p.global_position),p.global_position,false)
			hint = "E · Completar y regresar" if _dungeon.interaction() == "complete" else "Salida abierta · Seguí el rumbo al portal"
		elif _dungeon is RiftPilot and state.get("state") == "failed":
			direction = _exit_guide.caption(_dungeon.cell_at(p.global_position),p.global_position,true)
			hint = "E · Regresar al refugio" if _dungeon.interaction() == "abandon" else "Tiempo agotado · Volvé a la entrada"
	var gold := _rewards.workshop.wallet_gold()
	var bag := _rewards.inventory.bag_count()
	_prize_time = maxf(0, _prize_time - elapsed)
	var stored := _last_stash
	if _hub_contracts_available():
		stored = _rewards.inventory.stash_count()
	if stored != _last_stash:
		_prize = "Alijo  %d   ·   Mochila  %d" % [stored,bag]
		_prize_time = 2.5
	elif gold < _last_gold:
		_prize = "Gasto  %d oro   ·   Saldo  %d" % [_last_gold-gold,gold]
		_prize_time = 2.5
	elif gold > _last_gold or bag > _last_bag:
		var changes := PackedStringArray()
		if gold > _last_gold: changes.append("+%d oro" % (gold - _last_gold))
		if bag > _last_bag: changes.append("+%d pieza(s)" % (bag - _last_bag))
		_prize = "   ·   ".join(changes)
		_prize_time = 1.9
	var weapon_id := p.equipment_actor.weapon_id
	if _last_weapon_id != weapon_id:
		_last_weapon_id = weapon_id
		_prize = "Sin arma · I para equipar" if weapon_id.is_empty() else "Equipado · " + p.equipment_actor.label
		_prize_time = 2.6
	_last_stash = stored
	_last_bag = bag
	_last_gold = gold
	var info := "%d oro   ·   Mochila %d/%d" % [gold, bag, _rewards.inventory.capacity]
	if _prize_time > 0:
		info = _prize
	elif bag == _rewards.inventory.capacity:
		info = "Mochila llena · I para revisar el equipo"
	elif not _trail.tracker.rows.is_empty() and _trail.tracker.selected.is_empty():
		info = "Esc · Elegí un contrato para seguir"
	_display.foe = _focus_enemy(p)
	_display.update_state(p, region, direction, hint, info, elapsed)

func _focus_enemy(p: Player) -> Dictionary:
	var closest: EnemyActor
	var focused: EnemyActor
	_display.warning = {}
	var best := 14.0 * 14.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy is EnemyActor or not enemy.health.alive():
			continue
		if enemy.state == EnemyActor.State.WINDUP and (
			_display.warning.is_empty() or enemy.timer < _display.warning.remaining):
			var next: Dictionary = enemy.warning_at(p.global_position)
			if not next.is_empty():
				_display.warning = next
		if focused != null or not _camera.is_position_in_frustum(enemy.global_position + Vector3.UP):
			continue
		if enemy.get_instance_id() == p.cursor_target_id:
			focused = enemy
			continue
		var d: float = p.global_position.distance_squared_to(enemy.global_position)
		if d < best:
			best = d
			closest = enemy
	if focused != null:
		return focused.inspection()
	return closest.inspection() if is_instance_valid(closest) else {}
