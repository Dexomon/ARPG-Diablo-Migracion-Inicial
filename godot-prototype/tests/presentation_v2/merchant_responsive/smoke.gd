extends SceneTree
const Gallery=preload("res://scripts/presentation_v2/merchant_responsive/responsive_gallery.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var g:=Gallery.new()
	root.add_child(g)
	var failed:=0
	for size in [Vector2(960,540),Vector2(1112,632),Vector2(1280,720),Vector2(1920,1080)]:
		for preset in ["standard","large_text","high_contrast"]:
			g.preset(preset)
			g.size=size
			g.choose(1,0)
			g.select("fixture/sell/59")
			await process_frame
			await process_frame
			var d:=g.inspection()
			if d.offers!=60 or d.selection!="fixture/sell/59" or not d.footerDisabled: failed+=1
			var area:=g.get_global_rect()
			if not area.grow(1).encloses(d.left) or not area.grow(1).encloses(d.right) or not area.grow(1).encloses(d.footer): failed+=1
			if g.size.x>size.x+1 or g.size.y>size.y+1 or d.left.end.y>d.footer.position.y+1 or d.right.end.y>d.footer.position.y+1: failed+=1
			g.choose(2,0)
			if g.inspection().offers!=7: failed+=1
			g.choose(0,1)
			if g.inspection().offers!=3: failed+=1
	g.free()
	print("MERCHANT_RESPONSIVE failed=",failed)
	quit(0 if failed==0 else 1)
