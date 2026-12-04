extends SceneTree

const Progression = preload("res://scripts/progression/progression.gd")
const Reference = preload("res://scripts/progression/reference.gd")
const Data = preload("res://scripts/progression/reference_data.gd")
const Stats = preload("res://scripts/progression/stats.gd")
const Bridge = preload("res://scripts/progression/balance_bridge.gd")
const Item = preload("res://scripts/items/item.gd")

var total := 0
var failures := 0

func verify(ok: bool, name: String) -> void:
	total += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + name)
	else:
		print("PASS: " + name)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var p = Progression.new()
	verify(p.snapshot() == {"level":1, "xp":0.0, "paragonRank":0, "required":1680.0, "totalXp":0.0,
		"phase":"level", "receiptCount":0}, "initial state")
	verify(p.grant("first", 100.25).state.xp == 100.25, "fractional XP")
	var before: Dictionary = p.snapshot()
	verify(p.grant("first", 200).is_empty() and p.snapshot() == before, "duplicate receipt atomic")
	var invalid := true
	for value in [0, -1, INF, NAN, "100", true, null, Progression.MAX_SAFE + 1]:
		invalid = invalid and p.grant("invalid", value).is_empty()
	verify(invalid and not p.has_receipt("invalid") and p.snapshot() == before, "invalid grants do not consume receipts")
	verify(p.grant("", 20).is_empty() and p.grant(" ", 20).is_empty() and p.grant("a".repeat(161), 20).is_empty(), "event ID validation")
	verify(p.grant("invalid", 1).state.xp == 101.25, "valid retry after invalid grant")
	var boundary: Dictionary = p.grant("exact", 1578.75)
	verify(boundary.levelUps == 1 and boundary.state.level == 2 and boundary.state.xp == 0, "exact level threshold")
	var jump: Dictionary = p.grant("jump", Reference.required("level",2) + Reference.required("level",3) + 0.5)
	verify(jump.levelUps == 2 and jump.state.level == 4 and jump.state.xp == 0.5, "multi-level with carry")
	var exposed: Dictionary = p.snapshot()
	exposed.level = 100
	verify(p.snapshot().level == 4, "defensive state snapshot")
	var endgame = Progression.new()
	var all_xp := 0.0
	for level in range(1, 70):
		all_xp += Reference.required("level", level)
	var max_result: Dictionary = endgame.grant("max", all_xp + Reference.required("paragon",0) + 5.25)
	verify(max_result.levelUps == 69 and max_result.paragonUps == 1 and max_result.state.level == 70
		and max_result.state.paragonRank == 1 and max_result.state.xp == 5.25 and max_result.state.phase == "paragon",
		"level 70 routes carry into Paragon")
	var out_of_reference := 0.0
	for rank in range(1, 65):
		out_of_reference += Reference.required("paragon",rank)
	var max_before: Dictionary = endgame.snapshot()
	verify(endgame.grant("too_far", out_of_reference).is_empty() and endgame.snapshot() == max_before, "reference limit rejects atomically")
	var bad = Progression.new(func(_phase: String, _index: int): return 0.5)
	verify(bad.grant("bad", 1).is_empty() and not bad.has_receipt("bad"), "invalid injected threshold")
	var tiny = Progression.new(func(_phase: String, _index: int): return 1)
	verify(tiny.grant("huge", 5000).is_empty() and tiny.snapshot().level == 1, "work limit rejects without hanging")
	var callback: Array = []
	var listener := func(_result: Dictionary): callback.append(p.grant("reentrant", 1))
	p.changed.connect(listener)
	p.grant("ordinary", 1)
	verify(callback.size() == 1 and callback[0].is_empty() and not p.has_receipt("reentrant"), "signal reentrancy rejected")
	p.changed.disconnect(listener)
	var stats = Stats.new()
	var all_profiles := true
	for cls in Data.GROUP_BY_CLASS:
		var previous_health := 0.0
		for level in range(1, 71):
			var result: Dictionary = stats.evaluate(cls, {"level": level, "paragonRank":0})
			if result.is_empty():
				all_profiles = false
				continue
			all_profiles = all_profiles and result.mode == "reference_ungeared" and result.effective.size() == Data.COLUMNS.size() and result.effective.health > previous_health
			previous_health = result.effective.health
	verify(all_profiles, "all 490 ungeared class/level reference profiles")
	verify(stats.evaluate("guerrero", {"level":1,"paragonRank":0}).effective.str == 15
		and stats.evaluate("arcanista", {"level":1,"paragonRank":0}).effective.int == 15, "class main attributes")
	verify(stats.evaluate("bad", p.snapshot()).is_empty() and stats.evaluate("guerrero", {"level":1.5,"paragonRank":0}).is_empty()
		and stats.evaluate("guerrero", {"level":1,"paragonRank":1}).is_empty(), "invalid class/state")
	verify(stats.evaluate("guerrero", p.snapshot(), [{"id":"foo"}]).is_empty()
		and stats.evaluate("guerrero", p.snapshot(), [], {}, 1.5).is_empty(), "reference refuses non-base contributions")
	verify(stats.evaluate("guerrero", endgame.snapshot(), [], {"ofensiva":1}).is_empty(), "reference refuses allocated Paragon")
	var stat_snapshot: Dictionary = stats.evaluate("guerrero", p.snapshot())
	stat_snapshot.effective.str = -1
	verify(stats.evaluate("guerrero", p.snapshot()).effective.str >= 15, "defensive stat preview")
	var evaluators: Array = []
	var injected = Stats.new(func(cls, level, mods, points, aps):
		evaluators.append([cls, level, mods.duplicate(true), points.duplicate(true), aps])
		mods.clear()
		points.clear()
		return {"effective": Reference.baseline(cls,level), "raw": {}}
	)
	var mods := [{"id":"test", "stat":"str", "value":3}]
	var points := {"ofensiva":1}
	verify(injected.evaluate("guerrero", endgame.snapshot(), mods, points).mode == "balance"
		and evaluators[0][2] == mods and evaluators[0][3] == points, "injected evaluator / defensive inputs")
	verify(injected.evaluate("guerrero", endgame.snapshot(), [], {"ofensiva":1,"defensiva":1}).is_empty()
		and injected.evaluate("guerrero", endgame.snapshot(), [], {"invalid":0}).is_empty(), "Paragon allocation budget preview")
	var bridge = Bridge.new()
	var enabled: bool = bridge.enable()
	if "--require-balance" in OS.get_cmdline_user_args():
		verify(enabled, "published Balance API available")
	if enabled:
		var thresholds_ok := true
		for level in range(1,70):
			thresholds_ok = thresholds_ok and bridge.required("level",level) == Reference.required("level",level)
		for rank in range(65):
			thresholds_ok = thresholds_ok and bridge.required("paragon",rank) == Reference.required("paragon",rank)
		verify(thresholds_ok, "134 thresholds: Godot Balance vs JS reference")
		var real_stats = Stats.new(bridge.evaluate)
		var parity := true
		for cls in Data.GROUP_BY_CLASS:
			for level in range(1,71):
				var state := {"level":level,"paragonRank":0}
				var actual: Dictionary = real_stats.evaluate(cls,state)
				var expected: Dictionary = stats.evaluate(cls,state).effective
				if actual.is_empty():
					parity = false
					continue
				for key in Data.COLUMNS:
					parity = parity and absf(actual.effective[key] - expected[key]) <= 1e-12 * maxf(1, absf(expected[key]))
		verify(parity, "490 profiles x 14 stats: Godot Balance vs JS reference")
		var actual = real_stats.evaluate("guerrero", endgame.snapshot(), [{"id":"test/1", "category":"test", "source":"fixture", "stat":"str", "value":20}], {"ofensiva":1})
		verify(not actual.is_empty() and actual.effective.str == stats.evaluate("guerrero",endgame.snapshot()).effective.str + 20,
			"real evaluator accepts validated contributions")
		verify(real_stats.evaluate("guerrero", endgame.snapshot(), [{"id":"x","category":"test","source":"test","stat":"str","value":-1}]).is_empty(), "real evaluator rejects invalid contribution")
		var real_progression = Progression.new(bridge.required)
		var xp := all_xp
		for rank in range(70):
			xp += bridge.required("paragon",rank)
		verify(real_progression.grant("beyond",xp).state.paragonRank == 70, "live curve beyond reference ranks")
	else:
		verify(bridge.required("level",1) == 1680 and bridge.evaluate("guerrero",1,[],{},1.0).is_empty(), "standalone fallback, no fake evaluator")
	var scene = load("res://scenes/arena.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	for enemy in get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
	var player = scene.player
	verify(scene.inventory.level == 1 and player.progression.snapshot().level == 1 and scene.hud.xp_bar.max_value == 1680, "arena starts at level one")
	verify(scene.inventory.add(Item.make("level-two", "mandoble", 2))
		and not scene.inventory.equip("level-two"), "level gate before XP")
	var enemies := get_nodes_in_group("enemies")
	enemies[0].receive_hit(1000)
	verify(player.progression.snapshot().xp == 600 and scene.session.kills == 1, "defeat awards XP")
	scene._on_enemy_defeated(enemies[0])
	verify(player.progression.snapshot().xp == 600 and scene.session.kills == 1, "duplicate defeat earns neither gold nor XP")
	for i in range(1, enemies.size()):
		enemies[i].receive_hit(1000)
	verify(player.progression.snapshot().level == 2 and player.progression.snapshot().xp == 120
		and scene.inventory.level == 2 and scene.inventory.equip("level-two"), "level-up unlocks eligible equipment")
	for enemy in get_nodes_in_group("enemies"):
		if enemy.boss:
			enemy.receive_hit(1000)
	await process_frame
	await process_frame
	verify(player.progression.snapshot().xp == 1320 and player.progression.snapshot().totalXp == 3000
		and scene.session.kills == 4 and scene.session.gold == 105, "boss XP and original rewards")
	verify(scene.hud.xp_bar.value == 1320 and scene.hud.progression_label.text.begins_with("Nv. 2")
		and scene.hud.stats_label.text.contains("no aplicada"), "HUD displays current progress and clearly labels stats")
	verify(player.stat_preview.effective.str == 17 and player.health.maximum == 100, "reference updated without changing demo combat")
	print("PROGRESSION_SMOKE: ", total - failures, "/", total)
	quit(1 if failures else 0)
