extends Node3D
const Look = preload("res://scripts/character/appearance.gd")

const Inputs = preload("res://scripts/input_actions.gd")
const Player = preload("res://scripts/player.gd")
const PartyEnemy=preload("res://scripts/coop/campaign_enemy.gd")
var party
var party_visit:=0
const Enemy = preload("res://scripts/enemy.gd")
const CombatPath = preload("res://scripts/combat.gd")
const Session = preload("res://scripts/session.gd")
const Streak=preload("res://scripts/integration/kill_streak.gd")
var kill_streak=Streak.new()
var _pack_labels := preload("res://scripts/bestiary_c/pack_labels.gd").new()
const GroundLootReadout = preload("res://scripts/presentation_v2/loot_pickup_readability/ground_readout.gd")
const Hud = preload("res://scripts/hud.gd")
const Audiovisual = preload("res://scripts/integration/audiovisual_session.gd")
var audiovisual
const Collection = preload("res://scripts/integration/collection_session.gd")
const CodexView = preload("res://scripts/collection_view/collection.gd")
var collection = Collection.new()
var codex

const Inventory = preload("res://scripts/items/inventory.gd")
const Rewards = preload("res://scripts/items/rewards.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
const Chest = preload("res://scripts/items/chest.gd")
const ArsenalPanel=preload("res://scripts/ui/arsenal_panel.gd")
const SocketPanel=preload("res://scripts/ui/socket_panel.gd")
var legacy_inventory_panel
var legacy_workshop_panel
const InventoryPanel = preload("res://scripts/items/inventory_panel.gd")
const BuildInspector = preload("res://scripts/build_inspector_view/inspector.gd")
const ProgressionView = preload("res://scripts/progression_view/progression_view.gd")
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
var build_inspector
var progression_view
var _inspect_item_id := ""
var _inspect_revision := 0
var _inspect_last := {}
var _progression_revision := 0
var _progression_last := {}
const LootBridge = preload("res://scripts/integration/loot_bridge.gd")
const RewardIssuer = preload("res://scripts/integration/reward_issuer.gd")
const EquipmentStats = preload("res://scripts/integration/equipment_stats.gd")
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
const CubePanel = preload("res://scripts/workshop/cube_panel.gd")
var cube_panel
const WorkshopPanel = preload("res://scripts/workshop/workshop_panel.gd")
var workshop = Workshop.new()
var workshop_panel
const ArtisanPanel = preload("res://scripts/ui/artisan_panel.gd")
var artisan_panel
const MerchantPanel = preload("res://scripts/ui/merchant_panel.gd")
const StashPanel=preload("res://scripts/ui/stash_panel.gd")
var stash_panel
var merchant_panel
var _outlined_enemy: Node3D
# Fallback HUD focus is advisory only; cursor targeting remains immediate.
const HUD_FOCUS_INTERVAL := 0.10
var _hud_focus: Node3D
var _hud_focus_left := 0.0
const Paragon = preload("res://scripts/progression/paragon_allocation.gd")
const ParagonPanel = preload("res://scripts/progression/paragon_panel.gd")
var paragon
var paragon_panel
const Progression = preload("res://scripts/progression/progression.gd")
@export var loot2_requested: bool = false
var loot_bridge = LootBridge.new()
var equipment_stats = EquipmentStats.new()
var reward_issuer
var _spawn_sequence: int = 0
const CombatBridge = preload("res://scripts/integration/combat_bridge.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const ClassPanel = preload("res://scripts/character/class_panel.gd")
const Roster=preload("res://scripts/character/character_roster.gd")
var character_id: String = ""
const CLASS_SETTING := "edran/session_class"
var display_name := ""
var _presented_menu_id:int=0
var class_panel
var selected_class := Classes.DEFAULT
var _profile_root: String
var _changing_class := false
@export var requested_class := ""
const Profile = preload("res://scripts/character/character_profile.gd")
const Store = preload("res://scripts/character/profile_store.gd")
var battle = CombatBridge.new()
var profile_store = Store.new()
@export var calibrated_requested: bool = false
@export var checkpoints_enabled: bool = true
@export var admin_training := false
var calibrated: bool = false
var difficulty: int = 0
var next_difficulty: int = 0
var _run_id: String
var _profile_slot := -1
var _save_blocked := false
var checkpoint_status := ""
var _save_allowed := false
# Admin is a test overlay on this exact Arena, not a different scene.
var _admin_active := false
var _admin_unlock := false
var _admin_all_stops := false
var _admin_granted_waypoints: Array[String] = []
var _admin_jumping := false
const DIFFICULTIES := ["Normal","Difícil","Experto","Maestro"]


const Journal = preload("res://scripts/quests/journal.gd")
const TrainingNPC = preload("res://scripts/quests/npc.gd")
var journal = Journal.new()
var player
var inventory = Inventory.new()
var inventory_panel = InventoryPanel.new()
var session = Session.new()
var hud = Hud.new()
const TouchDeck = preload("res://scripts/integration_c/encargo_touch_deck.gd")
var _touch: TouchDeck
var remaining: int = 0
# Pending roaming actors are logical members of the current expedition.
const PackActivation=preload("res://scripts/integration/region_pack_activation.gd")
const SummonLedger=preload("res://scripts/integration/region_summon_ledger.gd")
const Blessings=preload("res://scripts/integration/regional/blessings.gd")
var blessings:Blessings
const RegionalTreasure=preload("res://scripts/integration/regional/treasure_chest.gd")
var regional_treasures:Dictionary={}
var _alerted_region_packs:Dictionary={}
var _regional_shields:Dictionary={}
const REGION_SPAWN_RADIUS := 68.0
const REGION_SPAWN_BATCH := 32
var _region_spawn_pending: Array[Dictionary] = []
var _region_spawn_timer := 0.0
var _region_population_last_usec := 0
var _region_population_last_batch := 0
var _region_population_peak_nodes := 0
var boss_spawned: bool = false
const DungeonBridge = preload("res://scripts/integration/dungeon_scene_bridge.gd")
const DungeonView = preload("res://scripts/world/dungeon_view.gd")
const DungeonPortal = preload("res://scripts/world/dungeon_portal.gd")
const DungeonPanel = preload("res://scripts/integration_c/c106_panel.gd")
const FOREST_VISIT := "res://scripts/integration_c/c106_crypt.gd"
const DungeonMap = preload("res://scripts/world/dungeon_minimap.gd")
const RegionBridge = preload("res://scripts/integration/region_scene_bridge.gd")
const RegionView = preload("res://scripts/world/region_view.gd")
const RoadDialogue = preload("res://scripts/roadside_c/dialogue.gd")
const RegionMap = preload("res://scripts/world/region_minimap.gd")
const WaypointPanel=preload("res://scripts/ui/transit_panel.gd")
var waypoint_panel
var waypoint_node:Node3D
var waypoint_cell:=Vector2i(-1,-1)
var waypoint_guide:=false
var _waypoint_material:StandardMaterial3D
var _waypoint_sign:Label3D
var waypoint_zones:Array=[]
const Transit=preload("res://scripts/integration/settlement/transit_catalog.gd")
var settlement_transit:Array=[]
var _refuge_act:=0
var _network_revision:=0
var waypoint_revision:=0

const RegionPanel = preload("res://scripts/world/region_panel.gd")
const Discovery = preload("res://scripts/integration/regional/discovery_session.gd")
var discovery
const CampaignSession = preload("res://scripts/integration/campaign/campaign_session.gd")
const CampaignJournal = preload("res://scripts/campaign_view/journal.gd")
const Interior = preload("res://scripts/world/interior_pilot.gd")
const ServiceCatalog = preload("res://scripts/interior_core/service_catalog.gd")
var campaign
var campaign_panel
var interior_view
var _campaign_npc := ""
var _campaign_dialogue := {}
var _campaign_context_revision := 0
var _campaign_sent := {}
# The active region is null in the refuge. Its data lives until Arena exits.
const FieldMemory = preload("res://scripts/integration_c/encargo_field_memory.gd")
var _field_memory := FieldMemory.new()
var _world_session: RegionBridge
var _world_rewards
var _world_run_id := ""
var region_journey
var region_view
const Village = preload("res://scripts/integration_c/encargo_villages.gd")
var _village: Village
var _village_sign: Node3D
var _village_talk: Village.Dialogue
var _village_origin := Vector3.ZERO
var _village_zoom := 13.0
var _traveler_panel: RoadDialogue
var _travelers := {}
var _trip_salt := 0
var region_map
var region_panel
const LocalRegionPanel = preload("res://scripts/world/local_region_panel.gd")
var local_region_panel
const Radiance = preload("res://scripts/landscapes_c/radiance.gd")
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
var _sun: DirectionalLight3D
var _visual: Dictionary
var _world_env: WorldEnvironment
var _base_environment: Environment
var _last_region_cell := Vector2i(-1,-1)
var region_layout: Dictionary = {}
var _pending_region_gate := ""
const RefugeView = preload("res://scripts/world/refuge_view.gd")
const RefugeMap = preload("res://scripts/world/refuge_map.gd")
@export var start_in_refuge := false
var in_refuge := false
var _return_refuge := false
var _refuge_pending := false
var refuge_view
var refuge_map
var _zone: Node3D
var _pickup_presentation_elapsed:=0.0
var _ground_selected:Node3D
var _ground_view_cache:Dictionary={}
var _ground_view_next:Dictionary={}
const PICKUP_PRESENTATION_INTERVAL:=0.20
var dungeon_run
var _dungeon_goal
var dungeon_view
var dungeon_portal
var dungeon_panel
var dungeon_minimap
var dungeon_layout: Dictionary = {}
var _transitioning := false
const MenuSettings=preload("res://scripts/ui/menu_settings.gd")
const PauseMenu = preload("res://scripts/ui/pause_menu.gd")
var pause_menu
const CharacterSheet = preload("res://scripts/ui/character_sheet.gd")
var character_sheet
const SkillAuthority=preload("res://scripts/integration/skill_authority.gd")
const SkillRuntime=preload("res://scripts/integration/skill_runtime.gd")
const SkillPanel=preload("res://scripts/ui/skill_panel.gd")
var skill_panel
const PassiveAuthority = preload("res://scripts/integration/passive_authority.gd")
const PassivePanel = preload("res://scripts/ui/passive_panel.gd")
var passive_authority
var passive_panel
const DefeatPanel = preload("res://scripts/integration_c/encargo_defeat.gd")
var _defeat_panel: DefeatPanel
var _defeat_offer := {}
var _defeat_slot := Vector3.ZERO
var _defeat_run := ""
var _owns_menu_pause := false
var _exiting := false
var _last_activity := ""
const ActionTrace=preload("res://scripts/integration/action_trace.gd")
var action_trace=ActionTrace.new()
const ExpeditionReport=preload("res://scripts/integration/expedition_report.gd")
var _expedition_report=ExpeditionReport.new()
var _last_expedition_report: Dictionary={}

var camera: Camera3D
# Fixed training rewards, not the encounter XP formula of Balance 2.0.
const TRAINING_XP_NORMAL := 600
const TRAINING_XP_BOSS := 1200

func _ready() -> void:
	# If F6 opens the old raw arena in the desktop editor, route back to title.
	# Explicit CLI diagnostic runs and headless test fixtures retain their entry.
	if DisplayServer.get_name()!="headless" and scene_file_path=="res://scenes/arena.tscn" and not Array(OS.get_cmdline_user_args()).any(func(arg): return arg in ["--demo","--training","--direct"]):
		set_process(false)
		set_physics_process(false)
		get_tree().call_deferred("change_scene_to_file","res://scenes/start_menu.tscn")
		return
	# Only orchestration and UI may process while menus pause the world.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Inputs.configure()
	var args := OS.get_cmdline_user_args()
	action_trace.enabled="--profile-actions" in args
	_run_id = "arena:" + Crypto.new().generate_random_bytes(16).hex_encode()
	var requested: bool = "--demo" not in args and "--training" not in args and (calibrated_requested or "--calibrated" in args or ProjectSettings.get_setting("edran/calibrated_combat",false))
	if "--demo" not in args and (requested or loot2_requested or "--loot2" in args or ProjectSettings.get_setting("edran/loot2_enabled", false)):
		if loot_bridge.enable() and equipment_stats.enable(loot_bridge):
			inventory.configure_loot2(loot_bridge)
			reward_issuer = RewardIssuer.new(loot_bridge, _run_id, randi())
		else:
			inventory.configure_loot2(null)
	calibrated = requested and inventory.mode() == "loot2" and battle.enable()
	_save_allowed = calibrated and checkpoints_enabled and not admin_training and "--no-save" not in args
	_profile_root = profile_store.directory
	var candidate: Variant = requested_class if not requested_class.is_empty() else ProjectSettings.get_setting(CLASS_SETTING,Classes.DEFAULT)
	if calibrated and Classes.valid(candidate): selected_class = candidate
	var roster_id:Variant=ProjectSettings.get_setting("edran/session_character_id","")
	if _save_allowed and requested_class.is_empty() and Roster.valid_id(roster_id):
		character_id=roster_id
	profile_store.directory = Roster.directory(_profile_root,character_id if not character_id.is_empty() else selected_class)
	if Roster.archived(profile_store.directory):
		_save_allowed=false
		_save_blocked=true
	var restored := {}
	var temporary: Variant = ProjectSettings.get_setting("edran/temporary_character",{})
	var appearance := {}
	ProjectSettings.set_setting("edran/temporary_character",{})
	if calibrated and not admin_training and not _save_allowed and temporary is Dictionary and temporary.get("classId")==selected_class and Profile.valid_display_name(temporary.get("name")) and temporary.get("difficulty") in [0,1,2,3]:
		display_name=temporary.name
		difficulty=temporary.difficulty
		appearance = Look.normalized(selected_class,temporary.get("appearance",{}))
	if _save_allowed:
		for entry in profile_store.candidates():
			restored = Profile.reconstruct(entry.profile,loot_bridge,equipment_stats,_run_id,selected_class,character_id)
			if not restored.is_empty():
				_profile_slot = entry.slot
				checkpoint_status = "Personaje cargado · sesión nueva"
				break
		if restored.is_empty() and profile_store.has_files():
			_save_blocked = true
			checkpoint_status = "Guardado incompatible/dañado; no se sobrescribirá."
	if not restored.is_empty():
		display_name = restored.displayName
		appearance = restored.appearance
		waypoint_zones=restored.waypointZones
		settlement_transit=restored.get("settlementTransit",[])
		inventory = restored.inventory
		workshop = restored.workshop
		difficulty = restored.difficulty
	next_difficulty = difficulty
	journal.start("arena_training")
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -35, 0)
	light.light_energy = 1.4
	_sun = light
	light.shadow_enabled = true
	add_child(light)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#171f26")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#bcc9db")
	env.ambient_light_energy = 0.55
	Radiance.configure(env)
	world.environment = env
	_world_env = world
	_base_environment = env
	add_child(world)
	add_to_group(Graphics.GROUP)
	apply_graphics(MenuSettings.read_visual())
	player = Player.new()
	player.attack_mode = MenuSettings.read_combat_mode() if _save_allowed else clampi(int(ProjectSettings.get_setting("edran/attack_mode",1)),0,2)
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.action_trace=action_trace
	player.configure_feedback_pool("--pooled-feedback" in args)
	player.character_class = selected_class
	player.appearance = Look.defaults(selected_class) if calibrated and not admin_training and appearance.is_empty() and "--legacy-ui" not in args else appearance
	if inventory.mode() == "loot2":
		player.progression = restored.progression if not restored.is_empty() else Progression.new(equipment_stats.required)
	paragon = restored.paragon if not restored.is_empty() else Paragon.new(player.progression)
	if calibrated:
		passive_authority = restored.passive if not restored.is_empty() else PassiveAuthority.new()
		if not passive_authority.ready() and not passive_authority.configure(selected_class,player.progression,"",character_id):
			passive_authority = null
			_save_allowed = false
			checkpoint_status = "Atlas no disponible; guardado suspendido."
	paragon.changed.connect(_refresh_equipped_stats)
	player.position = Vector3(0, 0.1, 4)
	add_child(player)
	audiovisual = Audiovisual.new()
	audiovisual.configure_feedback_pool("--pooled-feedback" in args)
	add_child(audiovisual)
	player.presentation_event.connect(audiovisual.emit_event)
	player.presentation_event.connect(_streak_event)
	player.strike.connect(_streak_strike)
	var listener := AudioListener3D.new()
	player.add_child(listener)
	listener.make_current()
	player.bind_equipment(inventory)
	inventory.character_class = player.character_class
	inventory.level = player.progression.snapshot().level
	player.progression.changed.connect(_on_progression_changed)
	if workshop.ready() or workshop.enable(inventory, equipment_stats, _run_id):
		workshop.difficulty = difficulty
		workshop.changed.connect(_refresh_equipped_stats)
	if calibrated and not workshop.ready():
		calibrated = false
		_save_allowed = false
	if requested and not calibrated:
		checkpoint_status = "Combate calibrado no disponible; entrenamiento."
	player.calibrated = calibrated
	if calibrated and passive_authority!=null: passive_authority.changed.connect(_refresh_equipped_stats)
	player.combat_bridge = battle
	player.combat_stats_provider = _combat_snapshot
	player.resonance_context_changed.connect(_refresh_equipped_stats)
	if calibrated and restored.is_empty():
		_grant_starter_weapon()
	# Workshop emits after validating canonical inventory changes; do not
	# evaluate the same snapshot twice through Inventory and Workshop.
	if not workshop.ready(): inventory.changed.connect(_refresh_equipped_stats)
	_refresh_equipped_stats()
	if calibrated and not player.apply_calibrated_stats(true):
		calibrated = false
		player.calibrated = false
		_save_allowed = false
		checkpoint_status = "Perfil de combate inválido; entrenamiento."
	if calibrated:
		player.skill_authority=restored.skills if not restored.is_empty() else SkillAuthority.new()
		if restored.is_empty() and not player.skill_authority.configure(selected_class,player.progression,null,character_id):
			player.skill_authority=null
			_save_allowed=false
		if player.skill_authority!=null:
			player.skill_runtime=SkillRuntime.new()
			player.skill_runtime.configure(player,player.skill_authority)
			player.add_child(player.skill_runtime)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13
	camera.rotation_degrees.x = -50
	add_child(camera)
	camera.current = true
	_update_camera(1.0)
	add_child(hud)
	if _touch == null and TouchDeck.enabled():
		_touch = TouchDeck.new()
	if _touch != null:
		_touch.mount(self)
	elif calibrated and not admin_training and "--legacy-ui" not in args:
		hud.enable_shared_combat_bar()
	hud.return_requested.connect(func():
		if not player.inventory_open and region_journey!=null:
			player.block_menu_click=true
			_begin_field_return())
	hud.menu_requested.connect(func():
		if not player.inventory_open and not _transitioning: _toggle_menu(pause_menu))
	if calibrated and "--legacy-ui" not in args:
		# Restore the fixed equipment slots and bag as the primary panel.
		legacy_inventory_panel=ArsenalPanel.new()
		legacy_inventory_panel.inventory=inventory
		legacy_inventory_panel.workshop=workshop
		legacy_inventory_panel.compare_provider=_compare_item
		legacy_inventory_panel.open_legacy=func():_toggle_menu(inventory_panel)
		add_child(legacy_inventory_panel)
		inventory_panel.workshop=workshop
		inventory_panel.open_alternate=func():_toggle_menu(legacy_inventory_panel)
		var gem_action:=func(id):
			if workshop_panel is SocketPanel:
				_toggle_menu(workshop_panel)
				workshop_panel.focus_gem(id)
		inventory_panel.open_gem=gem_action
		legacy_inventory_panel.open_gem=gem_action
	inventory_panel.inventory = inventory
	inventory_panel.compare_provider = _compare_item
	inventory_panel.drop_provider = _drop_bag_item
	if workshop.cube_ready(): inventory_panel.identity_provider = workshop.identity
	if calibrated: inventory_panel.inspect_selected = _open_build_inspector
	add_child(inventory_panel)
	if workshop.ready():
		if calibrated and "--legacy-ui" not in args:
			legacy_workshop_panel=WorkshopPanel.new()
			legacy_workshop_panel.authority=workshop
			legacy_workshop_panel.inventory=inventory
			add_child(legacy_workshop_panel)
			workshop_panel=SocketPanel.new()
			workshop_panel.open_legacy=func():_toggle_menu(legacy_workshop_panel)
			workshop_panel.open_inventory=func():_toggle_menu(inventory_panel)
		else:workshop_panel=WorkshopPanel.new()
		workshop_panel.authority = workshop
		workshop_panel.inventory = inventory
		add_child(workshop_panel)
		if calibrated:
			artisan_panel = ArtisanPanel.new()
			artisan_panel.authority = workshop
			artisan_panel.inventory = inventory
			artisan_panel.open_workshop = func():
				var target=legacy_workshop_panel if legacy_workshop_panel!=null else workshop_panel
				_toggle_menu(target)
				if target.has_method("show_affixes"):target.show_affixes()
			artisan_panel.open_gems = func(): _toggle_menu(workshop_panel)
			artisan_panel.open_trade = func(role: String):
				if role in ["herrero","armero"] and _vendor_nearby(role):
					merchant_panel.vendor = role
					_toggle_menu(merchant_panel)
			add_child(artisan_panel)
			merchant_panel=MerchantPanel.new()
			merchant_panel.authority=workshop
			merchant_panel.compare_provider=_compare_merchant
			merchant_panel.character_id=Profile.campaign_id(selected_class,character_id)
			merchant_panel.allowed=func(): return _merchant_contact()
			add_child(merchant_panel)
			if workshop.bind_stash_access(Profile.campaign_id(selected_class,character_id),_stash_contact):
				stash_panel=StashPanel.new()
				stash_panel.authority=workshop
				stash_panel.inventory=inventory
				add_child(stash_panel)
	if workshop.cube_ready():
		cube_panel = CubePanel.new()
		cube_panel.authority = workshop
		cube_panel.inventory = inventory
		cube_panel.progression = player.progression
		cube_panel.stat_provider = func(): return player.stat_preview
		add_child(cube_panel)
	if calibrated:
		paragon_panel = ParagonPanel.new()
		paragon_panel.paragon = paragon
		paragon_panel.progression = player.progression
		add_child(paragon_panel)
		class_panel = ClassPanel.new()
		class_panel.character_class = selected_class
		class_panel.has_checkpoint = _has_class_checkpoint
		class_panel.select_character = switch_character
		class_panel.saving_enabled = _save_allowed
		add_child(class_panel)
	if calibrated:
		dungeon_panel = DungeonPanel.new()
		dungeon_panel.can_visit = _forest_available
		dungeon_panel.prepare = _selected_dungeon
		dungeon_panel.leave = abandon_dungeon
		dungeon_panel.report_provider = expedition_report_snapshot
		add_child(dungeon_panel)
		dungeon_minimap = DungeonMap.new()
		dungeon_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(dungeon_minimap)
		dungeon_minimap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		dungeon_minimap.offset_left = -208
		dungeon_minimap.offset_top = -208
		dungeon_minimap.offset_right = -8
		dungeon_minimap.offset_bottom = -8
		dungeon_minimap.hide()
	if calibrated:
		campaign = restored.campaign if not restored.is_empty() else CampaignSession.new()
		if not restored.is_empty():
			# Old checkpoints may include pending reservations from a previous world.
			campaign.elites.bindings = FieldMemory.claimed(campaign.elites.bindings)
		if restored.is_empty() and not campaign.configure(Profile.campaign_id(selected_class,character_id)):
			_save_allowed = false
			checkpoint_status = "Diario no disponible; guardado suspendido."
		campaign_panel = CampaignJournal.new()
		add_child(campaign_panel)
		campaign_panel.configure(_campaign_snapshot,_campaign_action)
		build_inspector = BuildInspector.new()
		build_inspector.layer = 23
		build_inspector.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(build_inspector)
		Obsidian.mount(build_inspector.panel,16,true)
		build_inspector.configure(_inspection_snapshot,_inspection_action)
		progression_view = ProgressionView.new()
		progression_view.layer = 23
		progression_view.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(progression_view)
		Obsidian.mount(progression_view.panel,16,true)
		progression_view.configure(_progression_snapshot,func(_intent): return false)
		progression_view.heading.text = "PROGRESIÓN · Renacer pendiente de integración"
		region_panel = RegionPanel.new()
		region_panel.enter = _start_region
		add_child(region_panel)
		waypoint_panel=WaypointPanel.new()
		waypoint_panel.snapshot=_waypoint_snapshot
		waypoint_panel.request=_waypoint_intent
		waypoint_panel.network_snapshot=_network_snapshot
		waypoint_panel.network_request=_network_request
		add_child(waypoint_panel)
		local_region_panel = LocalRegionPanel.new()
		local_region_panel.toggle_route=func(value:bool):
			waypoint_guide=value
			_update_waypoint_maps()
		local_region_panel.request_return=func():
			if _return_safe():
				_close_panels()
				_begin_field_return()
		add_child(local_region_panel)
		region_map = RegionMap.new()
		region_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(region_map)
		region_map.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		region_map.offset_left = -208
		region_map.offset_top = -208
		region_map.offset_right = -8
		region_map.offset_bottom = -8
		region_map.hide()
	if calibrated and passive_authority != null:
		passive_panel = PassivePanel.new()
		passive_panel.authority = passive_authority
		passive_panel.evaluate_sources = _preview_atlas
		add_child(passive_panel)
	pause_menu = PauseMenu.new()
	if calibrated and not admin_training and campaign!=null:pause_menu.world=self
	pause_menu.resume = _close_panels
	pause_menu.save = save_character
	pause_menu.return_title = _return_title
	if calibrated and not admin_training:
		pause_menu.admin_snapshot = _admin_snapshot
		pause_menu.admin_apply = _admin_request
	pause_menu.context = _pause_context
	pause_menu.navigate = _navigate_pause
	pause_menu.destinations = _pause_destinations
	if calibrated:
		pause_menu.combat_mode=func():return player.attack_mode
		pause_menu.set_combat_mode=_set_combat_mode
	add_child(pause_menu)
	character_sheet = CharacterSheet.new()
	character_sheet.configure(player,inventory,func(): return "Dificultad: %s · próxima: %s\nF6 guardar · F9 cargar · F7/F8 dificultad\nCombate: %s\n%s" % [DIFFICULTIES[difficulty],DIFFICULTIES[next_difficulty],["Clásico","Manual móvil","Automático móvil"][player.attack_mode],checkpoint_status])
	add_child(character_sheet)
	if player.skill_authority!=null:
		skill_panel=SkillPanel.new()
		skill_panel.authority=player.skill_authority
		skill_panel.read_effective=func(): return player.stat_preview.get("effective", {})
		skill_panel.can_edit=func(): return (in_refuge or admin_training or _admin_active) and player.health.alive() and not _transitioning and not _changing_class
		add_child(skill_panel)
	if campaign != null:
		codex = CodexView.new()
		add_child(codex)
		codex.configure(func(): return collection.snapshot(campaign))
	inventory.condition_book.configure(profile_store.directory if _save_allowed and not _save_blocked else "",Profile.campaign_id(selected_class,character_id))
	_defeat_panel = DefeatPanel.new()
	add_child(_defeat_panel)
	_defeat_panel.chosen.connect(_choose_revive)
	_village_talk = Village.Dialogue.new()
	add_child(_village_talk)
	_traveler_panel = RoadDialogue.new()
	add_child(_traveler_panel)
	for window in _menu_windows():
		window.process_mode = Node.PROCESS_MODE_ALWAYS
		window.panel.visibility_changed.connect(_sync_menu_pause)
	if calibrated:
		refuge_map = RefugeMap.new()
		refuge_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(refuge_map)
		refuge_map.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		refuge_map.offset_left = -208
		refuge_map.offset_top = -208
		refuge_map.offset_right = -8
		refuge_map.offset_bottom = -8
		refuge_map.hide()
	get_viewport().size_changed.connect(_fit_minimaps)
	_fit_minimaps()
	if calibrated and start_in_refuge:
		_build_refuge()
		_snap_camera()
	else:
		_build_arena_world()
	_refresh_hud()
	hud.set_quest("Refugio · explorá y acercate a una entrada." if in_refuge else journal.description("arena_training"))
	if admin_training: hud.notice.text="Laboratorio · sin guardado · Esc para salir"
	var open_admin:bool=ProjectSettings.get_setting("edran/open_admin_on_entry",false)
	ProjectSettings.set_setting("edran/open_admin_on_entry",false)
	if open_admin and calibrated and not admin_training: _open_admin_on_entry.call_deferred()

func _open_admin_on_entry() -> void:
	if not is_instance_valid(pause_menu) or not is_instance_valid(pause_menu._admin): return
	_toggle_menu(pause_menu)
	pause_menu._open_admin()

func _fit_minimaps() -> void:
	var width:=get_viewport().get_visible_rect().size.x
	var side:=clampf((width-650.0)*.5-20.0,80.0,200.0)
	for map in [refuge_map,region_map,dungeon_minimap]:
		if not is_instance_valid(map): continue
		if _touch!=null:
			var unit := minf(width/1280.0,get_viewport().get_visible_rect().size.y/720.0)
			map.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			map.offset_left = -196*unit
			map.offset_top = 151*unit
			map.offset_bottom = 327*unit
			map.offset_right = -20*unit
			map.queue_redraw()
			continue
		map.offset_left=-side-8
		map.offset_top=-side-8
		map.queue_redraw()

func apply_graphics(values: Dictionary) -> void:
	_visual = values.duplicate()
	_sun.shadow_enabled = _visual.shadows
	Graphics.environment(_base_environment,_visual)
	if _world_env.environment != _base_environment:
		Graphics.environment(_world_env.environment,_visual)

func _set_region_environment(biome: String) -> void:
	var env := RegionView.Presentation.make_environment(biome)
	if env == null:
		_world_env.environment = _base_environment
		return
	Radiance.configure(env,biome)
	Graphics.environment(env,_visual)
	_world_env.environment = env

func _build_refuge(act:int=-1,preserve_vitals:bool=false) -> void:
	if act>=0:_refuge_act=clampi(act,0,4)
	elif not region_layout.is_empty():_refuge_act=clampi(int(RegionBridge.Catalog.get_region(region_layout.get("zoneId","")).get("actIndex",_refuge_act)),0,4)
	interior_view = null
	if region_journey!=null: region_journey.park_at_refuge()
	region_journey = null
	region_view = null
	region_layout = {}
	_pending_region_gate = ""
	if region_map != null: region_map.hide()
	in_refuge = true
	_return_refuge = false
	_refuge_pending = false
	remaining = 0
	refuge_view = RefugeView.new()
	refuge_view.configure(inventory.level,_refuge_act)
	if _refuge_act>0: _set_region_environment(["forest","ash","frost","citadel","abyss"][_refuge_act])
	_zone = refuge_view
	_zone.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_zone)
	_build_waypoint(Vector3.ZERO)
	if preserve_vitals:
		player.global_position=RefugeView.SPAWN
		player.velocity=Vector3.ZERO
		player.active=true
	else:player.reset_expedition(RefugeView.SPAWN)
	refuge_map.show()
	refuge_map.update_marker(player.global_position,inventory.level)
	hud.notice.text = Transit.REFUGES[_refuge_act]+" · Acercate a una puerta · E"
	_campaign_visit("town")

