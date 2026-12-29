extends SceneTree
## Run from the project root. No checkpoints or character imports.
const Classes = preload("res://scripts/character/class_catalog.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Spec = preload("res://scripts/skill_execution_core/execution_spec.gd")
const Reader = preload("res://scripts/integration_c/c122_rune_reader.gd")

var failures := 0
var pairs := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> bool:
	if not ok:
		failures += 1
		push_error(label)
	return ok

func _advance(runtime, seconds: float) -> void:
	# The production tick caps one external delta at 30 seconds.
	while seconds > 30.0:
		runtime.tick(30.0)
		seconds -= 30.0
	runtime.tick(seconds)

func _pair(player, id: String, first: int, second: int, label: String) -> void:
	var runtime = player.skill_runtime
	var auth = player.skill_authority
	runtime.reset()
	player.global_position = Vector3(100, 0, 100)
	player.attack_timer = 0
	player.dodge_timer = 0
	var left := 0.0
	var first_time := 0.0
	for idx in [first, second]:
		if not check(auth.select_rune(id, idx, auth.snapshot().revision), label + " select"): return
		player.health.current = 1
		player.skill_timer = 0
		player.abilities.resource = 100
		var quote: Dictionary = runtime.inspection(0)
		if not check(quote.allowed and quote.reason == "ok" and quote.runeIndex == idx, label + " quote"): return
		if not check(runtime.cast(0), label + " cast"): return
		var plan := Spec.compose(id, idx)
		var expected: float = 0 if plan.kind == "overload" else 100 - quote.cost
		check(is_equal_approx(player.abilities.resource, expected), label + " spend")
		if idx == first:
			first_time = quote.cooldownSeconds
			runtime.tick(.36)
			left = first_time - .36
			check(is_equal_approx(runtime.inspection(0).rechargeRemaining, left), label + " running")
		else:
			var second_time: float = quote.cooldownSeconds
			check(not is_equal_approx(first_time, second_time), label + " changed")
			var state: Dictionary = runtime.inspection(0)
			check(state.charges == 0 and is_equal_approx(state.remaining, left), label + " deadline")
			player.skill_timer = 0
			# Recall consumes its active beacon for free, never a third charge.
			if plan.kind == "recall":
				check(state.reason == "return" and state.cost == 0, label + " beacon")
				check(runtime.cast(0) and is_equal_approx(player.abilities.resource, expected), label + " return")
				var returned: Dictionary = runtime.inspection(0)
				check(returned.charges == 0 and is_equal_approx(returned.rechargeRemaining, left), label + " still recharging")
				player.skill_timer = 0
			check(not runtime.cast(0) and is_equal_approx(player.abilities.resource, expected), label + " blocked")
			_advance(runtime, left + .01)
			state = runtime.inspection(0)
			check(state.charges == 1 and is_equal_approx(state.rechargeRemaining, second_time - .01), label + " next")
			_advance(runtime, second_time)
			check(runtime.inspection(0).charges == 2 and not runtime._charge_recharge.has(id), label + " restored")
			pairs += 1
	runtime.reset()

func _run() -> void:
	var matrix := FileAccess.open("res://tests/integration_qa_v2/c123_runes.csv.txt", FileAccess.READ)
	if matrix == null:
		quit(1)
		return
	matrix.get_csv_line()
	var rows := []
	while matrix.get_position() < matrix.get_length():
		var row := matrix.get_csv_line()
		if row.size() == 11 and row[9] != row[10]: rows.append(row)
	matrix.close()
	for cls in Classes.IDS:
		var scene = load("res://scenes/refuge_start.tscn").instantiate()
		scene.requested_class = cls
		scene.checkpoints_enabled = false
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		var player = scene.player
		var auth = player.skill_authority
		var xp := 0.0
		for lv in range(1, 70): xp += player.progression._required(lv, 0)
		player.progression.grant("c124", xp)
		player.set_physics_process(false)
		for row in rows:
			var id: String = row[2]
			if Catalog.get_skill(id).cls != Catalog.canonical(cls): continue
			var idx: int = row[3].to_int()
			if not check(auth.assign(0, id, auth.snapshot().revision), row[1] + " assign"): continue
			var detail := Reader.describe(Spec.compose(id), Spec.compose(id, idx), {})
			# The CSV may spell an integral duration as either 6 or 6.0.
			var from_time := String.num(row[9].to_float(), 4)
			var to_time := String.num(row[10].to_float(), 4)
			check(row[9].is_valid_float() and row[10].is_valid_float() and detail.contains("Recarga %s → %s s por uso" % [from_time, to_time]), row[1] + " text: " + detail)
			_pair(player, id, -1, idx, row[1] + " equip")
			_pair(player, id, idx, -1, row[1] + " remove")
			await process_frame
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	check(rows.size() == 120 and pairs == 240, "matrix incomplete")
	print("C124 pairs=", pairs, " failures=", failures)
	quit(int(failures > 0))
