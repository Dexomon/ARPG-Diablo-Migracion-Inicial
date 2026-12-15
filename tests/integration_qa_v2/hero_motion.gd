extends SceneTree
## For A's assembled candidate. This check requires Godot with imported assets.
const Hero = preload("res://scripts/player.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)

func _run() -> void:
	for cls in Classes.IDS:
		var hero := Hero.new()
		hero.character_class = cls
		hero.set_physics_process(false)
		root.add_child(hero)
		var ap: AnimationPlayer = hero.visual.animation_player
		var installed: bool = ap != null and ap.has_animation_library(&"edran_c")
		_check(installed,cls+" motion library")
		if installed:
			var lib := ap.get_animation_library(&"edran_c")
			_check(lib.get_animation_list().size()==16,cls+" clip count")
			for take in lib.get_animation_list():
				var clip := lib.get_animation(take)
				_check(clip.get_track_count()==13,cls+" joint count")
				ap.play("edran_c/"+str(take),0)
				ap.seek(clip.length*.46,true)
				_check(hero.position==Vector3.ZERO and hero.visual.position==Vector3.ZERO,cls+" root motion")
			hero.visual.play("dodge",true,.28)
			_check(ap.current_animation in ["edran_c/lunge","edran_c/slip"],cls+" dodge")
			hero.visual.cast_motion("shield",.35)
			_check(ap.current_animation=="edran_c/ward",cls+" guard")
			hero.visual.play("defeat",true)
			_check(hero.visual.current_clip=="defeat",cls+" authored defeat")
		hero.free()
	print("GODOT-075C failures ",failures)
	quit(1 if failures else 0)
