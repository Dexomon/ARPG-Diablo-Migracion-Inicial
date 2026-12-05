extends RefCounted
## Opt-in presentation-only AnimationPlayer; never called by consume.
const CLIPS={"melee":"attack","projectile":"attack","area":"attack","dash":"run","beam":"attack","guard":"idle","heal":"idle","summon":"attack","status":"idle","impact":"hit","critical":"hit","rupture":"hit","death":"defeat"}
static func resolve(player:AnimationPlayer,kind:String)->String:
	if not is_instance_valid(player) or not CLIPS.has(kind): return ""
	var clip:String=CLIPS[kind]
	for candidate in (["dodge",clip,"walk"] if clip=="run" else [clip]):
		for name in player.get_animation_list():
			if String(name).get_slice("/",String(name).get_slice_count("/")-1)==candidate or String(name).ends_with("_"+candidate): return String(name)
	return ""
static func present(player:AnimationPlayer,kind:String)->bool:
	var name:=resolve(player,kind)
	if name.is_empty(): return false
	player.play(name,0.08)
	return true
