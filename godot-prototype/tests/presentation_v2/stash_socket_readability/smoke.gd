extends SceneTree
const P=preload("res://scripts/presentation_v2/stash_socket_readability/projection.gd")
const View=preload("res://scripts/presentation_v2/stash_socket_readability/view.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var rows:Array[Dictionary]=[]
	for location in ["bag","stash","equipped"]:
		for slot in P.SLOTS:
			rows.append({"id":location+"/"+slot,"name":"Pieza de prueba larga","slot":slot,"location":location,"favorite":true,"sockets":[null,{"type":"rubí","rank":2}]})
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		root.add_child(vp)
		var v:=View.new()
		vp.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		assert(v.consume({"confirmed":true,"revision":0,"rows":rows}))
		assert(v._list.item_count==21)
		v._filter.select(3)
		v._refresh_list()
		assert(v._list.item_count==7)
		v._list.select(0)
		v._select(0)
		assert(v._detail.text.contains("Equipado") and v._detail.text.contains("R2"))
		assert(not v.consume({"confirmed":true,"revision":0,"rows":[]}))
		v.clear()
		assert(v._list.item_count==0)
		vp.free()
	quit()
