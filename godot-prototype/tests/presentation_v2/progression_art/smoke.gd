extends SceneTree
const View=preload("res://scripts/presentation_v2/progression_art/board.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var f:=View.fixture()
	var failed:=0
	if not v.configure(f): failed+=1
	for b in f.boards:
		if not v.choose(b.id): failed+=1
		for z in View.ZOOMS:
			if not v.set_zoom(z) or not v.select(b.nodes[0].id): failed+=1
			if v.inspection().visibleNodes!=b.nodes.size(): failed+=1
	var invalid:=f.duplicate(true)
	invalid.boards[2].edges.append(["missing","atlas/raiz"])
	if v.configure(invalid): failed+=1
	v.clear()
	if v.inspection().visibleNodes!=0: failed+=1
	v.free()
	print("PROGRESSION_ART failed=",failed)
	quit(0 if failed==0 else 1)
