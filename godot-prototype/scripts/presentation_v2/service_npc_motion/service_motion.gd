extends Node3D
## Isolated service puppet; does not instantiate or animate the live NPC.
const Portraits=preload("res://scripts/presentation_v2/npc_portraits/portrait_catalog.gd")
const Services=preload("res://scripts/interior_core/service_catalog.gd")
const ROOT="res://assets/edran_service_npc_motion_v2/"
const STATES=["idle","greeting","work","conversation","departure"]
var _data:Dictionary={}
var _portraits:=Portraits.new()
var _body:Node3D
var _anim:AnimationPlayer
var _service:=""
var _visit:=""
var _revision:=-1
var _sequence:=-1
var _state:=""
var _reduced:=false
var _paused:=false
var _portrait:Dictionary={}
func _init()->void:
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-service-motion-1": _data=d
func catalog()->Array:
	return _data.get("rows",[]).duplicate(true)
func _row(id:String)->Dictionary:
	for r in _data.get("rows",[]):
		if r.serviceId==id: return r
	return {}
func _part(parent:Node3D,n:String,size:Vector3,p:Vector3,color:Color,round_part:bool=false)->void:
	var node:=MeshInstance3D.new()
	node.name=n
	if round_part:
		var mesh:=SphereMesh.new()
		mesh.radius=.5
		mesh.height=1
		mesh.radial_segments=12
		mesh.rings=6
		node.mesh=mesh
		node.scale=size
	else:
		var mesh:=BoxMesh.new()
		mesh.size=size
		node.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.92
	node.material_override=mat
	node.position=p
	parent.add_child(node)
func _pivot(parent:Node3D,n:String,p:Vector3)->Node3D:
	var node:=Node3D.new()
	node.name=n
	node.position=p
	parent.add_child(node)
	return node
func _build(r:Dictionary)->void:
	_body=Node3D.new()
	_body.name="ServicePuppet"
	add_child(_body)
	var torso:=_pivot(_body,"Torso",Vector3(0,.85,0))
	var left:=_pivot(torso,"Left",Vector3(-.31,.42,0))
	var right:=_pivot(torso,"Right",Vector3(.31,.42,0))
	var head:=_pivot(torso,"Head",Vector3(0,.64,0))
	var color:=Color(r.color)
	_part(torso,"Coat",Vector3(.57,.85,.38),Vector3(0,.16,0),color)
	_part(torso,"Apron",Vector3(.46,.61,.06),Vector3(0,.02,.22),color.darkened(.28))
	_part(head,"Face",Vector3(.38,.43,.36),Vector3(0,.18,0),Color("#b99171"),true)
	_part(head,"Cap",Vector3(.42,.16,.4),Vector3(0,.37,0),color.darkened(.35),true)
	for arm in [left,right]:
		_part(arm,"Sleeve",Vector3(.19,.42,.2),Vector3(0,-.2,0),color)
		_part(arm,"Hand",Vector3(.17,.18,.17),Vector3(0,-.47,0),Color("#b99171"),true)
	_part(_body,"LegL",Vector3(.21,.72,.24),Vector3(-.17,.36,0),Color("#302f30"))
	_part(_body,"LegR",Vector3(.21,.72,.24),Vector3(.17,.36,0),Color("#302f30"))
	# Simple decorative work prop, no physics or interaction.
	var prop_color:=Color("#b69b68")
	match r.prop:
		"hammer":
			_part(right,"Handle",Vector3(.08,.36,.08),Vector3(0,-.47,.13),Color("#76563e"))
			_part(right,"Tool",Vector3(.26,.14,.18),Vector3(0,-.25,.13),Color("#626e72"))
		"file":
			_part(right,"Tool",Vector3(.11,.39,.10),Vector3(0,-.44,.16),Color("#626e72"))
		"gem":
			_part(right,"Tool",Vector3(.17,.2,.17),Vector3(0,-.48,.13),Color("#579b9e"),true)
		"spoon":
			_part(right,"Tool",Vector3(.09,.35,.09),Vector3(0,-.45,.14),prop_color)
			_part(right,"Bowl",Vector3(.19,.12,.13),Vector3(0,-.22,.14),prop_color,true)
		"cup":
			_part(right,"Tool",Vector3(.2,.24,.2),Vector3(0,-.44,.15),prop_color)
		_:
			_part(right,"Tool",Vector3(.23,.29,.09),Vector3(0,-.43,.13),prop_color)
	_anim=AnimationPlayer.new()
	_body.add_child(_anim)
	_anim.root_node=NodePath("..")
	var lib:=AnimationLibrary.new()
	for state in STATES:
		var clip:Dictionary=r.clips[state]
		var anim:=Animation.new()
		anim.length=float(clip.duration)
		anim.loop_mode=Animation.LOOP_LINEAR if clip.loop else Animation.LOOP_NONE
		var paths=["Torso:rotation:x","Torso/Right:rotation:x","Torso/Left:rotation:x","Torso/Head:rotation:y"]
		for i in range(paths.size()):
			var track:=anim.add_track(Animation.TYPE_VALUE)
			anim.track_set_path(track,NodePath(paths[i]))
			for k in clip["keys"]:
				anim.track_insert_key(track,float(k[0]),float(k[i+1]))
		lib.add_animation(state,anim)
	_anim.add_animation_library("",lib)
