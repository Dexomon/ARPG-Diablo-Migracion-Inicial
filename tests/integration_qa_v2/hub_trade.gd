extends SceneTree
## Full distribution only. --no-save disables both checkpoint directions.
const Expedition = preload("res://tools/world_v2/expedition.tscn")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
	return ok

func _initialize() -> void:
	if "--no-save" not in OS.get_cmdline_user_args():
		printerr("Pass -- --no-save to run the disposable test")
		quit(2)
		return
	call_deferred("_run")

func _run() -> void:
	var game := Expedition.instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	game._embark(0,"hub/act-0")
	await physics_frame
	if check(game._started and not game._checkpoint_allowed, "disposable expedition"):
		game._pause()
		var progress_label := false
		for child in game._menu._frame.get_children():
			if child is Label and "Regiones visitadas 0/" in child.text and "Refugios 1" in child.text and "Bajas regionales 0" in child.text:
				progress_label = true
		check(game._menu.visible and paused and progress_label,"real expedition pause shows world progress")
		game._close_menu()
		check(not game._menu.visible and not paused,"pause closes cleanly")
		_trade(game)
	game.queue_free()
	await process_frame
	print("HUB_TRADE ", checks-failures, "/", checks)
	quit(1 if failures else 0)

func _trade(game) -> void:
	var services = game._services
	var directory = game._trail.directory
	var rewards: Rewards = game._rewards
	var workshop := rewards.workshop
	var hero = game._actor
	if not check(directory.posts.has("mercader-shop") and directory.posts.has("stash"), "stations"):
		return
	check(not services.enable_trade(), "no duplicate registration")
	check(not game._use_post() and not services.opened(), "arrival is not a contact")
	if not check(services.open_station("herrero-equipment"), "open smith"):
		return
	services._active._trade_button.pressed.emit()
	if not check(services.opened() and services._active.get("vendor") == "herrero" and hero.inventory_open, "smith hands off to trade"):
		return
	check(services._active._view.data.merchantId == "herrero", "smith stock")
	services.close()
	var merchant_pos: Vector3 = game._view.tile_center(directory.destinations["mercader-shop"].cell)
	hero.global_position = merchant_pos + Vector3.RIGHT*2.7
	check(not game._use_post(), "outside ring")
	hero.global_position = merchant_pos
	if not check(game._use_post() and services.opened() and hero.inventory_open, "open merchant"):
		return
	var ui = services._active._view
	check(ui.data.merchantId == "mercader","station restores merchant after smith")
	check(not services.open_station("stash"), "no overlapping modals")
	if not check(ui.offers.item_count > 0, "stock"):
		return
	var row: String = ui.offers.get_item_metadata(0)
	var snapshot := workshop.snapshot()
	var revision: int = ui.data.revision
	var piece := workshop.merchant_piece(row,revision)
	if not check(not piece.is_empty(), "real item"):
		return
	check(rewards.compare_offer(row,revision).available and workshop.snapshot()==snapshot, "comparison is read-only")
	check(not rewards.compare_offer(row,revision-1).available, "stale offer")
	var funds := workshop.wallet_gold()
	ui.offers.item_selected.emit(0)
	if not check(not ui.confirm.disabled, "confirm available"):
		return
	var cost: int = ui.preview.price
	ui.confirm.pressed.emit()
	ui.confirm.pressed.emit()
	check(workshop.wallet_gold()==funds-cost and rewards.inventory.owns(piece.id), "charge exactly once")
	services.close()
	check(not hero.inventory_open and not services.opened(), "movement unlocked")
	hero.global_position = game._view.tile_center(directory.destinations.stash.cell)
	if not check(game._use_post() and services.opened(), "open stash"):
		return
	var state := workshop.stash_snapshot()
	if not check(not state.is_empty(), "stash authority"):
		return
	var quote := workshop.stash_quote(piece.id,"bag",state.revision)
	services.close()
	check(not workshop.stash_execute(quote), "inactive stash rejects move")
	if not check(services.open_station("stash"), "menu route"):
		return
	var stash = services._active
	var moved := false
	for i in stash.bag_list.item_count:
		if stash.bag_list.get_item_metadata(i) == piece.id:
			stash.bag_list.item_selected.emit(i)
			stash.action.pressed.emit()
			moved = rewards.inventory.is_stashed(piece.id)
			break
	check(moved and not workshop.stash_execute(quote), "one move and stale replay")
	services.close()
	var profile := rewards.capture_verified()
	var loaded := Rewards.new()
	if not check(not profile.is_empty() and loaded.restore_character(profile,game._battle,1234,0), "in-memory restore"):
		return
	check(loaded.workshop_owner()!=rewards.workshop_owner(), "fresh session")
	check(loaded.inventory.is_stashed(piece.id) and loaded.workshop.wallet_gold()==funds-cost, "ownership and balance")
