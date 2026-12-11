extends SceneTree
const Audio = preload("res://scripts/audio_feedback/combat_audio.gd")
var failures := 0
var checks := 0
func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(reason)
func _initialize() -> void: call_deferred("run")
func event(id: String, kind: String, time: int) -> Dictionary:
	return {"id":id,"kind":kind,"nowMs":time,"position":Vector3.ZERO}
func run() -> void:
	var a := Audio.new()
	root.add_child(a)
	for kind in Audio.KINDS:
		for cue in Audio.KINDS[kind]:
			var stream = load(Audio.ROOT+cue+".wav")
			check(stream is AudioStreamWAV and stream.get_length() > 0.08 and stream.get_length() < 1.0,cue)
	var warmed:=a.prewarm()
	check(warmed>0 and a.inspection().cachedCues==warmed,"prewarm resources")
	a.clear(true)
	check(a.inspection().cachedCues==warmed and a.get_child_count()==0,"zone cleanup retains loaded cues")
	check(a.configure({"maxVoices":2}),"configure")
	check(a.consume(event("a","melee",0)),"melee")
	check(not a.consume(event("a","impact",0)),"dedup")
	check(not a.consume(event("b","melee",1)),"throttle")
	check(a.consume(event("c","impact",2)),"impact")
	check(a.consume(event("d","boss_warning",3)),"preempt")
	check(a.inspection().voices == 2 and "boss_warning" in a.inspection().cues,"cap")
	check(not a.consume(event("e","fire",2)),"stale")
	check(not a.consume(event("f","unknown",4)),"unknown")
	check(not a.configure({"sfx":NAN}),"nonfinite")
	check(a.configure({"muted":true}) and not a.consume(event("g","ice",5)),"mute")
	check(a.configure({"muted":false,"paused":true}) and not a.consume(event("h","heal",6)),"pause")
	check(a.configure({"paused":false,"master":0.5,"ui":0.3}),"unpause")
	check(a.advance(1000) and a.inspection().voices==0,"expiry")
	check(a.consume(event("i","ui_confirm",1000)),"UI")
	check(a.configure({"maxVoices":1}),"shrink")
	a.clear()
	check(a.get_child_count()==0 and a.inspection().seen==0,"cleanup")
	a.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("AUDIO ",checks-failures,"/",checks)
	quit(1 if failures else 0)
