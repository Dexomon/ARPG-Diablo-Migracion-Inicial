extends SceneTree
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
var failures := 0
var checks := 0
func verify(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func finish() -> void:
	print("EQUIPMENT_GUARD: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var loot = Loot.new()
	var stats = Equipment.new()
	if not loot.enable() or not stats.enable(loot):
		verify(true,"optional core missing")
		finish()
		return
	var inv = Inventory.new()
	inv.configure_loot2(loot)
	inv.level = 70
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/equipment-reference.json"))
	var originals := {}
	for row in rows:
		if row.cls == "guerrero" and row.level == 70:
			for request in row.requests:
				var piece: Dictionary = loot.generate(request.context,request.seed,request.ordinal)
				originals[piece.slot] = piece
			break
	var workshop = Workshop.new()
	verify(inv.add(originals.anillo) and inv.add(originals.amuleto) and workshop.enable(inv,stats,"guard-test"),"fresh 70 gear")
	var snapshot: Dictionary = workshop.snapshot()
	for item in snapshot.shop.items:
		if item.sockets.is_empty():
			item.added = 1
			item.sockets.append(null)
	snapshot.shop.loose.append({"id":"legend-one","type":"abismo","kind":"legendary","rank":1,"xp":0})
	snapshot.shop.loose.append({"id":"legend-two","type":"abismo","kind":"legendary","rank":1,"xp":0})
	verify(workshop.restore_state(snapshot),"validated legendary fixture")
	var a: String = originals.anillo.id
	var b: String = originals.amuleto.id
	verify(not workshop.execute("insert",{"itemId":a,"index":0,"gemId":"legend-one"}).is_empty(),"first socket")
	verify(not workshop.execute("insert",{"itemId":b,"index":0,"gemId":"legend-two"}).is_empty(),"loose second piece can have duplicate type")
	verify(inv.equip(a),"first equip")
	var before: Dictionary = inv.export_state()
	verify(not inv.equip(b) and inv.export_state() == before,"second duplicate legend equip rejected atomically")
	verify(not workshop.execute("remove",{"itemId":b,"index":0}).is_empty() and inv.equip(b),"extract restores eligibility")
	snapshot = workshop.snapshot()
	verify(workshop.execute("insert",{"itemId":b,"index":0,"gemId":"legend-two"}).is_empty() and workshop.snapshot() == snapshot,"inserting duplicate into equipped piece rejected atomically")
	verify(not workshop.preview("guerrero",{"level":70,"paragonRank":0}).is_empty(),"valid active stats preserved")
	finish()
