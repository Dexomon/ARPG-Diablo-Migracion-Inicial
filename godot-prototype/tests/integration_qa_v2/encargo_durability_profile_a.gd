extends SceneTree
## Real profile and checkpoint isolation. Every path is disposable.
var checks:=0
var errors:=0
func check(ok: bool,label: String)->void:
	checks+=1
	if not ok:
		errors+=1
		push_error("FAIL: "+label)

func _initialize()->void:
	call_deferred("_run")

func _spawn(folder: String, save: bool):
	var game=load("res://scenes/refuge_start.tscn").instantiate()
	game.profile_store.directory=folder
	game.requested_class="guerrero"
	game.checkpoints_enabled=save
	root.add_child(game)
	current_scene=game
	await physics_frame
	return game

func _dispose(game)->void:
	await process_frame
	game._close_panels()
	await process_frame
	current_scene=null
	game.queue_free()
	await process_frame
	await process_frame

func _run()->void:
	var folder: String="user://tests/condition-live-"+Crypto.new().generate_random_bytes(10).hex_encode()
	var game=await _spawn(folder,true)
	check(game.calibrated and game.in_refuge and game._save_allowed,"real save-enabled character")
	if not game.calibrated or not game._save_allowed: quit(1); return
	var equipped: Dictionary=game.inventory.equipment()
	check(not equipped.is_empty(),"starter equipment")
	if equipped.is_empty(): quit(1); return
	var book=game.inventory.condition_book
	var ledger: String=game.profile_store.directory.path_join("item_condition.json")
	check(ledger.begins_with(folder+"/") and book._path==ledger,"ledger belongs to the resolved character directory")
	check(not FileAccess.file_exists(ledger),"fresh character has no sidecar")
	game.player.global_position=game.RefugeView.LOCATIONS.world+Vector3.UP*.1
	check(game._start_region("f0",713),"actual entry and checkpoint")
	if game.region_journey==null: quit(1); return
	var saved: Dictionary=game.profile_store.candidates()[0].profile.duplicate(true)
	game.player.health.damage(game.player.health.current)
	game._present_defeat()
	check(game._defeat_panel.panel.visible and paused,"real death modal")
	game._defeat_panel._here.pressed.emit()
	check(game.player.health.alive() and not paused and FileAccess.file_exists(ledger),"durability writes before revive")
	for item in equipped.values():
		check(book.condition(item.id)==90,"charge persisted")
	check(game.profile_store.candidates()[0].profile==saved,"revive does not rewrite checkpoints or grant anything")
	var damaged_bytes:=FileAccess.get_file_as_bytes(ledger)
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ledger))
	check(data.get("owner")==game.Profile.campaign_id(game.selected_class,game.character_id) and data.valuesById.size()==equipped.size(),"exact owner and equipment only")
	await _dispose(game)
	game=await _spawn(folder,true)
	check(game.in_refuge and game._save_allowed and game.inventory.equipment()==equipped,"reload pre-revival profile intact")
	book=game.inventory.condition_book
	for item in equipped.values():
		check(book.condition(item.id)==90,"older checkpoint does not undo wear")
	check(FileAccess.get_file_as_bytes(ledger)==damaged_bytes,"reload is read-only")
	game.player.global_position=game.refuge_view.LOCATIONS.smith+Vector3.UP*.1
	check(game._interact(),"physical smith repair")
	for item in equipped.values():
		check(book.condition(item.id)==100,"repair persists at maximum")
	await _dispose(game)
	game=await _spawn(folder,true)
	book=game.inventory.condition_book
	for item in equipped.values():
		check(book.condition(item.id)==100,"reload after repair without new checkpoint")
	check(game.inventory.equipment()==equipped and not book.worn(game.inventory),"repair cannot replace items")
	var repaired_bytes:=FileAccess.get_file_as_bytes(ledger)
	await _dispose(game)
	game=await _spawn(folder,false)
	book=game.inventory.condition_book
	check(not game._save_allowed and book._path.is_empty(),"temporary mode cannot open real ledger")
	var temporary: Dictionary=game.inventory.equipment()
	check(not temporary.is_empty() and book.pay(temporary,book.quote(temporary)),"temporary condition can change in memory")
	check(FileAccess.get_file_as_bytes(ledger)==repaired_bytes,"temporary profile never writes actual ledger")
	await _dispose(game)
	print("GODOT-142A CONDITION PROFILE ",checks-errors,"/",checks)
	quit(int(errors>0))
