extends Node3D
## Drop-in candidate for abilities/feedback.gd. No gameplay authority.
const Geo=preload("res://scripts/combat_feedback_view/geometry.gd")
const CAP:=8
const TEXT_CAP:=5
var _slots:Array[Dictionary]=[]
var _serial:=0
var _clock:=0.0
var _counts:={"accepted":0,"dropped":0,"recycled":0,"stale":0}
func _ready()->void:
	var ring:=Geo.create("area")
	for i in range(CAP):
		var label:=Label3D.new()
		label.font_size=44
		label.outline_size=10
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test=true
		label.pixel_size=.006
		var mesh:=MeshInstance3D.new()
		mesh.mesh=ring
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.material_override=mat
		add_child(label)
		add_child(mesh)
		label.hide()
		mesh.hide()
		_slots.append({"label":label,"mesh":mesh,"mat":mat,"lease":0,"priority":0,"start":0.0,"end":0.0,"kind":"","height":0.0,"radius":1.0,"color":Color.WHITE})
func _release(i:int)->void:
	var s:Dictionary=_slots[i]
	s.label.hide()
	s.label.text=""
	s.label.position=Vector3.ZERO
	s.label.modulate=Color.WHITE
	s.mesh.hide()
	s.mesh.scale=Vector3.ONE
	s.mat.albedo_color=Color.WHITE
	s.lease=0
	s.kind=""
func release_lease(index:int,lease:int)->bool:
	if index<0 or index>=_slots.size() or lease<=0 or _slots[index].lease!=lease:
		_counts.stale+=1
		return false
	_release(index)
	return true
func _take(kind:String,priority:int)->int:
	if not is_node_ready() or not is_inside_tree() or get_tree().paused:
		_counts.dropped+=1
		return -1
	var free:=-1
	var low:=-1
	var texts:=0
	for i in range(_slots.size()):
		var s:Dictionary=_slots[i]
		if s.lease==0:
			if free<0: free=i
			continue
		if s.kind=="text": texts+=1
		if low<0 or s.priority<_slots[low].priority or (s.priority==_slots[low].priority and s.start<_slots[low].start): low=i
	if kind=="text" and texts>=TEXT_CAP:
		_counts.dropped+=1
		return -1
	if free<0:
		if low<0 or _slots[low].priority>=priority:
			_counts.dropped+=1
			return -1
		free=low
		_release(free)
		_counts.recycled+=1
	_serial+=1
	var slot:Dictionary=_slots[free]
	slot.lease=_serial
	slot.kind=kind
	slot.priority=priority
	slot.start=_clock
	slot.end=_clock+(.84 if kind=="text" else .22)
	_counts.accepted+=1
	return free
func flash(color:Color,radius:float)->void:
	if not is_finite(radius) or radius<.05 or radius>24: return
	var i:=_take("ring",1)
	if i<0: return
	var s:Dictionary=_slots[i]
	s.color=color
	s.radius=radius
	s.mesh.position=Vector3(0,.08,0)
	s.mesh.scale=Vector3(radius,1,radius)
	s.mat.albedo_color=color
	s.mesh.show()
func damage_number(amount:int,color:Color,height:float)->void:
	if amount>0: combat_text(str(amount),color,height)
func combat_text(value:String,color:Color,height:float)->void:
	if value.is_empty() or value.length()>64 or not is_finite(height): return
	var i:=_take("text",2)
	if i<0: return
	var s:Dictionary=_slots[i]
	var ordinal:=0
	for slot in _slots:
		if slot.lease!=0 and slot.kind=="text" and slot.lease!=s.lease: ordinal+=1
	s.height=height+.18*ordinal
	s.color=color
	s.label.text=value
	s.label.position=Vector3(0,s.height,0)
	s.label.modulate=color
	s.label.show()
func _process(delta:float)->void:
	advance_delta(delta)
func advance_delta(delta:float)->void:
	if not is_inside_tree() or get_tree().paused or not is_finite(delta) or delta<0: return
	_clock+=delta
	for i in range(_slots.size()):
		var s:Dictionary=_slots[i]
		if s.lease==0: continue
		if _clock>=s.end:
			_release(i)
			continue
		var age:float=_clock-s.start
		if s.kind=="text":
			s.label.position.y=s.height+.75*clampf(age/.72,0,1)
			var c:Color=s.color
			c.a*=1.0-clampf((age-.12)/.72,0,1)
			s.label.modulate=c
		else:
			var r:float=s.radius*lerpf(1,1.2,clampf(age/.22,0,1))
			s.mesh.scale=Vector3(r,1,r)
func clear()->void:
	for i in range(_slots.size()): _release(i)
	_clock=0.0
	# Never reset serial: old handles cannot release reused slots.
func inspection()->Dictionary:
	var active:Array=[]
	for i in range(_slots.size()):
		var s:Dictionary=_slots[i]
		if s.lease!=0: active.append({"index":i,"lease":s.lease,"kind":s.kind})
	return {"capacity":CAP,"nodes":get_child_count(),"active":active,"counts":_counts.duplicate()}
