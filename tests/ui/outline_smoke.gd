extends SceneTree
const Visual = preload("res://scripts/visual.gd")
func _initialize() -> void:
	var visual = Visual.new()
	root.add_child(visual)
	visual.setup("",Color.WHITE,.35,1.6)
	var material := StandardMaterial3D.new()
	visual.fallback.material_overlay=material
	visual.set_selected(true)
	var ok:bool=visual.fallback.material_overlay is ShaderMaterial
	visual.set_selected(false)
	ok=ok and visual.fallback.material_overlay==material
	visual.set_selected(true)
	visual.set_selected(true)
	visual.set_selected(false)
	ok=ok and visual.fallback.material_overlay==material
	print("OUTLINE: ", "OK" if ok else "FAIL")
	quit(0 if ok else 1)
