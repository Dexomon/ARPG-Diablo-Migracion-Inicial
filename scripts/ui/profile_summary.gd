extends RefCounted
## Read-only menu projection. A checksum alone is not a valid character.
const Classes = preload("res://scripts/character/class_catalog.gd")
const Store = preload("res://scripts/character/profile_store.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Stats = preload("res://scripts/integration/equipment_stats.gd")

static func inspect(root_path: String, saving: bool, core_enabled: bool) -> Dictionary:
	var result := {}
	var loot = Loot.new()
	var stats = Stats.new()
	var ready: bool = core_enabled and loot.enable() and stats.enable(loot)
	for cls in Classes.IDS:
		var summary := {"status":"unavailable","level":1,"paragon":0,"difficulty":0}
		if ready:
			if not saving:
				summary.status = "disposable"
			else:
				var store = Store.new()
				store.directory = Classes.profile_directory(root_path,cls)
				summary.status = "blocked" if store.has_files() else "new"
				for entry in store.candidates():
					var restored := Profile.reconstruct(entry.profile,loot,stats,"menu-inspection",cls)
					if restored.is_empty(): continue
					var state: Dictionary = restored.progression.snapshot()
					summary = {"status":"saved","level":state.level,"paragon":state.get("paragonRank",0),"difficulty":restored.difficulty,"name":restored.displayName if not restored.displayName.is_empty() else Classes.definition(cls).name,"modified":FileAccess.get_modified_time(store.directory.path_join("profile_%d.json"%entry.slot))}
					break
		result[cls] = summary
	return result
