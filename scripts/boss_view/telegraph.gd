extends Node3D
## Sólo consume transiciones de BOSS_MECHANICS_API. No genera intenciones.
const MAX_TIME := 9007199254740991
const MAX_SERIAL := 4096
const ACTION_MS := 450
const PHASE_MS := 1000
# shape, duration, maximum count. No damage/radius derived from legacy units.
const MECHANICS := {
	"summon":["support",600,4],"fan":["arc",750,7],"magma":["circle",1200,4],
	"nova":["circle",800,1],"breath":["arc",750,11],
	"phase-minions":["support",850,4],"phase-ring":["circle",1200,16]}
var _actor := ""
var _clock := -1
var _phase := 0
var _serial := 0
var _seen := {}
var _pending := {}
var _placement := {}
var _frozen := {}
var _warning_node: MeshInstance3D
var _action_node: MeshInstance3D
var _phase_node: MeshInstance3D
var _action_at := -1
var _phase_at := -1
var _progress := 0.0
var _warning_material: StandardMaterial3D
var _action_material: StandardMaterial3D
var _phase_material: StandardMaterial3D
var _action_id := ""

func configure(actor_id: String) -> bool:
	if not _ascii(actor_id,80):
		return false
	if not _actor.is_empty():
		return _actor==actor_id # idempotent; no replay reset
	_actor=actor_id
	_placement={"origin":Vector3.ZERO,"yaw":0.0,"radius":2.0,"length":5.0,"width":0.3,"points":[]}
	return true

## Opcional: adaptar al espacio real elegido por A antes de warning.
## Copiado y congelado hasta que se resuelve; no define hitboxes.
func set_placement(data: Dictionary) -> bool:
	if _actor.is_empty() or data.size()!=6:
		return false
	for key in data:
		if typeof(key)!=TYPE_STRING or key not in ["origin","yaw","radius","length","width","points"]:
			return false
	if not _point(data.get("origin")) or not _number(data.get("yaw"),-TAU,TAU):
		return false
	for key in ["radius","length","width"]:
		if not _number(data.get(key),0.05,64.0):
			return false
	if typeof(data.get("points"))!=TYPE_ARRAY or data.points.size()>16:
		return false
	var seen_points := {}
	for p in data.points:
		if not _point(p) or seen_points.has(p):
			return false
		seen_points[p]=true
	_placement=data.duplicate(true)
	return true

func advance(now_ms: int) -> void:
	if _actor.is_empty() or now_ms<0 or now_ms>MAX_TIME or now_ms<_clock:
		return
	_clock=now_ms
	if not _pending.is_empty():
		_progress=clampf(float(now_ms-int(_pending.atMs))/float(int(_pending.dueMs)-int(_pending.atMs)),0.0,1.0)
		if is_instance_valid(_warning_node):
			_warning_material.albedo_color=Color(1.0,0.55-0.25*_progress,0.12,0.20+0.45*_progress)
			# No warning persists as a false hazard after the scheduled deadline.
			_warning_node.visible=now_ms<=_pending.dueMs
	if is_instance_valid(_action_node):
		var t:=clampf(float(now_ms-_action_at)/ACTION_MS,0.0,1.0)
		_action_material.albedo_color=Color(1.0,0.73,0.32,(1.0-t)*0.8)
		if t>=1.0:
			_remove(_action_node)
			_action_node=null
			_action_material=null
			_action_id=""
	if is_instance_valid(_phase_node):
		var t:=clampf(float(now_ms-_phase_at)/PHASE_MS,0.0,1.0)
		_phase_material.albedo_color=Color(0.65,0.42,1.0,(1.0-t)*0.85)
		if t>=1.0:
			_remove(_phase_node)
			_phase_node=null
			_phase_material=null