var _return_time:=0.0
var _return_origin:=Vector3.ZERO
var _return_health:=0

func _build_waypoint(pos:Vector3)->void:
	if waypoint_panel==null:return
	waypoint_node=Node3D.new()
	waypoint_node.name="TransitStone"
	_zone.add_child(waypoint_node)
	waypoint_node.position=pos
	var stone:=MeshInstance3D.new()
	var cylinder:=CylinderMesh.new()
	cylinder.top_radius=1.5;cylinder.bottom_radius=1.8;cylinder.height=.45
	cylinder.radial_segments=12
	stone.mesh=cylinder
	stone.position.y=.23
	var base:=StandardMaterial3D.new()
	base.albedo_color=Color("#303e48")
	base.roughness=.85
	stone.material_override=base
	waypoint_node.add_child(stone)
	_waypoint_material=StandardMaterial3D.new()
	_waypoint_material.emission_enabled=true
	var ring:=MeshInstance3D.new()
	var torus:=TorusMesh.new()
	torus.inner_radius=1.03
	torus.outer_radius=1.34
	ring.mesh=torus
	ring.position.y=.49
	ring.material_override=_waypoint_material
	waypoint_node.add_child(ring)
	var crystal:=MeshInstance3D.new()
	var prism:=CylinderMesh.new()
	prism.top_radius=0.;prism.bottom_radius=.55;prism.height=2.6;prism.radial_segments=4
	crystal.mesh=prism
	crystal.position.y=1.75
	crystal.material_override=_waypoint_material
	waypoint_node.add_child(crystal)
	var beam:=MeshInstance3D.new()
	var column:=CylinderMesh.new()
	column.top_radius=.08;column.bottom_radius=.08;column.height=7.;column.radial_segments=8
	beam.mesh=column
	beam.position.y=4.8
	beam.material_override=_waypoint_material
	waypoint_node.add_child(beam)
	_waypoint_sign=Label3D.new()
	_waypoint_sign.position.y=3.7
	_waypoint_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_waypoint_sign.font_size=44
	_waypoint_sign.outline_size=10
	_waypoint_sign.no_depth_test=true
	_waypoint_sign.visibility_range_end=32.
	waypoint_node.add_child(_waypoint_sign)
	_update_waypoint_appearance()

func _update_waypoint_appearance()->void:
	if not is_instance_valid(waypoint_node):return
	var activated:bool=in_refuge or _admin_all_stops or (region_journey!=null and region_journey.zone() in waypoint_zones)
	var color:=Color("#61daef") if activated else Color("#efb74d")
	_waypoint_material.albedo_color=color.darkened(.3)
	_waypoint_material.emission=color
	_waypoint_material.emission_energy_multiplier=2.05 if activated else 1.12
	_waypoint_sign.modulate=color
	_waypoint_sign.text="TRÁNSITO ACTIVO · E" if activated else "PIEDRA SIN ACTIVAR · E"

func _update_waypoint_maps()->void:
	if region_journey==null or not is_instance_valid(region_map):return
	region_map.set_waypoint(waypoint_cell,_admin_all_stops or region_journey.zone() in waypoint_zones,region_view.tile_size,waypoint_guide and not _admin_all_stops)

func _near_waypoint()->bool:
	return is_instance_valid(waypoint_node) and (in_refuge or region_journey!=null) and interior_view==null and player.global_position.distance_to(waypoint_node.global_position)<2.4

func _waypoint_snapshot()->Dictionary:
	waypoint_revision+=1
	var zone:String=region_journey.zone() if region_journey!=null else ("town" if in_refuge and interior_view==null else "arena")
	var discovered:Array=["town"]
	for z in waypoint_zones:discovered.append(z)
	if _world_session!=null:
		for z in _world_session.visited():
			if z not in discovered:discovered.append(z)
	var unlocked:Array=["waypoint/town"]
	for z in waypoint_zones:unlocked.append("waypoint/"+z)
	var at: String="waypoint/"+zone if _near_waypoint() and "waypoint/"+zone in unlocked else ""
	var available:Array=[]
	var reasons:Dictionary={}
	if zone=="town" and not at.is_empty():
		for z in waypoint_zones:
			if _admin_unlock or RegionBridge.eligible(z,inventory.level):available.append("waypoint/"+z)
			else:reasons["waypoint/"+z]="Requiere mayor nivel."
	var safe:bool=region_journey!=null and _return_safe()
	return {"characterId":Profile.campaign_id(selected_class,character_id),"revision":waypoint_revision,"currentZone":zone,"discoveredZoneIds":discovered,"unlockedWaypointIds":unlocked,"availableWaypointIds":available,"destinationReasons":reasons,"atWaypointId":at,"actorAlive":player.health.alive(),"inCombat":region_journey!=null and not safe,"travelBlocked":zone=="arena" or admin_training,"canReturn":safe and zone in ["f0","f1","f2","f3","f4"],"returnReason":"Regreso no disponible","channelState":"idle","channelRemainingMs":0,"channelReason":""}

func _waypoint_intent(intent:Dictionary)->void:
	if not waypoint_panel.panel.visible or intent.get("revision")!=waypoint_revision or intent.get("characterId")!=Profile.campaign_id(selected_class,character_id):return
	var kind:String=intent.get("kind","")
	var z:String=intent.get("zoneId","")
	if kind=="travel" and in_refuge and _near_waypoint() and z in waypoint_zones:
		if _start_region(z,-1,true):return
	elif kind=="return" and z=="town" and _return_safe():
		_close_panels()
		_begin_field_return()
		return
	waypoint_panel.refresh()

func _network_current()->String:
	if is_instance_valid(_village) and region_journey!=null:return "village/"+region_journey.zone()
	if in_refuge and interior_view==null:return Transit.hub(_refuge_act)
	if region_journey!=null:return region_journey.zone()
	return ""

func _network_contact()->bool:
	if not calibrated or admin_training or _transitioning or _save_blocked or not player.health.alive() or interior_view!=null or dungeon_run!=null or _return_time>0:return false
	if is_instance_valid(_village):
		return player.global_position.distance_to(_village.to_global(Village.TRANSIT))<2.4
	if in_refuge:return _near_waypoint()
	return region_journey!=null and not _network_current().is_empty() and _near_waypoint() and _road_safe() and (_admin_all_stops or _network_current() in waypoint_zones)

