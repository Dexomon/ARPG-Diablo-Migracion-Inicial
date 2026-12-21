extends RefCounted
const Transit=preload("res://scripts/integration/settlement/transit_catalog.gd")
const Look = preload("res://scripts/character/appearance.gd")
## Validation and reconstruction happen on new authorities before Arena attaches
## a single signal. No partial loading to a running character.
const Classes = preload("res://scripts/character/class_catalog.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Paragon = preload("res://scripts/progression/paragon_allocation.gd")
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
const Passive = preload("res://scripts/integration/passive_authority.gd")
const LEGACY_SCHEMA := "edran-character-1"
const ATLAS_SCHEMA := "edran-character-2"
const SKILLS_SCHEMA := "edran-character-3"
const SCHEMA := "edran-character-4"
const Campaign = preload("res://scripts/integration/campaign/campaign_session.gd")
const Skills = preload("res://scripts/integration/skill_authority.gd")
const CORE_BASE := "loot-2.0-007D.1/gems-2.0-007E.1/economy-2.0-007F.1"
const CORE := CORE_BASE + "/resonance-2.0-007G3.1"

static func capture(progression, inventory, workshop, difficulty: int, paragon, passive = null, skills = null, campaign = null, display_name: String = "", character_id: String = "", waypoints: Array = [], appearance: Dictionary = {}, settlements: Array = []) -> Dictionary:
	if not workshop.ready() or inventory.mode() != "loot2" or difficulty not in [0,1,2,3] or not Classes.valid(inventory.character_class): return {}
	var authority = passive
	if authority == null:
		authority = Passive.new()
		if not authority.configure(inventory.character_class,progression,"",character_id): return {}
	var raw: String = authority.encode()
	if raw.is_empty(): return {}
	var skill_state=skills
	if skill_state==null:
		skill_state=Skills.new()
		if not skill_state.configure(inventory.character_class,progression,null,character_id): return {}
	var campaign_state = campaign
	if campaign_state == null:
		campaign_state = Campaign.new()
		if not campaign_state.configure(campaign_id(inventory.character_class,character_id)): return {}
	var checkpoint: Dictionary = campaign_state.export_checkpoint()
	if checkpoint.is_empty() or checkpoint.state.characterId != campaign_id(inventory.character_class,character_id): return {}
	if not display_name.is_empty() and not valid_display_name(display_name): return {}
	var result := {"schema":SCHEMA,"campaign":checkpoint,"core":CORE if workshop.cube_ready() else CORE_BASE,"cls":inventory.character_class,"difficulty":difficulty,
		"passiveAtlas":raw,"skillLoadout":skill_state.snapshot(),"paragon":paragon.snapshot(),"progression":progression.export_state(),"inventory":inventory.export_state(),"workshop":workshop.snapshot()}
	if not display_name.is_empty(): result.displayName = display_name
	if not character_id.is_empty(): result.characterId=character_id
	if not waypoints.is_empty():result.waypointZones=waypoints.duplicate()
	if not Transit.valid_discoveries(settlements): return {}
	if not settlements.is_empty(): result.settlementTransit=settlements.duplicate()
	if not Look.valid(inventory.character_class,appearance): return {}
	if not appearance.is_empty(): result.appearance=Look.normalized(inventory.character_class,appearance)
	var favorites: Array=workshop.favorite_ids()
	if not favorites.is_empty(): result.favoriteIds=favorites
	return result

static func valid_display_name(value: Variant) -> bool:
	if not value is String or value.length() < 1 or value.length() > 32 or value != value.strip_edges(): return false
	for i in value.length():
		var code: int = value.unicode_at(i)
		if code < 32 or code == 127 or code in [0x2028,0x2029,0x202e,0x202d,0x2066,0x2067,0x2068,0x2069]: return false
	return true

static func campaign_id(cls: String, character_id: String = "") -> String:
	return character_id if not character_id.is_empty() else "class-%d" % Classes.IDS.find(cls)

static func reconstruct(input: Dictionary, loot, equipment, run_id: String, expected_cls: String = "", character_id: String = "") -> Dictionary:
	if input.get("schema") not in [LEGACY_SCHEMA,ATLAS_SCHEMA,SKILLS_SCHEMA,SCHEMA] or input.get("core") not in [CORE_BASE,CORE] or not Classes.valid(input.get("cls")) or (not expected_cls.is_empty() and input.cls != expected_cls): return {}
	if input.get("characterId","")!=character_id or (not character_id.is_empty() and input.schema!=SCHEMA): return {}
	if input.has("displayName") and (input.schema != SCHEMA or not valid_display_name(input.displayName)): return {}
	if input.has("appearance") and (input.schema!=SCHEMA or not Look.valid(input.cls,input.appearance)): return {}
	for key in ["progression","inventory","workshop","paragon"]:
		if not input.get(key) is Dictionary: return {}
	if (input.core == CORE) != input.workshop.has("cube"): return {}
	var difficulty: Variant = input.get("difficulty")
	if not (difficulty is float or difficulty is int) or not is_finite(difficulty) or difficulty < 0 or difficulty > 3 or floor(difficulty) != difficulty: return {}
	if input.schema == LEGACY_SCHEMA and input.has("passiveAtlas"): return {}
	if input.schema != LEGACY_SCHEMA and (not input.get("passiveAtlas") is String or input.passiveAtlas.is_empty() or input.passiveAtlas.length() > Passive.MAX_RAW): return {}
	if input.schema in [LEGACY_SCHEMA,ATLAS_SCHEMA] and input.has("skillLoadout"): return {}
	if input.schema in [SKILLS_SCHEMA,SCHEMA] and not input.get("skillLoadout") is Dictionary: return {}
	if input.schema != SCHEMA and (input.has("campaign") or input.has("favoriteIds") or input.inventory.has("stash")): return {}
	if input.schema == SCHEMA and (not input.get("campaign") is Dictionary or input.campaign.is_empty()): return {}
	var waypoints:Variant=input.get("waypointZones",[])
	if not waypoints is Array or waypoints.size()>5:return {}
	var settlements:Variant=input.get("settlementTransit",[])
	if not Transit.valid_discoveries(settlements) or (input.schema!=SCHEMA and input.has("settlementTransit")):return {}
	var seen:Dictionary={}
	for z in waypoints:
		if not z is String or z not in ["f0","f1","f2","f3","f4"] or seen.has(z):return {}
		seen[z]=true
	var campaign = Campaign.new()
	if not campaign.configure(campaign_id(input.cls,character_id),input.get("campaign",{})): return {}
	var progress = Progression.new(equipment.required)
	if not progress.restore_state(input.progression): return {}
	var paragon = Paragon.new(progress)
	if not paragon.restore_state(input.paragon): return {}
	var inv = Inventory.new()
	if not inv.configure_loot2(loot): return {}
	inv.character_class = input.cls
	inv.level = progress.snapshot().level
	if not inv.restore_state(input.inventory): return {}
	var workshop = Workshop.new()
	if not workshop.enable(inv,equipment,run_id) or not workshop.restore_state(input.workshop) or not workshop.restore_favorites(input.get("favoriteIds",[])): return {}
	workshop.difficulty = int(difficulty)
	if workshop.preview(inv.character_class,progress.snapshot(),{},paragon.snapshot()).is_empty(): return {}
	var passive = Passive.new()
	if not passive.configure(input.cls,progress,input.get("passiveAtlas",""),character_id): return {}
	var skills=Skills.new()
	if not skills.configure(input.cls,progress,input.get("skillLoadout"),character_id): return {}
	return {"appearance":Look.normalized(input.cls,input.get("appearance",{})),"waypointZones":waypoints.duplicate(),"settlementTransit":settlements.duplicate(),"displayName":input.get("displayName",""),"campaign":campaign,"skills":skills,"passive":passive,"progression":progress,"paragon":paragon,"inventory":inv,"workshop":workshop,"difficulty":int(difficulty)}
