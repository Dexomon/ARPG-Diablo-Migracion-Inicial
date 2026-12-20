extends RefCounted
## Registry for preview candidates only. No scene dependencies, live swaps or
## conversion between schema versions. Access is always decided by the caller.
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Forest = preload("res://scripts/world_v2/dungeon_layout_act1/forest.gd")
const Ash = preload("res://scripts/world_v2/dungeon_layout_act2/ash.gd")
const Ice = preload("res://scripts/world_v2/dungeon_layout_act3/ice.gd")
const Citadel = preload("res://scripts/world_v2/dungeon_layout_act4/citadel.gd")
const Abyss = preload("res://scripts/world_v2/dungeon_layout_act5/abyss.gd")
const VERSION := "edran-dungeon-preview-manifest-1"
const ACTIVITIES := ["crypt","ruins","caverns"]
const VERSIONS := [Forest.VERSION,Ash.PLAN.version,Ice.PLAN.version,Citadel.PLAN.version,Abyss.PLAN.version]

static func _row(id: String) -> Dictionary:
	var spec := Layouts.get_spec(id)
	if spec.is_empty() or spec.act<0 or spec.act>=VERSIONS.size():
		return {}
	if spec.activityId not in ACTIVITIES or id!="dungeon-variant/%d/%s"%[spec.act,spec.activityId]:
		return {}
	return {"variantId":id,"act":spec.act,"activityId":spec.activityId,
		"minLevel":spec.minLevel,"returnZone":spec.returnZone,"layoutVersion":VERSIONS[spec.act]}

static func catalog() -> Dictionary:
	if Layouts.Data.DATA.size()!=15:
		return {}
	var rows: Array[Dictionary] = []
	for act in VERSIONS.size():
		for activity in ACTIVITIES:
			var row := _row("dungeon-variant/%d/%s"%[act,activity])
			if row.is_empty():
				return {}
			rows.append(row)
	return {"version":VERSION,"variants":rows,"runtimeEnabled":false}

## Bound recursion and iteration by the regenerated document. In particular,
## a float in an integer field must never pass by numeric equality.
static func _matches(expected: Variant, submitted: Variant) -> bool:
	if typeof(expected)!=typeof(submitted):
		return false
	match typeof(expected):
		TYPE_ARRAY:
			if expected.size()!=submitted.size():
				return false
			for i in expected.size():
				if not _matches(expected[i],submitted[i]):
					return false
		TYPE_DICTIONARY:
			if expected.size()!=submitted.size():
				return false
			for key in expected:
				if not submitted.has(key) or not _matches(expected[key],submitted[key]):
					return false
		_:
			return expected==submitted
	return true

static func validate_catalog(input: Dictionary) -> bool:
	var expected := catalog()
	return not expected.is_empty() and _matches(expected,input)

static func _context_row(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	if seed<0 or seed>4294967295 or difficulty<0 or difficulty>3 or level>70:
		return {}
	var row := _row(id)
	if row.is_empty() or level<row.minLevel:
		return {}
	return row

static func generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var row := _context_row(id,seed,level,difficulty)
	if row.is_empty():
		return {}
	var c: Dictionary
	match row.act:
		0: c = Forest.generate(id,seed,level,difficulty)
		1: c = Ash.generate(id,seed,level,difficulty)
		2: c = Ice.generate(id,seed,level,difficulty)
		3: c = Citadel.generate(id,seed,level,difficulty)
		4: c = Abyss.generate(id,seed,level,difficulty)
		_: return {}
	if c.is_empty() or c.version!=row.layoutVersion or c.layout.version!=row.layoutVersion:
		return {}
	if c.variantId!=id or c.runtimeEnabled or c.base.returnZone!=row.returnZone:
		return {}
	return c

## The context comes from the trusted caller, never from the candidate.
static func import_preview(input: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var expected := generate(id,seed,level,difficulty)
	if expected.is_empty() or not _matches(expected,input):
		return {}
	return expected

## Separate, explicit fallback. Never take geometry or spawns from a preview.
static func canonical(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var row := _context_row(id,seed,level,difficulty)
	if row.is_empty():
		return {}
	return Layouts.Generator.generate(row.activityId,seed,level,difficulty)

## Compare snapshots of a newly prepared visit, not a running save.
static func consumers_match(id: String, seed: int, level: int, difficulty: int,
		bridge_layout: Dictionary, run_snapshot: Dictionary, view_layout: Dictionary) -> bool:
	var expected := canonical(id,seed,level,difficulty)
	if expected.is_empty() or not _matches(expected,bridge_layout) or not _matches(expected,view_layout):
		return false
	if not _matches(expected,run_snapshot.get("layout")):
		return false
	var pending: Array[String] = []
	for spawn in expected.spawns:
		pending.append(spawn.id)
	return _matches(pending,run_snapshot.get("pendingSpawnIds")) \
		and _matches([],run_snapshot.get("defeatedSpawnIds")) \
		and _matches(false,run_snapshot.get("exitUnlocked")) \
		and _matches(false,run_snapshot.get("completed"))
