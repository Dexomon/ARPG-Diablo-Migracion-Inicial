extends SceneTree
const Kit=preload("res://scripts/presentation_v2/interiors/interior_kit.gd")
var kit:=Kit.new()
func _initialize()->void: call_deferred("run")
func run()->void:
	var root3d:=Node3D.new()
	root.add_child(root3d)
	var camera:=Camera3D.new()
	root3d.add_child(camera)
	camera.position=Vector3(25,42,20)
	camera.look_at(Vector3(25,0,0))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=60
	camera.current=true
	var light:=DirectionalLight3D.new()
	root3d.add_child(light)
	light.rotation_degrees=Vector3(-65,-20,0)
	var biomes=["forest","ash","frost","citadel","abyss"]
	for i in range(5):
		var room:=Rect2(i*11,0,10,10)
		var entry:=Rect2(i*11+4,8,2,2)
		var route:=Rect2(i*11+4,0,2,10)
		var stage:=kit.build(biomes[i],"poi",room,[entry],[route],"standard",true)
		if stage!=null: root3d.add_child(stage)
