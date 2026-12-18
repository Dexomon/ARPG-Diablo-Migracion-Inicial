extends "res://scripts/world/dungeon_view.gd"
## Canonical World V2 physical projection. Never passes V2 through the V1 validator.
const Adapter=preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const HubProjection=preload("res://scripts/integration/world_v2_hub_projection.gd")
const Styles=preload("res://scripts/world_presentation_core/biome_style.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Scenery=preload("res://scripts/integration/world_v2_scenery.gd")
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
var _landscape: Landscape
const Roadside = preload("res://scripts/roadside_c/encounters.gd")
var encounters: Roadside
var _scenery_raw:Dictionary={}
var _scenery_stats:Dictionary={"props":0,"surfaces":0,"batches":0}
var scenery_enabled:=true
var tile_size:=6.0
var _origin:=Vector3.ZERO
var _projection:Dictionary={}
var _walls:Array[Rect2i]=[]
var _wall_tiles:=0
var _markers:Node3D
var _built:=false

func configure(_old:Dictionary)->bool:
	# Deliberately reject the inherited entry point.
	return false

func configure_v2(raw:Dictionary,from_zone:String="")->bool:
	if is_inside_tree() or not _layout.is_empty():return false
	var p:=HubProjection.project(raw,from_zone) if not World.get_hub(str(raw.get("zoneId",""))).is_empty() else Adapter.project(raw,from_zone)
	if not p.get("ok",false) or p.get("runtimeEnabled",true):return false
	if Styles.get_style(p.layout.paletteId).is_empty():return false
	_projection=p
	_layout=p.layout
	if scenery_enabled and not p.get("safeHub",false):_scenery_raw=raw.duplicate(true)
	tile_size=float(p.tileSize)
	_origin=Vector3(p.origin.x,p.origin.y,p.origin.z)
	return true

# Merge horizontal runs vertically only when their exact x span is identical.
# Every covered cell is a wall; no artificial collision across floor tiles.
static func wall_rectangles(tiles:Array,width:int,height:int)->Array[Rect2i]:
	var out:Array[Rect2i]=[]
	var active:Dictionary={}
	for y in range(height):
		var next:Dictionary={}
		var x:=0
		while x<width:
			if tiles[y][x]==0:
				x+=1
				continue
			var start:=x
			while x<width and tiles[y][x]==1:x+=1
			var key:=Vector2i(start,x-start)
			var rect:Rect2i=active.get(key,Rect2i(start,y,x-start,0))
			rect.size.y+=1
			next[key]=rect
		for key in active:
			if not next.has(key):out.append(active[key])
		active=next
	for key in active:out.append(active[key])
	return out

func _ready()->void:
	if _layout.is_empty():return
	var style:=Styles.get_style(_layout.paletteId)
	var width:int=_layout.width
	var height:int=_layout.height
	var center:=_origin+Vector3(width*tile_size*.5,-.25,height*tile_size*.5)
	_box(center,Vector3(width*tile_size,.5,height*tile_size),Color(style.groundColor))
	if scenery_enabled and Landscape.supports(_layout.zoneId):
		_landscape = Landscape.new()
		_landscape.prepare_expedition(_projection)
		var floor_mesh := get_child(get_child_count()-1).get_child(1) as MeshInstance3D
		floor_mesh.material_override = _landscape.ground
		add_child(_landscape)
	_walls=wall_rectangles(_layout.tiles,width,height)
	var mesh: MultiMesh
	if _landscape == null or _projection.get("safeHub",false):
		var wall_mesh:=BoxMesh.new()
		wall_mesh.size=Vector3.ONE
		mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=wall_mesh
		mesh.instance_count=_walls.size()
	for i in range(_walls.size()):
		var rect:=_walls[i]
		var pos:=_origin+Vector3((rect.position.x+rect.size.x*.5)*tile_size,1.0,(rect.position.y+rect.size.y*.5)*tile_size)
		var size:=Vector3(rect.size.x*tile_size,2.0,rect.size.y*tile_size)
		var body:=StaticBody3D.new()
		body.position=pos
		body.collision_layer=1
		body.collision_mask=0
		var shape:=CollisionShape3D.new()
		var box:=BoxShape3D.new()
		box.size=size
		shape.shape=box
		body.add_child(shape)
		add_child(body)
		if mesh!=null: mesh.set_instance_transform(i,Transform3D(Basis.from_scale(size),pos))
		_wall_tiles+=rect.size.x*rect.size.y
		wall_bodies+=1
	if mesh!=null:
		var walls:=MultiMeshInstance3D.new()
		walls.multimesh=mesh
		var material:=StandardMaterial3D.new()
		material.albedo_color=Color(style.wallColor)
		material.roughness=.9
		walls.material_override = _landscape.walls if _landscape != null else material
		add_child(walls)
	_markers=Node3D.new()
	_markers.name="WorldV2Markers"
	add_child(_markers)
	for gate in _layout.gates:
		var region:=World.get_region(gate.toZone)
		var hub:=World.get_hub(gate.toZone)
		var name_text:=str(region.get("name",hub.get("name",gate.toZone)))
		var external:=region.is_empty() and hub.is_empty()
		_marker(gate,Color("#777b85") if external else Color("#83c4b0"),"Frontera no disponible · "+name_text if external else "Puerta · "+name_text)
	_marker(_projection.waypoint,Color("#77b9ec"),"Piedra de tránsito")
	for site in _projection.sitePlacements:
		_marker(site,Color("#d5b07a"),str(site.kind))
	if _projection.get("safeHub",false):
		for sector in _projection.sectors:
			_marker(sector,Color("#c9c4a1"),str(sector.name))
	_build_pack_preview()
	_build_scenery()
	_built=true

func paint_service_paths(destinations: Dictionary, reserved: Dictionary) -> void:
	if _landscape != null:
		_landscape.service_paths(_projection,destinations,reserved)

func _build_scenery()->void:
	var plan := {}
	if not _scenery_raw.is_empty():
		plan = Scenery.plan(_scenery_raw,_projection)
		_scenery_raw.clear()
	if _landscape != null:
		_landscape.populate_expedition(_projection,plan)
		encounters = _landscape.encounters
	if plan.is_empty():return
	var art:=Scenery.build(plan)
	if art==null:return
	art.name="WorldV2Scenery"
	add_child(art)
	_scenery_stats={"props":plan.props.size(),"surfaces":plan.surfaces.size(),"batches":art.get_child_count()}

func scenery_inspection()->Dictionary:return _scenery_stats.duplicate(true)

func _marker(point:Dictionary,color:Color,caption:String)->void:
	var ring:=TorusMesh.new()
	ring.inner_radius=.75
	ring.outer_radius=1.0
	var instance:=MeshInstance3D.new()
	instance.mesh=ring
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.emission_enabled=true
	mat.emission=color
	instance.material_override=mat
	instance.position=position_for(point)
	_markers.add_child(instance)
	var label:=Label3D.new()
	label.position=instance.position+Vector3(0,1.4,0)
	label.text=caption
	label.font_size=28
	label.pixel_size=.008
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate=color
	_markers.add_child(label)

# Diagnostics only. One batched mesh with candidate positions, not live enemies.
func _build_pack_preview()->void:
	if _projection.members.is_empty():return
	var dot:=CylinderMesh.new()
	dot.top_radius=.38
	dot.bottom_radius=.38
	dot.height=.22
	dot.radial_segments=6
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=dot
	mm.instance_count=_projection.members.size()
	for i in range(_projection.members.size()):
		var row:Dictionary=_projection.members[i]
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,position_for(row)+Vector3(0,.12,0)))
		mm.set_instance_color(i,Color("#dfb6ff") if row.archetype=="jefe" else Color("#e58f77") if row.archetype=="élite" else Color("#b8b0a2"))
	var inst:=MultiMeshInstance3D.new()
	inst.multimesh=mm
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	inst.material_override=mat
	add_child(inst)
	inst.name="CandidateMemberMarkers"

