extends SceneTree
const Catalog = preload("res://scripts/artisan_view_v2/recipe_catalog.gd")
const View = preload("res://scripts/artisan_view_v2/recipe_view.gd")
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Bridge = preload("res://scripts/integration/loot_bridge.gd")
var errors := []
var n := 0
var requests := []
var services := []
func check(ok: bool,msg: String):
	n += 1
	if not ok: errors.append(msg)
func _initialize(): call_deferred("run")
func run():
	var ws := Workshop.new()
	var inv := Inventory.new()
	var eq := Equipment.new()
	var bridge := Bridge.new()
	if not (bridge.enable() and eq.enable(bridge) and inv.configure_loot2(bridge) and ws.enable(inv,eq,"qa-recetario")):
		push_error("Requiere montaje balance y loot")
		quit(1)
		return
	var state := ws.snapshot()
	var rows := Catalog.forge(ws,inv,{"forge/arma":true,"forge/casco":false})
	check(rows.size()==7,"seven forge categories")
	for row in rows:
		var cost: Dictionary = ws.quote("fabricate",row.fields).cost
		for m in row.materials: check(m.required==cost[m.id],"real quote")
	check(Catalog.available(rows[0]),"initial stock")
	check(not Catalog.available(rows[1]) and not Catalog.available(rows[2]),"unlearned/unknown")
	var shortfall: Dictionary = rows[0].duplicate(true)
	shortfall.materials[0].owned=0
	check(not Catalog.available(shortfall),"shortfall")
	var meals := Catalog.cooking()
	check(meals.size()==5 and meals.all(func(r): return not Catalog.available(r)),"locked meals")
	rows.append_array(meals)
	var model := {"revision":1,"recipes":rows}
	var before := model.duplicate(true)
	var v := View.new()
	root.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.recipe_requested.connect(func(r): requests.append(r))
	v.service_requested.connect(func(s): services.append(s))
	check(v.refresh(model) and v.list.item_count==7,"configure")
	v.search.text="armas"
	v.search.text_changed.emit("armas")
	check(v.list.item_count==1,"search")
	v.list.item_selected.emit(0)
	check("aleatorio" in v.detail.text and "Aprendida" in v.detail.text,"detail")
	v.cancel.pressed.emit()
	check(v.confirm.disabled,"cancel")
	v.list.item_selected.emit(0)
	v.confirm.pressed.emit()
	v.confirm.pressed.emit()
	check(requests.size()==1 and requests[0].fields=={"slot":"arma"},"one intent")
	check(not v.refresh(model),"stale")
	v.artisan.select(1)
	v.artisan.item_selected.emit(1)
	v.jewel.pressed.emit()
	v.combine.pressed.emit()
	check(services==["socket","combine"],"jeweler")
	v.search.text=""
	v.artisan.select(2)
	v.artisan.item_selected.emit(2)
	v.list.item_selected.emit(0)
	check(v.confirm.disabled and "fijo" in v.detail.text,"meal detail")
	check(ws.snapshot()==state and before==model,"read-only")
	v.free()
	print("ARTISANS ",n-errors.size(),"/",n," ",errors)
	quit(int(not errors.is_empty()))
