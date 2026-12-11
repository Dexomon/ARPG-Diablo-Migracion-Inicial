extends RefCounted
## Original decorative establishments; old 023D models remain unchanged.
const Catalog=preload("res://scripts/presentation_v2/loot_services/presentation_catalog.gd")
const Old=preload("res://scripts/presentation_v2/services/service_station.gd")
const Signs=preload("res://scripts/presentation_v2/services/service_sign.gd")
const Materials=preload("res://scripts/world_texture_presentation/world_materials.gd")
var _catalog:=Catalog.new()
var _old:=Old.new()
var _signs:=Signs.new()
var _materials:=Materials.new()
func _box(root:Node3D,name_:String,size:Vector3,position:Vector3,material:Material)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=name_
	var mesh:=BoxMesh.new()
	mesh.size=size
	node.mesh=mesh
	node.material_override=material
	node.position=position
	root.add_child(node)
	return node
func _gem(root:Node3D,pos:Vector3,color:Color)->void:
	var node:=MeshInstance3D.new()
	var mesh:=SphereMesh.new()
	mesh.radius=0.17
	mesh.height=0.34
	mesh.radial_segments=6
	mesh.rings=3
	node.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=0.28
	mat.metallic=0.2
	node.material_override=mat
	node.position=pos
	root.add_child(node)
func _mat(color:String,metallic:float=0.0)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=0.8
	mat.metallic=metallic
	return mat
func build(key:String,biome:String,reduced:bool=false)->Node3D:
	var row:=_catalog.service(key,biome)
	if row.is_empty(): return null
	var node:=_old.build(row.serviceId,biome,reduced) if key in ["smith","merchant"] else Node3D.new()
	if node==null: return null
	node.name="ServiceDecorV2"
	var wood:Material=_materials.resolve("wood",biome,not reduced).material
	var stone:Material=_materials.resolve("stone",biome,not reduced).material
	var bronze:=_mat("#b79b63",0.55)
	var cloth:=_mat("#4b5965")
	var parchment:=_mat("#d2be94")
	match key:
		"smith":
			_box(node,"StorageCrate",Vector3(0.48,0.52,0.48),Vector3(1.75,0.26,-1.15),wood)
			_box(node,"DecorativeMetalBundle",Vector3(0.34,0.13,0.34),Vector3(1.75,0.59,-1.15),bronze)
		"merchant":
			_box(node,"ClothBundle",Vector3(0.50,0.18,0.36),Vector3(0.85,1.55,0.35),cloth)
			_box(node,"SmallParcel",Vector3(0.34,0.18,0.32),Vector3(-0.85,1.55,0.35),parchment)
		"jeweler":
			_box(node,"StonePedestal",Vector3(2.5,0.22,1.35),Vector3(0,0.11,-0.45),stone)
			for x in [-1.0,1.0]: _box(node,"DisplaySupport",Vector3(0.22,0.92,0.65),Vector3(x,0.68,-0.45),wood)
			_box(node,"DisplayCounter",Vector3(2.5,0.16,1.0),Vector3(0,1.14,-0.45),wood)
			_box(node,"VelvetTray",Vector3(1.8,0.06,0.68),Vector3(0,1.25,-0.45),cloth)
			for i in range(3): _gem(node,Vector3((i-1)*0.52,1.46,-0.45),[Color("#7cb5c6"),Color("#ad91d1"),Color("#b1d49a")][i])
			_box(node,"BackShelf",Vector3(2.3,0.12,0.36),Vector3(0,1.85,-1.05),wood)
		"stash":
			_box(node,"StoneBase",Vector3(2.25,0.24,1.55),Vector3(0,0.12,0),stone)
			_box(node,"ChestBody",Vector3(1.95,0.85,1.3),Vector3(0,0.665,0),wood)
			_box(node,"ClosedLid",Vector3(2.04,0.25,1.38),Vector3(0,1.215,0),wood)
			for x in [-0.72,0.72]:
				_box(node,"BronzeBand",Vector3(0.12,0.86,0.07),Vector3(x,0.67,0.68),bronze)
				_box(node,"TopBand",Vector3(0.12,0.055,1.42),Vector3(x,1.37,0),bronze)
			_box(node,"LatchPlate",Vector3(0.27,0.36,0.08),Vector3(0,1.03,0.71),bronze)
			var sprite:=Sprite3D.new()
			var path:=Catalog.ROOT+"stash.svg"
			sprite.texture=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
			sprite.pixel_size=0.012
			sprite.position=Vector3(0,1.83,0.05)
			sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			node.add_child(sprite)
			var label:=Label3D.new()
			label.text="Alijo"
			label.font_size=36
			label.pixel_size=0.007
			label.outline_size=8
			label.position=Vector3(0,2.28,0)
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			node.add_child(label)
		"board":
			for x in [-1.05,1.05]: _box(node,"BoardPost",Vector3(0.2,2.2,0.22),Vector3(x,1.1,-0.7),wood)
			_box(node,"Board",Vector3(2.4,1.42,0.14),Vector3(0,1.65,-0.7),wood)
			_box(node,"TopTrim",Vector3(2.55,0.18,0.26),Vector3(0,2.43,-0.7),bronze)
			for i in range(3):
				var notice:=_box(node,"BlankNotice",Vector3(0.49,0.68,0.035),Vector3((i-1)*0.7,1.67,-0.606),parchment)
				notice.rotation.z=float(i-1)*0.09
	if key in ["jeweler","board"]:
		var sign:=_signs.build(row.serviceId,biome,reduced)
		if sign!=null:
			sign.position=Vector3(0,0,1.35)
			node.add_child(sign)
	node.set_meta("visualKey",key)
	node.set_meta("serviceId",row.serviceId)
	node.set_meta("decorativeOnly",true)
	return node
func clear()->void:
	_old.clear()
	_signs.clear()
	_materials.clear()
