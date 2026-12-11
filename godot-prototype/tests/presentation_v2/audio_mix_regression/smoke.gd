extends SceneTree
const Fixture=preload("res://scripts/presentation_v2/audio_mix_regression/fixture.gd")
const Director=preload("res://scripts/presentation_v2/ambient_sound_expansion/director.gd")
const Audio=preload("res://scripts/presentation_v2/creature_audio_identity/identity_audio.gd")
const Skills=preload("res://scripts/presentation_v2/skills/skill_fx_view.gd")
var failures:Array[String]=[]
var sink_calls:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,msg:String)->void:
	if not ok:failures.append(msg)
func _run()->void:
	var d:=Director.new()
	var a:=Audio.new()
	var v:=Skills.new()
	# Always simulate playback; even a graphical run produces no actual sound.
	d.simulate_playback=true
	a.simulate_playback=true
	root.add_child(d)
	root.add_child(a)
	root.add_child(v)
	v.bind_audio_sink(func(event):
		sink_calls+=1
		return a.consume(event))
	_check(d.warmup_expansion(Fixture.AMBIENCE).get("cached")==20,"ambience import")
	_check(a.warmup_identity(Fixture.FAMILIES).get("cached")==66,"identity import")
	_check(a.configure({"maxVoices":4,"master":.5,"sfx":.7,"ui":.4}),"pool mix")
	_check(d.configure({"master":.5,"music":.4,"ambience":.7}),"director mix")
	var now:=0
	for act in range(5):
		var context:={"zoneId":"f"+str(act),"biome":Director.BIOMES[act],"mode":Fixture.MODES[act%3],"nowMs":now,"paused":false,"actIndex":act,"ambientEnvironment":"open","environmentConfirmed":true}
		_check(d.set_context(context),"context")
		now+=1000
		_check(d.advance(now),"advance director")
		_check(d.inspection().players==4,"director cap")
	for family in Fixture.FAMILIES:
		for semantic in ["presence","attack","defeat"]:
			var event:=Fixture.creature_event(family,semantic,now)
			_check(a.consume(event),"confirmed creature "+family+"/"+semantic)
			_check(not a.consume(event),"duplicate")
			_check(a.inspection().voices<=4 and a.get_child_count()==32,"pool cap")
			now+=1000
			a.advance(now)
	for row in Fixture.SKILLS:
		var event:=Fixture.skill_event(row,now,true)
		var before:=sink_calls
		var result:=v.consume(event)
		_check(result.audio and sink_calls==before+1,"single skill sink "+row.skillId)
		v.consume(event)
		_check(sink_calls==before+1,"duplicate skill sink")
		now+=1000
		var silent:=Fixture.skill_event(row,now,false)
		v.consume(silent)
		_check(sink_calls==before+1,"audio opt-out")
		now+=1000
		var warning:=Fixture.skill_event(row,now,true,"warning")
		v.consume(warning)
		_check(sink_calls==before+1,"warning must not emit extra cue")
		now+=1000
	# Four event categories use the same pool under burst, not one per producer.
	for i in range(32):
		var kind:String=["melee","impact","fire","ui_confirm","critical","boss_warning"][i%6]
		a.consume({"id":"burst/"+str(i),"kind":kind,"nowMs":now+i*10,"position":Vector3.ZERO})
		_check(a.inspection().voices<=4,"burst cap")
	now+=320
	a.advance(now)
	d.advance(now)
	v.advance(now)
	_check(a.configure({"paused":true}) and d.configure({"paused":true}) and v.configure({"paused":true}),"pause")
	_check(not a.advance(now+1) and not d.advance(now+1) and not v.advance(now+1),"pause clock")
	_check(not a.consume({"id":"paused","kind":"ui_error","nowMs":now}),"paused event")
	_check(a.configure({"paused":false,"muted":true}) and d.configure({"paused":false,"muted":true}) and v.configure({"paused":false}),"mute")
	for channel in d.inspection().channels.values():
		for slot in channel:_check(slot.db<=-79.9,"muted ambient slot")
	_check(not a.consume({"id":"muted","kind":"ui_error","nowMs":now}),"muted event")
	for player in a.get_children():
		if player.stream!=null:_check(player.volume_db<=-79.9,"muted active voice")
	v.clear()
	v.bind_audio_sink(Callable())
	a.release_identity()
	d.release_expansion()
	_check(a.inspection().voices==0 and a.inspection().identityCached==0,"pool cleanup")
	_check(d.inspection().expandedCached==0 and d.inspection().target.ambience=="","director cleanup")
	v.free()
	a.free()
	d.free()
	for error in failures:push_error(error)
	print("AUDIO MIX fixture failures=",failures.size()," (simulated only)")
	quit(0 if failures.is_empty() else 1)
