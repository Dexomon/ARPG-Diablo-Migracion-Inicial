extends SceneTree
## In-memory profiles only. No calls to the save manager.
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
const Progress = preload("res://scripts/progression/progression.gd")
const Paragon = preload("res://scripts/progression/paragon_allocation.gd")
const Trade = preload("res://scripts/merchant_core/trade.gd")
const Stash = preload("res://scripts/ui/stash_panel.gd")
const Rules = preload("res://scripts/stash_core/stash_rules.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
var loot := Loot.new()
var stats := Equipment.new()
var contact := true
var failures := 0
var transfers := 0
var profiles := 0

func check(ok: bool, msg: String) -> bool:
	if not ok:
		failures += 1
		push_error(msg)
	return ok

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not loot.enable() or not stats.enable(loot):
		push_error("C126 requires the assembled project")
		quit(1)
		return
	_full_stash()
	for n in 12:
		_case(n)
		await process_frame
	check(transfers == 72 and profiles == 12, "incomplete cohort")
	print("C126 profiles=", profiles, " transfers=", transfers, " failures=", failures)
	quit(int(failures > 0))

func _full_stash() -> void:
	var state := Rules.empty("full")
	for i in Rules.STASH_CAPACITY: state.ids.append(str(i))
	var model := {"characterId":"full", "inventoryCapacity":60, "inventoryRevision":0,
		"bagIds":["spare"], "stashIds":state.ids.duplicate(), "equippedIds":[], "inRefuge":true}
	var before := state.duplicate(true)
	var denied := Rules.quote_move(state, {"itemId":"spare","from":"bag","to":"stash","revision":0}, model)
	check(denied.reason == "stash_full" and Rules.commit(state, denied, model).is_empty() and state == before, "stash capacity")

func _case(n: int) -> void:
	var who := "c126-%d" % n
	var cls: String = Classes.IDS[n % Classes.IDS.size()]
	var inv := Inventory.new()
	inv.character_class = cls
	var w := Workshop.new()
	if not check(inv.configure_loot2(loot) and w.enable(inv, stats, who), who + " enable"): return
	if not check(w.bind_stash_access(who, func(): return contact), who + " contact"): return
	var context := {"encounterId":who,"rewardId":"gear","source":"alijo","encounterLevel":1,
		"playerLevel":1,"difficultyIndex":0,"cls":cls}
	# Two different IDs of the same base with their original rolls and sockets.
	var seen := {}
	var pair := []
	for ordinal in 128:
		var item := loot.generate(context, 126, ordinal)
		if item.is_empty() or not loot.can_equip(item, cls, 1): continue
		if item.rarity not in ["común","poco común"] or item.maxSockets == 0: continue
		if seen.has(item.baseId):
			pair = [seen[item.baseId], item]
			break
		seen[item.baseId] = item
	if not check(pair.size() == 2 and inv.add(pair[0]) and inv.add(pair[1]), who + " pair"): return
	var id: String = pair[0].id
	var other: String = pair[1].id
	var model := w.merchant_snapshot(who, 100)
	var sale := Trade.quote(model, "sell:"+id, 100)
	var intent := Trade.intent(model, sale, 100, w.merchant_receipt())
	check(not intent.is_empty(), who + " initial sale")
	var panel := Stash.new()
	panel.inventory = inv
	panel.authority = w
	root.add_child(panel)
	panel.toggle()
	panel.tools.search.text = "sin coincidencia c126"
	panel.tools.search.text_changed.emit(panel.tools.search.text)
	check(panel.bag_list.item_count == 0 and panel.action.disabled, who + " empty search")
	panel.tools.reset()
	check(panel.tools.normalized("  ÉPICO  ") == "epico", who + " accents")
	panel.tools.rarity.select(2)
	panel.tools.rarity.item_selected.emit(2)
	check(panel.bag_list.item_count == 0, who + " rarity")
	panel.tools.reset()
	panel.tools.slot.select(1 if pair[0].slot != "arma" else 2)
	panel.tools.slot.item_selected.emit(panel.tools.slot.selected)
	check(panel.bag_list.item_count == 0, who + " slot")
	panel.tools.reset()
	panel.bag_list.item_selected.emit(0)
	panel.tools.order.select(2)
	panel.tools.order.item_selected.emit(2)
	check(panel.action.disabled and panel.favorite.disabled and panel.bag_list.item_count == 2, who + " selection cleared")
	panel.tools.reset()
	panel.bag_list.item_selected.emit(0)
	panel.favorite.pressed.emit()
	check(w.is_favorite(id) and not w.is_favorite(other), who + " exact favorite")
	panel.tools.favorites.button_pressed = true
	check(panel.bag_list.item_count == 1 and panel.bag_list.get_item_metadata(0) == id, who + " filter")
	var stable := w.snapshot()
	check(w.merchant_execute(who, intent, 100).is_empty(), who + " prior sale")
	check(Trade.quote(w.merchant_snapshot(who, 100), "sell:"+id, 100) == {"error":"protected"}, who + " marked sale")
	check(w.execute("salvage", {"itemId":id}).is_empty() and w.snapshot() == stable, who + " protected salvage")
	var quote := w.stash_quote(id, "bag", inv.revision())
	contact = false
	check(not w.stash_execute(quote) and inv.stash_count() == 0, who + " contact lost")
	contact = true
	var forged := quote.duplicate(true)
	forged.characterId = "other"
	check(not w.stash_execute(forged), who + " foreign quote")
	panel.bag_list.item_selected.emit(0)
	panel.action.pressed.emit()
	if check(inv.is_stashed(id) and panel.stored_list.item_count == 1, who + " filtered deposit"):
		transfers += 1
	check(not w.stash_execute(quote) and not inv.add(pair[0]), who + " replay")
	check(not w.merchant_snapshot(who, 100).offers.any(func(o): return o.itemId == id), who + " absent sale")
	var capacity := inv.capacity
	inv.capacity = inv.bag_count()
	var full := w.stash_quote(id, "stash", inv.revision())
	check(full.reason == "bag_full" and not w.stash_execute(full) and inv.is_stashed(id), who + " full bag")
	inv.capacity = capacity
	var progress := Progress.new(stats.required)
	var wire := Profile.capture(progress, inv, w, 0, Paragon.new(progress))
	var saved: Dictionary = JSON.parse_string(JSON.stringify(wire, "", false, true))
	var restored := Profile.reconstruct(saved, loot, stats, who+"-restore")
	if check(not restored.is_empty() and restored.inventory.stash() == [pair[0]] and restored.workshop.is_favorite(id), who + " restore"):
		profiles += 1
	var corrupt := saved.duplicate(true)
	corrupt.inventory.bag.append(corrupt.inventory.stash[0])
	check(Profile.reconstruct(corrupt, loot, stats, who+"-bad").is_empty(), who + " duplicate refused")
	for i in 5:
		var source := "stash" if i % 2 == 0 else "bag"
		var move := w.stash_quote(id, source, inv.revision())
		if check(w.stash_execute(move), who + " transfer"): transfers += 1
		check(not w.stash_execute(move) and inv.owns(other) and inv.owns(id), who + " repeat")
	check(inv.stash_count() == 0 and inv.bag_count() == 2 and w.snapshot() == stable, who + " ledger")
	panel.tools.reset()
	for i in panel.bag_list.item_count:
		if panel.bag_list.get_item_metadata(i) == id:
			panel.bag_list.item_selected.emit(i)
			panel.favorite.pressed.emit()
			break
	check(not w.is_favorite(id), who + " explicit unmark")
	check(inv.equip(id) and not w.stash_quote(id, "bag", inv.revision()).allowed, who + " equipped")
	panel.queue_free()