func _network_snapshot()->Dictionary:
	_network_revision+=1
	var current:=_network_current()
	var meta:=Transit.get_stop(current,_admin_all_stops)
	var rows:Array=[]
	var contact:=_network_contact()
	var source_open:=Transit.unlocked(current,waypoint_zones,settlement_transit,_admin_all_stops)
	for act in range(5):
		for stop in Transit.stops(act,_admin_all_stops):
			var unlocked:=Transit.unlocked(stop.id,waypoint_zones,settlement_transit,_admin_all_stops)
			var allowed:bool=unlocked and contact and source_open and stop.id!=current and (_admin_all_stops or inventory.level>=stop.level)
			var reason:="Viaje disponible" if allowed else ("Estás aquí" if stop.id==current else ("Visitá y activá su piedra" if not unlocked else ("Requiere nivel %d"%stop.level if inventory.level<stop.level and not _admin_all_stops else "Acercate a una piedra activa")))
			rows.append(stop.merged({"unlocked":unlocked,"here":stop.id==current,"allowed":allowed,"reason":reason}))
	return {"revision":_network_revision,"act":int(meta.get("act",RegionBridge.Catalog.get_region(region_layout.get("zoneId","")).get("actIndex",_refuge_act))),"location":meta.get("name",RegionBridge.World.display_name(current)),"allStops":_admin_all_stops,"notice":"Piedra en contacto" if contact else "Mapa de consulta · viaje desde una piedra","stops":rows}

func _activate_settlement(id:String)->bool:
	if _admin_all_stops or id=="town" or id in settlement_transit:return true
	if not Transit.valid_discoveries(settlement_transit+[id]):return false
	settlement_transit.append(id)
	if _save_allowed and not save_character():
		settlement_transit.pop_back()
		return false
	return true

func _network_request(intent:Dictionary)->Dictionary:
	if intent.size()!=2 or intent.get("revision")!=_network_revision or not intent.get("id") is String or not waypoint_panel.panel.visible or (party==null and not get_tree().paused):
		return _admin_result(false,"Solicitud de tránsito vencida.")
	var id:String=intent.id
	var current:=_network_current()
	var target:=Transit.get_stop(id,_admin_all_stops)
	if target.is_empty() or current==id or not _network_contact() or not Transit.unlocked(current,waypoint_zones,settlement_transit,_admin_all_stops) or not Transit.unlocked(id,waypoint_zones,settlement_transit,_admin_all_stops):
		return _admin_result(false,"Piedra no disponible o destino sin descubrir.")
	if not _admin_all_stops and inventory.level<target.level:return _admin_result(false,"Requiere mayor nivel.")
	if _network_travel(target):return _admin_result(true,"Viaje realizado.")
	return _admin_result(false,"No se pudo preparar el viaje. Se conserva la ubicación.")

func _network_travel(target:Dictionary)->bool:
	var destination:String=target.anchor
	var current_anchor:String=region_journey.zone() if region_journey!=null else "town"
	# Same region: move between the annex and its physical stone without
	# replacing the regional map or replaying any reward.
	if destination==current_anchor and destination!="town":
		if _save_allowed and not save_character():return false
		_close_panels()
		if target.kind=="village" and not is_instance_valid(_village):return _enter_village_from_transit()
		if target.kind=="region" and is_instance_valid(_village):
			_leave_village()
			return true
		if target.kind=="field" and is_instance_valid(_village):
			_leave_village()
			if is_instance_valid(waypoint_node):
				player.global_position=waypoint_node.global_position+Vector3(0,.1,0)
				_snap_camera()
				return true
		return false
	var journey:RegionBridge=_world_session
	var fresh:=journey==null
	if fresh and destination!="town":
		journey=RegionBridge.new()
		if not journey.configure("world:"+Crypto.new().generate_random_bytes(16).hex_encode(),randi() if party==null else party.world_seed,next_difficulty):return false
	journey=journey if destination!="town" or current_anchor!="town" else null
	var prep:Dictionary={}
	var view
	# No separate mode or map graph is installed; the existing route attests a
	# one-time, validated destination. Preparation is side-effect free.
	if journey!=null:
		if party!=null:
			journey.party_level=party.level
			journey.party_size=party.party_size
		journey.difficulty=next_difficulty
		journey.campaign=campaign
		if _admin_active:journey.enable_admin(_admin_unlock,_admin_all_stops)
		journey.travel.permit_settlement(destination)
		prep=journey.prepare(destination,inventory.level,battle,false,true)
		if not prep.is_empty() and destination!="town":
			view=RegionView.new()
			if not view.configure(prep.layout):
				view.free()
				view=null
				prep={}
		if prep.is_empty():
			journey.travel.permit_settlement("")
			return false
	if _save_allowed and not save_character():
		if is_instance_valid(view):view.free()
		if journey!=null:journey.travel.permit_settlement("")
		return false
	if journey!=null and is_instance_valid(discovery):discovery.cancel()
	if journey!=null and not journey.commit(prep,inventory.level,battle):
		if is_instance_valid(view):view.free()
		journey.travel.permit_settlement("")
		return false
	_transitioning=true
	_admin_jumping=_admin_all_stops
	_close_panels()
	if destination=="town":
		_dispose_world()
		_fresh_run("refuge")
		_build_refuge(target.act,true)
		player.global_position=Vector3(0,.1,0)
		_snap_camera()
	else:
		_forget_promoted(prep)
		region_journey=journey
		if fresh:
			_world_session=journey
			_trip_salt = Time.get_ticks_usec() if party==null else party.world_seed
			_fresh_run("region")
			_world_rewards=reward_issuer
			_world_run_id=_run_id
		elif in_refuge:
			_fresh_run("region")
			reward_issuer=_world_rewards
			_run_id=_world_run_id
		_enter_region(prep,view,false,target.kind=="field")
		if target.kind=="village":_enter_village_from_transit()
	_admin_jumping=false
	_transitioning=false
	hud.notice.text="Viaje rápido · "+str(target.name)
	return true

func _enter_village_from_transit()->bool:
	if not is_instance_valid(_village_sign) or is_instance_valid(_village) or region_journey==null:return false
	# The anchor map is loaded normally; the safe annex remains the destination.
	player.global_position=_village_sign.global_position+Vector3(0,.1,0)
	_open_village(true)
	return true


func _return_safe() -> bool:
	return region_journey != null and region_journey.zone() in ["f0","f1","f2","f3","f4"] and _road_safe()

# Local visits check the same enemies and timers, without granting field travel.
func _road_safe() -> bool:
	if region_journey == null or interior_view != null or _transitioning or not player.health.alive() or player.attack_timer>0 or player.skill_timer>0 or player.dodge_timer>0: return false
	for row in _region_spawn_pending:
		if player.global_position.distance_squared_to(row.pos)<144.0: return false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and enemy.get_parent()==_zone and enemy.health.alive() and player.global_position.distance_to(enemy.global_position)<12.0: return false
	return true

func _begin_field_return() -> bool:
	if is_instance_valid(_village): return false
	if region_journey!=null and region_journey.zone() not in ["f0","f1","f2","f3","f4"]:
		hud.notice.text="El regreso rápido está habilitado desde los campos principales."
		return false
	if not _return_safe() or player.inventory_open:
		hud.notice.text="Alejate de los enemigos para regresar al Refugio."
		return false
	if _return_time>0:
		_return_time=0
		hud.notice.text="Regreso cancelado."
		return false
	_return_time=3.0
	_return_origin=player.global_position
	_return_health=player.health.current
	hud.notice.text="Regreso al Refugio · no te muevas (3 s). El mapa y el botín se conservan en esta sesión."
	return true

func _tick_field_return(delta:float) -> void:
	if _return_time<=0: return
	if not _return_safe() or player.inventory_open or player.global_position.distance_to(_return_origin)>.25 or player.health.current<_return_health:
		_return_time=0
		hud.notice.text="Regreso cancelado."
		return
	_return_time=maxf(0.,_return_time-delta)
	if _return_time>0:
		hud.notice.text="Regreso al Refugio · %.1f s"%_return_time
		return
	if _save_allowed and not save_character():
		hud.notice.text="No se pudo guardar; regreso cancelado."
		return
	_transitioning=true
	_dispose_world()
	_fresh_run("refuge")
	_build_refuge()
	_snap_camera()
	_transitioning=false
	hud.notice.text="Regresaste al Refugio. La exploración se conserva hasta cerrar la sesión."

func _go_refuge() -> bool:
	if admin_training: return false
	if interior_view != null: return false
	if not calibrated or dungeon_run != null or region_journey != null or in_refuge or _transitioning or player.inventory_open: return false
	# Explicit two-step exit if leaving an active training field.
	if not _refuge_pending and player.health.alive() and (remaining > 0 or get_tree().get_nodes_in_group("interactables").any(func(n): return n is Pickup and n.available())):
		_refuge_pending = true
		hud.notice.text = "H otra vez: volver al Refugio, dejar botín sin recoger."
		return false
	if _save_allowed and not save_character(): return false
	_transitioning = true
	_dispose_world()
	_fresh_run("refuge")
	_build_refuge()
	_snap_camera()
	_transitioning = false
	return true

func _build_arena_world() -> void:
	in_refuge = false
	_refuge_pending = false
	refuge_view = null
	if refuge_map != null: refuge_map.hide()
	_zone = Node3D.new()
	_zone.process_mode = Node.PROCESS_MODE_PAUSABLE
	_zone.name = "ArenaWorld"
	add_child(_zone)
	_make_box(Vector3(0, -0.25, 0), Vector3(28, 0.5, 28), Color("#4b5349"))
	for position in [Vector3(-14, 1, 0), Vector3(14, 1, 0)]:
		_make_box(position, Vector3(0.5, 2, 28), Color("#4a4844"))
	for position in [Vector3(0, 1, -14), Vector3(0, 1, 14)]:
		_make_box(position, Vector3(28, 2, 0.5), Color("#4a4844"))
	_make_box(Vector3(5, 0.75, 1), Vector3(2, 1.5, 3), Color("#77706a"))
	_make_box(Vector3(-5, 1, -4), Vector3(3, 2, 1), Color("#77706a"))
	var chest = Chest.new()
	if inventory.mode() != "demo":
		chest.payload_provider = _chest_payload
	chest.position = Vector3(-3, 0, 6)
	_zone.add_child(chest)
	var npc = TrainingNPC.new()
	npc.journal = journal
	npc.position = Vector3(4, 0, 8)
	_zone.add_child(npc)
	for p in [Vector3(-3, 0.1, -4), Vector3(0, 0.1, -6), Vector3(3, 0.1, -4)]:
		_spawn(p, false)

func _clear_cursor_selection() -> void:
	if is_instance_valid(_outlined_enemy): _outlined_enemy.visual.set_selected(false)
	_outlined_enemy=null
	_hud_focus=null
	_hud_focus_left=0.0
	if is_instance_valid(player): player.clear_cursor_target()

func _dispose_world() -> void:
	if _touch!=null: _touch.pad.reset()
	_leave_village()
	if region_journey!=null and is_instance_valid(_zone) and _zone==region_view and not region_layout.is_empty():
		_field_memory.leave(region_layout.zoneId,_zone)
	_village_sign = null
	_ground_selected=null
	_ground_view_cache.clear()
	_ground_view_next.clear()
	_pickup_presentation_elapsed=0.0
	if is_instance_valid(hud):
		hud.clear_streak()
		hud.clear_ground_loot()
	_alerted_region_packs.clear()
	kill_streak.reset()
	_region_spawn_pending.clear()
	_region_spawn_timer=0.0
	_region_population_last_usec=0
	_region_population_last_batch=0
	_region_population_peak_nodes=0
	_clear_cursor_selection()
	waypoint_node=null
	waypoint_cell=Vector2i(-1,-1)
	waypoint_guide=false
	_return_time=0
	if is_instance_valid(audiovisual): audiovisual.clear_world()
	_clear_campaign_context()
	interior_view = null
	regional_treasures.clear()
	blessings=null
	if is_instance_valid(discovery):
		discovery.cancel()
		discovery = null
	if is_instance_valid(hud.quest_label): hud.quest_label.get_parent().get_parent().show()
	if is_instance_valid(_world_env): _world_env.environment = _base_environment
	if is_instance_valid(camera): camera.size = 13
	if is_instance_valid(player):
		player.clear_basic_flights()
		if player.skill_runtime!=null:player.skill_runtime.clear_flights()
		if player.feedback.has_method("clear"):player.feedback.clear()
	if is_instance_valid(_zone):
		remove_child(_zone)
		_zone.queue_free()
	_zone = null

func _fresh_run(prefix: String) -> void:
	if is_instance_valid(hud):hud.clear_streak()
	_regional_shields.clear()
	kill_streak.reset()
	_run_id = prefix + ":" + Crypto.new().generate_random_bytes(16).hex_encode()
	_spawn_sequence = 0
	session = Session.new()
	reward_issuer = RewardIssuer.new(loot_bridge,_run_id,randi())
	remaining = 0
	boss_spawned = false

func _menu_windows() -> Array:
	return [inventory_panel,workshop_panel,legacy_inventory_panel,legacy_workshop_panel,artisan_panel,merchant_panel,stash_panel,paragon_panel,cube_panel,class_panel,dungeon_panel,pause_menu,region_panel,waypoint_panel,local_region_panel,passive_panel,character_sheet,skill_panel,campaign_panel,build_inspector,progression_view,codex,_traveler_panel,_village_talk,_defeat_panel].filter(func(w): return is_instance_valid(w) and is_instance_valid(w.panel))

func _sync_menu_pause() -> void:
	if _exiting or not is_inside_tree() or not is_instance_valid(player): return
	var opened := _menu_windows().filter(func(w): return w.panel.visible)
	var open := not opened.is_empty()
	var menu_id:int=opened[0].get_instance_id() if open else 0
	if menu_id!=_presented_menu_id and is_instance_valid(audiovisual):
		audiovisual.menu_event("close" if menu_id==0 else ("open" if _presented_menu_id==0 else "section"))
	_presented_menu_id=menu_id
	if open and not _owns_menu_pause and party==null:
		# Only release a pause owned by this arena.
		_owns_menu_pause = not get_tree().paused
		get_tree().paused = true
	elif (not open or party!=null) and _owns_menu_pause:
		_owns_menu_pause = false
		get_tree().paused = false
		player.block_menu_click = true
	if _touch!=null and player.inventory_open!=open: _touch.pad.reset()
	player.inventory_open = open
	if open: _clear_cursor_selection()
	if campaign_panel != null and not campaign_panel.panel.visible and not _campaign_npc.is_empty(): _clear_campaign_context()
	hud.set_paused(open)
	for map in [refuge_map,region_map,dungeon_minimap]:
		if is_instance_valid(map): map.modulate.a=0.0 if open else 1.0

func _close_panels() -> void:
	for window in _menu_windows():
		if window == codex and window.panel.visible: window.toggle()
		else: window.panel.hide()
	_sync_menu_pause()

func _toggle_menu(window) -> void:
	if window == null: return
	var was_open: bool = window.panel.visible
	_pending_region_gate = ""
	for other in _menu_windows():
		if other != window:
			if other == codex and other.panel.visible: other.toggle()
			else: other.panel.hide()
	if was_open:
		window.toggle()
	else:
		if window == campaign_panel: window.refresh()
		if window == dungeon_panel: window.configure(inventory.level,next_difficulty,dungeon_layout.get("activityId",""))
		if window == local_region_panel:
			if region_journey == null: return
			window.configure(region_layout,region_journey.exploration(),region_view.cell_at(player.global_position),inventory.level,region_view.dimensions_m(),region_view.site_placements,region_journey.discovered_sites(),waypoint_cell,_admin_all_stops or region_journey.zone() in waypoint_zones,region_view.tile_size,waypoint_guide and not _admin_all_stops,_return_safe())
		if window == region_panel:
			var current: String = region_journey.zone() if region_journey != null else "town"
			var discovered: Array = _world_session.visited() if _world_session!=null else ["town"]
			window.configure(70 if _admin_unlock else inventory.level,current,discovered,in_refuge and refuge_view.nearby(player) == "world","" if in_refuge or region_journey != null else ("Mazmorra" if dungeon_run != null else "Campo de entrenamiento"))
		window.toggle()
	_sync_menu_pause()

func _pause_targets() -> Dictionary:
	return {"inventory":inventory_panel,"skills":skill_panel,"sheet":character_sheet,"atlas":passive_panel,
		"paragon":paragon_panel,"progression":progression_view,"world":waypoint_panel if waypoint_panel!=null else region_panel,"journal":campaign_panel,
		"activities":dungeon_panel,"codex":codex,"workshop":workshop_panel,"cube":cube_panel,
		"local":local_region_panel}

func _pause_destinations() -> Dictionary:
	var targets := _pause_targets()
	var result := {}
	for id in targets:
		result[id]=is_instance_valid(targets[id])
	result.activities=result.activities and region_journey==null and interior_view==null and not admin_training
	result.world=result.world and not admin_training
	result.local=result.local and region_journey!=null and not is_instance_valid(_village)
	return result

func _navigate_pause(id: String) -> void:
	if not _pause_destinations().get(id,false): return
	_toggle_menu(_pause_targets()[id])

func _can_visit()->bool:
	return _save_allowed and not _save_blocked and not _admin_active and not admin_training and not _transitioning and not _changing_class and player.health.alive() and dungeon_run==null and (in_refuge or region_journey!=null or interior_view!=null)

func _pause_context() -> Dictionary:
	var location: String = Interior.Catalog.get_interior(interior_view.layout.id).name if interior_view != null else (Transit.REFUGES[_refuge_act] if in_refuge else (_village.caption() if is_instance_valid(_village) else RegionBridge.World.display_name(region_layout.zoneId) if region_journey != null else ("Mazmorra" if dungeon_run != null else "Campo de entrenamiento")))
	var warning := "Se guardará el personaje. La sesión de mapas y el botín sin recoger se perderán." if _save_allowed else ("ADMIN: se descartarán las modificaciones de prueba y se conservará tu perfil previo." if _admin_active else "Modo sin guardado: el personaje y la sesión se descartarán.")
	if campaign != null: warning += " El diario se guardará con el personaje." if _save_allowed else " El diario de campaña no se conservará."
	if _save_allowed and _save_blocked: warning = "El checkpoint está bloqueado; no se podrá regresar guardando."
	if party!=null and not party.home.is_empty():warning="Se guarda tu héroe con su propio diario. Termina la visita."
	return {"friends":_can_visit() or (party!=null and party.live),"canSave":_save_allowed and not _save_blocked,"description":"%s · %s · Nivel %d%s" % [location,Classes.definition(selected_class).name,inventory.level," · ADMIN sin guardado" if _admin_active else ""],"warning":warning}