func configure(dto:Dictionary)->bool:
	var sid:Variant=dto.get("serviceId")
	var visit:Variant=dto.get("visitId")
	var rev:Variant=dto.get("revision")
	var reduced:Variant=dto.get("reducedMotion",false)
	if not sid is String or not visit is String or visit.is_empty() or visit.length()>128 or not rev is int or rev<0 or not reduced is bool or dto.get("confirmed")!=true: return false
	var r:=_row(sid)
	var svc:=Services.get_service(sid)
	if r.is_empty() or svc.is_empty() or svc.npcId!=r.npcId: return false
	var same:bool=sid==_service and visit==_visit
	if same and rev<_revision: return false
	if same and rev==_revision and reduced==_reduced: return true
	if not same:
		clear()
		_build(r)
		_service=sid
		_visit=visit
		_portrait=_portraits.resolve(r.npcId,true,"standard",128)
		_state="idle"
		_anim.play("idle")
	_revision=rev
	_reduced=reduced
	if _reduced:
		_anim.seek(0.0,true)
		_anim.pause()
	elif not _paused:
		_anim.play(_state)
	return true
func consume(dto:Dictionary)->bool:
	var state:Variant=dto.get("state")
	var seq:Variant=dto.get("sequence")
	if _anim==null or dto.get("confirmed")!=true or dto.get("visitId")!=_visit or dto.get("serviceId")!=_service or dto.get("revision")!=_revision or not state is String or state not in STATES or not seq is int or seq<=_sequence: return false
	_sequence=seq
	if state==_state and state in ["idle","work","conversation"]: return true
	_state=state
	_anim.play(state,0.12)
	_anim.seek(0.0,true)
	if _paused or _reduced: _anim.pause()
	return true
func set_paused(value:bool)->void:
	_paused=value
	if _anim==null: return
	if value or _reduced: _anim.pause()
	elif not _state.is_empty(): _anim.play(_state)
func inspection()->Dictionary:
	return {"serviceId":_service,"visitId":_visit,"revision":_revision,"sequence":_sequence,"state":_state,"reducedMotion":_reduced,"paused":_paused,"portrait":_portrait.duplicate(),"clips":_anim.get_animation_list() if _anim!=null else PackedStringArray()}
func clear()->void:
	if is_instance_valid(_body):
		_body.free()
	_body=null
	_anim=null
	_portraits.clear()
	_portrait.clear()
	_service=""
	_visit=""
	_revision=-1
	_sequence=-1
	_state=""
	_paused=false
	_reduced=false
