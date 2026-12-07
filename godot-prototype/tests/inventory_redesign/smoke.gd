extends SceneTree

var requests := []
var errors := []
func check(value: bool, message: String):
	if not value: errors.append(message)

func _initialize(): call_deferred("run")

func run():
	var view = preload("res://scenes/inventory_redesign/inventory_view.tscn").instantiate()
	root.add_child(view)
	var model := {"revision":2,"items":[{"item":{"id":"one","slot":"arma","baseId":"hacha","displayRarity":"Épico"},"label":"Hacha","location":"bag","sockets":[null],"comparison":{"available":true,"metrics":[{"name":"DPS básico","old":2,"new":3}]}}],"gems":[{"id":"ruby","type":"rubi","rank":2}]}
	var before := model.duplicate(true)
	check(view.configure(model),"configure")
	check(view.bag.item_count==1 and view.stones.item_count==1,"grid")
	check("2 → 3" in view.bag.get_item_tooltip(0),"comparison")
	view.action_requested.connect(func(req): requests.append(req))
	view.bag.item_selected.emit(0)
	check(requests.is_empty(),"inspect")
	view.bag.item_clicked.emit(0,Vector2.ZERO,MOUSE_BUTTON_RIGHT)
	view.bag.item_activated.emit(0)
	check(requests==[{"action":"equip","instanceId":"one","revision":2}],"single action")
	check(not view.refresh(model) and model==before,"revision and immutable input")
	view.queue_free()
	await process_frame
	print("Inventario: ",errors)
	quit(int(not errors.is_empty()))