func _admin_snapshot() -> Dictionary:
	var here:String=region_journey.zone() if region_journey!=null else "town"
	return {"level":inventory.level,"difficulty":next_difficulty,"unlock":_admin_unlock,"allStops":_admin_all_stops,
		"seed":_world_session.seed if _world_session!=null else 42,"hasWorld":_world_session!=null,
		"location":RegionBridge.World.display_name(here),"zone":here,"active":_admin_active,
		"canApply":_admin_ready(),"canTravel":_admin_ready() and _admin_can_travel()}

func _admin_ready() -> bool:
	return party==null and calibrated and not admin_training and not _transitioning and not _changing_class and not _save_blocked and is_instance_valid(player) and player.health.alive()

func _admin_can_travel() -> bool:
	return not is_instance_valid(_village) and interior_view==null and dungeon_run==null and (in_refuge or region_journey!=null)

func _admin_result(ok:bool,message:String) -> Dictionary:
	return {"ok":ok,"message":message}

func _activate_admin() -> bool:
	if _admin_active: return true
	# Freeze the last ordinary checkpoint before mutating anything. Do not
	# touch disk afterward, including the separate durability ledger.
	if _save_allowed and not save_character(): return false
	_save_allowed=false
	_admin_active=true
	player.progression.enable_test_level()
	inventory.condition_book.detach_for_test()
	if is_instance_valid(pause_menu): pause_menu._save.disabled=true
	if is_instance_valid(class_panel): class_panel.saving_enabled=false
	if _world_session!=null: _world_session.enable_admin(_admin_unlock,_admin_all_stops)
	checkpoint_status="ADMIN · cambios de prueba sin guardado"
	return true

func _admin_request(req:Dictionary) -> Dictionary:
	if not _admin_ready() or not is_instance_valid(pause_menu._admin) or not pause_menu.panel.visible or not pause_menu._admin.visible or not get_tree().paused:
		return _admin_result(false,"Abrí Admin desde la pausa de la partida normal.")
	match req.get("kind"):
		"settings":
			var has_stops:=req.has("allStops")
			if req.size()!=(5 if has_stops else 4) or not req.get("level") is int or not req.get("difficulty") is int or not req.get("unlock") is bool or (has_stops and not req.allStops is bool):
				return _admin_result(false,"Controles inválidos.")
			return _admin_settings(req.level,req.difficulty,req.unlock,req.get("allStops",req.unlock))
		"travel":
			if req.size()!=4 or not req.get("zone") is String or not req.get("seed") is int or not req.get("reset") is bool:
				return _admin_result(false,"Destino inválido.")
			return _admin_travel(req.zone,req.seed,req.reset)
	return _admin_result(false,"Acción desconocida.")

func _admin_settings(target:int,diff:int,unlock:bool,all_stops:bool) -> Dictionary:
	if target<1 or target>70 or diff not in [0,1,2,3] or not is_finite(player.progression.test_level_total(target)):
		return _admin_result(false,"Nivel o dificultad inválidos.")
	var lower:bool=target<inventory.level
	var unequip:Array[String]=[]
	var atlas:Dictionary={}
	if lower:
		if passive_authority==null or player.skill_authority==null:
			return _admin_result(false,"No se pudo validar Atlas y habilidades.")
		atlas=passive_authority.test_lower_candidate(target)
		if atlas.is_empty(): return _admin_result(false,"No se pudo recalcular el Atlas.")
		for slot in inventory.equipment():
			if not loot_bridge.can_equip(inventory.equipment()[slot],selected_class,target): unequip.append(slot)
		if inventory.bag_count()+unequip.size()>inventory.capacity:
			return _admin_result(false,"Liberá espacio en la mochila para las piezas que se desequiparán.")
	if target==inventory.level and diff==next_difficulty and unlock==_admin_unlock and all_stops==_admin_all_stops:
		return _admin_result(true,"No hay cambios pendientes.")
	if not _activate_admin(): return _admin_result(false,"No se pudo preservar el perfil anterior. No se aplicaron cambios.")
	if lower:
		for slot in unequip: inventory.unequip(slot)
		paragon.reset()
		player.skill_authority.trim_test_runes(target)
		passive_authority.install_test_lower(atlas)
	if target!=inventory.level:
		if not player.progression.set_test_level(target):
			return _admin_result(false,"Nivel rechazado por la curva.")
		if lower: passive_authority.changed.emit()
		player.cancel_test_combat()
	next_difficulty=diff
	_admin_unlock=unlock
	_admin_all_stops=all_stops
	_network_revision+=1
	if unlock:
		for zone in ["f0","f1","f2","f3","f4"]:
			if zone not in waypoint_zones:
				waypoint_zones.append(zone)
				_admin_granted_waypoints.append(zone)
	else:
		for zone in _admin_granted_waypoints: waypoint_zones.erase(zone)
		_admin_granted_waypoints.clear()
	if _world_session!=null: _world_session.enable_admin(unlock,all_stops)
	if is_instance_valid(region_view): region_view.update_level(70 if unlock else inventory.level)
	_update_waypoint_appearance()
	_update_waypoint_maps()
	_refresh_hud()
	var access:=" · Teletransportador completo" if all_stops else ""
	return _admin_result(true,"Aplicado · nivel %d · próximas regiones %s%s. Los mapas ya generados se conservan."%[inventory.level,DIFFICULTIES[next_difficulty],access])

func _admin_travel(destination:String,seed:int,reset_world:bool) -> Dictionary:
	if not _admin_can_travel(): return _admin_result(false,"Salí del pueblo, interior o mazmorra antes de viajar.")
	if seed<0 or seed>4294967295 or (destination!="town" and RegionBridge.Catalog.get_region(destination).is_empty()):
		return _admin_result(false,"Destino o semilla inválidos.")
	var here:String=region_journey.zone() if region_journey!=null else "town"
	if destination=="town" and reset_world: return _admin_result(false,"Elegí una región para regenerar el mundo.")
	if destination==here and not reset_world: return _admin_result(false,"Ya estás en ese lugar.")
	if not _admin_unlock and not RegionBridge.eligible(destination,inventory.level):
		return _admin_result(false,"Subí de nivel o habilitá todos los accesos en Admin.")
	if _world_session!=null and seed!=_world_session.seed and not reset_world:
		return _admin_result(false,"Para cambiar la semilla marcá la confirmación de regenerar el mundo.")
	if not _activate_admin(): return _admin_result(false,"No se pudo preservar el perfil anterior.")
	var fresh:bool=reset_world or _world_session==null
	var journey:RegionBridge=_world_session
	var old_bindings:Array=[]
	if fresh:
		journey=RegionBridge.new()
		if not journey.configure("world:"+Crypto.new().generate_random_bytes(16).hex_encode(),seed,next_difficulty):
			return _admin_result(false,"No se pudo preparar el mundo.")
		if campaign!=null:
			old_bindings=campaign.elites.bindings.duplicate(true)
			campaign.elites.bindings=FieldMemory.claimed(campaign.elites.bindings)
	journey.enable_admin(_admin_unlock,_admin_all_stops)
	journey.difficulty=next_difficulty
	journey.campaign=campaign
	var prep:Dictionary=journey.prepare(destination,inventory.level,battle,true)
	var view
	if not prep.is_empty() and destination!="town":
		view=RegionView.new()
		if not view.configure(prep.layout):
			view.free()
			view=null
			prep={}
	if prep.is_empty() or not journey.commit(prep,inventory.level,battle):
		if is_instance_valid(view): view.free()
		if fresh and campaign!=null: campaign.elites.bindings=old_bindings
		return _admin_result(false,"No se pudo preparar el destino. El mapa actual se conserva.")
	_transitioning=true
	_admin_jumping=true
	_close_panels()
	if fresh:
		_dispose_world()
		_field_memory=FieldMemory.new()
		_travelers.clear()
		_regional_shields.clear()
		_world_session=journey
		_fresh_run("region")
		_world_rewards=reward_issuer
		_world_run_id=_run_id
		_trip_salt = Time.get_ticks_usec() if party==null else party.world_seed
	elif in_refuge and destination!="town":
		_fresh_run("region")
		reward_issuer=_world_rewards
		_run_id=_world_run_id
	region_journey=journey
	_forget_promoted(prep)
	if destination=="town":
		_dispose_world()
		_fresh_run("refuge")
		_build_refuge()
		_snap_camera()
	else:
		_enter_region(prep,view,here=="town",false)
	_admin_jumping=false
	_transitioning=false
	hud.notice.text="ADMIN · "+RegionBridge.World.display_name(destination)+" · sin guardado"
	return _admin_result(true,"Viaje realizado en la partida normal.")

func _return_title() -> bool:
	if _transitioning or _changing_class or not is_instance_valid(pause_menu) or not pause_menu.panel.visible: return false
	var title := load("res://scenes/start_menu.tscn") as PackedScene
	if title == null: return false
	if _save_allowed and not save_character(): return false
	_transitioning = true
	_close_panels()
	ProjectSettings.set_setting("edran/title_from_game",true)
	if get_tree().change_scene_to_packed(title) != OK:
		ProjectSettings.set_setting("edran/title_from_game",false)
		_transitioning = false
		pause_menu.panel.show()
		return false
	return true

func _exit_tree() -> void:
	if is_instance_valid(party):
		party.queue_free()
		party=null
	if action_trace.enabled:
		var metadata:Dictionary={"renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method","unknown"),"engine":Engine.get_version_info().get("string",""),"pooledFeedback":"--pooled-feedback" in OS.get_cmdline_user_args(),"serviceSkin":"--service-skin-v2" in OS.get_cmdline_user_args(),"cache":workshop.preview_diagnostics() if workshop.ready() else {}}
		if action_trace.export_report("user://edran-action-profile.json",metadata):print("EDRAN action profile: ",ProjectSettings.globalize_path("user://edran-action-profile.json"))
	_exiting = true
	if _owns_menu_pause:
		get_tree().paused = false
		_owns_menu_pause = false

func _pressed(action: String) -> bool:
	return (_touch!=null and _touch.pad.take(action)) or Input.is_action_just_pressed(action)

func _handle_menus() -> bool:
	if _pressed("close_menu"):
		if is_instance_valid(pause_menu) and pause_menu.back_to_pause(): return true
		if player.inventory_open: _close_panels()
		else: _toggle_menu(pause_menu)
		return true
	# Text search must not interpret typed shortcuts as gameplay commands.
	var focused:=get_viewport().gui_get_focus_owner()
	if player.inventory_open and (focused is LineEdit or focused is TextEdit): return true
	if _pressed("local_map") and region_journey != null:
		_toggle_menu(local_region_panel)
		return true
	if Input.is_action_just_pressed("collection_codex") and codex != null:
		_toggle_menu(codex)
		return true
	if Input.is_action_just_pressed("progression_details") and progression_view != null:
		_toggle_menu(progression_view)
		return true
	if _pressed("hud_details"):
		_toggle_menu(character_sheet)
		return true
	if _pressed("skills_menu") and skill_panel!=null:
		_toggle_menu(skill_panel)
		return true
	if _pressed("campaign_journal") and campaign_panel != null:
		_toggle_menu(campaign_panel)
		return true
	if _pressed("inventory"):
		_toggle_menu(inventory_panel)
		return true
	for entry in [["workshop",workshop_panel],["paragon",paragon_panel],["cube",cube_panel],["character_select",class_panel],["dungeon_select",dungeon_panel],["world_map",waypoint_panel if waypoint_panel!=null else region_panel],["passive_atlas",passive_panel]]:
		if entry[1] == null or not _pressed(entry[0]): continue
		if admin_training and entry[1] in [class_panel,dungeon_panel,region_panel,waypoint_panel]: return true
		if (region_journey != null or interior_view != null) and entry[1] in [class_panel,dungeon_panel]:
			hud.notice.text = "Regresá al Refugio para cambiar de personaje o abrir mazmorra."
		elif entry[1] == class_panel and dungeon_run != null:
			checkpoint_status = "Volvé a la arena antes de cambiar de personaje."
			hud.notice.text = checkpoint_status
		elif entry[1] == class_panel and (_admin_active or _save_allowed and "--legacy-ui" not in OS.get_cmdline_user_args()):
			_toggle_menu(pause_menu)
			hud.notice.text = "Elegí Volver al menú principal para cambiar de personaje."
		else:
			_toggle_menu(entry[1])
		return true
	return player.inventory_open or get_tree().paused

func _forest_available() -> bool:
	return in_refuge and _refuge_act == 0 and interior_view == null and not admin_training \
		and "--no-forest-crypt" not in OS.get_cmdline_user_args() \
		and ResourceLoader.exists("res://scripts/world_v2/dungeon_layout_variants.gd") \
		and ResourceLoader.exists(FOREST_VISIT)

func _selected_dungeon(activity_id: String) -> bool:
	return start_dungeon(activity_id,-1,activity_id=="crypt" and dungeon_panel.forest.button_pressed)

func start_dungeon(activity_id: String, seed: int = -1, forest: bool = false) -> bool:
	if admin_training: return false
	if interior_view != null: return false
	if not calibrated or _transitioning or dungeon_run != null or region_journey != null or _changing_class or not player.health.alive(): return false
	var chosen_seed: int = randi() if seed == -1 else seed
	var group_level:int=inventory.level if party==null else party.level
	if party!=null:chosen_seed=(party.world_seed+party_visit)%2147483647
	var run_id := "dungeon:" + Crypto.new().generate_random_bytes(16).hex_encode()
	var prepared: Dictionary
	var view: DungeonView
	var goal = null
	if forest:
		if activity_id != "crypt" or not _forest_available(): return false
		var pilot = load(FOREST_VISIT)
		if not pilot is Script or not pilot.can_instantiate(): return false
		var candidate = pilot.new()
		prepared = candidate.open_visit(chosen_seed,group_level,next_difficulty,run_id,battle)
		if prepared.is_empty():
			candidate.free()
			return false
		var objective = load("res://scripts/integration_c/c108_objective.gd")
		if not objective is Script or not objective.can_instantiate():
			candidate.free()
			return false
		goal = objective.new()
		if not goal.configure(pilot.Forest.PILOT,run_id,prepared.run,prepared.profiles,candidate):
			candidate.free()
			return false
		view = candidate
	else:
		prepared = DungeonBridge.prepare(activity_id,chosen_seed,group_level,next_difficulty,run_id,battle)
		if prepared.is_empty(): return false
		view = DungeonView.new()
		if not view.configure(prepared.layout):
			view.free()
			return false
	if _save_allowed and not save_character():
		view.free()
		return false
	_transitioning = true
	_return_refuge = in_refuge
	in_refuge = false
	refuge_view = null
	if refuge_map != null: refuge_map.hide()
	_close_panels()
	_dispose_world()
	_run_id = run_id
	_spawn_sequence = 0
	session = Session.new()
	reward_issuer = RewardIssuer.new(loot_bridge,_run_id,chosen_seed)
	dungeon_layout = prepared.layout
	dungeon_run = prepared.run
	if party!=null:party_visit+=1
	_dungeon_goal = goal
	_expedition_report=ExpeditionReport.new()
	_expedition_report.configure(run_id,activity_id,dungeon_layout.spawns.size(),int(dungeon_layout.difficultyIndex),inventory.level)
	dungeon_view = view
	_zone = view
	_zone.process_mode = Node.PROCESS_MODE_PAUSABLE
	difficulty = dungeon_layout.difficultyIndex
	workshop.difficulty = difficulty
	remaining = 0
	boss_spawned = true
	add_child(_zone)
	player.reset_expedition(view.position_for(dungeon_layout.entrance))
	for spawn in dungeon_layout.spawns:
		_spawn(view.position_for(spawn),spawn.boss,prepared.profiles[spawn.id],spawn.id)
	dungeon_portal = DungeonPortal.new()
	dungeon_portal.position = view.position_for(dungeon_layout.exit)
	_zone.add_child(dungeon_portal)
	dungeon_minimap.configure(dungeon_layout)
	dungeon_minimap.show()
	hud.notice.text = prepared.get("hint","Explorá la mazmorra. La salida se abre al derrotar a todos.")
	_snap_camera()
	_transitioning = false
	return true

func _snap_camera() -> void:
	camera.global_position = player.global_position + Vector3(0,10,8.39)

func try_dungeon_exit() -> bool:
	if not calibrated or _transitioning or dungeon_run == null or not player.health.alive() or player.inventory_open: return false
	if not dungeon_run.can_exit() or not dungeon_portal.in_reach(player) or not CombatPath.clear_path(player,dungeon_portal): return false
	if _save_allowed and not save_character(): return false
	if not dungeon_run.complete(): return false
	_last_expedition_report=_expedition_report.finish(dungeon_run.snapshot(),"completed",inventory.level)
	_last_activity = "Mazmorra completada: " + str(dungeon_layout.activityId)
	_return_to_arena()
	return true

func abandon_dungeon() -> bool:
	if _transitioning or dungeon_run == null: return false
	if _save_allowed and not save_character(): return false
	_last_expedition_report=_expedition_report.finish(dungeon_run.snapshot(),"abandoned" if player.health.alive() else "defeated",inventory.level)
	_last_activity = "Mazmorra abandonada. Se conserva el botín recogido."
	_return_to_arena()
	return true

func expedition_report_snapshot() -> Dictionary:
	if dungeon_run!=null: return _expedition_report.live(dungeon_run.snapshot(),inventory.level)
	return _last_expedition_report.duplicate(true)

func _return_to_arena() -> void:
	_transitioning = true
	_close_panels()
	_dispose_world()
	dungeon_run = null
	_dungeon_goal = null
	dungeon_layout = {}
	dungeon_view = null
	dungeon_portal = null
	dungeon_minimap.hide()
	_fresh_run("arena")
	difficulty = next_difficulty
	workshop.difficulty = difficulty
	journal = Journal.new()
	journal.start("arena_training")
	player.reset_expedition(Vector3(0,.1,4))
	if _return_refuge:
		_build_refuge()
	else:
		_build_arena_world()
	_snap_camera()
	hud.notice.text = _last_activity
	_transitioning = false

