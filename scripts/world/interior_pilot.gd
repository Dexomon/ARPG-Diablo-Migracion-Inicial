extends Node3D
const TradeSign = preload("res://scripts/ui/obsidian/trade_sign.gd")
## Authored rooms. The original validator and service catalog remain authoritative.
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Catalog = preload("res://scripts/interior_core/interior_catalog.gd")
const Generator = preload("res://scripts/interior_core/interior_generator.gd")
const Validator = preload("res://scripts/interior_core/interior_validator.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Combat = preload("res://scripts/combat.gd")
const District = preload("res://scripts/towns_c/district_art.gd")
const Plan = preload("res://scripts/towns_c/quarter_plan.gd")
const ROOMS := {
	"i0":preload("res://assets/edran_refuge_c/i0.glb"),
	"i1":preload("res://assets/edran_refuge_c/i1.glb"),
	"i2":preload("res://assets/edran_refuge_c/i2.glb"),
	"i3":preload("res://assets/edran_refuge_c/i3.glb")
}
const TILE := Plan.TILE
const CONTACT := 1.75
var layout: Dictionary = {}
var markers: Dictionary = {}
var exit_marker: Node3D

func configure(id: String, seed: int) -> bool:
	if not layout.is_empty(): return false
	if not ROOMS.has(id): return false
	var candidate := Generator.generate(id,seed,Plan.ROOMS[id])
	if not Validator.validate(candidate): return false
	layout = candidate
	return true

func position_for(cell: Dictionary) -> Vector3:
	return Vector3((float(cell.x)-(layout.width-1)*.5)*TILE,.1,(float(cell.y)-(layout.height-1)*.5)*TILE)

func _ready() -> void:
	if layout.is_empty(): return
	var w: float = layout.width*TILE
	var h: float = layout.height*TILE
	var room := District.new()
	room.name = "FurnishedRoom"
	add_child(room)
	room.install(ROOMS[layout.id],Plan.ROOMS[layout.id],w,h)
	for y in range(layout.height):
		for x in range(layout.width):
			if layout.tiles[y][x] == 1:
				var center := position_for({"x":x,"y":y})
				room.block(center+Vector3.UP*1.25,Vector3(TILE,2.7,TILE))
	# A gate behind the exit tile prevents falling off the physical floor.
	var exit_pos := position_for(layout.exit)
	room.block(exit_pos+Vector3(0,1.25,TILE*.48),Vector3(TILE,2.7,.22))
	exit_marker = _marker(exit_pos,"Regresar al Refugio",Color("#9adebe"))
	for s in layout.services:
		var marker := _marker(position_for(s),Campaign.npc(s.id).name,Color("#dcb478"))
		markers[s.id] = marker
		TradeSign.attach(marker,s.id,Vector3.UP*2.1,.98)
		var toward := exit_pos-marker.position
		Citizen.fixed(marker,s.id,Vector3.DOWN*.1,atan2(toward.x,toward.z))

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
