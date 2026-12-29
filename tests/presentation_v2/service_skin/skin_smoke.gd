extends SceneTree
const ServiceSkin=preload("res://scripts/presentation_v2/service_skin/service_skin.gd")
const Gallery=preload("res://tools/service_skin_v2/gallery.gd")
var failures:=0
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error(message)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var skin:=ServiceSkin.new()
	check(skin.warmup(),"resources")
	for id in skin.ICONS: check(skin.icon(id)!=null,id)
	check(skin.icon("unknown_fake")==null,"unknown")
	for preset in [Vector3(1280,720,1),Vector3(1920,1080,1.5)]:
		root.size=Vector2i(int(preset.x),int(preset.y))
		var g:=Gallery.new()
		g.scale_factor=preset.z
		root.add_child(g)
		await process_frame
		for i in range(5):
			g.show_page(i)
			await process_frame
			check(g.tabs.size()==g.PAGES[i][1].size(),"tabs")
			for b in g.tabs:
				check(b.custom_minimum_size.y>=44 and b.icon!=null,"control")
				b.grab_focus()
				check(b.has_focus(),"focus")
		var t:=skin.theme(preset.z)
		for state in ["normal","hover","pressed","disabled","focus"]:
			check(t.has_stylebox(state,"Button"),state)
		g.queue_free()
		await process_frame
	quit(0 if failures==0 else 1)
