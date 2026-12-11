extends SceneTree
const Gallery=preload("res://scripts/presentation_v2/merchant_ux/gallery.tscn")
const Model=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var gallery:=Gallery.instantiate()
	root.add_child(gallery)
	for dims in [Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=dims
		for preset in ["standard","high_contrast","large_text"]:
			check(gallery.preset(preset),"preset")
			await process_frame
			check(gallery.size.x<=dims.x+1 and gallery.size.y<=dims.y+1,"layout bounds")
			for i in range(8):
				gallery._choose_slot(i)
				var report:Dictionary=gallery.inspection()
				check(report.offers==(21 if i==0 else 3),"category")
				check(report.categories==8,"eight categories")
			gallery._choose_slot(0)
			gallery._choose_mode(1)
			check(gallery.inspection().offers==60,"60 bag")
			gallery._choose_mode(2)
			check(gallery.inspection().offers==0,"empty buyback")
			gallery._choose_mode(0)
			gallery._select_offer(0)
	check(Model.comparison({"available":true,"metrics":[{"name":"DPS","old":0,"new":2}]}).rows[0].direction=="up","zero reference")
	check(Model.comparison({"available":true,"metrics":[{"name":"DPS","old":NAN,"new":2}]}).is_empty(),"invalid metric")
	check(Model.bag_capacity(61,60).is_empty(),"invalid capacity")
	gallery.free()
	quit(0 if errors==0 else 1)