func _start_region(destination: String, seed: int = -1, via_waypoint:bool=false) -> bool:
	if not calibrated or not in_refuge or region_journey != null or dungeon_run != null or _transitioning or not player.health.alive(): return false
	if player.inventory_open and not region_panel.panel.visible and not (via_waypoint and waypoint_panel.panel.visible): return false
	if destination not in ["f0","f1","f2","f3","f4"]:return false
	if via_waypoint:
		if destination not in waypoint_zones or not _near_waypoint():return false
	elif refuge_view.nearby(player) != "world":return false
	if seed < -1 or seed > 4294967295 or next_difficulty not in [0,1,2,3]: return false
	var journey := _world_session
	if journey==null:
		journey = RegionBridge.new()
		var world_seed: int = (randi() if seed == -1 else seed) if party==null else party.world_seed
		var id := "world:" + Crypto.new().generate_random_bytes(16).hex_encode()
		if not journey.configure(id,world_seed,next_difficulty): return false
	# Created regions retain their encounter difficulty. Choose the setting for
	# unvisited layouts only, even if the player has changed level or equipment.
	if party!=null:
		journey.party_level=party.level
		journey.party_size=party.party_size
	journey.difficulty = next_difficulty
	if _admin_active: journey.enable_admin(_admin_unlock,_admin_all_stops)
	journey.campaign = campaign
	var preparation: Dictionary = journey.prepare(destination,inventory.level,battle)
	if preparation.is_empty(): return false
	var view = RegionView.new()
	if not view.configure(preparation.layout):
		view.free()
		return false
	if _save_allowed and not save_character():
		view.free()
		return false
	if not journey.commit(preparation,inventory.level,battle):
		view.free()
		return false
	_forget_promoted(preparation)
	_transitioning = true
	_close_panels()
	region_journey = journey
	_fresh_run("region")
	if _world_session==null:
		_world_session = journey
		_trip_salt = Time.get_ticks_usec() if party==null else party.world_seed
		_world_rewards = reward_issuer
		_world_run_id = _run_id
	else:
		# Preserve issuance cadence and receipt identity through shopping trips.
		reward_issuer = _world_rewards
		_run_id = _world_run_id
	_enter_region(preparation,view,true,via_waypoint)
	_transitioning = false
	return true

func _enter_region(preparation: Dictionary, view, first: bool, via_waypoint: bool = false) -> void:
	_dispose_world()
	in_refuge = false
	refuge_view = null
	refuge_map.hide()
	region_view = view
	region_layout = preparation.layout
	view.travelers_seed = _trip_salt
	view.live_members = preparation.members
	view.live_creatures = preparation.creatures
	_pending_region_gate = ""
	_zone = view
	_zone.process_mode = Node.PROCESS_MODE_PAUSABLE
	difficulty = region_layout.difficultyIndex
	workshop.difficulty = difficulty
	remaining = 0
	boss_spawned = true
	add_child(_zone)
	var stone:Dictionary=view.waypoint_placement
	if not stone.is_empty():
		waypoint_cell=Vector2i(stone.cell.x,stone.cell.y)
		waypoint_guide=region_layout.zoneId not in waypoint_zones
		_build_waypoint(view.position_for(stone.cell))
	if Village.PLACES.has(region_layout.zoneId):
		var access: Vector3 = view.position_for(stone.cell if not stone.is_empty() else preparation.arrival)
		_village_sign = Village.signpost(view,access+Vector3(2.1 if stone.is_empty() else 3.25,0,0),"Camino a "+str(Village.PLACES[region_layout.zoneId].name))
	var arrival: Vector3 = view.position_for(preparation.arrival)
	if via_waypoint and is_instance_valid(waypoint_node):
		arrival = waypoint_node.global_position+Vector3(0,.1,0)
	if first: player.reset_expedition(arrival)
	else:
		# In a continuous expedition, no free heal or cooldown reset.
		player.global_position = arrival
		player.velocity = Vector3.ZERO
	_field_memory.restore_ground(region_layout.zoneId,view,arrival)
	for spawn in preparation.members:
		if region_journey.defeated(spawn.id): continue
		var pos: Vector3 = _field_memory.position_for(region_layout.zoneId,spawn.id,view.position_for_member(spawn))
		if "/roam/" in spawn.id:
			_region_spawn_pending.append({"pos":pos,"spawn":spawn,"profile":preparation.profiles[spawn.id],"creature":preparation.creatures[spawn.id]})
			remaining+=1
		else:
			_spawn(pos,spawn.archetype == "jefe",preparation.profiles[spawn.id],spawn.id,preparation.creatures[spawn.id],spawn.get("campaignEliteId",""))
	_tick_region_population(0.0,true)
	view.update_level(70 if _admin_unlock else inventory.level)
	discovery = Discovery.new()
	view.add_child(discovery)
	discovery.configure(region_journey,view,player,func(): return inventory.level,region_layout)
	discovery.challenges.notice.connect(func(message:String):hud.notice.text=message)
	blessings=Blessings.new()
	view.add_child(blessings)
	blessings.configure(region_journey,view,player,region_layout)
	blessings.activated.connect(func(message:String):hud.notice.text=message)
	_build_regional_treasures(preparation.members)
	if is_instance_valid(view.encounters):
		view.encounters.bind_session(player,_travelers,_camp_left)
		view.encounters.attach_map(region_map)
		view.encounters.attach_map(local_region_panel.chart())
	_set_region_environment(region_layout.paletteId)
	camera.size = 18
	_last_region_cell = view.cell_at(player.global_position)
	region_journey.reveal(_last_region_cell)
	region_map.configure(region_layout,region_journey.exploration())
	region_map.show()
	region_map.set_sites(view.site_placements,region_journey.discovered_sites())
	region_map.update_marker(view.cell_at(player.global_position),inventory.level)
	_update_waypoint_maps()
	_campaign_visit(region_layout.zoneId)
	_snap_camera()
	hud.notice.text = "Seguí la ruta celeste del minimapa hasta la piedra · Tab." if waypoint_guide else "Tab mapa local · G tránsito · H regreso."

func _forget_promoted(preparation: Dictionary) -> void:
	# A newly promoted campaign elite replaces an ordinary enemy's stat block.
	for row in preparation.get("promoted",[]):
		_field_memory.forget(preparation.layout.zoneId,row)
		_regional_shields.erase(row)

func _travel_region(destination: String) -> bool:
	if region_journey == null or _transitioning or player.inventory_open or not player.health.alive(): return false
	if region_view.nearby(player) != destination or destination.is_empty(): return false
	if player.attack_timer > 0 or player.skill_timer > 0 or player.dodge_timer > 0: return false
	var preparation: Dictionary = region_journey.prepare(destination,inventory.level,battle)
	if preparation.is_empty():
		hud.notice.text = "Entrada bloqueada: nivel insuficiente o ruta no válida."
		return false
	var has_loot := get_tree().get_nodes_in_group("interactables").any(func(n): return n is Pickup and n.available())
	if has_loot and _pending_region_gate != destination:
		_pending_region_gate = destination
		hud.notice.text = "E otra vez para viajar. El botín queda en esta zona durante la sesión."
		return false
	var view
	if destination != "town":
		view = RegionView.new()
		if not view.configure(preparation.layout):
			view.free()
			return false
	if _save_allowed and not save_character():
		if is_instance_valid(view): view.free()
		return false
	if is_instance_valid(discovery): discovery.cancel()
	if not region_journey.commit(preparation,inventory.level,battle):
		if is_instance_valid(view): view.free()
		return false
	_forget_promoted(preparation)
	_transitioning = true
	if destination == "town":
		_dispose_world()
		_fresh_run("refuge")
		_build_refuge()
		player.global_position = RefugeView.LOCATIONS.world + Vector3(0,.1,0)
		_snap_camera()
		hud.notice.text = "De vuelta en el Refugio. El mapa sigue disponible durante esta sesión."
	else:
		_enter_region(preparation,view,false)
	_transitioning = false
	return true

func _leave_regions_after_defeat() -> bool:
	if region_journey == null or player.health.alive() or _transitioning: return false
	if _save_allowed and not save_character(): return false
	_transitioning = true
	_dispose_world()
	_fresh_run("refuge")
	_build_refuge()
	_snap_camera()
	_transitioning = false
	return true

func _make_box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(mesh)
	body.add_child(collider)
	_zone.add_child(body)

## Materialize nearby packs in small batches, nearest first. Pending members
## count toward remaining before they get a node. No respawn or reward on load.
func _tick_region_population(delta: float, immediate: bool = false) -> void:
	var started:int=action_trace.begin() if action_trace!=null else -1
	_tick_region_population_impl(delta,immediate)
	if started>=0:action_trace.end("region_population",started)

func _tick_region_population_impl(delta: float, immediate: bool = false) -> void:
	if region_journey==null or not is_instance_valid(_zone) or not player.health.alive(): return
	if not immediate:
		if get_tree().paused or _transitioning: return
		_region_spawn_timer-=delta
		if _region_spawn_timer>0: return
	_region_spawn_timer=.20
	var started_usec := Time.get_ticks_usec()
	var origin: Vector3 = player.global_position
	var alive_nodes := 0
	var aura_actors:Array[Node3D]=[]
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.get_parent()!=_zone or not enemy.health.alive(): continue
		alive_nodes+=1
		enemy.update_region_dormancy(origin if party==null else party.nearest(enemy.global_position).global_position)
		if not enemy.region_dormant():aura_actors.append(enemy)
	_refresh_regional_auras(aura_actors)
	_region_population_last_batch=0
	if not immediate:
		_region_population_last_batch=_tick_regional_boss_reinforcements(origin)+_tick_regional_summoners(origin)
		alive_nodes+=_region_population_last_batch
	_region_population_peak_nodes=maxi(_region_population_peak_nodes,alive_nodes)
	if _region_spawn_pending.is_empty():
		_region_population_last_usec=Time.get_ticks_usec()-started_usec
		return
	# Preserve full roaming groups: nearest member brings its pack into play.
	# A group that doesn't fit waits for the next bounded tick.
	var nearby:=PackActivation.select(_region_spawn_pending,origin,REGION_SPAWN_RADIUS,REGION_SPAWN_BATCH-_region_population_last_batch)
	if party!=null:
		for ally in party.allies.values():
			if not is_instance_valid(ally) or not ally.health.alive():continue
			var budget:=REGION_SPAWN_BATCH-_region_population_last_batch-nearby.size()
			if budget<=0:break
			for row in PackActivation.select(_region_spawn_pending,ally.global_position,REGION_SPAWN_RADIUS,budget):
				if row not in nearby:nearby.append(row)
	var consumed := {}
	for row in nearby:
		var member: Dictionary = row.spawn
		consumed[member.id]=true
		remaining-=1
		if not region_journey.defeated(member.id):
			_spawn(row.pos,false,row.profile,member.id,row.creature)
			if member.has("eventId") and region_journey.start_random_event(member.eventId):
				hud.notice.text={"ambush":"Evento: Emboscada","cursed_altar":"Evento: Altar maldito · derrotá al guardián y sus escoltas","guarded_chest":"Evento: Cofre custodiado · derrotá a los guardianes","wandering_boss":"Evento: Jefe errante · campeón regional"}.get(member.eventKind,"Evento regional")
			_region_population_last_batch+=1
	var waiting: Array[Dictionary] = []
	for row in _region_spawn_pending:
		if not consumed.has(row.spawn.id): waiting.append(row)
	_region_spawn_pending=waiting
	_region_population_peak_nodes=maxi(_region_population_peak_nodes,alive_nodes+_region_population_last_batch)
	_region_population_last_usec=Time.get_ticks_usec()-started_usec

## Read-only instrumentation for the D/C harness. No save, rewards, FPS
## prediction or sampling while paused. Logical population includes dormant.
func region_population_snapshot() -> Dictionary:
	if region_journey==null or not is_instance_valid(_zone): return {}
	var active := 0
	var dormant := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.get_parent()!=_zone or not enemy.health.alive(): continue
		if enemy.region_dormant(): dormant+=1
		else: active+=1
	return {"zoneId":region_journey.zone(),"remaining":remaining,"pending":_region_spawn_pending.size(),
		"active":active,"dormant":dormant,"liveNodes":active+dormant,
		"peakLiveNodes":_region_population_peak_nodes,"lastBatch":_region_population_last_batch,
		"lastTickUsec":_region_population_last_usec,"balanced":remaining==active+dormant+_region_spawn_pending.size()}

# Only active, same-family local creatures are eligible. No full-map pairwise
# scan: group leaders in spatial cells and inspect the adjacent nine cells.
func _refresh_regional_auras(actors:Array[Node3D])->void:
	var buckets:Dictionary={}
	for actor in actors:
		if not actor.regional_leader:continue
		var cell:=Vector2i(floori(actor.global_position.x/Enemy.AURA_RADIUS),floori(actor.global_position.z/Enemy.AURA_RADIUS))
		if not buckets.has(cell):buckets[cell]=[]
		buckets[cell].append(actor)
	for actor in actors:
		if actor.boss or actor.regional_leader or actor.creature_content.get("wanderingBoss",false) or actor.has_meta("campaign_elite_id"):
			actor.set_aura_source(null)
			continue
		var family:int=RegionBridge.faction(str(actor.creature_content.get("creatureId","")))
		var nearest:Node3D=null
		var best:=Enemy.AURA_RADIUS*Enemy.AURA_RADIUS
		var cell:=Vector2i(floori(actor.global_position.x/Enemy.AURA_RADIUS),floori(actor.global_position.z/Enemy.AURA_RADIUS))
		if family>=0:
			for x in range(-1,2):
				for z in range(-1,2):
					for leader in buckets.get(cell+Vector2i(x,z),[]):
						if RegionBridge.faction(str(leader.creature_content.get("creatureId","")))!=family:continue
						var distance:float=actor.global_position.distance_squared_to(leader.global_position)
						if distance<=best:
							best=distance
							nearest=leader
		actor.set_aura_source(nearest)

