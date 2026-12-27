extends RefCounted
## Two representations of one visit. Only the canonical Bridge owns the run.
const Bridge = preload("res://scripts/integration/dungeon_scene_bridge.gd")
const Manifest = preload("res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd")
const Objectives = preload("res://scripts/world_v2/dungeon_objective_pool/objectives.gd")
const Validator = preload("res://scripts/dungeons/dungeon_validator.gd")
const PILOT := "dungeon-variant/0/crypt"
const ACTIVITY := "crypt"

static func _cell(point: Dictionary) -> Vector2i:
	return Vector2i(point.x,point.y)

# Called only on regenerated documents. A moved room may change its origin,
# never its identity, footprint, occupants or the occupants' local offsets.
static func _compatible(source: Dictionary, projected: Dictionary, floor_count: int) -> bool:
	for key in ["activityId","seed","level","difficultyIndex","width","height"]:
		if source[key] != projected[key]: return false
	if source.version == projected.version or source.tiles == projected.tiles: return false
	if source.rooms.size() != projected.rooms.size() or source.spawns.size() != projected.spawns.size(): return false
	var shifts: Array[Vector2i] = []
	for i in source.rooms.size():
		var before: Dictionary = source.rooms[i]
		var after: Dictionary = projected.rooms[i]
		for key in ["id","width","height"]:
			if before[key] != after[key]: return false
		shifts.append(_cell(after)-_cell(before))
	var entry := _cell(projected.entrance)
	var end := _cell(projected.exit)
	if entry == end or entry != _cell(source.entrance)+shifts.front() or end != _cell(source.exit)+shifts.back():
		return false
	var reachable := Validator._reachable(projected.tiles,Vector2i(projected.width,projected.height),entry)
	if not reachable.has(end) or reachable.size() != floor_count: return false
	var occupied := {entry:true,end:true}
	for i in source.spawns.size():
		var spawn: Dictionary = source.spawns[i]
		var moved: Dictionary = projected.spawns[i]
		for key in ["id","archetype","level","boss"]:
			if spawn[key] != moved[key]: return false
		var point := _cell(moved)
		if occupied.has(point) or not reachable.has(point): return false
		occupied[point] = true
		var found := false
		for j in source.rooms.size():
			var room: Dictionary = source.rooms[j]
			if Rect2i(room.x,room.y,room.width,room.height).has_point(_cell(spawn)):
				found = point == _cell(spawn)+shifts[j]
				break
		if not found: return false
	return true

static func preview(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	if id != PILOT: return {}
	var objective := Objectives.describe(id)
	if not objective.get("supported",false) or objective.kind != "guardian": return {}
	var candidate := Manifest.generate(id,seed,level,difficulty)
	if candidate.is_empty() or candidate.layout.activityId != ACTIVITY: return {}
	var source := Manifest.canonical(id,seed,level,difficulty)
	if source.is_empty() or not _compatible(source,candidate.layout,candidate.floorCount): return {}
	return {"variantId":id,"layout":candidate.layout,"objective":objective,
		"returnZone":candidate.base.returnZone,"branches":candidate.branches}

static func validate(input: Dictionary, id: String, seed: int, level: int, difficulty: int) -> bool:
	var expected := preview(id,seed,level,difficulty)
	return not expected.is_empty() and Manifest._matches(expected,input)

static func prepare(id: String, seed: int, level: int, difficulty: int, run_id: String, battle) -> Dictionary:
	var plan := preview(id,seed,level,difficulty)
	if plan.is_empty() or battle == null: return {}
	var visit := Bridge.prepare(ACTIVITY,seed,level,difficulty,run_id,battle)
	if visit.is_empty(): return {}
	# The V1 layout stays inside DungeonRun. Only positions come from V2.
	for spawn in plan.layout.spawns:
		if not visit.profiles.has(spawn.id): return {}
	return {"plan":plan,"run":visit.run,"profiles":visit.profiles}
