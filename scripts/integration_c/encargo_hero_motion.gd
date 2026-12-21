extends RefCounted
## Offsets in degrees applied once to an individual doll's freshly generated clips.
## Posture, lateral sway, arm spread, casting lift, dodge bank, recovery, handedness.
const STYLE := {
	"orvel":  [5, 2, 6, 3, 5, 4, -1],
	"lethari":[-2, 5, 2, 9, 7, 3, 1],
	"sairen": [1, 7, 4, 6, 9, 7, -1],
	"khorai": [3, 2, 5, 4, 3, 2, 1],
	"avarim": [4, 6, 8, 8, 11, 5, 1],
	"nethren":[2, 3, 7, 3, 4, 6, -1],
	"demares":[-3, 4, 5, 10, 8, 4, -1],
	"gharok": [7, 4, 9, 4, 6, 8, 1],
	"mavari": [6, 6, 3, 5, 12, 6, -1],
	"drakhen":[-1, 3, 8, 7, 6, 5, 1],
	"durgan": [4, 3, 7, 2, 4, 3, 1],
	"tharun": [2, 2, 10, 5, 3, 9, -1],
	"zareth": [5, 7, 3, 6, 8, 5, 1],
	"grivak": [8, 5, 4, 7, 10, 4, -1],
	"vaelun": [-3, 5, 3, 8, 9, 3, 1],
	"kireth": [3, 1, 8, 6, 5, 2, -1],
	"elyndar":[-2, 2, 6, 9, 4, 8, 1]
}

static func _offset(style: Array, action: String, joint: String, t: float) -> Quaternion:
	var lean: float = style[0]
	var sway: float = style[1]
	var spread: float = style[2]
	var lift: float = style[3]
	var bank: float = style[4]
	var recoil: float = style[5]
	var side: float = style[6]
	var beat := sin(TAU*t)
	var arc := sin(PI*t)
	var degrees := Vector3.ZERO
	var arm := -1.0 if joint=="armR" else 1.0
	match action:
		"idle","walk","run":
			var effort := .34 if action=="idle" else (1.0 if action=="walk" else 1.28)
			var swing := effort*beat
			if joint=="torso":
				degrees = Vector3(lean*(.8+.2*cos(2*TAU*t)),side*sway*swing,sway*swing*.48)
			elif joint=="head":
				degrees = Vector3(-lean*.55,side*sway*cos(TAU*t)*.65,-sway*swing*.4)
			else:
				degrees = Vector3(arm*spread*swing,0,arm*spread*(.68+.18*beat))
		"lunge","slip":
			if joint=="torso":
				degrees = Vector3((lean+2)*arc,side*bank*beat*.48,side*bank*arc)
			elif joint=="head":
				degrees = Vector3(-lean*arc,-side*bank*arc,-side*bank*arc*.4)
			else:
				degrees = Vector3(-arm*lift*beat,0,arm*arc*spread)
		"flinch","defeat":
			if joint=="head":
				degrees = Vector3(-recoil*arc,side*spread*arc,side*recoil*arc)
			elif joint=="torso":
				degrees = Vector3(-recoil*arc,side*recoil*beat,0)
			else:
				degrees = Vector3(-recoil*arc,0,arm*spread*arc)
		_:
			# Ease the body away from the human stance only outside the strike key.
			var spell := action in ["cast","invoke","ward","channel"]
			var wind := arc if spell else arc*minf(1.0,absf(t-.458333)*4.0)
			if joint=="torso":
				degrees = Vector3(lean*wind,side*sway*beat*wind,side*spread*.36*wind)
			elif joint=="head":
				degrees = Vector3(-lift*wind*.5,-side*sway*wind,0)
			else:
				degrees = Vector3(-lift*wind if spell else arm*recoil*beat*wind,0,arm*spread*wind)
	return Quaternion.from_euler(degrees*(PI/180.0))

static func apply(player: AnimationPlayer, key: String, tail: MeshInstance3D) -> void:
	if not STYLE.has(key): return
	var style: Array = STYLE[key]
	for clip in player.get_animation_list():
		var anim := player.get_animation(clip)
		var action := String(clip).get_file()
		for track in anim.get_track_count():
			if anim.track_get_type(track)!=Animation.TYPE_ROTATION_3D: continue
			var path := anim.track_get_path(track)
			var joint := String(path.get_name(path.get_name_count()-1))
			if joint not in ["head","torso","armR","armL"]: continue
			for i in anim.track_get_key_count(track):
				var time := anim.track_get_key_time(track,i)/anim.length
				var original: Quaternion = anim.track_get_key_value(track,i)
				anim.track_set_key_value(track,i,(original*_offset(style,action,joint,time)).normalized())
		if action=="defeat":
			# The original fall contains only root tracks. Preserve their landing.
			for bone in ["head","armR","armL"]:
				var track := anim.add_track(Animation.TYPE_ROTATION_3D)
				anim.track_set_path(track,NodePath("HeroRig/torso/"+bone))
				for t in [0.0,.32,.68,1.0]:
					anim.rotation_track_insert_key(track,t*anim.length,_offset(style,action,bone,t))
		if tail!=null:
			var track := anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(track,player.get_node(player.root_node).get_path_to(tail))
			for i in 13:
				var t := i/12.0
				var yaw := (.13+float(style[1])*.045)*sin(TAU*t)
				var rise := .11*cos(TAU*t)
				if action=="defeat":
					# Curl sideways as the torso tips back.
					yaw = lerpf(0.0,1.52,t)
					rise = 0.0
				anim.rotation_track_insert_key(track,t*anim.length,Quaternion.from_euler(Vector3(rise,yaw,0)))
