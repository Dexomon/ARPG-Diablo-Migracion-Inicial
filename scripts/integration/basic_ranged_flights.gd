extends Node3D
## Original fantasy basic-attack presentation + one hit on contact.
## The existing Player resolver owns combat statistics, damage and receipts.
const CAP:=24
const SPEED:=40.0
# A finite lifetime/range protects the pool; no short-range gameplay cutoff.
const NEAR_GUIDE_RADIUS:=10.0
const HEIGHT:=.78
const LOOKS={
	"cazador":{"color":"#eed39a","length":.62,"width":.085,"orb":false},
	"arcanista":{"color":"#b2a0ff","length":.42,"width":.22,"orb":true},
	"nigromante":{"color":"#91e3c0","length":.52,"width":.15,"orb":false}
}
var _reach:=0.0
var _look:Dictionary={}
var _mesh:Mesh
var _material:StandardMaterial3D
var _trail_mesh:BoxMesh
var _trail_material:StandardMaterial3D
var _range_ring:MeshInstance3D
var _slots:Array[Dictionary]=[]

func configure(cls:String,reach:float)->bool:
	if not LOOKS.has(cls) or reach<=0.0 or not is_finite(reach) or _range_ring!=null:return false
	_reach=reach
	_look=LOOKS[cls]
	var tint:=Color(_look.color)
	_material=StandardMaterial3D.new()
	_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.albedo_color=tint
	_material.emission_enabled=true
	_material.emission=tint
	if _look.orb:
		var ball:=SphereMesh.new()
		ball.radius=float(_look.width)*.5
		ball.height=float(_look.width)
		_mesh=ball
	else:
		var dart:=BoxMesh.new()
		dart.size=Vector3(_look.width,_look.width,_look.length)
		_mesh=dart
	_trail_mesh=BoxMesh.new()
	_trail_mesh.size=Vector3(float(_look.width)*.55,float(_look.width)*.55,.85)
	_trail_material=StandardMaterial3D.new()
	_trail_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_trail_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_trail_material.albedo_color=Color(tint.r,tint.g,tint.b,.45)
	_range_ring=MeshInstance3D.new()
	var ring:=TorusMesh.new()
	var guide:=minf(reach,NEAR_GUIDE_RADIUS)
	ring.inner_radius=maxf(.01,guide-.045)
	ring.outer_radius=guide
	_range_ring.mesh=ring
	_range_ring.material_override=_trail_material
	_range_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_range_ring.position.y=.04
	add_child(_range_ring)
	_range_ring.hide()
	return true

func show_range(value:bool)->void:
	if is_instance_valid(_range_ring):_range_ring.visible=value

func _new_slot()->Dictionary:
	var visual:=Node3D.new()
	add_child(visual)
	visual.top_level=true
	var core:=MeshInstance3D.new()
	core.mesh=_mesh
	core.material_override=_material
	core.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(core)
	var trail:=MeshInstance3D.new()
	trail.mesh=_trail_mesh
	trail.material_override=_trail_material
	trail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.position.z=float(_look.length)*.5+.42
	visual.add_child(trail)
	visual.hide()
	return {"node":visual,"active":false}

func launch(origin:Vector3,direction:Vector3,resolver:Callable,report:Callable)->bool:
	if _mesh==null or not is_inside_tree() or not resolver.is_valid() or not report.is_valid() or not origin.is_finite() or not direction.is_finite():return false
	var heading:=Vector3(direction.x,0,direction.z).normalized()
	if heading.length_squared()<.001:return false
	var slot:Dictionary={}
	for row in _slots:
		if not row.active:slot=row;break
	if slot.is_empty():
		if _slots.size()>=CAP:return false
		slot=_new_slot()
		_slots.append(slot)
	var visual:Node3D=slot.node
	visual.global_position=origin+Vector3.UP*HEIGHT
	visual.look_at(visual.global_position+heading,Vector3.UP)
	visual.show()
	slot.active=true
	slot.direction=heading
	slot.left=_reach
	slot.resolve=resolver
	slot.report=report
	return true

func _retire(slot:Dictionary)->void:
	slot.active=false
	slot.node.hide()
	slot.erase("resolve")
	slot.erase("report")

func _finish(slot:Dictionary,target:Variant)->void:
	var resolver:Callable=slot.resolve
	var report:Callable=slot.report
	_retire(slot)
	var count:=0
	if is_instance_valid(target) and target is Node3D and target.is_in_group("enemies") and target.health.alive():
		if resolver.is_valid() and resolver.call(target):count=1
	if report.is_valid():report.call(count)

func tick(delta:float)->void:
	if not is_inside_tree() or get_tree().paused or delta<=0 or not is_finite(delta):return
	for slot in _slots:
		if not slot.active:continue
		var visual:Node3D=slot.node
		var distance:=minf(float(slot.left),SPEED*delta)
		var from:=visual.global_position
		var to:Vector3=from+Vector3(slot.direction)*distance
		var query:=PhysicsRayQueryParameters3D.create(from,to,1|4)
		query.hit_from_inside=true
		var impact:=get_world_3d().direct_space_state.intersect_ray(query)
		if not impact.is_empty():
			visual.global_position=impact.position
			_finish(slot,impact.get("collider"))
			continue
		visual.global_position=to
		slot.left=float(slot.left)-distance
		if slot.left<=.00001:_finish(slot,null)

func clear()->void:
	for slot in _slots:
		if slot.active:_retire(slot)
	show_range(false)

func inspection()->Dictionary:
	var active:=0
	for slot in _slots:
		if slot.active:active+=1
	return {"active":active,"allocated":_slots.size(),"range":_reach,"rangeVisible":is_instance_valid(_range_ring) and _range_ring.visible}
