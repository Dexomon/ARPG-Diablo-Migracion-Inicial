extends SceneTree
# Run only on a disposable project with forest_ground.png and old import data absent.
const Kit=preload("res://scripts/world_texture_presentation/world_materials.gd")
const Demo=preload("res://scenes/qa/world_texture_demo.tscn")
func _initialize()->void: call_deferred("run")
func run()->void:
	var kit:=Kit.new()
	var r:=kit.resolve("ground","forest")
	var checks:Array[bool]=[
		not ResourceLoader.exists(Kit.ROOT+"forest_ground.png"), r.available, not r.textured,
		r.reason=="missing_texture",r.material.albedo_texture==null,r.material.albedo_color==Color(r.fallback),
		kit.resolve("ground","forest").material==r.material,
		kit.resolve("ground","ash").textured]
	var demo:=Demo.instantiate()
	root.add_child(demo)
	await process_frame
	checks.append(not demo.inspection().samples.ground.textured and demo.inspection().samples.bark.textured)
	checks.append(demo.select_biome("frost") and demo.inspection().samples.ground.textured)
	demo.free()
	kit.clear()
	checks.append(kit.inspection().textures==0)
	print("WORLD_TEXTURE_MISSING ",checks.count(true),"/",checks.size())
	quit(0 if checks.all(func(x):return x) else 1)
