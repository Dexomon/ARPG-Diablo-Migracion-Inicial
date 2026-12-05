extends Node3D
signal interact_requested(site_id:String)
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const Styles:=preload("res://scripts/world_presentation_core/biome_style.gd")
var _content:Node3D
var _groups:Dictionary={}
var _report:Dictionary={}
var _ids:Dictionary={}
func build(sites:Array,tile_size:float,origin:Vector3)->bool:
	if sites.size()>16 or not is_finite(tile_size) or tile_size<0.5 or tile_size>16.0 or not origin.is_finite() or origin.length()>100000:
		return false
	var ids:Dictionary={}
	var cells:Dictionary={}
	var zone:=""
	for p in sites:
		if typeof(p)!=TYPE_DICTIONARY or p.size()!=4 or typeof(p.get("siteId"))!=TYPE_STRING or p.siteId.length()>64 or not _int(p.get("x"),1,62) or not _int(p.get("y"),1,62) or not _int(p.get("sector"),0,8):
			return false
		var site:=Sites.get_site(p.siteId)
		if site.is_empty() or ids.has(p.siteId) or (zone!="" and zone!=site.zoneId):
			return false
		var cell:=Vector2i(p.x,p.y)
		for other in cells:
			if absi(other.x-cell.x)+absi(other.y-cell.y)<3:
				return false
		cells[cell]=true
		ids[p.siteId]=true
		zone=site.zoneId
	clear()
	_content=Node3D.new()
	add_child(_content)
	_ids=ids
	var report:Array[Dictionary]=[]
	var lights:=0
	for p in sites:
		var data:=Sites.get_site(p.siteId)
		var style:=Styles.get_style(data.tags[0])
		var pos:=origin+Vector3((p.x+0.5)*tile_size,0,(p.y+0.5)*tile_size)
		var unit:=minf(tile_size,6.0)*0.15
		var stone:=Color(style.wallColor).lightened(0.18)
		var accent:=Color(style.ambientColor)
		match data.kind:
			"camp":
				for dx in [-0.75,0.75]:
					_piece("tent",accent,pos+Vector3(dx,0.42,0)*unit,Vector3(1.15,0.84,1.2)*unit,0.0)
				_piece("stone",stone,pos+Vector3(0,0.13,0)*unit,Vector3(0.5,0.26,0.5)*unit,0.0)
			"shrine":
				_piece("box",stone,pos+Vector3(0,0.25,0)*unit,Vector3(1.0,0.5,0.85)*unit,0.0)
				_piece("crystal",accent,pos+Vector3(0,0.75,0)*unit,Vector3(0.42,0.65,0.42)*unit,0.0)
			"watchtower":
				for dx in [-0.6,0.6]:
					_piece("box",stone,pos+Vector3(dx,0.66,0)*unit,Vector3(0.2,1.32,0.2)*unit,0.0)
				_piece("box",accent,pos+Vector3(0,1.25,0)*unit,Vector3(1.55,0.18,0.65)*unit,0.0)
			"ruin":
				for dx in [-0.75,0.75]:
					_piece("stone",stone,pos+Vector3(dx,0.24,0)*unit,Vector3(0.55,0.48,0.65)*unit,float(dx))
				_piece("box",stone,pos+Vector3(0,0.12,0.55)*unit,Vector3(1.6,0.22,0.28)*unit,0.2)
			"shelter":
				_piece("tent",stone,pos+Vector3(0,0.48,0)*unit,Vector3(1.7,0.96,1.4)*unit,0.0)
			"enclave":
				_piece("box",stone,pos+Vector3(0,0.63,0)*unit,Vector3(0.12,1.26,0.12)*unit,0.0)
				_piece("box",accent,pos+Vector3(0.35,0.95,0)*unit,Vector3(0.7,0.48,0.08)*unit,0.0)
			"entrance":
				# Decorative portal frame, not a gate, centre remains open.
				for dx in [-0.7,0.7]:
					_piece("box",stone,pos+Vector3(dx,0.7,0)*unit,Vector3(0.23,1.4,0.25)*unit,0.0)
				_piece("box",accent,pos+Vector3(0,1.43,0)*unit,Vector3(1.6,0.16,0.25)*unit,0.0)
			_:
				_piece("crystal",accent,pos+Vector3(0,0.25,0)*unit,Vector3(0.48,0.5,0.45)*unit,0.4)
		if lights<4 and data.kind in ["shrine","camp","enclave"]:
			var light:=OmniLight3D.new()
			light.position=pos+Vector3(0,unit,0)
			light.light_color=accent
			light.light_energy=0.5
			light.omni_range=unit*3.0
			light.shadow_enabled=false
			_content.add_child(light)
			lights+=1
		report.append({"siteId":p.siteId,"kind":data.kind,"sector":p.sector,"position":pos})
	var bounds:Array[AABB]=[]
	for key in _groups:
		var group:Dictionary=_groups[key]
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=group.mesh
		mm.instance_count=group.transforms.size()
		for i in range(mm.instance_count):
			mm.set_instance_transform(i,group.transforms[i])
			bounds.append(group.transforms[i]*group.mesh.get_aabb())
		var n:=MultiMeshInstance3D.new()
		n.multimesh=mm
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_content.add_child(n)
	_report={"sites":report,"zoneId":zone,"batches":_groups.size(),"lights":lights,"tileSize":tile_size,"origin":origin,"bounds":bounds}
	_groups.clear()
	return true
func _piece(shape:String,col:Color,pos:Vector3,scale_:Vector3,yaw:float)->void:
	var key:=shape+"/"+col.to_html()
	if not _groups.has(key):
		var mesh:PrimitiveMesh
		match shape:
			"tent":
				mesh=PrismMesh.new()
			"crystal":
				var cone:=CylinderMesh.new()
				cone.top_radius=0.0
				cone.bottom_radius=0.5
				cone.height=1.0
				cone.radial_segments=5
				mesh=cone
			"stone":
				var rock:=SphereMesh.new()
				rock.radius=0.5
				rock.height=1.0
				rock.radial_segments=5
				rock.rings=3
				mesh=rock
			_:
				mesh=BoxMesh.new()
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=col
		mat.roughness=0.85
		mesh.material=mat
		_groups[key]={"mesh":mesh,"transforms":[]}
	_groups[key].transforms.append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(scale_),pos))
func request_interaction(site_id:String)->bool:
	# Only A calls after authentic contact; signal is intentionally non-authoritative.
	if not is_inside_tree() or not is_visible_in_tree() or not _ids.has(site_id):
		return false
	interact_requested.emit(site_id)
	return true
func clear()->void:
	if is_instance_valid(_content):
		remove_child(_content)
		_content.free()
	_content=null
	_ids.clear()
	_groups.clear()
	_report.clear()
func inspection()->Dictionary:
	return _report.duplicate(true)
static func _int(v:Variant,lo:int,hi:int)->bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi
