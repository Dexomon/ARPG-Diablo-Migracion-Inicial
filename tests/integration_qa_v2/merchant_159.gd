extends SceneTree
## Overlay #159 only, disposable Linux profile.
var failures := []
func check(ok: bool, label: String):
	if not ok: failures.append(label)

func _initialize(): call_deferred("run")

func run():
	if OS.get_name() != "Linux" or not OS.get_environment("XDG_DATA_HOME").get_file().begins_with("edran-npc159-") or DirAccess.dir_exists_absolute("user://profiles"):
		quit(2)
		return
	var arena = load("res://scenes/refuge_start.tscn").instantiate()
	if DirAccess.dir_exists_absolute(arena.profile_store.directory):
		arena.free()
		quit(2)
		return
	root.add_child(arena)
	current_scene = arena
	await physics_frame
	if arena.get("merchant_panel")==null:
		printerr("Se requiere overlay #159 con calibración.")
		quit(2)
		return
	arena.player.global_position = arena.RefugeView.LOCATIONS.i1 + Vector3.UP * 0.1
	await physics_frame
	if not arena._interact() or arena.interior_view == null:
		push_error("Entrada a i1")
		quit(1)
		return
	arena.player.global_position = arena.interior_view.markers.mercader.global_position
	await physics_frame
	check(arena._interact() and paused,"contacto/pausa")
	check(arena._campaign_action({"kind":"service","id":"mercader-shop","revision":arena._campaign_context_revision}),"servicio")
	check(paused and arena.merchant_panel.panel.visible and not arena.campaign_panel.panel.visible,"cierre diálogo y modal")
	var v = arena.merchant_panel._view
	if v.offers.item_count==0:
		push_error("sin ofertas en contacto")
		quit(1)
		return
	v.offers.item_selected.emit(0)
	var funds: int = arena.workshop.wallet_gold()
	var bag_size: int = arena.inventory.bag().size()
	var cost: int = v.preview.price
	v.confirm.pressed.emit()
	check(arena.workshop.wallet_gold()==funds-cost and arena.inventory.bag().size()==bag_size+1,"pago modal")
	var capacity: int = arena.inventory.capacity
	arena.inventory.capacity = arena.inventory.bag().size()
	arena.merchant_panel._refresh()
	v.offers.item_selected.emit(0)
	check(v.confirm.disabled and v.preview.get("error")=="capacity","mochila llena")
	arena.inventory.capacity = capacity
	arena._close_panels()
	check(not paused and not arena.merchant_panel.panel.visible,"reanudar")
	var owned: Dictionary = arena.inventory.export_state()
	var gold: int = arena.workshop.wallet_gold()
	check(arena.save_character(),"checkpoint tras compra")
	await process_frame
	await process_frame
	arena.queue_free()
	await process_frame
	var restored = load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(restored)
	await physics_frame
	check(restored.inventory.export_state()==owned and restored.workshop.wallet_gold()==gold,"reapertura desde disco")
	print("Mercader NPC #159: ",failures)
	quit(int(not failures.is_empty()))
