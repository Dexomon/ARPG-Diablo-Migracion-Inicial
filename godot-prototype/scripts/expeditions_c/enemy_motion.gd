extends RefCounted
## Family, gesture, impact motif, shadow, highlight. Rendering only.
const STYLES := {
	"goblin":["cut","slash","#c25233","#fff4ad"],
	"wolf":["pounce","jaws","#df7134","#fff4cf"],
	"spider":["pounce","venom","#7cb52a","#e4ff91"],
	"archer":["draw","bolt","#cf6232","#ffedba"],
	"treant":["heavy","roots","#84943b","#ffe788"],
	"wolfdark":["pounce","claws","#9842bb","#faa6ff"],
	"cultist":["ritual","hex","#ad3fbb","#ffd0ff"],
	"skeleton":["cut","bone","#bd713b","#fff7cc"],
	"bat":["dive","wing","#be4679","#ffc2f0"],
	"mage":["ritual","prism","#7f4ec9","#e6c9ff"],
	"ogre":["heavy","smash","#c55c24","#ffc779"],
	"scorp":["sting","sting","#97ac12","#f0fc84"],
	"ghoul":["cut","claws","#ac2037","#ffbea0"],
	"archerS":["draw","barb","#b18042","#fff8c7"],
	"ghost":["drift","shroud","#328eb3","#a6fff5"],
	"golem":["heavy","crags","#7b93ac","#cfe9ff"],
	"frostwolf":["pounce","frost","#388cd5","#ceffff"],
	"wraith":["drift","tendril","#843cce","#fab2ff"],
	"knight":["cut","cleave","#ae713d","#ffeaba"],
	"imp":["cast","cinder","#ff5c1e","#fff580"],
	"lavaImp":["cast","lava","#e72e19","#ffcc55"],
	"slime":["squash","splash","#55ad2d","#ceff5d"],
	"rey-esqueleto":["heavy","crown","#c17838","#ffed9c"],
	"matriarca-arana":["sting","web","#a49370","#f7ffd0"],
	"coloso-magma":["heavy","volcano","#ff4315","#fff380"],
	"senor-vacio":["ritual","vortex","#6a32c2","#ed99ff"],
	"dragon-ancestral":["breath","flame","#dc3614","#ffec60"]
}
const PULSE := ["ritual","pulse","#cf3479","#ffe6ae"]
const LIBRARY := &"edran_hostile"
# Source clips often strike halfway through windup. Sample their anticipation
# first, place extension at contact, then spend a short tail on recovery.
const TIMES := [0.0,0.16,0.36,0.57,0.74,0.86,0.94,1.0,1.08,1.19,1.32]
const SOURCE := [0.0,0.05,0.11,0.17,0.19,0.24,0.35,0.5,0.71,0.90,1.0]
static var _cache := {}

static func family(creature_id: String, boss: bool) -> String:
	for key in STYLES:
		if creature_id==key or creature_id.ends_with("-"+key): return key
	return "rey-esqueleto" if boss else "skeleton"

static func gesture(kind: String, t: float) -> Vector3:
	# Pitch, roll and forward reach of the visible torso. The root body,
	# target selection and the floor footprint stay under simulation control.
	var gather := sin(PI*clampf(t/.91,0,1))
	var strike := smoothstep(.73,1.0,t)*(1.0-smoothstep(1.0,1.32,t))
	match kind:
		"pounce": return Vector3(.15*gather-.19*strike,.05*gather,.36*strike-.12*gather)
		"dive": return Vector3(-.28*gather+.4*strike,-.32*gather,.39*strike)
		"draw": return Vector3(-.09*gather+.09*strike,.14*gather-.14*strike,-.14*gather)
		"heavy": return Vector3(-.26*gather+.32*strike,.16*gather-.12*strike,.18*strike)
		"ritual": return Vector3(-.18*gather+.18*strike,0,.1*strike)
		"drift": return Vector3(-.15*gather+.21*strike,.19*gather,-.18*gather+.23*strike)
		"breath": return Vector3(-.21*gather+.22*strike,.06*gather,.18*strike)
		"sting": return Vector3(-.12*gather+.14*strike,-.15*gather,.22*strike)
		"squash": return Vector3(.06*gather,-.18*strike,.24*strike)
		"cast": return Vector3(-.13*gather+.25*strike,.22*gather-.24*strike,.15*strike)
	return Vector3(-.09*gather+.145*strike,.26*gather-.24*strike,.225*strike)

