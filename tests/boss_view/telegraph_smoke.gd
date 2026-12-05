extends SceneTree
const View := preload("res://scripts/boss_view/telegraph.gd")
const Bosses := preload("res://scripts/boss_core/boss_catalog.gd")
const State := preload("res://scripts/boss_core/state.gd")
var checks:=0
var failed:=0
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func _initialize() -> void:
	call_deferred("run")
func feed(v: Node3D,s: Dictionary,c: Dictionary,t: int) -> Dictionary:
	var r:=State.advance(s,c,t)
	check(not r.is_empty(),"state advance")
	v.advance(t)
	for intent in r.intents:
		var before: Dictionary=intent.duplicate(true)
		check(v.consume(intent),"consume "+intent.kind+"/"+intent.mechanicId)
		check(intent==before,"intent immutable")
		var report: Dictionary=v.inspection()
		check(not v.consume(intent) and v.inspection()==report,"replay rejected")
		check(v.get_child_count()<=3 and report.meshes<=3,"mesh cap")
		for node in v.get_children():
			check(node is MeshInstance3D and node.mesh!=null and node.mesh.get_surface_count()==1,"mesh real, no physical node")
	return r
func run() -> void:
	var v:=View.new()
	root.add_child(v)
	check(not v.configure("bad ?") and not v.consume({}),"invalid initial")
	for boss in Bosses.list_bosses():
		var actor: String="enc/"+boss.id
		check(v.configure(actor),"configure")
		check(v.configure(actor) and not v.configure("other"),"idempotent configure")
		var state:=State.empty(actor,boss.id)
		var c: Dictionary={"hpFraction":1.0,"activeMinions":0,"actorAlive":true}
		var r:=feed(v,state,c,0);state=r.state
		r=feed(v,state,c,5000);state=r.state
		check(r.intents.size()==1 and r.intents[0].kind=="warning","first warning")
		var warning: Dictionary=r.intents[0]
		var end: int=warning.dueMs
		var warning_report: Dictionary=v.inspection()
		check(warning_report.warningVisible and warning_report.progress==0.0,"initial visual")
		v.advance(5000)
		check(v.inspection()==warning_report,"paused clock")
		v.advance(4999)
		check(v.inspection()==warning_report,"rewind ignored")
		var forged:=warning.duplicate(true)
		forged.kind="action";forged.id=forged.id.replace("/warning","/action")
		check(not v.consume(forged),"early action rejected")
		v.advance(5000+(end-5000)/2)
		check(v.inspection().progress>0.45 and v.inspection().progress<0.55,"visual progress")
		v.advance(end)
		check(v.inspection().actionId.is_empty() and v.inspection().progress==1.0,"no scheduler")
		r=feed(v,state,c,end);state=r.state
		check(not v.inspection().warningVisible and not v.inspection().actionId.is_empty(),"resolve visual")
		v.advance(end+449)
		check(v.inspection().meshes==1,"impact remains")
		v.advance(end+450)
		check(v.inspection().meshes==0,"impact expires")
		# Phase transitions from actual core; cap recheck sends cancel.
		c.hpFraction=0.69;c.activeMinions=7
		r=feed(v,state,c,end+1000);state=r.state
		check(v.inspection().phase==1 and v.inspection().pending.count==1,"phase summon")
		c.activeMinions=8
		r=feed(v,state,c,end+1850);state=r.state
		check(v.inspection().pending.is_empty() and v.inspection().actionId.is_empty(),"cancel visual")
		c.hpFraction=0.39
		r=feed(v,state,c,end+2000);state=r.state
		check(v.inspection().phase==2,"phase 2")
		c.hpFraction=0.14
		r=feed(v,state,c,end+2001);state=r.state
		check(v.inspection().phase==3 and v.inspection().pending.count==16,"phase ring")
		c.actorAlive=false
		r=feed(v,state,c,end+2002);state=r.state
		check(v.inspection().pending.is_empty(),"death cancel")
		var replay: Dictionary=r.intents[0]
		v.clear()
		check(v.get_child_count()==0 and v.inspection().seenCount==0 and not v.consume(replay),"clear death")
	# Strict placement and correlation / tamper tests.
	check(v.configure("custom"),"custom actor")
	var spec: Dictionary={"origin":Vector3(2,0,4),"yaw":0.3,"radius":1.4,"length":6.0,"width":0.25,
		"points":[Vector3(2,0,4),Vector3(4,0,4),Vector3(2,0,6),Vector3(4,0,6)]}
	var before:=spec.duplicate(true)
	check(v.set_placement(spec) and spec==before,"placement pure")
	var bad:=spec.duplicate(true);bad.origin=Vector3(INF,0,0)
	check(not v.set_placement(bad),"infinite placement")
	bad=spec.duplicate(true);bad.points.resize(17)
	check(not v.set_placement(bad),"placement cap")
	bad=spec.duplicate(true);bad.points[1]=bad.points[0]
	check(not v.set_placement(bad),"duplicate visual points")
	v.advance(100)
	var w: Dictionary={"id":"custom/boss/1/warning","kind":"warning","mechanicId":"magma","shape":"circle","atMs":100,"dueMs":1300,"phase":0,"count":4}
	for pair in [["id","other/boss/1/warning"],["id","custom/boss/0/warning"],["id","custom/boss/4097/warning"],["id","custom/boss/01/warning"],["shape","line"],["atMs",99],["dueMs",1301],["phase",1],["count",3],["count",4.0],["mechanicId","fake"]]:
		var altered:=w.duplicate(true);altered[pair[0]]=pair[1]
		check(not v.consume(altered),"invalid "+pair[0])
	check(v.consume(w),"valid magma placements")
	var warning_bounds: AABB=v.get_child(0).mesh.get_aabb()
	check(warning_bounds.size.x>2 and warning_bounds.size.z>2,"actual impact mesh bounds")
	var stored: Dictionary=v.inspection()
	stored.pending.count=99
	check(v.inspection().pending.count==4,"inspection copy")
	var other:=w.duplicate(true);other.id="custom/boss/2/warning"
	check(not v.consume(other),"second pending rejected")
	spec.points[0]=Vector3(500,0,500)
	check(v.set_placement(spec),"next geometry")
	v.advance(1301)
	check(not v.inspection().warningVisible and v.inspection().actionId.is_empty(),"late no auto action")
	var res:=w.duplicate(true);res.id="custom/boss/1/action";res.kind="action";res.atMs=1301
	var wrong:=res.duplicate(true);wrong.count=3
	check(not v.consume(wrong),"changed impact count")
	wrong=res.duplicate(true);wrong.dueMs=1302
	check(not v.consume(wrong),"changed due")
	check(v.consume(res) and v.inspection().actionId==res.id,"late action")
	check(v.get_child(0).mesh.get_aabb()==warning_bounds,"frozen placement reused")
	check(not v.consume(res),"dedup action")
	v.clear()
	check(v.get_child_count()==0,"clear all")
	# Fill all 4096 serials and issue action/cancel pairs, bounded replay ledger.
	check(v.configure("cap"),"cap configure")
	for serial in range(1,4097):
		var at:=serial*2000
		v.advance(at)
		var intent: Dictionary={"id":"cap/boss/"+str(serial)+"/warning","kind":"warning","mechanicId":"summon","shape":"support","atMs":at,"dueMs":at+600,"phase":0,"count":1}
		check(v.consume(intent),"bounded serial")
		intent.id="cap/boss/"+str(serial)+"/cancel";intent.kind="cancel";intent.count=0
		check(v.consume(intent),"bounded cancel")
		check(v.get_child_count()==0,"mesh cleanup")
	check(v.inspection().seenCount==8192,"exact dedup cap")
	v.clear()
	v.free()
	print("BOSS_VIEW: ",checks-failed,"/",checks)
	quit(int(failed>0))
