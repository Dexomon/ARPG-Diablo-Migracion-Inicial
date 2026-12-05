extends Node3D
## Decorative threshold only. The arrival cell and travel authority stay with A.
const Catalog:=preload("res://scripts/interior_entrance_view/catalog.gd")
const Styles:=preload("res://scripts/world_presentation_core/biome_style.gd")
const STATUS_COLORS:={"accessible":Color("#80d8a7"),"closed":Color("#b85c59"),"level_required":Color("#e8c16a")}
const STATUS_TEXT:={"accessible":"Acceso disponible","closed":"Cerrado","level_required":"Nivel insuficiente"}
var _content:Node3D
var _meshes:Dictionary={}
var _materials:Dictionary={}
var _status_material:StandardMaterial3D
var _status_label:Label3D
var _report:Dictionary={}
var _tile:=0.0

func build(gate:Dictionary,biome:String,tile_size:float,position:Vector3)->bool:
	if not is_finite(tile_size) or tile_size<0.5 or tile_size>16 or not position.is_finite() or position.length()>100000:
		return false
	var variant:=Catalog.get_variant(gate,biome)
	if variant.is_empty():
		return false
	clear()
	_tile=tile_size
	_content=Node3D.new()
	_content.name="ThresholdVisual"
	_content.position=position
	add_child(_content)
	var stone:=Color(Styles.get_style(biome).wallColor).lightened(0.19)
	var accent:=Color(variant.accent)
	for side in [-1.0,1.0]:
		var x:float=side*0.34
		# Central corridor |x| < 0.20 tile remains empty for every motif.
		_piece("box",Vector3(x,0.026,0),Vector3(0.25,0.052,0.29),stone)
		match variant.motif:
			"boulder","root","ice":
				var shape:="crystal" if variant.motif=="ice" else "rock"
				_piece(shape,Vector3(x,0.14,0),Vector3(0.20,0.23,0.23),stone)
				_piece(shape,Vector3(x,0.25,0.025),Vector3(0.13,0.16,0.14),accent)
				if variant.motif=="root":
					_piece("cylinder",Vector3(x,0.13,-0.10),Vector3(0.08,0.21,0.08),accent)
			"beam","rail","door":
				_piece("box",Vector3(x,0.17,0),Vector3(0.11,0.28,0.15),accent)
				_piece("box",Vector3(x,0.30,0),Vector3(0.23,0.06,0.18),stone)
				if variant.motif=="rail":
					_piece("box",Vector3(x,0.07,-0.18),Vector3(0.055,0.025,0.18),accent)
				if variant.motif=="door":
					_piece("box",Vector3(x,0.195,-0.085),Vector3(0.15,0.12,0.02),stone)
			"roof","snowroof":
				_piece("box",Vector3(x,0.16,0),Vector3(0.16,0.22,0.19),accent)
				_piece("roof",Vector3(x,0.30,0),Vector3(0.24,0.12,0.24),stone if variant.motif=="roof" else accent.lightened(0.45))
			"steps":
				for i in range(3):
					_piece("box",Vector3(x,0.06+0.04*i,-0.12+0.09*i),Vector3(0.22,0.08+0.08*i,0.09),accent)
			"column","broken":
				var high:=0.29 if side<0 or variant.motif=="column" else 0.17
				_piece("cylinder",Vector3(x,high/2+0.045,0),Vector3(0.16,high,0.16),stone)
				_piece("box",Vector3(x,high+0.045,0),Vector3(0.21,0.045,0.21),accent)
			"fang","obsidian":
				_piece("crystal",Vector3(x,0.19,0),Vector3(0.18,0.30,0.19),stone)
				_piece("crystal",Vector3(x,0.13,-0.14),Vector3(0.11,0.17,0.12),accent)
				if variant.motif=="obsidian":
					_piece("crystal",Vector3(x,0.24,0.12),Vector3(0.09,0.22,0.09),accent)
			"trail":
				_piece("rock",Vector3(x,0.12,0),Vector3(0.20,0.15,0.21),accent)
				_piece("box",Vector3(x,0.22,0),Vector3(0.13,0.055,0.14),stone)
			"lantern":
				_piece("cylinder",Vector3(x,0.13,0),Vector3(0.09,0.22,0.09),stone)
				_piece("box",Vector3(x,0.255,0),Vector3(0.15,0.12,0.15),accent)
	# Shared explicit state indicator; no lock/keys or travel logic.
	_status_material=StandardMaterial3D.new()
	_status_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for side in [-1.0,1.0]:
		var indicator:=_piece("box",Vector3(side*0.34,0.065,0.19),Vector3(0.16,0.035,0.055),accent)
		indicator.material_override=_status_material
	_status_label=Label3D.new()
	_status_label.position=Vector3(0.34,0.41,-0.08)*_tile
	_status_label.font_size=48
	_status_label.pixel_size=_tile*0.0005
	_status_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_status_label.no_depth_test=false
	_content.add_child(_status_label)
	_report={"gateId":gate.id,"variantId":variant.id,"biome":biome,"kind":variant.kind,"position":position,"tileSize":tile_size}
	set_available(false,"closed")
	return true

func _piece(shape:String,at:Vector3,dimensions:Vector3,color:Color)->MeshInstance3D:
	if not _meshes.has(shape):
		var mesh:PrimitiveMesh
		match shape:
			"rock":
				var rock:=SphereMesh.new()
				rock.radius=0.5
				rock.height=1
				rock.radial_segments=5
				rock.rings=3
				mesh=rock
			"crystal","cylinder":
				var cylinder:=CylinderMesh.new()
				cylinder.top_radius=0.0 if shape=="crystal" else 0.5
				cylinder.bottom_radius=0.5
				cylinder.height=1
				cylinder.radial_segments=5 if shape=="crystal" else 8
				mesh=cylinder
			"roof":
				mesh=PrismMesh.new()
			_:
				mesh=BoxMesh.new()
		_meshes[shape]=mesh
	var key:=color.to_html()
	if not _materials.has(key):
		var material:=StandardMaterial3D.new()
		material.albedo_color=color
		material.roughness=0.9
		_materials[key]=material
	var node:=MeshInstance3D.new()
	node.mesh=_meshes[shape]
	node.material_override=_materials[key]
	node.position=at*_tile
	node.scale=dimensions*_tile
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(node)
	return node

func set_available(allowed:bool,reason:String)->void:
	if _report.is_empty():
		return
	var status:="accessible" if allowed else ("level_required" if reason=="level_required" else "closed")
	_status_material.albedo_color=STATUS_COLORS[status]
	_status_label.modulate=STATUS_COLORS[status]
	_status_label.text=STATUS_TEXT[status]
	_report.allowed=allowed
	_report.reason=status

func clear()->void:
	if is_instance_valid(_content):
		remove_child(_content)
		_content.free()
	_content=null
	_status_label=null
	_status_material=null
	_meshes.clear()
	_materials.clear()
	_report.clear()
	_tile=0.0

func inspection()->Dictionary:
	return _report.duplicate(true)
