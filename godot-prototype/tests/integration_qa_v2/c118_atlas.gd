extends SceneTree
const Authority = preload("res://scripts/integration/passive_authority.gd")
const Progress = preload("res://scripts/progression/progression.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Delta = preload("res://scripts/integration_c/c118_atlas_delta.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	_run.call_deferred()

func _profile(cls: String, level: int) -> void:
	var progress := Progress.new()
	progress.enable_test_level()
	check(progress.set_test_level(level), "level")
	var a := Authority.new()
	check(a.configure(cls, progress, "", "qa/118"), cls)
	var state := a.snapshot()
	var id := ""
	for node in a.graph().nodes:
		if node.has("root") or node.kind != "menor": continue
		var quote := a.quote(node.id)
		if quote.get("path", []).size() == 1 and quote.affordable:
			id = node.id
			break
	check(not id.is_empty(), "first affordable")
	if id.is_empty(): return
	var saved := a.encode()
	var next := a.preview_change(id, state.revision, "route")
	check(not next.is_empty() and next.balance.remaining == level - 1, "preview budget")
	check(a.encode() == saved and a.contributions().is_empty(), "no spend")
	check(a.allocate_route(id, state.revision), "commit")
	check(a.contributions() == next.sources and a.balance() == next.balance, "exact preview")
	check(a.preview_change(id, state.revision, "refund").is_empty(), "stale")
	var restored := Authority.new()
	check(restored.configure(cls, progress, a.encode(), "qa/118"), "restore")
	check(restored.snapshot() == a.snapshot() and a.contributions() == restored.contributions(), "roundtrip")
	check(not Authority.new().configure(cls, progress, a.encode(), "qa/other"), "identity")
	check(not Authority.new().configure("monje" if cls != "monje" else "guerrero", progress, a.encode(), "qa/118"), "class")
	if level == 70:
		progress.grant("qa/paragon", progress.snapshot().required)
		check(progress.snapshot().paragonRank == 1 and a.sync() and a.balance() == next.balance, "rank separate")
	var revision: int = a.snapshot().revision
	var refund := a.preview_change(id, revision, "refund")
	check(a.refund(id, revision) and a.balance() == refund.balance and refund.sources.is_empty(), "refund")
	check(a.balance().remaining == level and a.contributions().is_empty(), "full refund")

func _run() -> void:
	for cls in Classes.IDS:
		for level in [1, 35, 70]:
			_profile(cls, level)
	var before := {"raw":{"block":.33}, "effective":{"block":.30}}
	var after := {"raw":{"block":.38}, "effective":{"block":.30}}
	check("límite" in Delta.compare(before, after), "cap")
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	scene.requested_class = "guerrero"
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var a: Authority = scene.passive_authority
	var panel = scene.passive_panel
	var prog = scene.player.progression
	prog.grant("qa/118/levels", prog.test_level_total(35))
	panel.toggle()
	panel._select("hierro-2")
	var next := a.preview_change("hierro-2", a.snapshot().revision, "route")
	var expected: Dictionary = scene._preview_atlas(next.sources)
	check("Fuerza" in panel._comparison.text and a.snapshot().allocated.is_empty(), "actual delta")
	panel._buy()
	check(scene._combat_snapshot() == expected and scene.player.stat_preview == expected, "equipped result")
	panel._select("hierro-1")
	check(panel._refund.disabled and panel._comparison.visible == false, "bridge")
	var original := a.encode()
	panel._request_reset()
	check(a.encode() == original and "Al reiniciar" in panel._comparison.text, "confirm reset")
	panel._request_reset()
	check(a.balance().remaining == 35 and a.contributions().is_empty(), "reset")
	# Allow pending tooltip and focus callbacks to finish while their controls exist.
	await process_frame
	await process_frame
	scene.queue_free()
	await process_frame
	print("C118 ", checks - failures, "/", checks)
	quit(int(failures > 0))
