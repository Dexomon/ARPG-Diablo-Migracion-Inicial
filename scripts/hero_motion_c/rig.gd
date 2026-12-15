extends RefCounted
## Build per-player tracks once. Never edit the imported GLB or move a body.
const Takes = preload("res://scripts/hero_motion_c/takes.gd")
const JOINTS := ["torso","head","armR","forearmR","armL","forearmL","legR","shinR","footR","legL","shinL","footL"]
const BONES := ["chest","head","upperarm_R","lowerarm_R","upperarm_L","lowerarm_L",
	"thigh_R","shin_R","foot_R","thigh_L","shin_L","foot_L"]
const LENGTH := {"idle":3.2,"walk":.60,"run":.43,"flinch":.24,"slip":.28,"lunge":.28}
const BANK := &"edran_c"
var _actor := ""
var _warrior := false
var _paths: Array[NodePath] = []
var _axes: Array[Quaternion] = []
var _rest: Array[Quaternion] = []
var _rise: NodePath
var _origin := Vector3.ZERO
var _reach := .62
var _scale := 1.0
var _chain := 0
var _next := 0

func install(model: Node3D, player: AnimationPlayer, cls: String) -> bool:
	if model == null or player == null or not Takes.BASIC.has(cls):
		return false
	var root := player.get_node_or_null(player.root_node)
	if root == null or player.has_animation_library(BANK):
		return false
	_actor = cls
	_warrior = cls == "guerrero" and not model.has_node("HeroRig")
	if not (_skeleton(root,model) if _warrior else _links(root,model)):
		return false
	var library := AnimationLibrary.new()
	for take in ["walk","run","idle"] + Takes.TAKES.keys():
		library.add_animation(take,_compile(take))
	return player.add_animation_library(BANK,library) == OK

func _links(root: Node, model: Node3D) -> bool:
	var modular := model.has_node("HeroRig")
	var key := "HeroRig" if modular else "rig-"+_actor.replace("í","i")
	var frame := model.find_child(key,true,false) as Node3D
	if frame == null:
		return false
	_rise = root.get_path_to(frame)
	_origin = frame.position
	if modular:
		_reach = .75
	else:
		_scale = 16.0 # 1/16 metre in the original rigid class models.
	for joint in JOINTS:
		var part := frame.find_child(joint,true,false) as Node3D
		if part == null:
			return false
		_paths.append(root.get_path_to(part))
		_axes.append(Quaternion(Vector3.UP,-PI*.5) if modular else Quaternion.IDENTITY)
		_rest.append(Quaternion.IDENTITY)
	return true

func _skeleton(root: Node, model: Node3D) -> bool:
	for node in model.find_children("*","Skeleton3D",true,false):
		var rig := node as Skeleton3D
		var pelvis := rig.find_bone("pelvis")
		if pelvis < 0:
			continue
		var path := str(root.get_path_to(rig)) + ":"
		_rise = NodePath(path+"pelvis")
		_origin = rig.get_bone_rest(pelvis).origin
		_reach = .86
		for bone in BONES:
			var idx := rig.find_bone(bone)
			if idx < 0:
				return false
			var parent := rig.get_bone_parent(idx)
			var basis := rig.get_bone_global_rest(parent).basis.orthonormalized()
			_paths.append(NodePath(path+bone))
			# Convert from authored +X forward to +Z, then to parent bone space.
			_axes.append(basis.get_rotation_quaternion().inverse()*Quaternion(Vector3.UP,-PI*.5))
			_rest.append(rig.get_bone_rest(idx).basis.orthonormalized().get_rotation_quaternion())
		return true
	return false

static func _angles(pitch: float, turn: float = 0, bank: float = 0) -> Quaternion:
	return Quaternion.from_euler(Vector3(deg_to_rad(bank),deg_to_rad(turn),deg_to_rad(pitch)))

func _pose(k: Array) -> Array[Quaternion]:
	var shoulder := 32.0 if _warrior else 0.0
	var pose: Array[Quaternion] = [
		_angles(-k[1],k[2],k[3]),_angles(k[1]*.56,-k[2]*.66,-k[3]*.52),
		_angles(k[4],0,-k[6])*_angles(0,0,shoulder),_angles(k[5]),
		_angles(k[7],0,k[9])*_angles(0,0,-shoulder),_angles(k[8])]
	for j in [10,12]:
		pose.append(_angles(k[j]))
		pose.append(_angles(-k[j+1]))
		pose.append(_angles(.86*(k[j+1]-k[j])))
	return pose

static func _extension(hip: float, knee: float) -> float:
	return .55*cos(deg_to_rad(hip))+.45*cos(deg_to_rad(hip-knee))

func _compile(take: String) -> Animation:
	var anim := Animation.new()
	anim.length = LENGTH.get(take,1.0)
	if take in ["idle","walk","run"]:
		anim.loop_mode = Animation.LOOP_LINEAR
	for path in _paths:
		var track := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(track,path)
		anim.track_set_interpolation_type(track,Animation.INTERPOLATION_CUBIC)
	var height := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(height,_rise)
	for k in Takes.keys(_actor,take):
		var t: float = k[0]*anim.length
		var pose := _pose(k)
		for i in pose.size():
			var axis := _axes[i]
			var value := axis*pose[i]*axis.inverse()*_rest[i]
			anim.rotation_track_insert_key(i,t,value.normalized())
		var stance := maxf(_extension(k[10],k[11]),_extension(k[12],k[13]))
		var offset: float = _reach*(stance-1.0)+k[14]
		anim.position_track_insert_key(height,t,_origin+Vector3.UP*offset*_scale)
	return anim

func basic(gear: String, duration: float) -> String:
	var now := Time.get_ticks_msec()
	_chain = (_chain+1)%3 if now <= _next else 0
	_next = now + roundi(duration*1000)+420
	if gear == "arco":
		return "draw"
	if _actor in ["arcanista","nigromante","cazador"]:
		return Takes.BASIC[_actor]
	if gear in ["garras","nudillos"] or _actor=="monje":
		return "slash" if _chain==2 else "palm"
	if gear=="daga" or _actor=="asesino":
		return "palm" if _chain==1 else "slash"
	if gear in ["hacha","mandoble","martillo","maza"]:
		return "cleave" if _chain==1 else "smash"
	return "smash" if _chain==2 else Takes.BASIC[_actor]

func resolve(clip: String, gesture: String) -> String:
	var take := gesture
	if take.is_empty():
		match clip:
			"idle","walk","run": take = clip
			"attack": take = Takes.BASIC[_actor]
			"hit": take = "flinch"
			"dodge": take = "slip" if _actor in ["asesino","cazador","monje","arcanista"] else "lunge"
			_: return ""
	return str(BANK)+"/"+take

func spell(kind: String, sustained: bool) -> String:
	return Takes.cast(_actor,kind,sustained)
