extends RefCounted
## Optional bridge to Codex #002E. The published resolver is the only source of
## unique/set/cube identity and budget; never sum its intermediate modifiers.
const GemBridge = preload("res://scripts/integration/gem_bridge.gd")
const SLOT_FAMILIES := {"arma":"weapon","casco":"armor","pecho":"armor","guantes":"armor","botas":"armor","anillo":"jewelry","amuleto":"jewelry"}
const FLAGS := ["afterDodge","area","summon","alternating","guard","singleTarget","lowResource"]
const GEM_FLAGS := ["afterDodge","area","summon","alternating"]
var _powers: Script
var _sets: Script
var _cube: Script
var _loot: Script

func enable() -> bool:
	var modules := {"api":["generate","verify_generated"],"powers_api":["unique_for","verify_unique"],"sets_api":["set_for","verify_set"],
		"cube_api":["create_cube","verify_cube","cube_catalog","cube_quote","cube_transact","resolve_cube_powers"]}
	var loaded := {}
	for name in modules:
		var path: String = "res://loot/" + str(name) + ".gd"
		if not ResourceLoader.exists(path): return false
		var script = load(path)
		if not script is Script: return false
		for method in modules[name]:
			if not GemBridge._has_method(script,method): return false
		loaded[name] = script
	_loot = loaded.api
	_powers = loaded.powers_api
	_sets = loaded.sets_api
	_cube = loaded.cube_api
	return true

func ready() -> bool:
	return _cube != null

func identity(original: Dictionary) -> Dictionary:
	if not ready(): return {}
	var power: Variant = _powers.unique_for(original)
	var set_identity: Variant = _sets.set_for(original)
	return {"unique":power,"set":set_identity}

func create() -> Dictionary:
	return _cube.create_cube() if ready() else {}

func verify(input: Dictionary, shop: Dictionary, economy: Dictionary) -> Dictionary:
	if not ready(): return {}
	var checked: Dictionary = _cube.verify_cube(input,shop,economy)
	if checked.is_empty(): return {}
	# Codex verifies evidence but preserves wire numbers. Normalize extracted
	# original using the same canonical generator as Inventory.restore_state.
	for entry in checked.extracted:
		var origin: Dictionary = entry.original.origin
		var original: Dictionary = _loot.generate(origin,int(origin.seed),int(origin.ordinal))
		if original.is_empty(): return {}
		entry.original = original
	return checked

func catalog(cube: Dictionary) -> Array:
	return _cube.cube_catalog(cube) if ready() else []

func quote(request: Dictionary, command: Dictionary) -> Dictionary:
	return _cube.cube_quote(request,command) if ready() else {}

func transact(request: Dictionary, command: Dictionary) -> Dictionary:
	return _cube.cube_transact(request,command) if ready() else {}

func resolve(cls: String, level: int, wrappers: Array, cube: Dictionary, conditions: Dictionary = {}) -> Dictionary:
	if not ready(): return {}
	var result: Dictionary = _cube.resolve_cube_powers({"cls":cls,"level":level,"equipment":wrappers},cube,conditions)
	if result.is_empty() or result.budget != 100 or result.spent < 0 or result.spent > result.budget: return {}
	return result

static func gem_flags(conditions: Dictionary) -> Dictionary:
	var result := {}
	for flag in conditions:
		if flag in GEM_FLAGS: result[flag] = conditions[flag]
	return result