func consume(intent: Dictionary) -> bool:
	if _actor.is_empty() or _clock<0 or not _shape(intent) or intent.atMs!=_clock or _seen.has(intent.id):
		return false
	var serial:=_parse_serial(intent.id,intent.kind)
	if serial<1:
		return false
	if intent.kind=="phase":
		if serial<=_serial or not _pending.is_empty() or intent.phase<=_phase or intent.mechanicId!="phase-"+str(intent.phase) or intent.shape!="none" or intent.count!=0 or intent.dueMs!=intent.atMs:
			return false
		_serial=serial
		_phase=intent.phase
		_phase_at=_clock
		_remove(_phase_node)
		_phase_material=_material(Color(0.65,0.42,1.0,0.85))
		_phase_node=_phase_mesh(_placement,_phase,_phase_material)
	elif intent.kind=="warning":
		if serial<=_serial or not _pending.is_empty() or intent.phase!=_phase or not _mechanic(intent):
			return false
		var spec: Array=MECHANICS[intent.mechanicId]
		if intent.dueMs-intent.atMs!=spec[1] or not _count_valid(intent,spec[2]):
			return false
		if not _placement.points.is_empty() and intent.mechanicId in ["magma","summon","phase-minions","phase-ring"] and _placement.points.size()!=intent.count:
			return false
		_serial=serial
		_pending=intent.duplicate(true)
		_frozen=_placement.duplicate(true)
		_progress=0.0
		_warning_material=_material(Color(1.0,0.55,0.12,0.2))
		_warning_node=_figure(intent,_frozen,_warning_material)
	elif intent.kind in ["action","cancel"]:
		if _pending.is_empty() or serial!=_serial or intent.mechanicId!=_pending.mechanicId or intent.shape!=_pending.shape or intent.phase!=_pending.phase or intent.dueMs!=_pending.dueMs or intent.atMs<_pending.atMs:
			return false
		if intent.kind=="action":
			if intent.atMs<intent.dueMs or intent.count<1 or intent.count>_pending.count:
				return false
			if intent.mechanicId not in ["summon","phase-minions"] and intent.count!=_pending.count:
				return false
			_remove(_action_node)
			_action_material=_material(Color(1.0,0.73,0.32,0.8))
			_action_node=_figure(intent,_frozen,_action_material)
			_action_at=_clock
			_action_id=intent.id
		elif intent.count!=0:
			return false
		_remove(_warning_node)
		_warning_node=null
		_warning_material=null
		_pending={}
		_frozen={}
		_progress=0.0
	else:
		return false
	_seen[intent.id]=true
	return true

func clear() -> void:
	_remove(_warning_node)
	_remove(_action_node)
	_remove(_phase_node)
	_warning_node=null
	_action_node=null
	_phase_node=null
	_warning_material=null
	_action_material=null
	_phase_material=null
	_actor=""
	_clock=-1
	_phase=0
	_serial=0
	_seen.clear()
	_pending={}
	_frozen={}
	_placement={}
	_action_at=-1
	_phase_at=-1
	_action_id=""
	_progress=0.0

func inspection() -> Dictionary:
	return {"actorId":_actor,"nowMs":_clock,"phase":_phase,"seenCount":_seen.size(),
		"pending":_pending.duplicate(true),"warningVisible":is_instance_valid(_warning_node) and _warning_node.visible,
		"progress":_progress,"actionId":_action_id,"phaseVisible":is_instance_valid(_phase_node),
		"meshes":int(is_instance_valid(_warning_node))+int(is_instance_valid(_action_node))+int(is_instance_valid(_phase_node))}

func _shape(i: Dictionary) -> bool:
	if i.size()!=8:
		return false
	for key in i:
		if typeof(key)!=TYPE_STRING or key not in ["id","kind","mechanicId","shape","atMs","dueMs","phase","count"]:
			return false
	for key in ["id","kind","mechanicId","shape"]:
		if typeof(i.get(key))!=TYPE_STRING or i[key].length()>128:
			return false
	return _int(i.get("atMs"),0,MAX_TIME) and _int(i.get("dueMs"),0,MAX_TIME) and _int(i.get("phase"),0,3) and _int(i.get("count"),0,16)

func _parse_serial(id: String,kind: String) -> int:
	var prefix:=_actor+"/boss/"
	var suffix:="/"+kind
	if not id.begins_with(prefix) or not id.ends_with(suffix):
		return -1
	var serial_text:=id.substr(prefix.length(),id.length()-prefix.length()-suffix.length())
	if serial_text.length()>4 or not serial_text.is_valid_int():
		return -1
	var serial:=int(serial_text)
	return serial if serial>=1 and serial<=MAX_SERIAL and str(serial)==serial_text else -1

func _mechanic(i: Dictionary) -> bool:
	if not MECHANICS.has(i.mechanicId) or MECHANICS[i.mechanicId][0]!=i.shape:
		return false
	return (i.mechanicId!="phase-minions" or i.phase==1) and (i.mechanicId!="phase-ring" or i.phase==3)

static func _count_valid(i: Dictionary,maximum: int) -> bool:
	return i.count>=1 and i.count<=maximum if i.mechanicId in ["summon","phase-minions"] else i.count==maximum

static func _ascii(v: Variant,max_len: int) -> bool:
	if typeof(v)!=TYPE_STRING or v.length()<1 or v.length()>max_len:
		return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-":
			return false
	return true

static func _int(v: Variant,lo: int,hi: int) -> bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi

