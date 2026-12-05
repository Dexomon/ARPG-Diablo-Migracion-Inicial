extends Node3D
const Catalog:=preload("catalog.gd")
const Profiles:=preload("profiles.gd")
const Styles:=preload("res://scripts/world_presentation_core/biome_style.gd")
var _content:Node3D
var _meshes:Dictionary={}
var _materials:Dictionary={}
var _bounds:Array[AABB]=[]
var _report:Dictionary={}
var _tile:float
var _w:float
var _h:float
func build(room:Dictionary,tile_size:float,origin:Vector3)->bool:
	if not Catalog.validate(room) or not is_finite(tile_size) or tile_size<0.5 or tile_size>16 or not origin.is_finite() or origin.length()>100000: return false
	clear()
	_tile=tile_size;_w=room.width*tile_size;_h=room.height*tile_size
	_content=Node3D.new();_content.position=origin;add_child(_content)
	var style:=Styles.get_style(room.biome)
	var stone:=Color(style.wallColor).lightened(0.2)
	var wood:=Color("#745038").lerp(stone,0.28)
	var metal:=Color(style.ambientColor)
	# Four decorated bays; two crossing corridors of width one cell remain clear.
	for sx in [-1.0,1.0]:
		for sz in [-1.0,1.0]:
			var p:=Vector3(_w*0.5+sx*(_w*0.5-_tile*0.55),0,_h*0.5+sz*(_h*0.5-_tile*0.65))
			_piece("wall",p,Vector3(0.78,0.51,0.15),stone)
			_piece("column",p+Vector3(0,0,sz*-0.33*_tile),Vector3(0.19,0.68,0.19),stone)
			# Distinct profiles rather than stacked primitive meshes.
			match room.kind:
				"refuge","inn":
					_piece("table" if room.kind=="inn" else "plank",p+Vector3(0,0,sz*-0.50*_tile),Vector3(0.66,0.20,0.25),wood)
					_piece("vessel",p+Vector3(sx*-0.20*_tile,0,sz*-0.68*_tile),Vector3(0.22,0.28,0.22),metal)
				"dwelling","workshop":
					_piece("shelf" if room.kind=="dwelling" else "anvil",p+Vector3(0,0,sz*-0.50*_tile),Vector3(0.58,0.48,0.27),wood)
					_piece("vessel",p+Vector3(sx*-0.30*_tile,0,sz*-0.50*_tile),Vector3(0.16,0.18,0.16),metal)
				"temple","crypt","fortress":
					_piece("arch",p+Vector3(0,0,sz*-0.25*_tile),Vector3(0.70,0.70,0.19),metal)
					_piece("chest" if room.kind=="crypt" else ("vessel" if room.kind=="temple" else "column"),p+Vector3(sx*-0.28*_tile,0,sz*-0.59*_tile),Vector3(0.22,0.32,0.22),stone)
				"cave","mine":
					_piece("rock" if room.kind=="cave" else "gable",p+Vector3(0,0,sz*-0.50*_tile),Vector3(0.65,0.55,0.42),stone)
					_piece("vessel",p+Vector3(sx*-0.21*_tile,0,sz*-0.69*_tile),Vector3(0.16,0.32,0.16),metal)
				"camp":
					_piece("gable",p+Vector3(0,0,sz*-0.46*_tile),Vector3(0.79,0.45,0.40),wood)
					_piece("vessel",p+Vector3(sx*-0.25*_tile,0,sz*-0.68*_tile),Vector3(0.20,0.24,0.20),metal)
			if sx==sz:
				var light:=OmniLight3D.new()
				light.position=p+Vector3(0,_tile*0.6,0)
				light.light_color=metal
				light.light_energy=0.55
				light.omni_range=_tile*2
				light.shadow_enabled=false
				_content.add_child(light)
	_report={"room":room.duplicate(true),"origin":origin,"tileSize":tile_size,"meshCount":_bounds.size(),"lights":2,"bounds":_bounds.duplicate(),"triangles":_triangle_count()}
	return true
func _piece(kind:String,pos:Vector3,size_:Vector3,color:Color)->void:
	if not _meshes.has(kind): _meshes[kind]=Profiles.profile(kind)
	var key:=color.to_html()
	if not _materials.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=color;m.roughness=0.88;m.cull_mode=BaseMaterial3D.CULL_DISABLED
		_materials[key]=m
	var n:=MeshInstance3D.new()
	n.mesh=_meshes[kind];n.material_override=_materials[key]
	n.position=pos;n.scale=size_*_tile
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(n)
	_bounds.append(n.transform*n.mesh.get_aabb())
func _triangle_count()->int:
	var count:=0
	for n in _content.get_children():
		if n is MeshInstance3D:
			count+=n.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()/3
	return count
func inspection()->Dictionary:
	return _report.duplicate(true)
func clear()->void:
	if is_instance_valid(_content):
		remove_child(_content);_content.free()
	_content=null;_meshes.clear();_materials.clear();_bounds.clear();_report.clear()