static func rise(kind: String, t: float) -> float:
	var wind := sin(PI*clampf(t/.95,0,1))
	var leap := sin(PI*clampf((t-.72)/.56,0,1))
	match kind:
		"dive": return .38*wind-.17*leap
		"drift","ritual": return .16*wind
		"pounce": return -.07*wind+.19*leap
		"heavy": return .045*wind-.045*leap
		"squash": return .24*leap
	return 0.0

static func _joint(part: String, kind: String, t: float) -> Vector3:
	var pull := sin(PI*clampf(t/.95,0,1))
	var thrust := sin(PI*clampf((t-.75)/.50,0,1))
	var sign_x := -1.0 if part.ends_with("L") or part.ends_with("_-1") else 1.0
	if part.begins_with("arm") or part.begins_with("sleeve"):
		match kind:
			"draw":
				return Vector3(.64*pull+.27*thrust,sign_x*.22*pull,(-.49 if sign_x<0 else .18)*pull)
			"cast","ritual","drift": return Vector3(.68*pull+.42*thrust,sign_x*.34*thrust,sign_x*.51*pull)
			"heavy": return Vector3(.46*pull-.16*thrust,sign_x*.25*pull,sign_x*.28*pull)
			"cut": return Vector3(.34*pull,sign_x*(.54*pull-.46*thrust),sign_x*.37*pull)
	if part.begins_with("wing"):
		return Vector3(0,sign_x*(.34*pull-.2*thrust),sign_x*(.4*pull-.38*thrust))
	if part.begins_with("claw") or part.begins_with("fang"):
		return Vector3(-.22*pull+.27*thrust,sign_x*(.4*pull-.29*thrust),0)
	if part=="head": return Vector3(-.19*pull+.24*thrust,.085*pull,0)
	if part=="jaw": return Vector3(0,0,-.4*thrust)
	if part=="torso": return Vector3(0,(-.19*pull+.24*thrust) if kind=="cut" else .085*pull,0)
	if part.begins_with("tail"): return Vector3(.59*pull-.52*thrust if kind=="sting" else .11*pull,.23*pull,0)
	return Vector3.ZERO

static func _bake(source: Animation, kind: String) -> Animation:
	var clip := Animation.new()
	clip.length=1.32
	for idx in source.get_track_count():
		var mode := source.track_get_type(idx)
		if mode not in [Animation.TYPE_ROTATION_3D,Animation.TYPE_POSITION_3D,Animation.TYPE_SCALE_3D] or source.track_get_key_count(idx)==0: continue
		var path := source.track_get_path(idx)
		if path.get_name_count()==0: continue
		var part := str(path.get_name(path.get_name_count()-1))
		var track := clip.add_track(mode)
		clip.track_set_path(track,path)
		for i in TIMES.size():
			var t: float = TIMES[i]
			var stamp: float = source.length*SOURCE[i]
			match mode:
				Animation.TYPE_ROTATION_3D:
					var q := source.rotation_track_interpolate(idx,stamp)
					var extra := Quaternion.from_euler(_joint(part,kind,t))
					clip.rotation_track_insert_key(track,t,(q*extra).normalized())
				Animation.TYPE_POSITION_3D:
					clip.position_track_insert_key(track,t,source.position_track_interpolate(idx,stamp))
				Animation.TYPE_SCALE_3D:
					var scale_at := source.scale_track_interpolate(idx,stamp)
					if kind=="squash":
						var squeeze := .19*sin(PI*clampf(t/.91,0,1))
						scale_at*=Vector3(1+squeeze,1-squeeze,1+squeeze)
					clip.scale_track_insert_key(track,t,scale_at)
	return clip

static func play(visual, kind: String, windup: float) -> void:
	var player: AnimationPlayer = visual.animation_player
	if player==null: return
	var source_name := &""
	for key in player.get_animation_list():
		if key.get_file()=="attack" or key.ends_with("_attack"):
			source_name=StringName(key)
			break
	if source_name==&"":
		visual.play("attack",true,windup)
		return
	if not player.has_animation_library(LIBRARY):
		player.add_animation_library(LIBRARY,AnimationLibrary.new())
	var library := player.get_animation_library(LIBRARY)
	if not library.has_animation(kind):
		var original := player.get_animation(source_name)
		var cache_key := "%s/%s"%[original.get_instance_id(),kind]
		if not _cache.has(cache_key):
			if _cache.size()>=96: _cache.clear()
			_cache[cache_key]=_bake(original,kind)
		var clip: Animation = _cache[cache_key]
		if clip.get_track_count()==0:
			visual.play("attack",true,windup)
			return
		library.add_animation(kind,clip)
	visual.current_clip="attack"
	player.play("edran_hostile/"+kind,minf(.09,windup*.12),1.0/maxf(windup,.001))
