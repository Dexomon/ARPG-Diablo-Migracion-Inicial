extends SceneTree
const Kit=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
var kit:=Kit.new()
func _initialize()->void: call_deferred("run")
func run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,15,13)
	camera.look_at(Vector3.ZERO)
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-55,-30,0)
	for x in range(5):
		for z in range(8):
			var b:String=["forest","ash","frost","citadel","abyss"][x]
			var s:String=["ground","wall","path","water"][z/2]
			var v:="base" if z%2==0 else "weathered"
			var row:=kit.resolve(b,s,v)
			if row.is_empty(): continue
			var mesh:=PlaneMesh.new()
			mesh.size=Vector2(1.7,1.7)
			var n:=MeshInstance3D.new()
			n.mesh=mesh
			n.material_override=row.material
			stage.add_child(n)
			n.position=Vector3((x-2)*2,0,(z-3.5)*2)
