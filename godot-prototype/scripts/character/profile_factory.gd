extends RefCounted
## Create a REAL initial checkpoint with the same starter and core as Arena.
## Never overwrites an existing class, including corrupt/unreadable files.
const Profile = preload("res://scripts/character/character_profile.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Store = preload("res://scripts/character/profile_store.gd")
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Stats = preload("res://scripts/integration/equipment_stats.gd")
const Combat = preload("res://scripts/integration/combat_bridge.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Progress = preload("res://scripts/progression/progression.gd")
const Paragon = preload("res://scripts/progression/paragon_allocation.gd")
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")

static func create(root_path: String, cls: String, display_name: String, difficulty: int, character_id: String = "", explicit_directory: String = "", appearance: Dictionary = {}) -> bool:
	if not Classes.valid(cls) or not Profile.valid_display_name(display_name) or difficulty not in [0,1,2,3] or root_path.is_empty(): return false
	var store=Store.new()
	store.directory=explicit_directory if not explicit_directory.is_empty() else Classes.profile_directory(root_path,cls)
	if store.has_files() or FileAccess.file_exists(store.directory.path_join(".edran-archived")): return false
	var loot=Loot.new()
	var stats=Stats.new()
	var combat=Combat.new()
	if not loot.enable() or not stats.enable(loot) or not combat.enable(): return false
	var inv=Inventory.new()
	if not inv.configure_loot2(loot): return false
	inv.character_class=cls
	inv.level=1
	var progress=Progress.new(stats.required)
	var paragon=Paragon.new(progress)
	var workshop=Workshop.new()
	var run_id="character:"+Crypto.new().generate_random_bytes(16).hex_encode()
	if not workshop.enable(inv,stats,run_id): return false
	workshop.difficulty=difficulty
	var context={"encounterId":run_id,"rewardId":"starter-weapon","source":"alijo","encounterLevel":1,"difficultyIndex":difficulty,"cls":cls,"playerLevel":1,"unlockedTorment":0,"highestRift":0}
	var equipped=false
	for seed in range(512):
		var candidate:Dictionary=loot.generate(context,seed,0)
		if not candidate.is_empty() and candidate.slot=="arma" and loot.can_equip(candidate,cls,1):
			equipped=inv.add(candidate) and inv.equip(candidate.id)
			break
	if not equipped:return false
	var profile:=Profile.capture(progress,inv,workshop,difficulty,paragon,null,null,null,display_name,character_id,[],appearance)
	if profile.is_empty() or Profile.reconstruct(profile,loot,stats,run_id+":verify",cls,character_id).is_empty(): return false
	if store.has_files() or FileAccess.file_exists(store.directory.path_join(".edran-archived")): return false
	return store.save(profile)
