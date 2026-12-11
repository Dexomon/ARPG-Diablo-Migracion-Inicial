extends SceneTree
const Table=preload("res://scripts/presentation_v2/skills/skill_presentation.gd")
const View=preload("res://scripts/presentation_v2/skills/skill_fx_view.gd")
var checks:=0
var failures:=0
var audio_calls:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func sink(_event:Dictionary)->bool:
	audio_calls+=1
	return true
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var table:=Table.new()
	var total:=0
	for cls in Table.CLASSES:
		for i in range(20):
			for rune in range(-1,5):
				var row:=table.lookup(cls+"/"+str(i),rune)
				check(not row.is_empty(),"mapper parity")
				if not row.is_empty(): total+=1
	check(total==840,"variants")
	var view:=View.new()
	root.add_child(view)
	view.bind_audio_sink(Callable(self,"sink"))
	check(view.configure({"maxEffects":4,"maxWarnings":2,"reducedMotion":true,"flash":false}),"configure")
	var event:={"id":"qa/1","skillId":"guerrero/0","runeIndex":-1,"operationIndex":0,"nowMs":0,
		"phase":"effect","position":Vector3.ZERO,"durationMs":300,"radius":2.0,"playAudio":true}
	check(view.consume(event).accepted,"effect")
	check(audio_calls==1,"one audio")
	check(not view.consume(event).accepted,"duplicate")
	check(audio_calls==1,"no duplicate audio")
	for i in range(3):
		var warning:=event.duplicate()
		warning.id="warning/"+str(i)
		warning.phase="warning"
		warning.warningShape="circle"
		var result:=view.consume(warning)
		check(result.accepted==(i<2),"warning cap")
	check(audio_calls==1,"no implicit warning audio")
	check(view.inspection().warnings==2,"warnings")
	check(view.cancel("warning/0",0),"cancel warning")
	check(view.cancel("qa/1",0),"cancel effect")
	check(view.advance(301),"advance")
	check(view.inspection().warnings==0,"expire")
	check(view.inspection().effects.active==0,"effects")
	check(view.configure({"paused":true}),"pause")
	check(not view.advance(302),"frozen")
	check(view.configure({"paused":false}),"resume")
	check(view.advance(302),"clock")
	view.clear()
	check(view.inspection().seen==0,"clear dedup")
	check(view.inspection().particles==0,"particles")
	check(view.inspection().warningPool==8,"fixed pool")
	view.free()
	print("SKILL_PRESENTATION ",checks-failures,"/",checks)
	quit(1 if failures else 0)
