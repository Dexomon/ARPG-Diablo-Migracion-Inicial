extends Node3D
# Presentation only. Allocate on demand: idle enemies own no Label3D or ring.
const TEXT_CAP:=5
const RING_CAP:=3
const TEXT_DURATION:=0.84
const RING_DURATION:=0.22
var _texts:Array[Dictionary]=[]
var _rings:Array[Dictionary]=[]

func _ready()->void:
	set_process(false)

func _new_text()->Dictionary:
	var label:=Label3D.new()
	label.font_size=44
	label.outline_size=10
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test=true
	label.pixel_size=.006
	add_child(label)
	label.hide()
	return {"node":label,"active":false,"age":0.0,"height":0.0,"color":Color.WHITE}

func _new_ring()->Dictionary:
	var node:=MeshInstance3D.new()
	var mesh:=TorusMesh.new()
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override=mat
	node.position.y=.08
	add_child(node)
	node.hide()
	return {"node":node,"mesh":mesh,"material":mat,"radius":-1.0,"active":false,"age":0.0}

func _available(slots:Array[Dictionary])->int:
	for i in range(slots.size()):
		if not slots[i].active:return i
	return -1

func _active_count(slots:Array[Dictionary])->int:
	var count:=0
	for slot in slots:
		if slot.active:count+=1
	return count

func _can_emit()->bool:
	return is_node_ready() and is_inside_tree() and not get_tree().paused and not is_queued_for_deletion()

func flash(color:Color,radius:float)->void:
	if not _can_emit() or not is_finite(radius) or radius<=0.05:return
	var i:=_available(_rings)
	if i<0:
		if _rings.size()>=RING_CAP:return
		_rings.append(_new_ring())
		i=_rings.size()-1
	var slot:Dictionary=_rings[i]
	var node:MeshInstance3D=slot.node
	var mesh:TorusMesh=slot.mesh
	var material:StandardMaterial3D=slot.material
	if slot.radius!=radius:
		mesh.inner_radius=maxf(.05,radius-.12)
		mesh.outer_radius=radius
		slot.radius=radius
	material.albedo_color=color
	node.scale=Vector3.ONE
	node.show()
	slot.age=0.0
	slot.active=true
	set_process(true)

func damage_number(amount:int,color:Color,height:float)->void:
	if amount>0:combat_text(str(amount),color,height)

func combat_text(value:String,color:Color,height:float)->void:
	if not _can_emit() or value.is_empty() or not is_finite(height):return
	var ordinal:=_active_count(_texts)
	var i:=_available(_texts)
	if i<0:
		if _texts.size()>=TEXT_CAP:return
		_texts.append(_new_text())
		i=_texts.size()-1
	var slot:Dictionary=_texts[i]
	var label:Label3D=slot.node
	slot.height=height+.18*ordinal
	slot.color=color
	slot.age=0.0
	slot.active=true
	label.text=value
	label.position=Vector3(0,slot.height,0)
	label.modulate=color
	label.show()
	set_process(true)

func _release_text(slot:Dictionary)->void:
	var label:Label3D=slot.node
	label.hide()
	label.text=""
	slot.active=false
	slot.age=0.0

func _release_ring(slot:Dictionary)->void:
	var node:MeshInstance3D=slot.node
	node.hide()
	slot.active=false
	slot.age=0.0

func _process(delta:float)->void:
	advance_delta(delta)

func advance_delta(delta:float)->void:
	if not is_inside_tree() or get_tree().paused or not is_finite(delta) or delta<0:return
	var active:=false
	for slot in _texts:
		if not slot.active:continue
		slot.age+=delta
		if slot.age>=TEXT_DURATION:
			_release_text(slot)
			continue
		var label:Label3D=slot.node
		var age:float=slot.age
		label.position.y=float(slot.height)+.75*clampf(age/.72,0,1)
		var tint:Color=slot.color
		tint.a*=1.0-clampf((age-.12)/.72,0,1)
		label.modulate=tint
		active=true
	for slot in _rings:
		if not slot.active:continue
		slot.age+=delta
		if slot.age>=RING_DURATION:
			_release_ring(slot)
			continue
		var node:MeshInstance3D=slot.node
		var scale_factor:=lerpf(1.0,1.2,clampf(float(slot.age)/RING_DURATION,0,1))
		node.scale=Vector3(scale_factor,1,scale_factor)
		active=true
	set_process(active)

func clear()->void:
	for slot in _texts:_release_text(slot)
	for slot in _rings:_release_ring(slot)
	set_process(false)

func inspection()->Dictionary:
	return {"textNodes":_texts.size(),"ringNodes":_rings.size(),"activeTexts":_active_count(_texts),"activeRings":_active_count(_rings),"processing":is_processing()}
