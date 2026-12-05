extends Node3D
## Safe service rooms from the immutable B layout. No economic authority.
const Catalog = preload("res://scripts/interior_core/interior_catalog.gd")
const Generator = preload("res://scripts/interior_core/interior_generator.gd")
const Validator = preload("res://scripts/interior_core/interior_validator.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Combat = preload("res://scripts/combat.gd")
const TILE := 2.4
const CONTACT := 1.75
var layout: Dictionary = {}
var markers: Dictionary = {}
var exit_marker: Node3D

func configure(id: String, seed: int) -> bool:
	if not layout.is_empty(): return false
	var candidate := Generator.generate(id,seed)
	if not Validator.validate(candidate): return false
	layout = candidate
	return true

func position_for(cell: Dictionary) -> Vector3:
	return Vector3((float(cell.x)-(layout.width-1)*.5)*TILE,.1,(float(cell.y)-(layout.height-1)*.5)*TILE)

func _ready() -> void:
	if layout.is_empty(): return
	var w: float = layout.width*TILE
	var h: float = layout.height*TILE
	_box(self,Vector3(0,-.2,0),Vector3(w,.4,h),Color("#484039"),true)
	for y in range(layout.height):
		for x in range(layout.width):
			if layout.tiles[y][x] == 1:
				_box(self,position_for({"x":x,"y":y})+Vector3(0,1.35,0),Vector3(TILE,2.7,TILE),Color("#62584d"),true)
	# A gate behind the exit tile prevents falling off the physical floor.
	var exit_pos := position_for(layout.exit)
	_box(self,exit_pos+Vector3(0,1.35,TILE*.48),Vector3(TILE,2.7,.25),Color("#62584d"),true)
	exit_marker = _marker(exit_pos,"Regresar al Refugio",Color("#9adebe"))
	for s in layout.services:
		var marker := _marker(position_for(s),Campaign.npc(s.id).name,Color("#dcb478"))
		markers[s.id] = marker
		# Original stylized standing figure, no collider: preserve B's navigation.
		var cloak := CylinderMesh.new()
		cloak.top_radius=.22
		cloak.bottom_radius=.43
		cloak.height=1.2
		_mesh(marker,cloak,Vector3(0,.65,0),Color("#675146"))
		var head := SphereMesh.new()
		head.radius=.23
		head.height=.46
		_mesh(marker,head,Vector3(0,1.49,0),Color("#c5a68a"))
	for p in layout.props:
		var color := Color("#836b50") if p.kind in ["table","bench","shelf","rack","crate","counter","board"] else Color("#72665f")
		var height := .15 if p.kind == "rug" else .65
		_box(self,position_for(p)+Vector3(0,height*.5,0),Vector3(.95,height,.95),color,false)

func _marker(pos: Vector3, caption: String, color: Color) -> Node3D:
	var node := Node3D.new()
	node.position=pos
	add_child(node)
	var ring := TorusMesh.new()
	ring.inner_radius=.66
	ring.outer_radius=.8
	_mesh(node,ring,Vector3(0,.04,0),color)
	var label := Label3D.new()
	label.text=caption+" · E"
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=30
	label.outline_size=8
	label.pixel_size=.008
	label.position=Vector3(0,2.1,0)
	node.add_child(label)
	return node

func nearby(actor: Node3D) -> String:
	if not is_instance_valid(actor) or not is_instance_valid(exit_marker): return ""
	var best := CONTACT
	var result := ""
	var candidates := markers.duplicate()
	candidates["town"]=exit_marker
	for id in candidates:
		var marker: Node3D = candidates[id]
		var distance := actor.global_position.distance_to(marker.global_position)
		if distance <= best and Combat.clear_path(actor,marker):
			best=distance
			result=id
	return result

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.mesh=mesh
	visual.position=pos
	var material := StandardMaterial3D.new()
	material.albedo_color=color
	material.roughness=.85
	visual.material_override=material
	parent.add_child(visual)
	return visual

func _box(parent: Node3D,pos: Vector3,size: Vector3,color: Color,solid: bool) -> void:
	var mesh := BoxMesh.new()
	mesh.size=size
	if not solid:
		_mesh(parent,mesh,pos,color)
		return
	var body := StaticBody3D.new()
	body.position=pos
	body.collision_layer=1
	body.collision_mask=0
	parent.add_child(body)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size=size
	collider.shape=shape
	body.add_child(collider)
	_mesh(body,mesh,Vector3.ZERO,color)
