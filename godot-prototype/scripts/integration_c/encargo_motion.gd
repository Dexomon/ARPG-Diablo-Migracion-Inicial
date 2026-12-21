extends RefCounted
## Local accents only. Feet, root tracks, attack windows and steering stay authored.
const LIB := &"edran_field"
const GROUPS := {
	"hunter":["wolf","wolfdark","frostwolf"],
	"web":["spider","matriarca-arana","scorp"],
	"wing":["bat","dragon-ancestral"],
	"spell":["cultist","mage","ghost","wraith","senor-vacio","imp","lavaImp"],
	"bow":["archer","archerS"],
	"mass":["treant","ogre","golem","coloso-magma"],
	"blade":["ghoul","skeleton","knight","goblin","rey-esqueleto"],
	"gel":["slime"]
}
static var _cache := {}

static func group(family: String) -> String:
	for key in GROUPS:
		if family in GROUPS[key]:
			return key
	return "blade"

static func accent(part: String, style: String, run: bool, phase: float) -> Vector3:
	var p := TAU*phase
	var beat := sin(p)
	var second_beat := sin(2.0*p)
	var side := -1.0 if part.ends_with("L") or part.ends_with("_-1") else 1.0
	var lift := .5-.5*cos(p)
	var hand := part.begins_with("arm") or part.begins_with("upper") or part.begins_with("sleeve")
	if part=="head" or part=="neck":
		match style:
			"hunter": # sniff in short pulses, then lock the gaze
				return Vector3(.28*lift+.061*second_beat,.21*beat,.04*beat) if not run else Vector3(.09+.052*second_beat,.03*beat,0)
			"wing": return Vector3(-.14*beat,.25*beat if not run else .04*beat,.05*second_beat)
			"web": return Vector3(.09*second_beat,.12*beat,0)
			_: return Vector3(.055*second_beat,.22*beat if not run else .04*beat,.05*beat)
	if part.begins_with("tail"):
		return Vector3(.08*second_beat,.32*beat if run else .19*second_beat,0)
	if part.begins_with("wing"):
		return Vector3(.11*beat,.17*side*lift,side*(.22*second_beat if run else .31*lift))
	if part.begins_with("claw") or part.begins_with("fang"):
		return Vector3(.09*second_beat,side*(.21+.12*second_beat if run else .24*lift),.1*beat)
	if part=="abdomen":
		return Vector3(.08*second_beat,.16*beat,.09*beat)
	if part=="jaw":
		return Vector3(0,0,-.23*lift)
	if part in ["spine","torso","body"]:
		return Vector3(.07*lift,.085*beat,.04*second_beat)
	if hand:
		match style:
			"bow": return Vector3(.36 if run else .21*lift,.1*side*beat,-.14*side)
			"spell": return Vector3(.18*second_beat+.18,side*.2*beat,side*(.48 if run else .36*lift))
			"mass": return Vector3(.21*beat*side,.13*side*lift,side*.11)
			"blade": return Vector3(.32*lift if run else .14*second_beat,.12*side*beat,.18*side*lift)
	return Vector3.ZERO

static func _fixed_track(part: String) -> bool:
	var name := part.to_lower()
	for prefix in ["root","pelvis","hips","leg","thigh","shin","knee","foot","ankle","heel","toe","paw"]:
		if name.begins_with(prefix):
			return true
	return false

static func _build(source: Animation, style: String, run: bool) -> Animation:
	var out := source.duplicate() as Animation
	out.loop_mode = Animation.LOOP_LINEAR
	for track in source.get_track_count():
		var mode := source.track_get_type(track)
		if not source.track_get_key_count(track):
			continue
		var path := source.track_get_path(track)
		var part := str(path.get_subname(0)) if path.get_subname_count()>0 else str(path.get_name(path.get_name_count()-1))
		var gel := style=="gel" and mode==Animation.TYPE_SCALE_3D and part=="body"
		if not gel and (mode!=Animation.TYPE_ROTATION_3D or _fixed_track(part)):
			continue
		var accents: Array[Vector3] = []
		if not gel:
			for i in 25:
				accents.append(accent(part,style,run,float(i)/24.0))
			# Keep authored tracks exactly when this style adds no gesture.
			if accents.all(func(value: Vector3): return value.is_zero_approx()):
				continue
		for k in range(out.track_get_key_count(track)-1,-1,-1):
			out.track_remove_key(track,k)
		for i in 25:
			var phase := float(i)/24.0
			var stamp := phase*source.length
			if gel:
				var width := 1.0+(.11 if run else .06)*sin(phase*TAU*2)
				var scale_at := source.scale_track_interpolate(track,stamp)
				out.scale_track_insert_key(track,stamp,scale_at*Vector3(width,1.0/(width*width),width))
			else:
				var q := source.rotation_track_interpolate(track,stamp)
				var extra := Quaternion.from_euler(accents[i])
				out.rotation_track_insert_key(track,stamp,(q*extra).normalized())
	return out

static func play(visual, style: String, run: bool) -> void:
	var player: AnimationPlayer = visual.animation_player
	var action := "walk" if run else "idle"
	if player==null:
		return
	var name := StringName("edran_field/"+action)
	if visual.current_clip==action and player.current_animation==name:
		return
	if not player.has_animation_library(LIB):
		player.add_animation_library(LIB,AnimationLibrary.new())
	var library := player.get_animation_library(LIB)
	if not library.has_animation(action):
		for key in player.get_animation_list():
			if key.begins_with("edran_field/") or (key.get_file()!=action and not key.ends_with("_"+action)):
				continue
			var source := player.get_animation(key)
			var cache_key := "%d/%s/%s"%[source.get_instance_id(),style,action]
			if not _cache.has(cache_key):
				if _cache.size()>=128:
					_cache.clear()
				_cache[cache_key] = _build(source,style,run)
			library.add_animation(action,_cache[cache_key])
			break
	if not library.has_animation(action):
		visual.play(action)
		return
	visual.current_clip = action
	player.play(name,.11,1.0 if run else .82)
	# Offset each instance so a whole group does not scan in unison.
	player.seek(player.current_animation_length*float(visual.get_instance_id()%113)/113.0)
