extends RefCounted
## Consumer of B's canonical generation/travel. A single transient expedition.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Content = preload("res://scripts/encounter_core/encounter_content.gd")
const Travel = preload("res://scripts/world_core/world_travel.gd")
var travel = Travel.new()
var seed: int
var difficulty: int
var _prepared: Dictionary = {}
var _defeated: Dictionary = {}
var _configured := false

func configure(id: String, world_seed: int, difficulty_index: int) -> bool:
	if _configured or world_seed < 0 or world_seed > 4294967295 or difficulty_index not in [0,1,2,3]: return false
	if not travel.configure(id): return false
	seed = world_seed
	difficulty = difficulty_index
	_configured = true
	return true

func zone() -> String:
	return travel.snapshot().get("currentZone","")

static func eligible(destination: String, player_level: int) -> bool:
	if destination == "town": return player_level >= 1
	var meta := Catalog.get_region(destination)
	return not meta.is_empty() and player_level >= meta.minLevel and player_level <= 70

func prepare(destination: String, player_level: int, battle) -> Dictionary:
	if not _configured or not eligible(destination,player_level) or not travel.can_travel(destination,"gate") or not battle.ready(): return {}
	var quote: Dictionary = travel.quote_travel(destination,"gate","visit:%d" % (travel.snapshot().revision+1))
	if quote.is_empty(): return {}
	if destination == "town": return {"quote":quote}
	var data: Dictionary = _prepared.get(destination,{})
	if data.is_empty():
		var meta := Catalog.get_region(destination)
		var layout := Generator.generate(destination,seed,mini(player_level,meta.maxLevel),difficulty)
		if not Validator.validate(layout): return {}
		var content := Content.compose(layout)
		if content.is_empty() or content.size() != layout.spawns.size(): return {}
		var creatures := {}
		for entry in content: creatures[entry.spawnId] = entry
		var profiles := {}
		for spawn in layout.spawns:
			var profile: Dictionary = battle.encounter(spawn.level,difficulty,spawn.archetype)
			if profile.is_empty(): return {}
			profiles[spawn.id] = profile
		data = {"layout":layout,"profiles":profiles,"creatures":creatures}
	var return_id: String = World.get_gate(zone(),destination).returnGateId
	for gate in data.layout.gates:
		if gate.gateId == return_id:
			return {"quote":quote,"layout":data.layout.duplicate(true),"profiles":data.profiles.duplicate(true),"creatures":data.creatures.duplicate(true),"arrival":{"x":gate.x,"y":gate.y}}
	return {}

func commit(preparation: Dictionary, player_level: int, battle) -> bool:
	# Verify the entire prepared transition against current authoritative state.
	if not preparation.has("quote") or not preparation.quote is Dictionary or not preparation.quote.get("toZone") is String: return false
	var destination: String = preparation.quote.toZone
	var expected := prepare(destination,player_level,battle)
	if expected.is_empty() or preparation != expected: return false
	if not travel.commit_travel(expected.quote): return false
	if destination != "town" and not _prepared.has(destination):
		_prepared[destination] = {"layout":expected.layout.duplicate(true),"profiles":expected.profiles.duplicate(true),"creatures":expected.creatures.duplicate(true)}
	return true

func defeated(spawn_id: String) -> bool:
	return _defeated.has(spawn_id)

func record_defeat(spawn_id: String) -> bool:
	if not _prepared.has(zone()) or _defeated.has(spawn_id): return false
	for spawn in _prepared[zone()].layout.spawns:
		if spawn.id == spawn_id:
			_defeated[spawn_id] = true
			return true
	return false
