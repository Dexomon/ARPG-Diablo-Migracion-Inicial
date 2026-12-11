extends SceneTree
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Bridge = preload("res://scripts/integration/loot_bridge.gd")
const Preview = preload("res://scripts/workshop_redesign/insert_preview.gd")
func _initialize(): call_deferred("run")

func run():
	var workshop := Workshop.new()
	var inv := Inventory.new()
	var stats := Equipment.new()
	var bridge := Bridge.new()
	if not (bridge.enable() and stats.enable(bridge) and inv.configure_loot2(bridge) and workshop.enable(inv,stats,"preview-test")):
		push_error("Requiere montaje con Balance y Loot/Gemas/Economía")
		quit(1)
		return
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/equipment-reference.json"))
	var req: Dictionary = rows[0].requests[0]
	var item: Dictionary
	for seed in 512:
		item = bridge.generate(req.context,seed,0)
		if not item.is_empty() and item.maxSockets>0 and bridge.can_equip(item,"guerrero",1): break
	if not inv.add(item) or not inv.equip(item.id):
		quit(1)
		return
	if item.naturalSockets==0 and workshop.execute("add",{"itemId":item.id,"method":"materials"}).is_empty():
		quit(1)
		return
	var before := workshop.snapshot()
	var preview := Preview.new()
	var model := preview.capture(workshop,inv,1)
	var id: String = model.gems[0].id
	var choices: Array = model.targets.call(id)
	if choices.is_empty() or not preview.targets("absent").is_empty() or before!=workshop.snapshot():
		quit(1)
		return
	var target: Dictionary = choices[0]
	if not target.get("equipped",false) or target.get("slot")!=item.slot:
		push_error("equipped target must be explicitly marked");quit(1);return
	var fields:Dictionary={"itemId":item.id,"gemId":id,"index":target.index}
	var q:Dictionary=workshop.quote("insert",fields)
	if q.get("cost")!=target.cost or workshop.snapshot()!=before:
		push_error("quote must match insertion preview without mutation"); quit(1); return
	var result := workshop.execute("insert",fields)
	var ok: bool = result.get("cost")==target.cost and workshop.snapshot().shop.items[0].sockets[target.index].id==id
	var occupied:Dictionary=workshop.snapshot()
	ok=ok and workshop.quote("insert",fields).is_empty() and workshop.snapshot()==occupied
	var removal:Dictionary={"itemId":item.id,"index":target.index}
	ok=ok and workshop.quote("remove",removal)=={"cost":{}} and workshop.snapshot()==occupied
	print("Paridad previsión, cotización y operación de autoridad: ",ok)
	quit(int(not ok))