# At most one guardian reinforcement group per population tick. Candidate cells
# exclude canonical anchors, reserved POIs, waypoints and live actors.
func _tick_regional_boss_reinforcements(origin:Vector3)->int:
	if region_journey==null or get_tree().paused or _transitioning:return 0
	var actors:Array=get_tree().get_nodes_in_group("enemies")
	var guardians:Array=actors.filter(func(actor):
		return is_instance_valid(actor) and actor.get_parent()==_zone and actor.health.alive() and actor.phases_enabled and actor.phase_stage>=1 and actor.global_position.distance_squared_to(origin)<=28.0*28.0 and not region_journey.boss_reinforced(str(actor.get_meta("region_spawn_id",""))))
	if guardians.is_empty():return 0
	var reserved:Dictionary={}
	for row in region_layout.spawns+region_layout.gates+region_layout.props+[region_layout.entrance]+region_view.site_placements:
		reserved[Vector2i(row.x,row.y)]=true
	if not region_view.waypoint_placement.is_empty():
		var waypoint:Dictionary=region_view.waypoint_placement.cell
		var center:=Vector2i(waypoint.x,waypoint.y)
		for d in [Vector2i.ZERO,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:reserved[center+d]=true
	for actor in actors:
		if is_instance_valid(actor) and actor.get_parent()==_zone and actor.health.alive():reserved[region_view.cell_at(actor.global_position)]=true
	for actor in guardians:
		var id:String=str(actor.get_meta("region_spawn_id",""))
		var center:Vector2i=region_view.cell_at(actor.global_position)
		var cells:Array[Vector2i]=[]
		for radius in range(1,4):
			for dx in range(-radius,radius+1):
				for dz in range(-radius,radius+1):
					if maxi(absi(dx),absi(dz))!=radius:continue
					var cell:=center+Vector2i(dx,dz)
					if reserved.has(cell) or not region_view.walkable(cell) or region_view.distance_tiles(center,cell)<0:continue
					cells.append(cell)
					reserved[cell]=true
					if cells.size()==4:break
				if cells.size()==4:break
			if cells.size()==4:break
		if cells.size()!=4:continue
		var rows:Array=region_journey.register_boss_reinforcements(id,cells,battle)
		for row in rows:_spawn(region_view.position_for_member(row.spawn),false,row.profile,row.spawn.id,row.creature)
		if not rows.is_empty():
			hud.notice.text="El guardián convocó refuerzos"
			return rows.size()
	return 0

func _tick_regional_summoners(origin:Vector3)->int:
	if region_journey==null or get_tree().paused or _transitioning:return 0
	var created:=0
	# Keep a small reserve so normal roaming groups still get their batch.
	for actor in get_tree().get_nodes_in_group("enemies"):
		if created>=2:break
		if not is_instance_valid(actor) or actor.get_parent()!=_zone or not actor.health.alive() or actor.boss:continue
		var id:String=str(actor.get_meta("region_spawn_id",""))
		if not SummonLedger.eligible(id,str(actor.creature_content.get("creatureId",""))):continue
		if actor.global_position.distance_squared_to(origin)>20.0*20.0:continue
		var due:Array[int]=region_journey.summons.due(region_journey.zone(),id,.20,region_journey.defeated)
		for slot in due:
			if created>=2:break
			var row:Dictionary=region_journey.register_summon(id,slot,region_view.cell_at(actor.global_position),battle)
			if row.is_empty():continue
			_spawn(region_view.position_for_member(row.spawn),false,row.profile,row.spawn.id,row.creature)
			created+=1
			actor.feedback.flash(Color("#b6a4df"),1.5)
	return created

func _spawn(pos: Vector3, boss: bool, profile: Dictionary = {}, spawn_id: String = "", creature: Dictionary = {}, campaign_elite_id: String = "") -> void:
	var enemy:Enemy=PartyEnemy.new()
	if party!=null:enemy.set("party",party)
	if not campaign_elite_id.is_empty(): enemy.set_meta("campaign_elite_id",campaign_elite_id)
	enemy.boss = boss
	enemy.creature_content = creature.duplicate(true)
	enemy.target = player
	enemy.position = pos
	_spawn_sequence += 1
	enemy.set_meta("reward_id", spawn_id if not spawn_id.is_empty() else "enemy:%d" % _spawn_sequence)
	if not spawn_id.is_empty() and region_journey != null:
		enemy.set_meta("region_spawn_id",spawn_id)
		enemy.set_meta("region_run_id",_run_id)
		enemy.path_provider = region_view.next_waypoint
		enemy.regional_hit.connect(_alert_region_pack)
		if not boss and campaign_elite_id.is_empty() and Enemy.regional_shield_eligible(spawn_id) and not creature.get("wanderingBoss",false):
			enemy.shield_enabled=true
			enemy.initial_shield=int(_regional_shields.get(spawn_id,-1))
			enemy.shield_changed.connect(_remember_regional_shield.bind(spawn_id,_run_id))
	elif not spawn_id.is_empty():
		enemy.set_meta("dungeon_spawn_id",spawn_id)
		enemy.set_meta("dungeon_run_id",_run_id)
		enemy.path_provider = dungeon_view.next_waypoint
	if calibrated:
		var encounter_level := mini(70, inventory.level + (1 if boss else 0))
		enemy.encounter_profile = profile.duplicate(true) if not profile.is_empty() else battle.encounter(encounter_level,difficulty,"minijefe" if boss else "normal")
	if region_journey!=null and boss and profile.get("archetype","")=="jefe":
		enemy.phases_enabled=true
		enemy.boss_phase_changed.connect(func(stage:int):hud.notice.text="%s · Fase %d"%[enemy.display_name,stage+1])
	if region_journey!=null and not boss and campaign_elite_id.is_empty() and not creature.get("wanderingBoss",false):
		enemy.regional_leader=Enemy.leader_eligible(spawn_id,enemy.encounter_profile)
		enemy.elite_affixes=Enemy.EliteAffixes.select(spawn_id,enemy.encounter_profile)
	enemy.defeated.connect(_on_enemy_defeated)
	enemy.presentation_event.connect(audiovisual.emit_event)
	_zone.add_child(enemy)
	if party!=null:party.register(enemy)
	if _dungeon_goal != null:
		_dungeon_goal.register_actor(enemy,spawn_id)
	if region_journey!=null and not spawn_id.is_empty():
		_field_memory.restore_actor(region_layout.zoneId,spawn_id,enemy)
	remaining += 1

# At most one group scan per roaming pack per zone visit. No cross-pack
# alerts, no newly spawned actors, and no change to encounter receipts.
func _remember_regional_shield(value:int,id:String,run:String)->void:
	if region_journey!=null and run==_run_id:_regional_shields[id]=value

func _alert_region_pack(enemy)->void:
	if region_journey==null or _transitioning or get_tree().paused or not is_instance_valid(player) or not player.health.alive():return
	if not is_instance_valid(enemy) or enemy.get_parent()!=_zone or enemy.get_meta("region_run_id","")!=_run_id:return
	var id:String=str(enemy.get_meta("region_spawn_id",""))
	if not "/roam/" in id:return
	var key:=PackActivation.pack_key(id)
	if _alerted_region_packs.has(key):return
	var origin:Vector3=player.global_position
	var offset:Vector3=enemy.global_position-origin
	offset.y=0.0
	if offset.length_squared()>Enemy.REGION_RETAIN_DISTANCE*Enemy.REGION_RETAIN_DISTANCE:return
	_alerted_region_packs[key]=true
	for member in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(member) or member==enemy or member.get_parent()!=_zone:continue
		if member.get_meta("region_run_id","")!=_run_id:continue
		if PackActivation.pack_key(str(member.get_meta("region_spawn_id","")))!=key:continue
		member.alert_region(origin)

func _on_enemy_defeated(enemy) -> void:
	var started:int=action_trace.begin() if action_trace!=null else -1
	_record_enemy_defeat(enemy)
	if started>=0:action_trace.end("defeat_rewards",started)

func _record_enemy_defeat(enemy) -> void:
	if not is_instance_valid(enemy) or enemy.get_parent() != _zone or enemy.health.alive() or _transitioning:
		return
	if party!=null and enemy.has_meta("party_history"):
		# The group was elsewhere when this actor died. Retire it without
		# generating combat income, quest proofs, drops or XP for late arrivals.
		var old_id:=str(enemy.get_meta("reward_id"))
		if region_journey!=null and region_journey.record_defeat(old_id):remaining-=1
		if dungeon_run!=null and dungeon_run.record_defeat(old_id):remaining-=1
		return
	if dungeon_run != null:
		if enemy.get_meta("dungeon_run_id","") != _run_id: return
		var dungeon_id := str(enemy.get_meta("dungeon_spawn_id",""))
		if _dungeon_goal != null and not _dungeon_goal.accepts(enemy,dungeon_id,dungeon_run): return
		if not dungeon_run.record_defeat(dungeon_id): return
		if _dungeon_goal != null: _dungeon_goal.observe(enemy,dungeon_id,dungeon_run)
	if region_journey != null:
		var spawn_id: String = enemy.get_meta("region_spawn_id","")
		if enemy.get_meta("region_run_id","") != _run_id or region_journey.defeated(spawn_id) or session.awarded.has(enemy.get_instance_id()): return
		if enemy.has_meta("campaign_elite_id") and (party==null or party.home.is_empty()):
			# All three ledgers share this synchronous transaction. Reject a stale or
			# substituted actor before recording a regional defeat or awarding loot.
			var prepared: Dictionary = region_journey._prepared.get(region_layout.zoneId,{})
			var member: Array = prepared.get("members",[]).filter(func(m): return m.id==spawn_id and m.get("campaignEliteId","")==enemy.get_meta("campaign_elite_id"))
			if campaign==null or get_tree().paused or member.size()!=1 or prepared.profiles.get(spawn_id)!=enemy.encounter_profile or prepared.creatures.get(spawn_id)!=enemy.creature_content: return
			if not campaign.elites.claim(campaign,region_layout,enemy.get_meta("campaign_elite_id"),spawn_id,enemy.creature_content.creatureId):
				push_error("Campaign elite proof rejected")
				return
		if not region_journey.record_defeat(spawn_id): return
	if not session.award(enemy.get_instance_id(), enemy.boss, 0 if calibrated else -1):
		return
	if party!=null:party.defeated(enemy)
	if region_journey!=null:
		var completed:String=region_journey.complete_random_event(str(enemy.get_meta("region_spawn_id","")))
		if not completed.is_empty():
			hud.notice.text="Evento completado · enemigos derrotados"
			for chest in regional_treasures.values():
				if is_instance_valid(chest):chest.refresh_caption()
	var streak_multiplier:float=1.0
	if _streak_eligible():
		streak_multiplier=kill_streak.record_defeat()
	audiovisual.emit_event("death", enemy.global_position)
	if not enemy.creature_content.is_empty(): collection.defeat(enemy.creature_content.creatureId,enemy.encounter_profile.get("archetype",""))
	if region_journey != null and campaign != null and not get_tree().paused:
		var obj: Dictionary = campaign.current()
		if obj.get("kind","") == "defeat":
			var target: String = obj.targetId
			var archetype: String = enemy.encounter_profile.get("archetype","")
			var matches: bool = (target == region_layout.zoneId and archetype != "jefe") or (target == "élite" and archetype == "élite") or (enemy.boss and archetype == "jefe" and target == enemy.creature_content.get("creatureId",""))
			if matches and obj.id != "camp-0-elites" and not enemy.has_meta("campaign_elite_id"):
				campaign.record("defeat",target,region_layout.zoneId,_run_id+"/"+str(enemy.get_meta("region_spawn_id","")))
	if is_instance_valid(discovery) and discovery.record_defeat(enemy) and discovery._state.get("status") == "success":
		hud.notice.text = "Encargo completado · bajas registradas en esta sesión."
	remaining -= 1
	var event_id := "defeat:%d" % enemy.get_instance_id()
	var reward_id := str(enemy.get_meta("reward_id"))
	var source := "jefe" if enemy.boss else "normal"
	var encounter_level := 2 if enemy.boss else 1
	var xp: float = TRAINING_XP_BOSS if enemy.boss else TRAINING_XP_NORMAL
	if calibrated:
		# Snapshot from spawn, not a recalculation using a level after the kill.
		encounter_level = int(enemy.encounter_profile.level)
		source = "minijefe" if enemy.creature_content.get("wanderingBoss",false) else DungeonBridge.loot_source(enemy.encounter_profile.archetype)
		event_id = _run_id + "/" + reward_id
		xp = battle.xp(enemy.encounter_profile, inventory.level)*streak_multiplier
		var gain: Dictionary = workshop.credit_encounter(_context(reward_id,source,encounter_level),event_id)
		if dungeon_run!=null and not gain.is_empty():
			_expedition_report.record_income(event_id,gain)
		if gain.is_empty():
			checkpoint_status = "Ingreso rechazado por la autoridad: " + reward_id
			push_error("Canonical income rejected: " + event_id)
	# Capture pre-reward level; later level-ups cannot reroll a generated item.
	var payload: Dictionary = {}
	if inventory.mode() == "demo":
		payload = Rewards.enemy_drop(enemy.get_instance_id(), enemy.boss)
	elif inventory.mode() == "loot2":
		payload = reward_issuer.issue_enemy(reward_id,source,encounter_level,inventory.character_class,inventory.level,difficulty)
		session.items[-1] = inventory.label_for(payload) if not payload.is_empty() else "Sin botín"
	else:
		session.items[-1] = "Loot no disponible"
	if xp > 0:
		var before_xp: float=player.progression.snapshot().totalXp
		if player.progression.grant(event_id,xp).is_empty():
			push_error("XP receipt rejected: " + event_id)
		elif dungeon_run!=null:
			_expedition_report.record_xp(event_id,maxf(0.0,float(player.progression.snapshot().totalXp)-before_xp))
	if dungeon_run == null and region_journey == null: journal.record(event_id, "enemy_defeated", "skeleton_king" if enemy.boss else "skeleton")
	if not payload.is_empty():
		var pickup = Pickup.new()
		pickup.payload = payload
		pickup.display_name = inventory.label_for(payload)
		if workshop.cube_ready(): pickup.art_identity=workshop.identity(payload)
		pickup.position = _zone.to_local(enemy.global_position)
		pickup.initial_visuals=enemy.global_position.distance_squared_to(player.global_position)<=Pickup.SHOW_RADIUS*Pickup.SHOW_RADIUS
		_zone.add_child(pickup)
	if dungeon_run != null:
		if dungeon_run.can_exit(): dungeon_portal.set_unlocked(true)
		return
	if region_journey != null: return
	if remaining == 0 and not boss_spawned and player.health.alive():
		boss_spawned = true
		_spawn(Vector3(0, 0.1, -9), true)

func _context(reward_id: String, source: String, encounter_level: int) -> Dictionary:
	return {"encounterId":_run_id,"rewardId":reward_id,"source":source,"encounterLevel":encounter_level,
		"difficultyIndex":difficulty,"cls":inventory.character_class,"playerLevel":inventory.level,"unlockedTorment":0,"highestRift":0}

func _grant_starter_weapon() -> void:
	var context := _context("starter-weapon","alijo",1)
	for seed in range(512):
		var candidate: Dictionary = loot_bridge.generate(context,seed,0)
		if not candidate.is_empty() and candidate.slot == "arma" and loot_bridge.can_equip(candidate,inventory.character_class,inventory.level):
			inventory.add(candidate)
			inventory.equip(candidate.id)
			return

func _camp_left(ids: Array) -> int:
	var left := ids.size()
	if region_journey != null:
		for id in ids:
			if region_journey.defeated(id): left -= 1
	return left

# Construct only from the current prepared encounter/validated POI projection.
func _build_regional_treasures(members:Array)->void:
	for spec in RegionalTreasure.plan(region_layout,members,region_view.site_placements):
		var id:String=spec.id
		if not region_journey.register_treasure(id,spec) or region_journey.treasure_claimed(id):continue
		var chest:=RegionalTreasure.new()
		chest.chest_id=id
		chest.journey=region_journey
		chest.spec=spec
		chest.position=region_view.position_for(spec)
		chest.payload_provider=_regional_treasure_payload.bind(id,int(spec.level),str(spec.kind))
		chest.claimed.connect(_regional_treasure_claimed.bind(id,int(spec.level),str(spec.kind)))
		_zone.add_child(chest)
		regional_treasures[id]=chest

func _regional_treasure_payload(id:String,level:int,kind:String)->Dictionary:
	if region_journey==null or inventory.mode()!="loot2" or _transitioning or get_tree().paused:return {}
	var source:="normal" if kind=="buried" else ("jefe" if kind=="wandering_merchant" else "alijo")
	return region_journey.treasure_payload(id,func():return reward_issuer.issue(id,source,level,inventory.character_class,inventory.level,difficulty))

func _regional_treasure_claimed(id:String,level:int,kind:String)->void:
	if kind=="buried":
		var gain:Dictionary=workshop.credit_encounter(_context(id,"normal",level),_run_id+"/"+id)
		if gain.is_empty():push_error("Buried treasure income rejected: "+id)
	hud.notice.text={"buried":"Tesoro recuperado","guarded_chest":"Cofre custodiado abierto","wandering_merchant":"Mercader errante · regalo recibido"}.get(kind,"Tesoro recibido")

func _chest_payload() -> Dictionary:
	if inventory.mode() != "loot2":
		return {}
	return reward_issuer.issue("chest:arena_cache", "alijo", inventory.level if calibrated else 1, inventory.character_class, inventory.level,difficulty)

# Live flags are derived from committed gameplay, not UI. Area is per cast.
# Comparison uses neutral conditions for both full loadouts; never changes live stats.
func _compare_item(id: String) -> Dictionary:
	if not calibrated or not workshop.ready() or not battle.ready():
		return {"available":false,"reason":"Comparación real disponible en combate calibrado."}
	var state: Dictionary = player.progression.snapshot()
	var allocation: Dictionary = paragon.snapshot()
	var old: Dictionary = workshop.preview(inventory.character_class,state,{},allocation,_atlas_sources())
	var next: Dictionary = workshop.preview_replacement(id,inventory.character_class,state,{},allocation,_atlas_sources())
	return _compare_loadouts(old,next)

func _compare_merchant(offer_id:String,revision:int)->Dictionary:
	if not calibrated or not workshop.ready() or not _merchant_contact():return {"available":false,"reason":"Oferta no disponible."}
	var piece:Dictionary=workshop.merchant_piece(offer_id,revision)
	if piece.is_empty():return {"available":false,"reason":"Oferta vencida."}
	var state:Dictionary=player.progression.snapshot()
	var allocation:Dictionary=paragon.snapshot()
	var result:=_compare_loadouts(workshop.preview(inventory.character_class,state,{},allocation,_atlas_sources()),workshop.preview_merchant(offer_id,revision,inventory.character_class,state,allocation,_atlas_sources()))
	var equipped:Dictionary=inventory.equipment().get(piece.slot,{})
	result.current=inventory.label_for(equipped) if not equipped.is_empty() else "Ranura vacía"
	return result

func _compare_loadouts(old:Dictionary,next:Dictionary)->Dictionary:
	if old.is_empty() or next.is_empty():
		return {"available":false,"reason":"No equipable: clase, nivel o combinación de gemas/equipo."}
	var old_attack: Dictionary = battle.attack_profile(old.effective)
	var next_attack: Dictionary = battle.attack_profile(next.effective)
	if old_attack.is_empty() or next_attack.is_empty(): return {"available":false,"reason":"No se pudo calcular el perfil."}
	return {"available":true,"metrics":[
		{"name":"DPS básico","old":old_attack.dps,"new":next_attack.dps},
		{"name":"Vida máxima","old":old.effective.health,"new":next.effective.health},
		{"name":"Resistencia","old":old.effective.resistance,"new":next.effective.resistance},
		{"name":"Armadura","old":old.effective.armor,"new":next.effective.armor}]}

# Read-only connection to C's published 036C/037C views. The same live
# evaluator backs both this panel and inventory comparison.
func _drop_bag_item(id:String)->bool:
	if not calibrated or not workshop.ready() or _transitioning or in_refuge or interior_view!=null or not is_instance_valid(_zone) or not player.health.alive() or not inventory_panel.panel.visible:return false
	for node in get_tree().get_nodes_in_group("interactables"):
		if node is Pickup and node.available() and node.payload.get("id")==id:return false
	var piece:Dictionary=workshop.drop_to_ground(id)
	if piece.is_empty():return false
	var pickup=Pickup.new()
	pickup.payload=piece
	pickup.display_name=inventory.label_for(piece)
	pickup.art_identity=workshop.identity(piece)
	# Same walkable position as the player; collectible via E after menu closes.
	pickup.position=_zone.to_local(player.global_position)
	_zone.add_child(pickup)
	return true

func _find_bag_item(id: String) -> Dictionary:
	for item in inventory.bag():
		if item.id == id: return item
	return {}

func _open_build_inspector(id: String) -> bool:
	if build_inspector == null or not (inventory_panel.panel.visible or (is_instance_valid(legacy_inventory_panel) and legacy_inventory_panel.panel.visible)) or _transitioning or not player.health.alive() or _find_bag_item(id).is_empty(): return false
	_inspect_item_id = id
	_toggle_menu(build_inspector)
	return build_inspector.panel.visible

func _inspection_snapshot() -> Dictionary:
	if not calibrated or not workshop.ready(): return {}
	var item := _find_bag_item(_inspect_item_id)
	if item.is_empty(): return {}
	var state: Dictionary = player.progression.snapshot()
	var allocation: Dictionary = paragon.snapshot()
	var old: Dictionary = workshop.preview(inventory.character_class,state,{},allocation,_atlas_sources())
	var next: Dictionary = workshop.preview_replacement(item.id,inventory.character_class,state,{},allocation,_atlas_sources())
	var model := {"characterId":Profile.campaign_id(selected_class,character_id),"cls":selected_class,"candidateId":item.id,"slot":item.slot,"targetSlot":item.slot,"twoHand":item.get("twoHand",false),"twoHandVerified":false,
		"comparison":_compare_item(item.id),"before":old.get("contributions",[]),"after":next.get("contributions",[])}
	if model != _inspect_last:
		_inspect_last = model.duplicate(true)
		_inspect_revision += 1
	model.revision = _inspect_revision
	return model

func _inspection_action(intent: Dictionary) -> bool:
	if not is_instance_valid(build_inspector) or not build_inspector.panel.visible or _transitioning or not player.health.alive() or intent.size()!=4 or intent.get("kind")!="quote": return false
	var model := _inspection_snapshot()
	if model.is_empty() or intent.get("characterId")!=model.characterId or intent.get("revision")!=model.revision or intent.get("itemId")!=model.candidateId: return false
	if model.twoHand or not model.comparison.available: return false
	# A consultation: never calls equip, workshop.execute or profile_store.
	return true

func _progression_snapshot() -> Dictionary:
	if not calibrated or not workshop.ready(): return {}
	var state: Dictionary = player.progression.snapshot()
	var model := {"characterId":Profile.campaign_id(selected_class,character_id),"progression":state,"preview":_combat_snapshot()}
	if model != _progression_last:
		_progression_last = model.duplicate(true)
		_progression_revision += 1
	model.revision = _progression_revision
	# There is no active Godot Renacer schema; do not pretend legacy rewards
	# exist or allow resetting Paragon. Only actual level/stat data is displayed.
	model.authority = {"characterId":model.characterId,"cls":selected_class,"level":state.level,"paragonRank":state.paragonRank,"revision":model.revision,"ruleset":"godot-pending"}
	model.snapshot = model.authority.duplicate(true)
	return model

func _atlas_sources() -> Array:
	return passive_authority.contributions() if calibrated and passive_authority!=null and passive_authority.ready() else []

func _combat_snapshot(extra: Dictionary = {}) -> Dictionary:
	var started:int=action_trace.begin() if action_trace!=null else -1
	var result: Dictionary=_combat_snapshot_impl(extra)
	if started>=0:action_trace.end("combat_snapshot",started)
	return result

func _combat_snapshot_impl(extra: Dictionary = {}) -> Dictionary:
	return _preview_atlas(_atlas_sources(), extra)

func _preview_atlas(sources: Array, extra: Dictionary = {}) -> Dictionary:
	if not workshop.ready(): return {}
	var flags := extra.duplicate()
	if workshop.cube_ready(): flags.guard = player.effects.remaining("guard") > 0
	return workshop.preview(inventory.character_class,player.progression.snapshot(),flags,paragon.snapshot() if calibrated else {},sources)

func _refresh_equipped_stats() -> void:
	var next: Dictionary = {}
	if workshop.ready():
		next = _combat_snapshot()
	elif inventory.mode() == "loot2":
		next = equipment_stats.evaluate(inventory.character_class, player.progression.snapshot(), inventory.equipment())
	elif inventory.mode() == "demo":
		return
	if calibrated:
		if next.is_empty():
			push_error("Invalid equipped combat profile; kept last valid snapshot.")
			return
		# Identical effective snapshot: no HP/resource resizing or setter churn.
		if next==player.stat_preview: return
		var previous: Dictionary = player.stat_preview
		player.stat_preview = next
		if not player.apply_calibrated_stats():
			player.stat_preview = previous
			push_error("Rejected combat stats")
	else:
		player.stat_preview = next
	if cube_panel != null and cube_panel.panel.visible: cube_panel.update_budget()

func _on_progression_changed(result: Dictionary) -> void:
	var changed_level: bool=inventory.level!=result.state.level
	inventory.level = result.state.level
	if changed_level and passive_authority != null: passive_authority.sync()
	if changed_level:
		if is_instance_valid(region_view): region_view.update_level(70 if _admin_unlock else inventory.level)
		if is_instance_valid(refuge_view): refuge_view.update_level(inventory.level)
	if changed_level or result.get("paragonUps",0)>0: _refresh_equipped_stats()
	if changed_level and inventory_panel.bag_list!=null and inventory_panel.panel.visible: inventory_panel.refresh()
	if changed_level and is_instance_valid(legacy_inventory_panel) and legacy_inventory_panel.panel.visible: legacy_inventory_panel.refresh()

func _update_camera(delta: float) -> void:
	var desired: Vector3 = player.global_position + Vector3(0, 10, 8.39)*(2.0 if is_instance_valid(_village) else 1.0)
	camera.global_position = camera.global_position.lerp(desired, minf(delta * 7, 1))

# Read-only targeting shared by the prompt and the actual E action, so a
# label cannot choose a different chest or pickup than the interaction.
func _nearest_interactable() -> Node3D:
	var nearest: Node3D = null
	var distance := 2.0
	for target in get_tree().get_nodes_in_group("interactables"):
		if not is_instance_valid(target) or target.is_queued_for_deletion() or not target.available():
			continue
		var d: float = target.global_position.distance_to(player.global_position)
		if d <= distance and ((dungeon_run == null and region_journey == null) or CombatPath.clear_path(player,target)):
			distance = d
			nearest = target
	return nearest

func _prompt(text: String, enabled: bool = true) -> Dictionary:
	return {"text":text,"available":enabled}

func _near_village() -> bool:
	return is_instance_valid(_village_sign) and not is_instance_valid(_village) and region_journey!=null \
		and player.global_position.distance_to(_village_sign.global_position)<1.85 and region_view.nearby(player).is_empty()

func _enter_village() -> bool:
	if not _near_village() or not _road_safe() or _return_time>0 or player.inventory_open:
		return false
	if player.skill_runtime!=null and player.skill_runtime.channeling():
		return false
	_open_village(false)
	return true

func _open_village(via_transit:bool) -> void:
	_village_origin = player.global_position
	_village_zoom = camera.size
	camera.size = 17.0
	_clear_cursor_selection()
	player.clear_basic_flights()
	if _touch!=null: _touch.pad.reset()
	player.active = false
	player.velocity = Vector3.ZERO
	_zone.process_mode = Node.PROCESS_MODE_DISABLED
	_zone.hide()
	region_map.hide()
	if is_instance_valid(discovery):discovery.suspend_view()
	_village = Village.new()
	_village.process_mode = Node.PROCESS_MODE_PAUSABLE
	_village.position = Vector3(2048,0,2048)
	add_child(_village)
	_village.build(region_journey.zone(),player,region_journey.seed)
	player.global_position = _village.to_global(Village.TRANSIT+Vector3(0,.1,0) if via_transit else Village.SPAWN)
	player.reset_physics_interpolation()
	_snap_camera()
	hud.clear_ground_loot()
	hud.set_return_available(false,0)
	hud.notice.text = _village.caption()

func _leave_village() -> void:
	if not is_instance_valid(_village):
		return
	_village.process_mode = Node.PROCESS_MODE_DISABLED
	_village.queue_free()
	_village = null
	_zone.show()
	_zone.process_mode = Node.PROCESS_MODE_PAUSABLE
	region_map.show()
	camera.size = _village_zoom
	player.global_position = _village_origin
	player.reset_physics_interpolation()
	player.velocity = Vector3.ZERO
	if _touch!=null: _touch.pad.reset()
	player.active = player.health.alive()
	player.block_menu_click = true
	_snap_camera()
	hud.notice.text = "De vuelta en el camino"

func _interact_village_stone()->bool:
	if not is_instance_valid(_village) or not _network_contact() or player.inventory_open or get_tree().paused:return false
	var stop:String="village/"+str(region_journey.zone())
	if not _activate_settlement(stop):return false
	if is_instance_valid(waypoint_panel.tabs):waypoint_panel.tabs.current_tab=0
	_toggle_menu(waypoint_panel)
	return true

func _visit_tick(delta: float) -> void:
	if _pressed("close_menu"):
		if is_instance_valid(pause_menu) and pause_menu.back_to_pause(): return
		if player.inventory_open:
			_close_panels()
		else:
			_toggle_menu(pause_menu)
		return
	if player.inventory_open or get_tree().paused:
		return
	_update_camera(delta)
	hud.set_quest(_village.caption(),"E · Hablar o piedra de viaje  G · Mapa de Edran  H · Camino")
	if _pressed("world_map"):
		_toggle_menu(waypoint_panel)
		return
	if _network_contact():
		var stop:String="village/"+str(region_journey.zone())
		hud.set_interaction(_prompt("Piedra · viajar" if Transit.unlocked(stop,waypoint_zones,settlement_transit,_admin_all_stops) else "Activar piedra de "+str(Village.PLACES[region_journey.zone()].name)))
		if _pressed("interact"):
			_interact_village_stone()
		if _pressed("refuge"):_leave_village()
		return
	var index := _village.contact()
	var prompt := {}
	if index==-2:
		prompt = _prompt("Regresar al camino")
	elif index>=0:
		prompt = _prompt("Hablar · "+str(_village.line(index)[0]))
	hud.set_interaction(prompt)
	if _pressed("refuge") or (index==-2 and _pressed("interact")):
		_leave_village()
	elif index>=0 and _pressed("interact"):
		_village_talk.prepare(_village.caption(),_village.line(index),_village.history(),_village.roads())
		_toggle_menu(_village_talk)

func _event_contact_wins(nearest:Node3D)->bool:
	if region_journey==null or not is_instance_valid(discovery) or not is_instance_valid(nearest):return false
	return discovery.interaction_distance()<=player.global_position.distance_to(nearest.global_position)+.04

func _interact_discovery()->bool:
	if not is_instance_valid(discovery):return false
	var message:String=discovery.interact()
	if message.is_empty():return false
	hud.notice.text=message
	region_map.set_sites(region_view.site_placements,region_journey.discovered_sites())
	return true

func _interaction_prompt() -> Dictionary:
	_ground_selected=null
	if not player.health.alive() or player.inventory_open or get_tree().paused or _transitioning: return {}
	if _near_village() and not _near_waypoint():
		var safe: bool = _road_safe() and _return_time<=0 and (player.skill_runtime==null or not player.skill_runtime.channeling())
		return _prompt("Visitar "+str(Village.PLACES[region_layout.zoneId].name) if safe else "Despejá el camino para entrar",safe)
	if _near_waypoint():
		if region_journey!=null and not _return_safe():return _prompt("Despejá la zona para usar la piedra",false)
		return _prompt("Piedra de tránsito · viajar" if in_refuge or _admin_all_stops or region_journey.zone() in waypoint_zones else "Activar piedra de tránsito")
	if interior_view != null:
		var npc: String = interior_view.nearby(player)
		if npc == "town": return _prompt("Regresar al Refugio")
		if interior_view.markers.has(npc):
			return _prompt(("Consultar · " if npc == "tablon" else "Hablar · ")+str(Interior.Campaign.npc(npc).name))
		return {}
	if in_refuge:
		var id: String = refuge_view.nearby(player)
		if id in ["i0","i1","i2","i3"]: return _prompt("Entrar · "+RefugeView.NAMES[id])
		if id == "world": return _prompt("Elegir destino")
		if id == "stash" and stash_panel!=null:return _prompt("Abrir alijo")
		if id == "smith" and workshop_panel != null:
			return _prompt("Reparar gratis y abrir herrería" if inventory.condition_book.worn(inventory) else "Abrir herrería")
		if id == "cube" and cube_panel != null: return _prompt("Abrir Cubo")
		if id in ["crypt","ruins","caverns"]:
			var activity := DungeonBridge.Catalog.get_activity(id)
			if inventory.level < activity.minLevel: return _prompt("%s · requiere Nv. %d"%[RefugeView.NAMES[id],activity.minLevel],false)
			return _prompt("Entrar · "+RefugeView.NAMES[id])
		return {}
	var nearest := _nearest_interactable()
	if _event_contact_wins(nearest):return _prompt("Examinar · "+discovery.nearby_hint().trim_prefix("E · "))
	if nearest is Pickup:
		_ground_selected=nearest
		if inventory.bag_count() >= inventory.capacity: return _prompt("Inventario lleno",false)
		var item_name: String = nearest.display_name if not nearest.display_name.is_empty() else inventory.label_for(nearest.payload)
		return _prompt("Recoger · "+item_name)
	if nearest is Chest:
		if inventory.bag_count() >= inventory.capacity: return _prompt("Inventario lleno · Cofre",false)
		if nearest is RegionalTreasure:
			return _prompt({"buried":"Desenterrar tesoro","wandering_merchant":"Recibir regalo · Mercader errante"}.get(nearest.spec.kind,"Abrir cofre"))
		return _prompt("Abrir cofre")
	if nearest is TrainingNPC: return _prompt("Hablar · Instructor")
	if region_journey != null:
		var destination: String = region_view.nearby(player)
		if not destination.is_empty():
			var name_text: String = RegionBridge.World.display_name(destination)
			if not region_journey.can_enter(destination,inventory.level):
				return _prompt("%s · requiere Nv. %d"%[name_text,RegionBridge.Catalog.get_region(destination).get("minLevel",1)],false)
			if player.attack_timer > 0 or player.skill_timer > 0 or player.dodge_timer > 0:
				return _prompt("Esperá a terminar la acción",false)
			var has_loot := get_tree().get_nodes_in_group("interactables").any(func(n): return n is Pickup and n.available())
			if has_loot:
				return _prompt("Confirmar · el botín queda en este mapa" if _pending_region_gate == destination else "Viajar · queda botín sin recoger")
			return _prompt("Viajar · "+name_text)
		if is_instance_valid(discovery):
			var hint: String = discovery.nearby_hint()
			if not hint.is_empty(): return _prompt("Examinar · "+hint.trim_prefix("E · "))
		if is_instance_valid(region_view.encounters):
			var visitor: Dictionary = region_view.encounters.contact()
			if not visitor.is_empty(): return _prompt(visitor.text)
		return {}
	if dungeon_run != null and is_instance_valid(dungeon_portal) and dungeon_portal.in_reach(player) and CombatPath.clear_path(player,dungeon_portal):
		return _prompt("Salir de la mazmorra" if dungeon_run.can_exit() else "Salida sellada · derrotá a las amenazas",dungeon_run.can_exit())
	return {}

func _interact() -> bool:
	var started:int=action_trace.begin() if action_trace!=null else -1
	var result: bool=_interact_impl()
	if started>=0:action_trace.end("interact",started)
	return result

func _interact_impl() -> bool:
	if not player.health.alive() or player.inventory_open or get_tree().paused or _transitioning:
		return false
	if _near_village() and not _near_waypoint():
		return _enter_village()
	if _near_waypoint() and waypoint_panel!=null:
		if in_refuge and not _activate_settlement(Transit.hub(_refuge_act)):return false
		if region_journey!=null and not _return_safe():
			hud.notice.text="Despejá la zona para activar la piedra.";return false
		if not _admin_all_stops and region_journey!=null and region_journey.zone() in ["f0","f1","f2","f3","f4"] and region_journey.zone() not in waypoint_zones:
			waypoint_zones.append(region_journey.zone())
			if _save_allowed and not save_character():waypoint_zones.pop_back();return false
			waypoint_guide=false
			_update_waypoint_appearance()
			_update_waypoint_maps()
			hud.notice.text="Piedra activada. Ya podés viajar desde el Refugio."
		if _admin_all_stops:waypoint_panel.tabs.current_tab=0
		_toggle_menu(waypoint_panel)
		return true
	if interior_view != null:
		var contact: String = interior_view.nearby(player)
		if contact == "town": return _leave_interior()
		if not contact.is_empty(): return _talk_interior(contact)
		return false
	if in_refuge:
		var id: String = refuge_view.nearby(player)
		if id in ["i0","i1","i2","i3"]: return _enter_interior(id)
		if id == "world":
			_toggle_menu(region_panel)
			return true
		if id=="stash" and stash_panel!=null:
			_toggle_menu(stash_panel)
			return true
		if id == "smith" and workshop_panel != null:
			if inventory.condition_book.worn(inventory):
				if inventory.condition_book.repair(inventory):
					inventory.condition_changed()
					hud.notice.text = "Equipo reparado sin coste"
				else:
					hud.notice.text = "No se pudo guardar la reparación."
			if artisan_panel != null:
				artisan_panel.configure("herrero")
				_toggle_menu(artisan_panel)
			else: _toggle_menu(workshop_panel)
			return true
		if id == "cube" and cube_panel != null:
			_toggle_menu(cube_panel)
			return true
		if id in ["crypt","ruins","caverns"]:
			if not start_dungeon(id):
				hud.notice.text = "Entrada bloqueada: nivel insuficiente o guardado no válido."
				return false
			return true
		return false
	var nearest := _nearest_interactable()
	if _event_contact_wins(nearest) and _interact_discovery():return true
	if nearest != null and nearest.interact(inventory,player.global_position):
		if nearest is Pickup:
			audiovisual.collected_item(nearest.payload)
			if player.equipment_actor.first_pickup(nearest.payload):
				hud.notice.text = "Arma equipada · I para ver tu equipo"
			if dungeon_run!=null: _expedition_report.record_pickup(str(nearest.payload.get("id","")))
		return true
	if region_journey != null:
		var destination: String = region_view.nearby(player)
		if not destination.is_empty(): return _travel_region(destination)
		if _interact_discovery():return true
		if is_instance_valid(region_view.encounters):
			var visit: Dictionary = region_view.encounters.interact()
			if not visit.is_empty():
				if visit.has("message"):
					hud.notice.text = visit.message
				else:
					_traveler_panel.configure(visit)
					_toggle_menu(_traveler_panel)
				return true
		return false
	return try_dungeon_exit() if dungeon_run != null else false

func save_character() -> bool:
	var started:int=action_trace.begin() if action_trace!=null else -1
	var result: bool=_save_character_impl()
	if started>=0:action_trace.end("checkpoint",started)
	return result

func _save_character_impl() -> bool:
	if not _save_allowed or _save_blocked:
		checkpoint_status = "Guardado desactivado o bloqueado."
		return false
	# Never persist a visited world's quests, waypoints or difficulty.
	var home:Dictionary=party.home if party!=null else {}
	var own_difficulty:int=home.get("difficulty",next_difficulty)
	var profile := Profile.capture(player.progression,inventory,workshop,own_difficulty,paragon,passive_authority,player.skill_authority,home.get("campaign",campaign),display_name,character_id,home.get("waypoints",waypoint_zones),player.appearance,home.get("transit",settlement_transit))
	FieldMemory.journal_only(profile)
	# Revalidate before writing, including all generated originals and histories.
	if Profile.reconstruct(profile,loot_bridge,equipment_stats,_run_id + ":validate",selected_class,character_id).is_empty():
		checkpoint_status = "Estado inválido: no se guardó."
		return false
	if not profile_store.save(profile,_profile_slot):
		checkpoint_status = "No se pudo guardar; punto anterior conservado."
		return false
	_profile_slot = profile_store.candidates()[0].slot
	checkpoint_status = "Personaje y diario guardados · próxima salida a zonas nuevas · " + DIFFICULTIES[next_difficulty]
	return true

func _has_class_checkpoint(cls: String) -> bool:
	if not Classes.valid(cls) or not _save_allowed: return false
	var store = Store.new()
	store.directory = Classes.profile_directory(_profile_root,cls)
	return store.has_files() and not Roster.archived(store.directory)

# Explicit selector action only. Separate one-slot-per-class checkpoint paths;
# never change the class of the live character or overwrite a different profile.
func switch_character(cls: String) -> bool:
	if party!=null or _admin_active: return false
	if _save_allowed and "--legacy-ui" not in OS.get_cmdline_user_args(): return false
	if interior_view != null: return false
	if not calibrated or dungeon_run != null or region_journey != null or _transitioning or _changing_class or not Classes.valid(cls) or cls == selected_class: return false
	if _save_allowed and not save_character(): return false
	_changing_class = true
	_close_panels()
	ProjectSettings.set_setting(CLASS_SETTING,cls)
	ProjectSettings.set_setting("edran/session_character_id","")
	get_tree().call_deferred("reload_current_scene")
	return true

func _set_combat_mode(mode:int)->void:
	if mode<0 or mode>2:return
	player.attack_mode=mode
	ProjectSettings.set_setting("edran/attack_mode",mode)
	if _save_allowed:MenuSettings.write_combat_mode(mode)
	hud.notice.text="Combate: "+["Clásico","Manual móvil","Automático móvil"][mode]

# Read-only verified loot views are cached for pickups visible in successive
# ticks. A changed payload or a new ID must go back through LootBridge.view.
# No cache participates in item granting, inventory or claims.
func _ground_verified_view(payload:Dictionary)->Dictionary:
	if inventory.mode()!="loot2" or not loot_bridge.ready():return {}
	var id:String=str(payload.get("id",""))
	if id.is_empty():return {}
	var cached:Dictionary=_ground_view_next.get(id,_ground_view_cache.get(id,{}))
	if not cached.is_empty() and cached.payload==payload:
		_ground_view_next[id]=cached
		return cached.view
	var view:Dictionary=loot_bridge.view(payload)
	_ground_view_next[id]={"payload":payload.duplicate(true),"view":view}
	return view

# One scene-level update rather than one _process callback per pickup.
func _tick_pickup_presentation(delta:float)->void:
	if not is_instance_valid(player) or not is_instance_valid(_zone) or _transitioning or get_tree().paused or not player.health.alive():
		if is_instance_valid(hud):hud.clear_ground_loot()
		return
	_pickup_presentation_elapsed+=delta
	if _pickup_presentation_elapsed<PICKUP_PRESENTATION_INTERVAL:return
	_pickup_presentation_elapsed=0.0
	var origin:Vector3=player.global_position
	var visible_pickups:Array=[]
	for node in get_tree().get_nodes_in_group("ground_pickups"):
		if is_instance_valid(node) and node is Pickup and _zone.is_ancestor_of(node):
			node.update_presentation(origin)
			if node.visuals_active():visible_pickups.append(node)
	_ground_view_next={}
	var readout:=GroundLootReadout.inspect(_zone,visible_pickups,_ground_selected,inventory,_ground_verified_view)
	_ground_view_cache=_ground_view_next
	_ground_view_next={}
	if is_instance_valid(hud):hud.set_ground_loot(readout)

func _present_defeat() -> void:
	if _defeat_panel.panel.visible or _transitioning or _changing_class or _exiting:
		return
	if _touch!=null: _touch.pad.reset()
	if is_instance_valid(discovery):discovery.challenges.cancel("death")
	_leave_village()
	_close_panels()
	_return_time = 0
	_pending_region_gate = ""
	kill_streak.reset()
	hud.clear_ground_loot()
	hud.set_interaction({})
	_defeat_run = _run_id
	_defeat_slot = player.global_position
	_defeat_offer = inventory.condition_book.quote(inventory.equipment())
	if in_refuge or interior_view!=null or not _defeat_slot.is_finite() or _defeat_slot.y < -1:
		_defeat_offer = {"reason":"No hay un punto seguro donde caíste."}
	_defeat_panel.present(_defeat_offer,calibrated and not admin_training)

func _choose_revive(here: bool) -> void:
	if not _defeat_panel.panel.visible or player.health.alive() or _transitioning or _defeat_run!=_run_id:
		return
	if here:
		if not inventory.condition_book.pay(inventory.equipment(),_defeat_offer):
			_defeat_panel.failed("No se pudo registrar el desgaste. No se cobró nada.")
			return
		_defeat_run = ""
		player.reset_expedition(_defeat_slot)
		if player.skill_runtime!=null:
			player.skill_runtime.inv_time = 2.0
		inventory.condition_changed()
		hud.notice.text = "Volviste a la batalla · −%d de durabilidad"%_defeat_offer.cost
	elif not calibrated or admin_training:
		player.reset_expedition(Vector3(0,.1,4))
		hud.notice.text = "De vuelta al entrenamiento"
	else:
		# Preserve the active character even when the checkpoint is unavailable.
		# Only the explicit free action may leave a failed checkpoint in memory.
		var stored := not _save_allowed or save_character()
		if dungeon_run!=null:
			_last_expedition_report = _expedition_report.finish(dungeon_run.snapshot(),"defeated",inventory.level)
			_return_refuge = true
			_last_activity = "De vuelta en el Refugio"
			_return_to_arena()
		else:
			_transitioning = true
			_dispose_world()
			_fresh_run("refuge")
			_build_refuge()
			_transitioning = false
		hud.notice.text = "Refugio · sin desgaste" if stored else "No se pudo guardar. Progreso solo en memoria · F6 para reintentar."
	_defeat_run = ""
	_defeat_offer = {}
	_defeat_panel.panel.hide()
	player.reset_physics_interpolation()
	player.block_menu_click = true
	_snap_camera()

func _streak_eligible()->bool:
	return calibrated and not in_refuge and (region_journey!=null or dungeon_run!=null) and not _transitioning and not get_tree().paused and is_instance_valid(player) and player.health.alive()

func _streak_event(kind:String,_position:Vector3,_direction:Vector3)->void:
	if kind in ["impact","critical"] and _streak_eligible():kill_streak.record_hit()

func _streak_strike(count:int)->void:
	if count>0 and _streak_eligible():kill_streak.record_hit()

func _process(delta: float) -> void:
	if action_trace.enabled:action_trace.frame(Time.get_ticks_usec(),not get_tree().paused and not _transitioning and is_instance_valid(player) and player.health.alive())
	if not player.health.alive():
		_present_defeat()
		return
	if _defeat_panel.panel.visible:
		_defeat_panel.panel.hide()
	if is_instance_valid(_village):
		_visit_tick(delta)
		return
	var menu_open := _handle_menus()
	if not menu_open and _streak_eligible():kill_streak.advance(delta)
	_tick_field_return(delta)
	_update_audiovisual(delta)
	if menu_open:
		if is_instance_valid(discovery):
			discovery.advance(0)
			hud.quest_label.get_parent().get_parent().show()
		_refresh_hud(delta)
		return
	if calibrated:
		if Input.is_action_just_pressed("combat_mode"):
			_set_combat_mode((player.attack_mode+1)%3)
		if party==null and Input.is_action_just_pressed("difficulty_down"): next_difficulty = maxi(0,next_difficulty-1)
		if party==null and Input.is_action_just_pressed("difficulty_up"): next_difficulty = mini(3,next_difficulty+1)
		if Input.is_action_just_pressed("save_character"): save_character()
		if Input.is_action_just_pressed("load_character") and (dungeon_run != null or region_journey != null or interior_view != null):
			checkpoint_status = "Regresá al Refugio antes de cargar otro checkpoint."
		elif party==null and Input.is_action_just_pressed("load_character") and _save_allowed and not _save_blocked and not profile_store.candidates().is_empty():
			get_tree().reload_current_scene()
			return
	if calibrated and _pressed("refuge"):
		if region_journey != null: _begin_field_return()
		else: _go_refuge()
		return
	if Input.is_action_just_pressed("restart"):
		if interior_view != null:
			hud.notice.text = "Usá la salida del interior (E)."
			return
		if region_journey != null:
			hud.notice.text = "Usá la puerta de regreso. Esc permite guardar y volver al menú."
			return
		if in_refuge:
			hud.notice.text = "Elegí una puerta del Refugio para explorar."
			return
		if dungeon_run != null:
			_toggle_menu(dungeon_panel)
			return
		# In calibrated mode R starts another expedition with the saved character.
		if not calibrated or not _save_allowed or save_character():
			get_tree().reload_current_scene()
		return
	_tick_region_population(delta)
	if not player.inventory_open and _pressed("interact"):
		_interact()
		if is_instance_valid(_village):
			# The annex has its own coordinates. Never reveal it on the regional map.
			return
	_update_camera(delta)
	_refresh_hud(delta)
	_tick_pickup_presentation(delta)
	if dungeon_run != null:
		_expedition_report.advance(delta)
		dungeon_minimap.update_marker(dungeon_view.cell_at(player.global_position),dungeon_run.can_exit())
		if _dungeon_goal != null:
			hud.set_quest(_dungeon_goal.headline,_dungeon_goal.guidance)
		else:
			hud.set_quest("%s · %d/%d derrotados · %s" % [
				DungeonBridge.Catalog.get_activity(dungeon_layout.activityId).name,
				dungeon_layout.spawns.size()-remaining,dungeon_layout.spawns.size(),
				"Salida abierta (E)" if dungeon_run.can_exit() else "Salida sellada"])
		if dungeon_run.can_exit() and player.health.alive(): hud.notice.text = "Recogé tu botín y alcanzá la salida verde."
	elif region_journey != null:
		var cell: Vector2i = region_view.cell_at(player.global_position)
		if cell != _last_region_cell:
			_last_region_cell = cell
			if region_journey.reveal(cell): region_map.update_exploration(region_journey.exploration())
		region_map.update_marker(cell,inventory.level)
		if is_instance_valid(discovery):
			discovery.advance(delta)
			hud.quest_label.get_parent().get_parent().visible = not discovery.hud_visible()
		if is_instance_valid(blessings):blessings.advance(delta)
		hud.set_quest("%s · %s" % [RegionBridge.World.display_name(region_layout.zoneId),campaign.hint()],campaign.guidance(region_layout.zoneId))
		if not _pending_region_gate.is_empty() and region_view.nearby(player) != _pending_region_gate: _pending_region_gate = ""
	elif interior_view != null:
		hud.set_quest(Interior.Catalog.get_interior(interior_view.layout.id).name + " · " + campaign.hint(),campaign.guidance(interior_view.layout.id))
	elif in_refuge:
		refuge_map.set_objective(campaign.refuge_marker())
		refuge_map.update_marker(player.global_position,inventory.level)
		hud.set_quest(str(Transit.REFUGES[_refuge_act])+" · "+campaign.hint(),campaign.guidance("town"))
	else:
		hud.set_quest(journal.description("arena_training"))

func _update_audiovisual(delta: float) -> void:
	# Training shares the refuge soundscape, not its travel or quest identity.
	var zone := "town"
	var biome := "refuge"
	if interior_view != null:
		zone = interior_view.layout.id
		biome = "interior"
	elif region_journey != null:
		zone = region_layout.zoneId
		biome = region_layout.paletteId
	elif dungeon_run != null:
		zone = dungeon_layout.activityId
		biome = "interior"
	audiovisual.tick(delta,get_tree().paused,zone,biome,player,_zone)

func _valid_hud_focus(enemy: Node3D) -> bool:
	return is_instance_valid(enemy) and enemy.get_parent()==_zone and enemy.health.alive() and player.global_position.distance_squared_to(enemy.global_position)<81.0 and camera.is_position_in_frustum(enemy.global_position+Vector3.UP)

func _nearby_hud_focus(delta: float) -> Node3D:
	# Bounded scans even when nothing is close. Validate cached target every
	# frame (death, zone, range, camera); cursor and combat are independent.
	if not is_instance_valid(_hud_focus) or not _valid_hud_focus(_hud_focus):
		_hud_focus=null
	_hud_focus_left-=maxf(delta,0.0)
	if delta>=0.0 and _hud_focus_left>0.0: return _hud_focus
	_hud_focus_left=HUD_FOCUS_INTERVAL
	var best:=81.0
	_hud_focus=null
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.get_parent()!=_zone or not enemy.health.alive(): continue
		var distance: float=player.global_position.distance_squared_to(enemy.global_position)
		if distance>=best or not camera.is_position_in_frustum(enemy.global_position+Vector3.UP): continue
		best=distance
		_hud_focus=enemy
	return _hud_focus

func _refresh_hud(delta: float = -1.0) -> void:
	var started:int=action_trace.begin() if action_trace!=null else -1
	_refresh_hud_impl(delta)
	if started>=0:action_trace.end("hud",started)

func _refresh_hud_impl(delta: float = -1.0) -> void:
	var wallet: int = -1
	if calibrated and workshop.ready():
		wallet = workshop.wallet_gold()
	hud.refresh(player,session,remaining,inventory.mode(),wallet,in_refuge or region_journey != null or interior_view != null,delta)
	hud.set_return_available(region_journey!=null and region_journey.zone() in ["f0","f1","f2","f3","f4"] and interior_view==null, _return_time)
	if admin_training: hud.status.text="Laboratorio · sin guardado"
	elif _admin_active: hud.status.text="ADMIN · Sin guardado"
	var focus = null
	var hovered: Node3D = null
	if not in_refuge and not player.inventory_open and not _transitioning and player.health.alive() and player.cursor_target_id != 0:
		var candidate: Object = instance_from_id(player.cursor_target_id)
		if is_instance_valid(candidate) and candidate is Node3D and candidate.get_parent() == _zone and candidate.is_in_group("enemies") and candidate.health.alive(): hovered = candidate
	if hovered != _outlined_enemy:
		if is_instance_valid(_outlined_enemy): _outlined_enemy.visual.set_selected(false)
		_outlined_enemy = hovered
		if is_instance_valid(_outlined_enemy): _outlined_enemy.visual.set_selected(true)
	if is_instance_valid(hovered):
		focus=hovered
		# When the cursor leaves, choose a fresh fallback on the next frame.
		_hud_focus=null
		_hud_focus_left=0.0
	elif not in_refuge and not player.inventory_open and not _transitioning and player.health.alive():
		focus=_nearby_hud_focus(delta)
	else:
		_hud_focus=null
		_hud_focus_left=0.0
	hud.show_target(focus.inspection() if focus != null else {})
	if not in_refuge and not _transitioning:
		_pack_labels.update(_zone,camera,focus,delta)
	if region_journey != null and remaining == 0 and player.health.alive() and _return_time<=0 and not _pending_region_gate.is_empty():
		hud.notice.text = "E para confirmar · el botín te espera en esta zona."
	if calibrated:
		hud.set_expedition("Dificultad: %s · próxima: %s
N personajes · M mazmorras · P Paragon
F3 combate: %s · H regreso\nJ diario · B códice (sesión) · F2 progresión
F6 guardar · F9 cargar\nF7/F8 dificultad · Esc Admin
%s" % [DIFFICULTIES[difficulty],DIFFICULTIES[next_difficulty],["Clásico","Manual móvil","Automático móvil"][player.attack_mode],checkpoint_status])
	elif not checkpoint_status.is_empty():
		hud.set_expedition(checkpoint_status)
	hud.set_interaction(_interaction_prompt())
	hud.set_streak(kill_streak.snapshot())


# Campaign pilot: physical contacts and committed transitions are the sole sources.
# The profile v4 checkpoint couples progress with its validated event ledger.
func _campaign_visit(zone: String) -> void:
	if campaign == null or _admin_jumping: return
	collection.visit(zone)
	campaign.record("discover",zone,zone,_run_id+"/visit/"+zone+"/"+str(campaign._state.revision))

func _clear_campaign_context() -> void:
	_campaign_npc = ""
	_campaign_dialogue = {}
	_campaign_context_revision += 1
	_campaign_sent.clear()

func campaign_guide_origin() -> String:
	if interior_view != null: return interior_view.layout.id
	if region_journey != null: return region_journey.zone()
	return "town"

func _campaign_snapshot() -> Dictionary:
	if campaign == null: return {}
	var services: Array = []
	if interior_view != null and not _campaign_npc.is_empty() and interior_view.nearby(player) == _campaign_npc and player.health.alive():
		for service in ServiceCatalog.list_for_npc(_campaign_npc):
			services.append({"id":service.id,"available":true,"revision":_campaign_context_revision})
		return campaign.snapshot(_campaign_dialogue,services)
	return campaign.snapshot()

func _stash_contact()->bool:
	return calibrated and in_refuge and interior_view==null and not _transitioning and is_instance_valid(player) and player.health.alive() and is_instance_valid(refuge_view) and refuge_view.nearby(player)=="stash"

func _vendor_nearby(role: String) -> bool:
	if not calibrated or _transitioning or _changing_class or not is_instance_valid(player) or not player.health.alive(): return false
	if interior_view != null: return interior_view.nearby(player) == role
	return role == "herrero" and in_refuge and is_instance_valid(refuge_view) and refuge_view.nearby(player) == "smith"

func _merchant_contact() -> bool:
	return merchant_panel != null and _vendor_nearby(merchant_panel.vendor)

func _campaign_action(intent: Dictionary) -> bool:
	if campaign == null or campaign_panel == null or not campaign_panel.panel.visible or _transitioning or not player.health.alive(): return false
	if intent.get("kind") == "track" and intent.size() == 3:
		if not intent.get("id") is String or not intent.get("revision") is int: return false
		return campaign.track(intent.id,intent.revision)
	if interior_view == null or _campaign_npc.is_empty() or interior_view.nearby(player) != _campaign_npc or not intent.get("revision") is int or intent.revision != _campaign_context_revision or not intent.get("id") is String: return false
	if intent.get("kind") == "dialogue" and intent.size() == 4:
		if _campaign_dialogue.is_empty() or intent.get("id") != _campaign_dialogue.id or intent.get("choice") != "close": return false
		_campaign_dialogue = {}
		return true
	if intent.get("kind") == "service" and intent.size() == 3:
		var service := ServiceCatalog.get_service(intent.id)
		if service.is_empty() or service.npcId != _campaign_npc or _campaign_sent.has(service.id): return false
		_campaign_sent[service.id] = true
		if service.id == "mapa-routes":
			campaign.record("interact","mapa",interior_view.layout.id,_run_id+"/npc/mapa/"+str(campaign._state.revision))
		if artisan_panel != null and service.kind in ["workshop","merchant"]:
			var npc_id: String = _campaign_npc
			if service.kind=="merchant" and npc_id=="mercader" and merchant_panel!=null:
				merchant_panel.vendor = "mercader"
				_toggle_menu(merchant_panel)
			elif npc_id == "joyero": _toggle_menu(workshop_panel)
			else:
				artisan_panel.configure(npc_id)
				_toggle_menu(artisan_panel)
			return true
		# Other services remain consultations, not transactions.
		hud.notice.text = service.name + " · " + service.description
		return true
	return false

func _enter_interior(id: String) -> bool:
	if not calibrated or not in_refuge or _transitioning or player.inventory_open or not player.health.alive() or get_tree().paused or refuge_view.nearby(player) != id: return false
	if Interior.Catalog.get_interior(id).is_empty(): return false
	var view = Interior.new()
	if not view.configure(id,713+int(id.substr(1))):
		view.free()
		return false
	if _save_allowed and not save_character():
		view.free()
		return false
	_transitioning = true
	_dispose_world()
	_fresh_run("interior")
	in_refuge = false
	refuge_view = null
	refuge_map.hide()
	interior_view = view
	_zone = view
	_zone.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(view)
	player.global_position = view.position_for(view.layout.entrance)
	player.velocity = Vector3.ZERO
	_campaign_visit(id)
	_snap_camera()
	hud.notice.text = "Interior seguro · acercate a un personaje para conversar (E)."
	_transitioning = false
	return true

func _leave_interior() -> bool:
	if interior_view == null or _transitioning or player.inventory_open or get_tree().paused or not player.health.alive() or interior_view.nearby(player) != "town": return false
	var id: String = interior_view.layout.id
	if _save_allowed and not save_character(): return false
	_transitioning = true
	_dispose_world()
	_fresh_run("refuge")
	_build_refuge()
	player.global_position = RefugeView.LOCATIONS[id]+Vector3(0,.1,0)
	_snap_camera()
	_transitioning = false
	return true

func _talk_interior(npc: String) -> bool:
	if campaign == null or interior_view == null or _transitioning or player.inventory_open or get_tree().paused or not player.health.alive() or interior_view.nearby(player) != npc or not interior_view.markers.has(npc): return false
	_clear_campaign_context()
	_campaign_npc = npc
	var obj: Dictionary = campaign.current()
	if npc == "tablon":
		var chapter: int = obj.get("act",4)
		var is_report: bool = obj.get("id","").ends_with("-report")
		if obj.get("kind","") == "talk" and obj.get("targetId","") == npc:
			campaign.record("talk",npc,interior_view.layout.id,_run_id+"/npc/"+npc+"/"+str(campaign._state.revision))
		_campaign_dialogue = {"id":"camp-%d-%s" % [chapter,"report" if is_report else "brief"],"revision":_campaign_context_revision}
	campaign_panel.configure(_campaign_snapshot,_campaign_action)
	_toggle_menu(campaign_panel)
	return true
