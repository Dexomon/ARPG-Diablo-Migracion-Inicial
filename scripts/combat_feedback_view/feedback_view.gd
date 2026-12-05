extends Node3D
const Geo=preload("res://scripts/combat_feedback_view/geometry.gd")
const Mapper=preload("res://scripts/combat_feedback_view/skill_visual_map.gd")
const KINDS=["melee","projectile","area","dash","beam","guard","heal","summon","status","element","impact","critical","rupture","death","elite_warning","boss_warning"]
const COLORS={"physical":Color(.85,.77,.55),"fire":Color(1,.39,.14),"ice":Color(.40,.8,1),"shock":Color(.95,.9,.35),"poison":Color(.48,.95,.37),"void":Color(.67,.42,.92),"blood":Color(.89,.25,.3),"arcane":Color(.55,.67,1)}
const TEXT={"critical":"CRÍTICO","rupture":"RUPTURA","elite_warning":"ÉLITE","boss_warning":"JEFE","heal":"+","guard":"GUARDIA","status":"ESTADO","element":"ELEMENTO"}
const LIMIT:=32
var _settings:={"maxEffects":24,"paused":false,"reducedMotion":false,"flash":true,"shake":true}
var _slots:Array[Dictionary]=[]
var _meshes:Dictionary={}
var _seen:Dictionary={}
var _clock:=-1
var _stats:={"accepted":0,"rejected":0,"dropped":0,"recycled":0,"cancelled":0}
func _ready()->void:
	for kind in KINDS: _meshes[kind]=Geo.create(kind)
	for i in range(LIMIT):
		var node:=Node3D.new()
		var mesh:=MeshInstance3D.new()
		var material:=StandardMaterial3D.new()
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.material_override=material
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var label:=Label3D.new()
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=42
		label.outline_size=12
		label.position.y=.8
		node.add_child(mesh)
		node.add_child(label)
		add_child(node)
		node.hide()
		_slots.append({"node":node,"mesh":mesh,"material":material,"label":label,"id":"","kind":"","start":0,"end":0,"priority":0,"radius":1.0,"color":Color.WHITE})
func configure(settings:Dictionary)->bool:
	var next:=_settings.duplicate()
	for k in settings:
		if not next.has(k): return false
		var v=settings[k]
		if k=="maxEffects":
			if not v is int or v<1 or v>LIMIT: return false
		elif not v is bool: return false
		next[k]=v
	_settings=next
	while _active_count()>_settings.maxEffects: _release(_lowest())
	_render()
	return true
func _priority(kind:String)->int:
	if kind=="boss_warning": return 5
	if kind=="elite_warning": return 4
	if kind in ["critical","rupture"]: return 3
	if kind in ["guard","heal","death"]: return 2
	return 1
func _active_count()->int:
	return _slots.filter(func(s):return not s.id.is_empty()).size()
func _lowest()->Dictionary:
	var low:Dictionary={}
	for s in _slots:
		if s.id.is_empty(): continue
		if low.is_empty() or s.priority<low.priority or (s.priority==low.priority and s.start<low.start): low=s
	return low
func _release(s:Dictionary)->void:
	s.node.hide()
	s.id=""
	s.kind=""
	s.label.text=""
func _reject()->bool:
	_stats.rejected+=1
	return false
