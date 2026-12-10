extends SceneTree
const Authority = preload("res://scripts/integration/passive_authority.gd")
const Progress = preload("res://scripts/progression/progression.gd")
var errors := []
func check(ok: bool, label: String):
	if not ok: errors.append(label)
func _initialize(): call_deferred("run")
func run():
	var authority := Authority.new()
	check(authority.configure("guerrero",Progress.new()),"authority")
	var view = preload("res://scenes/atlas_tooltips/atlas_tooltip.tscn").instantiate()
	root.add_child(view)
	check(view.configure(authority),"configure")
	var before := authority.snapshot()
	var count := 0
	for node in authority.graph().nodes:
		check(view.show_node(node.id) and view.heading.text==node.label and "sin bonificación activa" in view.body.text,node.id)
		if node.kind=="maestría": check("pendiente" in view.body.text and "Precisión" in view.body.text,"mastery")
		count += 1
	check(count==127 and before==authority.snapshot(),"read-only")
	check(view.show_node("hierro-1") and view.heading.text=="Empuñadura firme" and "Fuerza +3 pts" in view.body.text and "Sin asignar" in view.body.text,"example")
	check(authority.allocate_route("hierro-1",before.revision),"allocate via authority")
	check(view.show_node("hierro-1") and "Asignado" in view.body.text and "activo (balance piloto)" in view.body.text and "Fuerza +3 pts" in view.body.text,"owned shows actual effect")
	check(not view.show_node("unknown") and not view.visible,"clear invalid")
	view.free()
	print("Atlas: ",count," nodos; errores ",errors)
	quit(int(not errors.is_empty()))
