extends SceneTree
## Disposable actors and arena. Use the assembled game, with checkpoints disabled.
const Classes = preload("res://scripts/character/class_catalog.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Combat = preload("res://scripts/combat.gd")
const Trace = preload("res://scripts/integration_c/c112_trajectory.gd")
const Specs = preload("res://scripts/skill_execution_core/execution_spec.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")

class PointInput:
	extends "res://scripts/player.gd"
	var point := {}
	func cursor_aim(_reach: float = 10.0) -> Dictionary:
		return point
	func action_down(action: String) -> bool:
		return action == "attack"

var failures := 0
var checks := 0
var misses := 0
var reports: Array[int] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _record(count: int) -> void:
	reports.append(count)

func _wall(zone: Node3D, z: float) -> StaticBody3D:
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 2, .06)
	collider.shape = box
	wall.position = Vector3(0, 1, z)
	wall.add_child(collider)
	zone.add_child(wall)
	return wall

func _enemy(zone: Node3D, x: float, z: float) -> Enemy:
	var mob := Enemy.new()
	mob.position = Vector3(x, 0, z)
	zone.add_child(mob)
	mob.set_physics_process(false)
	mob.health.setup(1000000)
	return mob

func _shoot(p: PointInput) -> void:
	_check(p._wants_basic_attack(), "cursor action")
	p._attack_heading = p.heading
	_check(p._release_basic_ranged(), "release")

func _aim(cls: String, count: int) -> void:
	var zone := Node3D.new()
	root.add_child(zone)
	var p := PointInput.new()
	p.character_class = cls
	zone.add_child(p)
	p.set_physics_process(false)
	p.strike.connect(_record)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 24
	camera.position = Vector3(0, 15, -4)
	camera.rotation.x = -PI / 2
	zone.add_child(camera)
	var decoy := _enemy(zone, 1.5, -3)
	await physics_frame
	await physics_frame
	reports.clear()
	var ground := Vector3(0, 0, -8)
	p.point = p.aim_at_screen(camera, camera.unproject_position(ground), 64)
	_check(p.point.targetId == 0 and p.point.aim.dot(Vector3.FORWARD) > .999, "empty cursor")
	for i in count:
		_shoot(p)
		p.basic_flights.tick(2)
		p.basic_flights.tick(2)
		_check(reports.size() == i + 1 and reports.back() == 0, "one miss")
		misses += 1
	_check(decoy.health.current == decoy.health.maximum, "no side attraction")
	var first := _enemy(zone, 0, -4)
	var far := _enemy(zone, 0, -8)
	await physics_frame
	await physics_frame
	p.point = p.aim_at_screen(camera, camera.unproject_position(ground), 64)
	_check(p.point.targetId == far.get_instance_id(), "explicit target")
	reports.clear()
	_shoot(p)
	_check(reports.is_empty(), "no launch damage")
	p.basic_flights.tick(.5)
	p.basic_flights.tick(1)
	_check(reports == [1] and first.health.current == 999972 and far.health.current == 1000000, "first body only")
	_wall(zone, -2)
	await physics_frame
	await physics_frame
	p.point = p.aim_at_screen(camera, camera.unproject_position(ground), 64)
	_check(p.point.targetId == 0 and p.point.target.z > -2, "wall clips selection")
	_shoot(p)
	p.basic_flights.tick(.5)
	_check(reports == [1, 0] and first.health.current == 999972 and decoy.health.current == 1000000, "cover")
	_shoot(p)
	p.reset_expedition(Vector3.ZERO)
	p.basic_flights.tick(2)
	_check(reports == [1, 0] and p.basic_flights.inspection().active == 0 and not p._attack_has_point, "travel")
	zone.free()

func _pierce() -> void:
	var zone := Node3D.new()
	root.add_child(zone)
	var front := _enemy(zone, 0, -.42)
	var wall := _wall(zone, -.85)
	var rear := _enemy(zone, 0, -1.32)
	await physics_frame
	await physics_frame
	var start := Vector3(0, .6, 0)
	var stop := start + Vector3.FORWARD * 1.125
	var space := zone.get_world_3d().direct_space_state
	var seen: Array[RID] = []
	var hits := Trace.sweep(space, start, stop, true, seen)
	_check(hits.size() == 2 and hits[0].collider == front and hits[1].collider == wall, "wall in same step")
	_check(seen == [front.get_rid()], "exclude only first")
	wall.free()
	await physics_frame
	await physics_frame
	hits = Trace.sweep(space, start, stop, true, seen)
	_check(hits.size() == 1 and hits[0].collider == rear, "second without replay")
	seen.clear()
	hits = Trace.sweep(space, start, stop, true, seen)
	_check(hits.size() == 2 and seen.size() == 2, "both in one step")
	seen.clear()
	hits = Trace.sweep(space, start, stop, false, seen)
	_check(hits.size() == 1 and hits[0].collider == front and seen.is_empty(), "single")
	zone.free()

func _armed(cls: String) -> void:
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.requested_class = cls
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var p: Player = scene.player
	p.set_physics_process(false)
	var runtime = p.skill_runtime
	_check(p.calibrated and runtime != null and scene.inventory.equipment().has("arma"), cls + " starter weapon")
	if runtime == null:
		scene.free()
		return
	var xp := 0.0
	for lv in range(1, 70):
		xp += p.progression._required(lv, 0)
	p.progression.grant("c112-qa", xp)
	var auth = p.skill_authority
	var mob := _enemy(scene, 100, 98.7)
	var definition := Classes.definition(cls)
	var skills := Catalog.list_for_class(cls)
	p.strike.connect(_record)
	for i in 10:
		p.global_position = Vector3(100, 0, 100)
		p.heading = Vector3.FORWARD
		p._attack_heading = p.heading
		p._attack_target_id = mob.get_instance_id()
		mob.global_position = Vector3(100, .002, 98.7)
		mob.health.setup(1000000)
		reports.clear()
		await physics_frame
		var resolver := p._hit_calibrated.bind("", p.stat_preview.effective.duplicate(true))
		if definition.shape == "single":
			_check(p._release_basic_ranged(resolver), cls + " launch")
			p.basic_flights.tick(.2)
		else:
			p._report_strike(Combat.hit_targets(p, p.heading, [mob, mob], definition.reach, 28, resolver))
		_check(reports == [1] and mob.health.current < mob.health.maximum, cls + " calibrated basic")
		var id: String = skills[i % 2].id
		var rune := i / 2
		_check(auth.assign(0, id, auth.snapshot().revision), cls + " slot")
		_check(auth.select_rune(id, rune, auth.snapshot().revision), cls + " rune")
		p.skill_timer = 0
		p.abilities.resource = 100
		p.health.current = maxi(1, p.health.maximum / 2)
		var plan := Specs.compose(id, rune)
		_check(runtime.cast(0) == (plan.status == "ready_for_adapter"), cls + " cast " + id)
		runtime.tick(.1)
		runtime.reset()
		_check(runtime._flights.is_empty() and runtime._jobs.is_empty(), "skill cleanup")
	scene.free()
	await process_frame

func _run() -> void:
	await _pierce()
	await _aim("cazador", 7)
	await _aim("arcanista", 7)
	await _aim("nigromante", 6)
	for cls in Classes.IDS:
		await _armed(cls)
	_check(misses == 20, "miss count")
	print("C112 ", checks - failures, "/", checks, " misses=", misses)
	quit(1 if failures else 0)
