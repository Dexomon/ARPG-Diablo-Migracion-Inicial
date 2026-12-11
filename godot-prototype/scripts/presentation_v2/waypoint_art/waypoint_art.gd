extends RefCounted
## Candidate visual only; caller owns waypoint placement, state, interaction and travel.
const Waypoints=preload("res://scripts/waypoint_core/catalog.gd")
const Terrain=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
const ROOT="res://assets/edran_waypoint_art_v2/"
const BIOMES=["forest","ash","frost","citadel","abyss"]
const STATES=["active","inactive"]
var _data:Dictionary={}
var _terrain:=Terrain.new()
var _meshes:Dictionary={}
var _materials:Dictionary={}
var _icons:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-waypoint-art-2": _data=raw
func _rect_valid(r:Variant)->bool:
	return r is Rect2 and r.position.is_finite() and r.size.is_finite() and r.size.x>0 and r.size.y>0
func plan(snapshot:Dictionary,free_floor:Rect2,reserved:Array)->Dictionary:
	var id:Variant=snapshot.get("waypointId")
	var zone:Variant=snapshot.get("zoneId")
	var pos:Variant=snapshot.get("position")
	var state:Variant=snapshot.get("state")
	var confirmed:Variant=snapshot.get("placementConfirmed",false)
	var profile:Variant=snapshot.get("profile","standard")
	var yaw:Variant=snapshot.get("quarterTurns",0)
	if not id is String or not zone is String or not pos is Vector3 or not pos.is_finite() or not state is String or state not in STATES or not confirmed is bool or not confirmed or profile not in Terrain.PROFILES or not yaw is int or yaw<0 or yaw>3: return {}
	var meta:=Waypoints.get_waypoint(id)
	if meta.is_empty() or meta.zoneId!=zone or not _rect_valid(free_floor) or reserved.size()>256: return {}
	var biome:String="forest" if zone=="town" else BIOMES[int(meta.actIndex)]
	var row:Dictionary=_data.get("styles",{}).get(biome,{})
	if row.is_empty(): return {}
	var size:=Vector2(float(row.footprint[0]),float(row.footprint[1]))
	var bounds:=Rect2(Vector2(pos.x,pos.z)-size*.5,size).grow(float(row.clearance))
	if not free_floor.encloses(bounds): return {}
	for r in reserved:
		if not _rect_valid(r) or bounds.intersects(r): return {}
	return {"waypointId":id,"zoneId":zone,"position":pos,"state":state,"profile":profile,"quarterTurns":yaw,"biome":biome,"footprint":bounds,"style":row.duplicate(true),"decorativeOnly":true}
func _mat(biome:String,state:String,profile:String)->Material:
	var key:=biome+"/"+state+"/"+profile
	if not _materials.has(key):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(_data.styles[biome].accent) if state=="active" else Color("#8b8b87")
		if profile=="contrast": mat.albedo_color=Color.WHITE if state=="active" else Color("#777777")
		mat.roughness=.78
		_materials[key]=mat
	return _materials[key]
func _mesh(shape:String,size:Vector3,sides:int)->Mesh:
	var key:=shape+"/"+str(size)+"/"+str(sides)
	if not _meshes.has(key):
		var mesh:Mesh
		if shape in ["cylinder","cone"]:
			var m:=CylinderMesh.new()
			m.bottom_radius=size.x*.5
			m.top_radius=0.0 if shape=="cone" else size.x*.5
			m.height=size.y
			m.radial_segments=sides
			m.rings=1
			mesh=m
		else:
			var m:=BoxMesh.new()
			m.size=size
			mesh=m
		_meshes[key]=mesh
	return _meshes[key]
func _part(root:Node3D,shape:String,size:Vector3,pos:Vector3,sides:int,mat:Material)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=_mesh(shape,size,sides)
	node.position=pos
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	return node
func _vec(row:Array)->Vector3:
	return Vector3(float(row[0]),float(row[1]),float(row[2]))
func build(snapshot:Dictionary,free_floor:Rect2,reserved:Array)->Node3D:
	var plan_:=plan(snapshot,free_floor,reserved)
	if plan_.is_empty(): return null
	var style:Dictionary=plan_.style
	var stage:=Node3D.new()
	stage.name="WaypointArtV2"
	stage.position=plan_.position
	stage.rotation.y=float(plan_.quarterTurns)*PI*.5
	var stone:Material=_terrain.resolve(plan_.biome,"wall","weathered",plan_.profile).get("material")
	var accent:=_mat(plan_.biome,plan_.state,plan_.profile)
	_part(stage,"cylinder",Vector3(2.6,.18,2.6),Vector3(0,.09,0),int(style.sides),stone)
	_part(stage,"cylinder",Vector3(1.9,.17,1.9),Vector3(0,.265,0),int(style.sides),accent)
	var core:=_vec(style.core)
	_part(stage,"cone" if plan_.biome in ["ash","frost"] else "box",core,Vector3(0,.35+core.y*.5,0),int(style.sides),stone)
	var post:=_vec(style.post)
	for i in range(int(style.posts)):
		var angle:=TAU*float(i)/float(style.posts)
		var pos:=Vector3(cos(angle)*float(style.radial),.35+post.y*.5,sin(angle)*float(style.radial))
		var node:=_part(stage,style.shape,post,pos,6,stone)
		node.rotation.y=-angle
	# State changes silhouette as well as color: open upward marker versus flat crossed cap.
	if plan_.state=="active":
		_part(stage,"cone",Vector3(.42,.38,.42),Vector3(0,.35+core.y+.19,0),6,accent)
	else:
		_part(stage,"box",Vector3(.62,.12,.2),Vector3(0,.35+core.y+.06,0),4,accent)
		var cross:=_part(stage,"box",Vector3(.62,.12,.2),Vector3(0,.35+core.y+.06,0),4,accent)
		cross.rotation.y=PI*.5
	var icon_key:String=plan_.biome+"-"+plan_.state
	if not _icons.has(icon_key):
		var path:String=ROOT+icon_key+".svg"
		_icons[icon_key]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	var badge:=Sprite3D.new()
	badge.texture=_icons[icon_key]
	badge.position=Vector3(0,2.8,0)
	badge.pixel_size=.008
	badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	stage.add_child(badge)
	var label:=Label3D.new()
	label.text="TRÁNSITO · ACTIVO" if plan_.state=="active" else "TRÁNSITO · INACTIVO"
	label.font_size=36 if plan_.profile!="contrast" else 46
	label.pixel_size=.006
	label.outline_size=10
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position=Vector3(0,3.3,0)
	stage.add_child(label)
	stage.set_meta("report",{"waypointId":plan_.waypointId,"state":plan_.state,"biome":plan_.biome,"footprint":plan_.footprint,"nodes":stage.get_child_count(),"decorativeOnly":true,"lights":0,"particles":0,"audio":0})
	return stage
func clear()->void:
	_meshes.clear()
	_materials.clear()
	_icons.clear()
	_terrain.clear()