static func _number(v: Variant,lo: float,hi: float) -> bool:
	return typeof(v) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(v)) and v>=lo and v<=hi

static func _point(v: Variant) -> bool:
	return typeof(v)==TYPE_VECTOR3 and v.is_finite() and v.length()<=100000

func _remove(node: Node) -> void:
	if is_instance_valid(node):
		remove_child(node)
		node.free()

static func _material(color: Color) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.albedo_color=color
	return m

# Procedural geometry in XZ plane, always no physics. One mesh per visual.
func _figure(i: Dictionary,g: Dictionary,mat: StandardMaterial3D) -> MeshInstance3D:
	var mesh:=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
	var origin: Vector3=g.origin+Vector3(0,0.035,0)
	var angle: float=g.yaw
	var n: int=i.count
	var radius: float=g.radius
	match i.mechanicId:
		"fan":
			for j in range(n):
				var yaw:=angle+(j-(n-1)*0.5)*0.16
				_line(mesh,origin,origin+Vector3(sin(yaw),0,-cos(yaw))*g.length,g.width)
		"breath":
			_arc(mesh,origin,g.length,angle-0.35,angle+0.35)
		"magma","summon","phase-minions","phase-ring":
			for j in range(n):
				var p: Vector3
				if not g.points.is_empty():
					p=g.points[j]+Vector3(0,0.035,0)
				else:
					var theta:=angle+float(j)*TAU/maxi(1,n)
					p=origin+Vector3(sin(theta),0,cos(theta))*radius*1.55
				if i.shape=="support":
					_ring(mesh,p,radius*0.32,radius*0.42)
					# Cross-shaped summoning sigil, not spawned creatures.
					_line(mesh,p-Vector3(radius*0.23,0,0),p+Vector3(radius*0.23,0,0),radius*0.07)
					_line(mesh,p-Vector3(0,0,radius*0.23),p+Vector3(0,0,radius*0.23),radius*0.07)
				else:
					_disk(mesh,p,radius*0.28 if i.mechanicId=="phase-ring" else radius)
			if i.mechanicId=="phase-ring" or i.shape=="support":
				_ring(mesh,origin,radius*1.42,radius*1.55)
		_:
			_disk(mesh,origin,radius)
			_ring(mesh,origin+Vector3(0,0.002,0),radius*0.9,radius)
	mesh.surface_end()
	return _attach(mesh,i.kind+"_"+i.mechanicId,n)

func _phase_mesh(g: Dictionary,phase: int,mat: StandardMaterial3D) -> MeshInstance3D:
	var mesh:=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
	var p: Vector3=g.origin+Vector3(0,0.07,0)
	for j in range(phase):
		var r: float=g.radius*(0.65+j*0.2)
		_ring(mesh,p,r*0.9,r)
	mesh.surface_end()
	return _attach(mesh,"Phase",phase)

func _attach(mesh: Mesh,label_: String,count: int) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=label_
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta("motifs",count)
	add_child(node)
	return node

static func _tri(mesh: ImmediateMesh,a: Vector3,b: Vector3,c: Vector3) -> void:
	mesh.surface_add_vertex(a)
	mesh.surface_add_vertex(b)
	mesh.surface_add_vertex(c)

static func _radial(p: Vector3,r: float,a: float) -> Vector3:
	return p+Vector3(sin(a),0,-cos(a))*r

static func _arc(mesh: ImmediateMesh,p: Vector3,r: float,start: float,end: float) -> void:
	for j in range(32):
		_tri(mesh,p,_radial(p,r,lerpf(start,end,float(j)/32)),_radial(p,r,lerpf(start,end,float(j+1)/32)))

static func _disk(mesh: ImmediateMesh,p: Vector3,r: float) -> void:
	_arc(mesh,p,r,0,TAU)

static func _ring(mesh: ImmediateMesh,p: Vector3,inner: float,outer: float) -> void:
	for j in range(32):
		var a:=float(j)*TAU/32
		var b:=float(j+1)*TAU/32
		var aa:=_radial(p,inner,a)
		var ab:=_radial(p,inner,b)
		var ba:=_radial(p,outer,a)
		var bb:=_radial(p,outer,b)
		_tri(mesh,aa,ba,bb)
		_tri(mesh,aa,bb,ab)

static func _line(mesh: ImmediateMesh,a: Vector3,b: Vector3,width: float) -> void:
	var along:=b-a
	var side:=Vector3(-along.z,0,along.x).normalized()*width*0.5
	_tri(mesh,a-side,a+side,b+side)
	_tri(mesh,a-side,b+side,b-side)
