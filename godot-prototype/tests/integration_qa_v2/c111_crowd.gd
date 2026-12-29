extends "res://tests/integration_qa_v2/enemy_grounding.gd"
## Reuse the original bait, spawn path and assertions, with separate counters.
const Probe = preload("res://scripts/integration_c/c111_contacts.gd")
const Flight = preload("res://scripts/integration/basic_ranged_flights.gd")
const DENSITIES := [32, 64, 128, 256]
const CYCLES := 10
const FRAMES := 150
const PACK := 16
const STRIDE := 18.0
const SOLIDS := [Rect2(-.2, -8, .4, 6.5), Rect2(-.2, 1.5, .4, 6.5), Rect2(-3, -4, 1, 1)]
var contacts: Array[int] = []
var reports: Array[int] = []

func _contact(actor: Node3D) -> bool:
	contacts.append(actor.get_instance_id())
	return true

func _report_shot(value: int) -> void:
	reports.append(value)

func _shots(pool: Flight, first: Mob) -> void:
	contacts.clear()
	reports.clear()
	for z in [0.0, 3.3]:
		_check(pool.launch(Vector3(2, 0, z), Vector3.LEFT, _contact, _report_shot), "launch")
		pool.tick(.25)
	_check(contacts == [first.get_instance_id()] and reports == [1, 0], "door and cover")
	_check(pool.inspection().active == 0, "no lingering shot")

func _density(count: int) -> void:
	var zone := Node3D.new()
	root.add_child(zone)
	var lanes := count / PACK
	_box(zone, Vector3(0, -.25, (lanes - 1) * STRIDE * .5), Vector3(40, .5, lanes * STRIDE))
	var members: Array[Mob] = []
	var baits: Array[Bait] = []
	var offsets: Array[Vector3] = []
	var pool := Flight.new()
	zone.add_child(pool)
	_check(pool.configure("cazador", 9.0), "shot pool")
	for lane in lanes:
		var shift := Vector3(0, 0, lane * STRIDE)
		offsets.append(shift)
		for rect: Rect2 in SOLIDS:
			var p := rect.get_center()
			_box(zone, shift + Vector3(p.x, 1, p.y), Vector3(rect.size.x, 2, rect.size.y))
		var bait := Bait.new()
		bait.position = shift + Vector3(2.2, 0, 0)
		zone.add_child(bait)
		baits.append(bait)
		for j in PACK:
			var pos := Vector3(-4.2 - floorf(j / 5.0), .1, (j % 5 - 2) * 1.6)
			if j == 0: pos = Vector3(-1.5, .1, 0)
			if j == 1: pos = Vector3(-1.5, .1, 3.3)
			var mob := _spawn(zone, bait, pos + shift, "forest-wolf", members.size())
			mob.target = null
			members.append(mob)
	var start: Array[Vector3] = []
	for mob in members:
		start.append(mob.position)
	for cycle in CYCLES:
		var probe := Probe.new()
		var before: Array[Vector3] = start.duplicate()
		var through := {}
		var prior_failures := failures
		for bait in baits:
			bait.hits = 0
		for i in count:
			members[i].position = start[i]
		await physics_frame
		_shots(pool, members[0])
		for i in count:
			members[i].target = baits[i / PACK]
		for frame in FRAMES:
			if frame == 20:
				for lane in lanes:
					var falling := members[lane * PACK + 2 + cycle]
					falling.position.y = 5.0
					falling.velocity.y = -40.0 if cycle % 2 == 0 else 24.0
			await physics_frame
			for i in count:
				var mob := members[i]
				var lane := i / PACK
				_sample(mob)
				probe.observe(mob, mob.visual.position.y, mob.telegraph.visible)
				var a: Vector3 = before[i] - offsets[lane]
				var b := mob.position - offsets[lane]
				for rect: Rect2 in SOLIDS:
					_check(not Probe.crosses(a, b, rect), "solid crossed")
				if a.x <= 0 and b.x > 0 and absf(b.z) < 1.5:
					through[lane] = true
				before[i] = mob.position
		var hits := 0
		for bait in baits:
			hits += bait.hits
			_check(bait.hits > 0, "lane never attacked")
		_check(through.size() == lanes, "door traversal")
		_check(probe.telegraph_samples > 0 and probe.max_body_error < .00001, "attack and ground")
		for mob in members:
			mob.target = null
		await physics_frame
		for mob in members:
			_check(mob.velocity.is_zero_approx() and not mob.telegraph.visible, "interrupted pursuit")
		var row := probe.report()
		row.merge({"actors": count, "cycle": cycle, "doors": through.size(), "hits": hits,
			"failures": failures - prior_failures})
		print("C111 ", JSON.stringify(row))
	zone.free()

func _run() -> void:
	for density in DENSITIES:
		await _density(density)
	print("C111_END ", checks - failures, "/", checks)
	quit(1 if failures else 0)
