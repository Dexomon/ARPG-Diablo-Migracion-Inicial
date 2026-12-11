extends RefCounted
## Owns decoration only. Room/entry/reserved rectangles must be confirmed by A/B.
const Terrain=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
const World=preload("res://scripts/world_texture_presentation/world_materials.gd")
const ROOT="res://assets/edran_interiors_v2/"
const MAX_PROPS:=12
const MAX_LIGHTS:=2
var _data:Dictionary={}
var _terrain:=Terrain.new()
var _world:=World.new()
var _mesh_cache:Dictionary={}
var _accent_cache:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-interior-presentation-2": _data=raw
func _valid_rect(r:Variant)->bool:
	return r is Rect2 and r.position.is_finite() and r.size.is_finite() and r.size.x>0 and r.size.y>0 and r.size.x<=192 and r.size.y<=192
func plan(biome:String,theme:String,room:Rect2,entrances:Array,reserved:Array,profile:String="standard")->Dictionary:
	if not _data.get("styles",{}).has(biome) or not _data.get("themes",{}).has(theme) or profile not in Terrain.PROFILES: return {}
	if not _valid_rect(room) or minf(room.size.x,room.size.y)<4 or entrances.is_empty() or entrances.size()>16 or reserved.size()>128: return {}
	for r in entrances+reserved:
		if not _valid_rect(r) or not room.intersects(r): return {}
	var occupied:Array=entrances.duplicate()
	occupied.append_array(reserved)
	var accepted:Array[Dictionary]=[]
	var omitted:=0
	var styles:Array=_data.themes[theme]
	var points:Array[Vector2]=[
		room.position+room.size*Vector2(.17,.17),room.position+room.size*Vector2(.83,.17),
		room.position+room.size*Vector2(.17,.83),room.position+room.size*Vector2(.83,.83),
		room.position+room.size*Vector2(.17,.50),room.position+room.size*Vector2(.83,.50),
		room.position+room.size*Vector2(.50,.17),room.position+room.size*Vector2(.50,.83)]
	for i in range(points.size()):
		var kind:String=styles[i%styles.size()]
		var spec:Dictionary=_data.modules[kind]
		var size:=Vector2(float(spec.size[0]),float(spec.size[1]))
		var turns:=1 if i in [4,5] else 0
		if turns==1: size=Vector2(size.y,size.x)
		var footprint:=Rect2(points[i]-size*.5,size).grow(.25)
		var blocked:=not room.encloses(footprint)
		for r in occupied:
			if footprint.intersects(r): blocked=true
		if blocked:
			omitted+=1
			continue
		occupied.append(footprint)
		accepted.append({"kind":kind,"position":points[i],"quarterTurns":turns,"footprint":footprint})
	return {"biome":biome,"theme":theme,"profile":profile,"props":accepted,"omitted":omitted,"room":room,"decorativeOnly":true}
func _material(biome:String,key:String,profile:String)->Material:
	if key=="stone":
		return _terrain.resolve(biome,"wall","base","low" if profile=="low" else profile).get("material")
	if key=="wood":
		return _world.resolve("wood",biome,profile=="standard").get("material")
	var cache_key:=biome+"/"+profile
	if not _accent_cache.has(cache_key):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(_data.styles[biome].accent)
		if profile=="contrast": mat.albedo_color=mat.albedo_color.lightened(.24)
		mat.roughness=.85
		_accent_cache[cache_key]=mat
	return _accent_cache[cache_key]
func _mesh(shape:String,size:Vector3)->Mesh:
	var key:=shape+"/"+str(size)
	if not _mesh_cache.has(key):
		var mesh:Mesh
		if shape=="cylinder":
			var m:=CylinderMesh.new()
			m.top_radius=size.x*.5
			m.bottom_radius=size.x*.5
			m.height=size.y
			m.radial_segments=10
			m.rings=1
			mesh=m
		else:
			var m:=BoxMesh.new()
			m.size=size
			mesh=m
		_mesh_cache[key]=mesh
	return _mesh_cache[key]
func build(biome:String,theme:String,room:Rect2,entrances:Array,reserved:Array,profile:String="standard",lights:bool=false)->Node3D:
	var report:=plan(biome,theme,room,entrances,reserved,profile)
	if report.is_empty(): return null
	var stage:=Node3D.new()
	stage.name="InteriorDecorV2"
	var groups:Dictionary={}
	var light_count:=0
	for prop in report.props:
		var basis:=Basis(Vector3.UP,float(prop.quarterTurns)*PI*.5)
		var origin:=Vector3(prop.position.x,0,prop.position.y)
		for part in _data.modules[prop.kind].parts:
			var size:=Vector3(float(part[1][0]),float(part[1][1]),float(part[1][2]))
			var offset:=Vector3(float(part[2][0]),float(part[2][1]),float(part[2][2]))
			var key:String=String(part[0])+"/"+str(size)+"/"+String(part[3])
			if not groups.has(key): groups[key]={"mesh":_mesh(part[0],size),"mat":_material(biome,part[3],profile),"transforms":[]}
			groups[key].transforms.append(Transform3D(basis,origin+basis*offset))
		if lights and profile=="standard" and prop.kind=="lantern" and light_count<MAX_LIGHTS:
			var light:=OmniLight3D.new()
			light.position=origin+Vector3.UP*1.75
			light.light_color=Color(_data.styles[biome].light)
			light.light_energy=.55
			light.omni_range=3.5
			light.shadow_enabled=false
			stage.add_child(light)
			light_count+=1
	var count:=0
	for key in groups:
		var g:Dictionary=groups[key]
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=g.mesh
		mm.instance_count=g.transforms.size()
		for i in range(mm.instance_count): mm.set_instance_transform(i,g.transforms[i])
		var instance:=MultiMeshInstance3D.new()
		instance.multimesh=mm
		instance.material_override=g.mat
		instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(instance)
		count+=mm.instance_count
	stage.set_meta("report",report.merged({"batches":groups.size(),"partInstances":count,"lights":light_count},true))
	return stage
func clear()->void:
	_mesh_cache.clear()
	_accent_cache.clear()
	_terrain.clear()
	_world.clear()
