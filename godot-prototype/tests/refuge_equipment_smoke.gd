extends SceneTree
var checks := 0
var failures := 0
func verify(ok: bool, text: String) -> void:
	checks += 1
	if ok: print("PASS: "+text)
	else:
		failures += 1
		push_error("FAIL: "+text)
func _initialize() -> void:
	call_deferred("_run")
func finish() -> void:
	print("REFUGE_EQUIPMENT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
func _run() -> void:
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	verify(scene.calibrated,"calibrated core available")
	if not scene.calibrated:
		finish()
		return
	var player = scene.player
	verify(scene.in_refuge and scene.refuge_map.visible and scene.remaining == 0 and get_nodes_in_group("enemies").is_empty(),"main scene starts in safe physical refuge")
	verify(scene.refuge_view.get_node("FortifiedRefuge").find_children("*","MeshInstance3D",true,false).size() > 40 and player.global_position.distance_to(scene.RefugeView.SPAWN) < 0.3,"original scenery and spawn")
	verify(not scene._interact() and scene.dungeon_run == null,"no remote entrance from spawn")
	var inventory = scene.inventory
	var old_hp: int = player.health.current
	var old_progress: Dictionary = player.progression.snapshot()
	var old_equipment: Dictionary = inventory.equipment()
	var bag_item := {}
	for seed in range(400):
		var candidate: Dictionary = scene.loot_bridge.generate(scene._context("compare-fixture","alijo",1),seed,0)
		if not candidate.is_empty() and scene.loot_bridge.can_equip(candidate,inventory.character_class,inventory.level) and candidate.slot == "arma" and candidate.id != old_equipment.arma.id:
			bag_item = candidate
			break
	verify(not bag_item.is_empty() and inventory.add(bag_item),"eligible generated item")
	if bag_item.is_empty():
		finish()
		return
	var initial_bag: Array = inventory.bag()
	var initial_shop: Dictionary = scene.workshop.snapshot()
	var planned: Dictionary = scene._compare_item(bag_item.id)
	verify(planned.get("available",false) and planned.get("metrics",[]).size() == 4,"canonical comparison for DPS, life, resistance and armor")
	verify(inventory.equipment() == old_equipment and inventory.bag() == initial_bag and scene.workshop.snapshot() == initial_shop and player.health.current == old_hp and player.progression.snapshot() == old_progress,"comparison is entirely read-only")
	verify(not scene._compare_item("invalid").available,"unknown item rejected")
	scene.inventory_panel.toggle()
	scene.inventory_panel._bag_grid.get_child(0).pressed.emit()
	var rows = scene.inventory_panel._comparison_rows
	var dps_row: Control = rows.metric_control("DPS básico")
	verify(paused and scene.inventory_panel._comparison.visible and rows.get_child_count()==5,"selected item displays four metrics in paused inventory")
	verify(dps_row != null and (dps_row.get_node("MetricText") as Label).text.contains("DPS básico"),"DPS row visible")
	if dps_row != null:
		dps_row.grab_focus()
		scene.inventory_panel._show_comparison(bag_item)
		verify(rows.metric_control("DPS básico")==dps_row and root.gui_get_focus_owner()==dps_row,"comparison row remains keyboard focusable across refresh")
	verify(scene.inventory_panel._bag_grid.get_child(0).icon != null,"weapon symbol rendered")
	if planned.get("available",false):
		var expected_sign := "+" if planned.metrics[0].new-planned.metrics[0].old > .00001 else ("−" if planned.metrics[0].new-planned.metrics[0].old < -.00001 else "=")
		var expected_word := "Aumenta" if expected_sign=="+" else ("Disminuye" if expected_sign=="−" else "Sin cambio")
		var label: Label = dps_row.get_node("MetricText") if dps_row!=null else null
		verify(label!=null and label.text.contains(expected_sign) and label.text.contains(expected_word) and label.text.contains("→"),"explicit signed DPS direction and before/after")
		verify(label!=null and (absf(planned.metrics[0].old)<=.00001 or label.text.contains("%")),"relative change remains readable")
		verify(scene.inventory_panel._hover_comparison(bag_item.id).contains(expected_word),"hover uses identical direction")
	var actual: Dictionary = {}
	if planned.get("available",false):
		scene.inventory_panel._equip_button.pressed.emit()
		actual = scene.workshop.preview(inventory.character_class,player.progression.snapshot(),{},scene.paragon.snapshot())
		var dps: Dictionary = scene.battle.attack_profile(actual.effective)
		verify(is_equal_approx(planned.metrics[0].new,dps.dps) and is_equal_approx(planned.metrics[1].new,actual.effective.health) and is_equal_approx(planned.metrics[2].new,actual.effective.resistance) and is_equal_approx(planned.metrics[3].new,actual.effective.armor),"preview equals real equipped result")
		verify(inventory.equipment()[bag_item.slot].id == bag_item.id and not scene._compare_item(bag_item.id).available,"equipped item cannot be replaced by itself")
		var reverse: Dictionary = scene._compare_item(old_equipment.arma.id)
		verify(reverse.get("available",false) and is_equal_approx(reverse.metrics[0].new,planned.metrics[0].old) and is_equal_approx(reverse.metrics[0].old,planned.metrics[0].new),"reverse swap compares displaced item exactly")
	scene.inventory_panel.toggle()
	verify(not paused,"close inventory resumes")
	var high_context: Dictionary = scene._context("locked-comparison","alijo",30)
	high_context.playerLevel = 30
	var high: Dictionary = {}
	for seed in range(200):
		var candidate: Dictionary = scene.loot_bridge.generate(high_context,seed,0)
		if not candidate.is_empty() and candidate.requiredLevel > inventory.level:
			high = candidate
			break
	verify(not high.is_empty() and inventory.add(high) and not scene._compare_item(high.id).available,"level-locked piece gives no misleading preview")
	if not high.is_empty():
		scene.inventory_panel.toggle()
		scene.inventory_panel._selected_kind="bag"
		scene.inventory_panel._show_comparison(high)
		verify(rows.metric_control("DPS básico")==null and rows.get_child(0).visible,"unavailable comparison clears stale metrics")
		scene.inventory_panel.toggle()
	player.global_position = scene.RefugeView.LOCATIONS.ruins+Vector3(0,.1,0)
	await physics_frame
	verify(not scene._interact() and scene.in_refuge and scene.dungeon_run == null,"locked ruins rejects level one")
	player.global_position = scene.RefugeView.LOCATIONS.smith+Vector3(0,.1,0)
	await physics_frame
	verify(scene._interact() and paused and scene.artisan_panel!=null and scene.artisan_panel.panel.visible,"physical smith opens current artisan menu")
	scene._close_panels()
	player.global_position = scene.RefugeView.LOCATIONS.crypt+Vector3(0,.1,0)
	await physics_frame
	verify(scene._interact() and not scene.in_refuge and scene.dungeon_run != null and not scene.refuge_map.visible,"physical crypt gate enters procedural dungeon")
	if scene.dungeon_run == null:
		finish()
		return
	verify(not scene.try_dungeon_exit() and not scene._go_refuge(),"no early exit or hub teleport")
	verify(scene.player == player and scene.inventory == inventory and scene.dungeon_minimap.visible,"same character and inventory authority on transition")
	for enemy in get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
		enemy.receive_hit(enemy.health.current)
	verify(scene.dungeon_run.can_exit(),"all procedural enemies unlock portal")
	player.global_position = scene.dungeon_portal.global_position+Vector3(0,.1,0)
	await physics_frame
	verify(scene._interact() and scene.in_refuge and scene.dungeon_run == null and scene.refuge_map.visible,"actual exit returns to original refuge")
	verify(scene.inventory == inventory and scene.player == player and scene.player.progression.snapshot().totalXp >= old_progress.totalXp,"return preserves authorities and XP")
	player.global_position = scene.RefugeView.LOCATIONS.training+Vector3(0,.1,0)
	await physics_frame
	verify(not scene._interact() and scene.in_refuge,"training gate no longer accessible from normal adventure")
	verify(scene.refuge_view.nearby(player).is_empty() and not scene.refuge_view._rings.has("training"),"training entrance no longer shown or interactive")
	finish()
