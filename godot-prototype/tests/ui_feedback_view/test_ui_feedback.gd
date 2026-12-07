extends SceneTree
const Feedback=preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const Combat=preload("res://scripts/audio_feedback/combat_audio.gd")
const Demo=preload("res://scenes/qa/ui_feedback_demo.tscn")
var checks:=0
var failures:=0
func check(ok:bool,reason:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(reason)
func _initialize()->void: call_deferred("run")
func ev(id:String,kind:String,now:int,label:String="")->Dictionary:
	return {"id":id,"kind":kind,"nowMs":now,"label":label}
func ctx(now:int,prox:String,obj:String,revision:int)->Dictionary:
	return {"nowMs":now,"proximityId":prox,"objectiveId":obj,"objectiveRevision":revision}
func run()->void:
	for kind in Feedback.KINDS:
		var stream:=load(Feedback.ROOT+kind+".wav") as AudioStreamWAV
		check(stream!=null,"WAV "+kind)
		if stream!=null:
			check(stream.get_length()>=.08 and stream.get_length()<=.4,"duration "+kind)
			check(stream.mix_rate==22050 and stream.data.size()>0 and not stream.stereo,"format "+kind)
	var f:=Feedback.new()
	f.simulate_playback=true
	root.add_child(f)
	check(f.inspection().poolSize==3 and f.get_child_count()==3,"fixed pool")
	var init:=f.inspection()
	check(not f.configure({"ui":NAN}),"bad gain")
	check(not f.configure({"maxVoices":4,"muted":true}),"atomic bad options")
	check(f.inspection().settings==init.settings,"atomic")
	check(not f.consume(ev("","open",0)),"empty id")
	check(not f.consume(ev("bad","unknown",0)),"unknown event")
	check(not f.consume(ev("bad","open",0,"False\nlabel")),"bad label")
	check(f.consume(ev("a","open",0)),"open")
	check(f.notice().active and f.notice().kind=="open" and f.notice().offsetPx>0,"normal motion")
	check(not f.consume(ev("a","open",1)),"duplicate")
	check(f.consume(ev("a2","open",2)) and f.inspection().played==1 and f.inspection().throttled==1,"rapid open accepted but throttled")
	check(not f.consume(ev("late","close",1)),"stale")
	check(f.advance(100) and is_equal_approx(f.notice().offsetPx,0.0),"motion finishes")
	check(f.configure({"maxVoices":1}),"set cap")
	check(f.consume(ev("b","deny",110)) and f.inspection().activeKinds==["deny"],"deny preempts")
	check(f.consume(ev("c","section",111)) and f.notice().kind=="deny" and f.inspection().voices==1,"warning retained")
	check(f.configure({"reducedMotion":true}) and f.notice().offsetPx==0 and f.notice().opacity==1.0,"reduced")
	check(f.configure({"muted":true}) and f.inspection().voices==0,"mute stops")
	check(f.consume(ev("d","objective",112))==false,"context-only kind")
	check(f.consume(ev("e","confirm",1800)) and f.notice().kind=="confirm" and f.inspection().voices==0,"visual remains when mute")
	check(f.configure({"muted":false,"ui":0}),"zero UI")
	check(f.consume(ev("f","equip",2000)) and f.inspection().voices==0,"zero UI silent")
	check(f.configure({"ui":.65,"maxVoices":3}),"restore")
	f.clear()
	check(f.inspection().clock==-1 and f.inspection().seen==0 and not f.notice().active,"clear")
	check(f.set_context(ctx(0,"","quest",0)) and f.inspection().voices==0,"bootstrap silent")
	check(f.set_context(ctx(10,"p1","quest",0)) and f.notice().kind=="proximity","entry")
	var played:int=f.inspection().played
	for i in range(11,111):
		check(f.set_context(ctx(i,"p1","quest",0)),"poll")
	check(f.inspection().played==played,"no proximity spam")
	check(f.set_context(ctx(200,"","quest",0)),"exit")
	check(f.set_context(ctx(1000,"p1","quest",0)) and f.inspection().played==played,"reenter throttled")
	check(f.set_context(ctx(1100,"p1","quest",1)) and f.notice().kind=="objective","objective change")
	played=f.inspection().played
	check(f.set_context(ctx(1101,"p1","quest",1)) and f.inspection().played==played,"objective poll")
	check(not f.set_context(ctx(1102,"p1","quest",0)),"objective rollback rejected")
	check(not f.set_context(ctx(0,"","quest",1)),"stale context")
	check(f.set_context(ctx(2000,"p1","quest2",0)) and f.notice().kind=="objective","new objective rev reset")
	f.clear()
	# Real peer compatibility, no mutation of peer settings or clock. Simulate only output in dummy driver.
	var combat:=Combat.new()
	combat.simulate_playback=true
	root.add_child(combat)
	check(combat.configure({"maxVoices":3}),"peer configure")
	check(combat.consume({"id":"combat-a","kind":"melee","nowMs":0}),"real D API melee")
	check(combat.consume({"id":"combat-b","kind":"critical","nowMs":0}),"real D API critical")
	var peer_before:Dictionary=combat.inspection()
	check(f.configure({"sharedMaxVoices":3,"maxVoices":3}) and f.bind_combat_audio(combat),"bind real D")
	check(f.inspection().effectiveMaxVoices==1 and f.inspection().peerVoices==2,"budget")
	check(f.consume(ev("ui1","open",0)) and f.inspection().voices==1,"shared budget")
	check(combat.inspection()==peer_before,"peer unchanged")
	check(combat.consume({"id":"combat-c","kind":"boss_warning","nowMs":0}),"peer fills")
	check(f.advance(1) and f.inspection().voices==0 and f.inspection().effectiveMaxVoices==0,"trim")
	check(f.consume(ev("ui2","deny",2)) and f.inspection().voices==0,"shared cap")
	f.clear()
	check(combat.inspection().voices==3,"clear not peer")
	check(f.bind_combat_audio(null),"unbind")
	combat.clear()
	combat.queue_free()
	f.clear()
	# Ledger bounded even under adversarial event bursts.
	check(f.configure({"muted":true}),"muted ledger")
	for i in range(Feedback.LEDGER_LIMIT): check(f.consume(ev("burst"+str(i),"section",0)),"ledger")
	check(not f.consume(ev("overflow","section",0)) and f.inspection().seen==Feedback.LEDGER_LIMIT,"bounded")
	check(f.advance(30001) and f.inspection().seen==0,"pruned")
	f.clear()
	f.queue_free()
	await process_frame
	# Real playback smoke with elapsed real time to drain Godot dummy driver; no audio quality claim.
	var real:=Feedback.new()
	root.add_child(real)
	check(not real.simulate_playback and real.consume(ev("real","confirm",0)),"real player")
	check(real.inspection().voices==1 and real.get_child(0).stream is AudioStreamWAV and real.get_child(0).playing,"playing waveform")
	await create_timer(.25).timeout
	check(real.advance(300) and real.inspection().voices==0,"real expiry")
	real.queue_free()
	await create_timer(.20).timeout
	# Demo at two sizes, real layout and binding.
	for dims in [Vector2i(960,540),Vector2i(1280,720)]:
		var v:=SubViewport.new()
		v.size=dims
		root.add_child(v)
		var d:=Demo.instantiate()
		v.add_child(d)
		d.set_process(false)
		await process_frame
		await process_frame
		var screen:=Rect2(Vector2.ZERO,Vector2(dims))
		var state:Dictionary=d.inspection()
		for rect in state.buttonRects: check(screen.encloses(rect),"visible control "+str(dims))
		check(screen.encloses(state.notice.rect) and screen.encloses(state.sliderRect),"notice and slider visible")
		for kind in Feedback.ACTIONS:
			d.step(d._clock+2000)
			check(d.fire(kind),"demo event")
			check(d.inspection().notice.text==Feedback.DESCRIPTORS[kind].label,"bound notice")
		d.feedback.configure({"reducedMotion":true})
		d.step(d._clock+2000)
		d.context(true,true)
		var notice:Dictionary=d.inspection().notice
		check(notice.text=="Objetivo actualizado" and notice.opacity==1.0 and notice.inset==10,"reduced actual view")
		d.feedback.clear()
		v.queue_free()
		await process_frame
	print("UI_FEEDBACK ",checks-failures,"/",checks)
	quit(1 if failures else 0)
