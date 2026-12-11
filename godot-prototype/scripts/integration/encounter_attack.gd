extends RefCounted
## Regional attacks: one frozen floor shape is shared by preview and impact.
const Patterns = preload("res://scripts/encounter_core/attack_patterns.gd")
const HALF_ANGLE := 65.0
const GEOMETRY_CACHE_CAP:=64
static var _geometry_cache:Dictionary={}
static var _shared_material:StandardMaterial3D

static func spec(pattern_id: String, boss: bool) -> Dictionary:
	var pattern := Patterns.get_pattern(pattern_id)
	# No invented support buffs/summons. Old training/dungeon attacks unchanged.
	if pattern.is_empty() or pattern.shape == "support":
		return {"id":"fallback-melee","shape":"disk","range":2.8 if boss else 1.7,"radius":0.0,"windup":1.05 if boss else .70,"recovery":1.20 if boss else .55}
	return {"id":pattern.id,"shape":"disk" if pattern.shape == "single" else pattern.shape,"range":pattern.range,"radius":pattern.radius,"windup":pattern.telegraphMs/1000.0,"recovery":pattern.recoveryMs/1000.0}

static func plan(attack: Dictionary, origin: Vector3, aim: Vector3) -> Dictionary:
	var a := Vector3(origin.x,.035,origin.z)
	var target := Vector3(aim.x,.035,aim.z)
	var delta := target-a
	var forward := delta.normalized() if delta.length_squared() > .00001 else Vector3.FORWARD
	var center := a + forward*minf(delta.length(),attack.range)
	return {"shape":attack.shape,"origin":a,"forward":forward,"center":center,"range":attack.range,"radius":attack.radius}

static func contains(p: Dictionary, point: Vector3) -> bool:
	if p.is_empty(): return false
	var offset := Vector3(point.x,p.origin.y,point.z)-Vector3(p.origin)
	match p.shape:
		"disk": return offset.length_squared() <= p.range*p.range
		"arc": return offset.length_squared() <= p.range*p.range and (offset.length_squared() < .00001 or offset.normalized().dot(p.forward) >= cos(deg_to_rad(HALF_ANGLE)))
		"line":
			var along: float = offset.dot(p.forward)
			return along >= 0 and along <= p.range and (offset-p.forward*along).length_squared() <= p.radius*p.radius
		"circle":
			var rel := Vector3(point.x,p.center.y,point.z)-Vector3(p.center)
			return rel.length_squared() <= p.radius*p.radius
	return false

# Resources are immutable by convention: only each instance transform/visibility
# changes. Cache key includes every dimension that affects the floor shape.
static func telegraph_material()->StandardMaterial3D:
	if _shared_material==null:
		_shared_material=StandardMaterial3D.new()
		_shared_material.albedo_color=Color(0.92,0.25,0.10,0.42)
		_shared_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		_shared_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		_shared_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	return _shared_material

static func _geometry(p:Dictionary)->Mesh:
	var key:="%s|%s|%s"%[p.shape,str(p.range),str(p.radius)]
	if _geometry_cache.has(key):return _geometry_cache[key]
	var mesh:Mesh
	match p.shape:
		"disk","circle":
			var disk:=CylinderMesh.new()
			disk.top_radius=p.radius if p.shape=="circle" else p.range
			disk.bottom_radius=disk.top_radius
			disk.height=.025
			mesh=disk
		"line":
			var box:=BoxMesh.new()
			box.size=Vector3(p.radius*2,.025,p.range)
			mesh=box
		"arc":
			var fan:=SurfaceTool.new()
			fan.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in range(32):
				var a:=deg_to_rad(-HALF_ANGLE+2*HALF_ANGLE*i/32.0)
				var b:=deg_to_rad(-HALF_ANGLE+2*HALF_ANGLE*(i+1)/32.0)
				fan.add_vertex(Vector3.ZERO)
				fan.add_vertex(Vector3(sin(a),0,cos(a))*p.range)
				fan.add_vertex(Vector3(sin(b),0,cos(b))*p.range)
			mesh=fan.commit()
	if mesh!=null and _geometry_cache.size()<GEOMETRY_CACHE_CAP:_geometry_cache[key]=mesh
	return mesh

static func cached_geometry_count()->int:
	return _geometry_cache.size()

static func visualize(instance:MeshInstance3D,p:Dictionary)->void:
	var pos:Vector3=p.origin
	var yaw:=0.0
	match p.shape:
		"circle":pos=p.center
		"line":
			pos+=p.forward*p.range*.5
			yaw=atan2(p.forward.x,p.forward.z)
		"arc":yaw=atan2(p.forward.x,p.forward.z)
	instance.mesh=_geometry(p)
	instance.global_transform=Transform3D(Basis(Vector3.UP,yaw),pos)
	instance.show()
