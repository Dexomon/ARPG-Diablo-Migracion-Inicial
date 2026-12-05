extends SceneTree
const Audio = preload("res://scripts/audio_feedback/combat_audio.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var audio := Audio.new()
	root.add_child(audio)
	var now := 0
	for kind in Audio.KINDS:
		print("Cue: ",kind)
		audio.consume({"id":"demo/"+kind,"kind":kind,"nowMs":now})
		await create_timer(0.72).timeout
		now+=720
		audio.advance(now)
	audio.clear()
	quit()
