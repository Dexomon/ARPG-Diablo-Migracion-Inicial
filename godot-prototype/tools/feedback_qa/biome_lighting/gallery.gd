extends Node3D
const Kit=preload("res://scripts/presentation_v2/biome_lighting/lighting.gd")
var kit:=Kit.new()
var current:Node3D
var env:WorldEnvironment
var label:Label
var index:=0
const BIOMES=["forest","ash","frost","citadel","abyss"]
func _ready()->void:
	env=WorldEnvironment.new()
	add_child(env)
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(9,10,12)
	cam.look_at(Vector3.ZERO)
	cam.current=true
	var layer:=CanvasLayer.new()
	add_child(layer)
	var next:=Button.new()
	next.text="Siguiente variante"
	layer.add_child(next)
	next.position=Vector2(12,12)
	next.pressed.connect(func(): index=(index+1)%45; _show_case())
	label=Label.new()
	layer.add_child(label)
	label.position=Vector2(12,58)
	_show_case()
func _show_case()->void:
	if is_instance_valid(current): current.free()
	current=Node3D.new()
	add_child(current)
	var biome:String=BIOMES[floori(float(index)/9)]
	var variant:String=Kit.VARIANTS[floori(float(index%9)/3)]
	var profile:String=Kit.PROFILES[index%3]
	label.text=biome+" / "+variant+" / "+profile
	env.environment=kit.environment(biome,variant,profile)
	var d:=kit.describe(biome,variant,profile)
	var anchors:Array=[]
	for i in range(int(d.localLights)): anchors.append(Vector3(i*3-1.5,2,1))
	current.add_child(kit.build_lights(biome,variant,profile,anchors))
	for i in range(4):
		var mesh:=BoxMesh.new()
		mesh.size=Vector3(2,0.25 if i==0 else 1.4,2)
		var node:=MeshInstance3D.new()
		node.mesh=mesh
		node.position=Vector3((i-1.5)*2.4,mesh.size.y*.5,0)
		node.material_override=kit.terrain(biome,["ground","wall","path","water"][i],profile).get("material")
		current.add_child(node)