func set_member_preview(enabled:bool)->void:
	var markers:=get_node_or_null("CandidateMemberMarkers") as MultiMeshInstance3D
	if markers!=null:markers.visible=enabled

func tile_center(cell:Vector2i)->Vector3:
	return _origin+Vector3((cell.x+.5)*tile_size,0,(cell.y+.5)*tile_size)

func cell_at(pos:Vector3)->Vector2i:
	var local:=pos-_origin
	return Vector2i(floori(local.x/tile_size),floori(local.z/tile_size))

func dimensions_m()->Vector2:
	return Vector2(_layout.get("width",0),_layout.get("height",0))*tile_size

func arrival_position()->Vector3:
	return position_for(_projection.arrival) if not _projection.is_empty() else Vector3.ZERO

func projection_snapshot()->Dictionary:
	return _projection.duplicate(true)

func context()->Dictionary:
	if _layout.is_empty():return {}
	return {"zoneId":_layout.zoneId,"seed":_layout.seed,"level":_layout.level,"difficultyIndex":_layout.difficultyIndex}

func gate_near(position:Vector3)->Dictionary:
	if not _built or not position.is_finite():return {}
	var nearest:Dictionary={}
	var distance:=1.8*1.8
	for gate in _layout.gates:
		var delta:=position-position_for(gate)
		if absf(delta.y)>2.0:continue
		delta.y=0.0
		var d:=delta.length_squared()
		if d<=distance:
			distance=d
			nearest=gate
	return nearest.duplicate(true)

func inspection()->Dictionary:
	return {"built":_built,"wallRects":wall_bodies,"wallTiles":_wall_tiles,"candidateMembers":_projection.get("members",[]).size(),"gates":_layout.get("gates",[]).size(),"sites":_projection.get("sitePlacements",[]).size(),"runtimeEnabled":false}
