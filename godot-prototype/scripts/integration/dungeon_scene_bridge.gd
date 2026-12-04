extends RefCounted
## A-only adapter; generator and run remain B's unmodified authorities.
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Generator = preload("res://scripts/dungeons/dungeon_generator.gd")
const Run = preload("res://scripts/dungeons/dungeon_run.gd")

static func prepare(activity_id: String, seed: int, level: int, difficulty: int, run_id: String, battle) -> Dictionary:
	if not battle.ready(): return {}
	var layout := Generator.generate(activity_id,seed,level,difficulty)
	if layout.is_empty(): return {}
	var run = Run.new()
	if not run.configure(layout,run_id): return {}
	var profiles := {}
	for spawn in layout.spawns:
		var profile: Dictionary = battle.encounter(spawn.level,difficulty,spawn.archetype)
		if profile.is_empty(): return {}
		profiles[spawn.id] = profile
	return {"layout":layout,"run":run,"profiles":profiles}

static func loot_source(archetype: String) -> String:
	match archetype:
		"frágil","normal","resistente": return "normal"
		"élite","minijefe","jefe": return archetype
		_: return ""
