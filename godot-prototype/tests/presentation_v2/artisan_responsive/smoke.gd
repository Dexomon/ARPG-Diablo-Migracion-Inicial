extends SceneTree
const View=preload("res://scripts/presentation_v2/artisan_responsive/artisan_gallery.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var f:=_fixture()
	var failed:=0
	for size in [Vector2(1112,632),Vector2(1280,720)]:
		for preset in ["standard","large_text","high_contrast"]:
			v.size=size
			v.preset(preset)
			if not v.configure(f): failed+=1
			v.choose("Herrería")
			if not v.select("forge/arma"): failed+=1
			v.choose("Joyería")
			if not v.select("jewel/insert"): failed+=1
			await process_frame
			await process_frame
			var d:=v.inspection()
			if d.rows!=4 or not d.footerDisabled or not d.rect.grow(1).encloses(d.footer) or not d.rect.grow(1).encloses(d.detail): failed+=1
	if v.configure(f.merged({"confirmed":false},true)): failed+=1
	v.clear()
	v.free()
	print("ARTISAN_RESPONSIVE failed=",failed)
	quit(0 if failed==0 else 1)
func _fixture()->Dictionary:
	var f:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_artisan_responsive_v2/fixture.json"))
	f.revision=int(f.revision)
	for r in f.recipes:
		for m in r.materials:
			m.required=int(m.required)
			if m.owned!=null: m.owned=int(m.owned)
		if r.has("target"): r.target.index=int(r.target.index)
	return f
