extends Node3D
const View:=preload("res://scripts/interior_entrance_view/view.gd")
const Catalog:=preload("res://scripts/interior_entrance_view/catalog.gd")
const World:=preload("res://scripts/world_core/world_catalog.gd")
func _ready()->void:
	var examples:Dictionary={}
	for zone in World.list_zones():
		for target in World.list_neighbors(zone.id):
			var gate:=World.get_gate(zone.id,target)
			var biome:=Catalog.biome_for_gate(gate)
			var spec:=Catalog.get_variant(gate,biome)
			if not spec.is_empty() and not examples.has(spec.id):
				examples[spec.id]={"gate":gate,"biome":biome}
	var i:=0
	for spec in Catalog.list_variants():
		var entry:Dictionary=examples[spec.id]
		var pos:=Vector3((i%5-2)*5.5,0,(floorf(i/5.0)-1)*5.5)
		var base:=MeshInstance3D.new()
		var mesh:=BoxMesh.new()
		mesh.size=Vector3(5.2,0.12,5.2)
		base.mesh=mesh
		base.position=pos-Vector3(0,0.06,0)
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color("#343437")
		base.material_override=mat
		add_child(base)
		var view:=View.new()
		add_child(view)
		view.build(entry.gate,entry.biome,5.0,pos)
		view.set_available(i%3==0,"level_required" if i%3==1 else "closed")
		var label:=Label3D.new()
		label.text=spec.id
		label.position=pos+Vector3(0,0.08,2.25)
		label.rotation.x=-PI/2
		label.font_size=40
		label.pixel_size=0.008
		add_child(label)
		i+=1
	var camera:=Camera3D.new()
	add_child(camera)
	camera.position=Vector3(0,32,25)
	camera.look_at(Vector3.ZERO)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=23
	camera.current=true
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-55,-35,0)
	add_child(light)
