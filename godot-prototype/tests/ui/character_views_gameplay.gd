extends SceneTree
var total := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	total += 1
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error("FAIL: "+label)

func _initialize() -> void: call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	check(scene.calibrated and scene.build_inspector != null and scene.progression_view != null,"integrated views available")
	if not scene.calibrated:
		quit(1); return
	var item := {}
	for seed in range(400):
		var candidate: Dictionary = scene.loot_bridge.generate(scene._context("compare-fixture","alijo",1),seed,0)
		if not candidate.is_empty() and candidate.slot == "arma" and scene.loot_bridge.can_equip(candidate,scene.inventory.character_class,scene.inventory.level):
			item = candidate
			break
	check(not item.is_empty() and scene.inventory.add(item),"actual eligible loot in bag")
	if item.is_empty():
		quit(1); return
	var gear: Dictionary = scene.inventory.equipment()
	var bag: Array = scene.inventory.bag()
	var wallet: Dictionary = scene.workshop.snapshot()
	var progress: Dictionary = scene.player.progression.snapshot()
	scene._toggle_menu(scene.inventory_panel)
	scene.inventory_panel._select("bag",item.id)
	check(not scene.inventory_panel._inspect_button.disabled,"inventory button for actual candidate")
	scene.inventory_panel._inspect_button.pressed.emit()
	var v = scene.build_inspector
	check(v.panel.visible and not scene.inventory_panel.panel.visible and paused and scene.player.inventory_open,"inspector exclusive modal")
	var model: Dictionary = v.snapshot()
	check(not model.is_empty() and model.get("candidateId")==item.id and model.get("comparison")==scene._compare_item(item.id),"same actual comparison")
	if model.is_empty():
		quit(1); return
	var preview: Dictionary=scene.workshop.preview(scene.selected_class,progress,{},scene.paragon.snapshot())
	var replacement: Dictionary=scene.workshop.preview_replacement(item.id,scene.selected_class,progress,{},scene.paragon.snapshot())
	check(model.before==preview.contributions and model.after==replacement.contributions,"exact evaluator contributions no double counting")
	var intent: Dictionary={"kind":"quote","characterId":model.characterId,"revision":model.revision,"itemId":model.candidateId}
	check(scene._inspection_action(intent),"fresh read-only request accepted")
	check(not scene._inspection_action(intent.merged({"revision":model.revision-1},true)),"stale request rejected")
	check(scene.inventory.equipment()==gear and scene.inventory.bag()==bag and scene.workshop.snapshot()==wallet and scene.player.progression.snapshot()==progress,"quote never changes character")
	var current: Dictionary=v.snapshot()
	current.before.clear()
	check(v.snapshot().before==model.before,"defensive view snapshot")
	scene._toggle_menu(scene.progression_view)
	var p = scene.progression_view
	check(p.panel.visible and not v.panel.visible and paused,"progression exclusive modal")
	check(p.data.progression==progress and p.data.preview==scene._combat_snapshot(),"real XP and actual stats supplied")
	check(not p._quote().allowed,"Renacer explicitly disabled without native rule")
	p.prepare()
	check(p.pending.is_empty(),"cannot request unimplemented reset")
	var wider := [Vector2i(960,540),Vector2i(1280,720)]
	for size in wider:
		root.size=size
		await process_frame
		await process_frame
		check(root.get_visible_rect().encloses(p.panel.get_global_rect()),"progression fits logical viewport "+str(size))
	scene._close_panels()
	check(not paused and not p.panel.visible,"close releases simulation")
	check(not scene._inspection_action(intent),"hidden inspector rejects request")
	scene._toggle_menu(scene.inventory_panel)
	scene.inventory_panel._select("bag",item.id)
	scene.inventory_panel._inspect_button.pressed.emit()
	var stale: Dictionary = v.snapshot()
	scene.inventory.equip(item.id)
	check(not scene._inspection_action({"kind":"quote","characterId":stale.characterId,"revision":stale.revision,"itemId":stale.candidateId}),"moved candidate rejected after view was opened")
	scene._close_panels()
	print("CHARACTER_VIEWS: %d/%d" % [total-failures,total])
	quit(1 if failures else 0)
