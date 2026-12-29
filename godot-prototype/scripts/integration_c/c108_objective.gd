extends RefCounted
## A live, visit-bound reader of DungeonRun. Never pays or unlocks a portal.
const Pool = preload("res://scripts/world_v2/dungeon_objective_pool/objectives.gd")
const Registry = preload("res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd")
const Run = preload("res://scripts/dungeons/dungeon_run.gd")
const Enemy = preload("res://scripts/enemy.gd")
var _run: Run
var _zone: WeakRef
var _id: String
var _visit: String
var _profiles: Dictionary
var _actors := {}
var _bosses := {}
var _state := {}
var _count := 0
var headline := ""
var guidance := ""

func configure(id: String, visit: String, run: Run, profiles: Dictionary, zone: Node3D) -> bool:
	if _run != null or run == null or not is_instance_valid(zone): return false
	if not Pool.describe(id).get("supported",false): return false
	var snap := run.snapshot()
	if snap.is_empty() or snap.runId != visit or not snap.defeatedSpawnIds.is_empty(): return false
	var layout: Dictionary = snap.layout
	if layout.spawns.size() != profiles.size(): return false
	var initial := Pool.progress(id,layout.seed,layout.level,layout.difficultyIndex,visit,snap)
	if initial.is_empty(): return false
	for spawn in layout.spawns:
		var profile: Variant = profiles.get(spawn.id)
		if not profile is Dictionary or profile.get("archetype") != spawn.archetype or profile.get("level") != spawn.level:
			return false
	_run = run
	_visit = visit
	_id = id
	_zone = weakref(zone)
	_profiles = profiles.duplicate(true)
	for spawn in layout.spawns:
		_bosses[spawn.id] = spawn.boss
	_update(initial,snap)
	return true

func _matches(enemy: Enemy, id: String) -> bool:
	return _run != null and is_instance_valid(enemy) and is_instance_valid(_zone.get_ref()) \
		and enemy.get_parent() == _zone.get_ref() and _profiles.has(id) \
		and enemy.get_meta("reward_id","") == id and enemy.get_meta("dungeon_spawn_id","") == id \
		and enemy.get_meta("dungeon_run_id","") == _visit and enemy.boss == _bosses[id] \
		and Registry._matches(_profiles[id],enemy.encounter_profile)

func register_actor(enemy: Enemy, id: String) -> bool:
	if _actors.has(id) or not _matches(enemy,id) or not enemy.health.alive(): return false
	_actors[id] = weakref(enemy)
	return true

func accepts(enemy: Enemy, id: String, run: Run) -> bool:
	return run == _run and _actors.has(id) and _actors[id].get_ref() == enemy \
		and _matches(enemy,id) and not enemy.health.alive()

# Called synchronously *after* DungeonRun accepted the death. A click, a
# forged label, or a stale snapshot cannot advance this tracker.
func observe(enemy: Enemy, id: String, run: Run) -> bool:
	if not accepts(enemy,id,run): return false
	var snap := run.snapshot()
	if snap.defeatedSpawnIds.size()!=_count+1 or snap.defeatedSpawnIds.back()!=id: return false
	var layout: Dictionary = snap.layout
	var result := Pool.progress(_id,layout.seed,layout.level,layout.difficultyIndex,_visit,snap)
	if result.is_empty(): return false
	_actors.erase(id)
	_update(result,snap)
	return true

func _update(result: Dictionary, snap: Dictionary) -> void:
	_count = snap.defeatedSpawnIds.size()
	_state = result
	headline = "%s · %d/%d" % [result.title,result.current,result.total]
	if result.exitUnlocked:
		guidance = "E · Salida abierta. Recogé tu botín."
	elif result.objectiveMet:
		guidance = "Guardián vencido · Amenazas restantes: %d" % snap.pendingSpawnIds.size()
	else:
		guidance = result.text

func status() -> Dictionary:
	return _state.duplicate(true)