func consume(e:Dictionary)->bool:
	var id=e.get("id")
	var kind=e.get("kind")
	var now=e.get("nowMs")
	var pos=e.get("position")
	var direction=e.get("direction",Vector3.BACK)
	var duration=e.get("durationMs",500)
	var radius=e.get("radius",1.0)
	var element=e.get("element","physical")
	var skill=e.get("skillId","")
	var actor=e.get("actor")
	if not is_node_ready() or not id is String or id.is_empty() or id.length()>128 or not kind is String or not KINDS.has(kind) or not now is int or now<0 or now<_clock: return _reject()
	if not pos is Vector3 or not pos.is_finite() or not direction is Vector3 or not direction.is_finite() or direction.length_squared()<0.00001 or not is_finite(direction.length_squared()): return _reject()
	if not duration is int or duration<60 or duration>10000 or not (radius is int or radius is float) or not is_finite(float(radius)) or radius<.05 or radius>24 or not element is String or not COLORS.has(element): return _reject()
	if not skill is String or (not skill.is_empty() and Mapper.Catalog.get_skill(skill).is_empty()): return _reject()
	if actor!=null and (not actor is Node3D or not is_instance_valid(actor) or not actor.is_inside_tree()): return _reject()
	if not advance(now): return _reject()
	if _seen.has(id) or _seen.size()>=4096: return _reject()
	_seen[id]=now
	if _settings.paused:
		_stats.dropped+=1
		return false
	var priority:=_priority(kind)
	var slot:Dictionary={}
	if _active_count()>=_settings.maxEffects:
		slot=_lowest()
		if slot.priority>=priority:
			_stats.dropped+=1
			return false
		_release(slot)
		_stats.recycled+=1
	else:
		for s in _slots:
			if s.id.is_empty():
				slot=s
				break
	if slot.is_empty(): return _reject()
	slot.id=id
	slot.kind=kind
	slot.start=now
	slot.end=now+duration
	slot.priority=priority
	slot.radius=float(radius)
	slot.color=COLORS[element] if priority<4 else Color(1,.75,.31)
	slot.mesh.mesh=_meshes[kind]
	slot.node.global_position=pos+Vector3.UP*(1.6 if priority>=4 else .11)
	slot.node.rotation.y=atan2(direction.x,direction.z)
	slot.label.text=TEXT.get(kind,"")
	if kind=="element": slot.label.text=element.to_upper()
	slot.label.visible=not slot.label.text.is_empty()
	slot.node.show()
	_stats.accepted+=1
	_render()
	return true
func advance(now_ms:int)->bool:
	if now_ms<0 or now_ms<_clock: return false
	if _settings.paused and _clock>=0 and now_ms!=_clock: return false
	_clock=now_ms
	for s in _slots:
		if not s.id.is_empty() and now_ms>=s.end: _release(s)
	for id in _seen.keys():
		if now_ms-int(_seen[id])>30000: _seen.erase(id)
	_render()
	return true
func cancel(id:String,now_ms:int)->bool:
	if not advance(now_ms): return false
	for s in _slots:
		if s.id==id and not id.is_empty():
			_release(s)
			_stats.cancelled+=1
			return true
	return false
func _render()->void:
	for s in _slots:
		if s.id.is_empty(): continue
		var u:=clampf(float(_clock-s.start)/maxi(1,s.end-s.start),0,1)
		var factor:=1.0 if _settings.reducedMotion else lerpf(.85,1.12,u)
		s.node.scale=Vector3.ONE*s.radius*factor
		# Label remains readable irrespective of requested radius.
		s.label.scale=Vector3.ONE/maxf(.05,s.radius*factor)
		var c:Color=s.color
		c.a=(.70 if _settings.flash and not _settings.reducedMotion else .48)*(1.0-.68*u)
		s.material.albedo_color=c
func clear()->void:
	for s in _slots: _release(s)
	_seen.clear()
	_clock=-1
func inspection()->Dictionary:
	var active:=_slots.filter(func(s):return not s.id.is_empty())
	var result:=_stats.duplicate()
	result.merge({"active":active.size(),"meshNodes":_slots.size(),"labelNodes":_slots.size(),"particles":0,"lights":0,"pooledNodes":_slots.size()*3,"clock":_clock,"seen":_seen.size(),"ids":active.map(func(s):return s.id),"kinds":active.map(func(s):return s.kind),"shakeHint":0.18 if _settings.shake and not _settings.reducedMotion and active.any(func(s):return s.kind in ["critical","rupture"]) else 0.0,"settings":_settings.duplicate()})
	return result
