extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _gate(view,to:String)->Dictionary:
	for g in view.projection_snapshot().layout.gates:
		if g.toZone==to:return g
	return {}
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	var p=scene._actor
	var j=scene._journey
	var initial:Dictionary=j.access_snapshot()
	check(initial.level==1 and not j.allows("f1"),"act II initially locked")
	var gate:=_gate(scene._view,"f1")
	check(not gate.is_empty(),"canonical cross-act gate")
	if gate.is_empty():scene.free();quit(1);return
	p.global_position=scene._view.position_for(gate)
	check(not scene._travel_gate(),"level gate rejects")
	var member:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(member)
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(member.id)
	if is_instance_valid(actor):actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	check(scene._population.defeated_ids().has(member.id),"defeat ledger before expansion")
	var before:Dictionary=scene._view.context()
	var xp:=0.0
	for l in range(1,15):xp+=scene._balance.required("level",l)
	check(not p.progression.grant("test/act-level",xp).is_empty() and p.progression.snapshot().level==15,"actual progression reaches threshold")
	scene._sync_act_access()
	check(j.allows("f1") and j.allows("hub/act-1") and not j.allows("f2"),"exact next act unlocked")
	check(j.access_snapshot().regions.f0==initial.regions.f0 and scene._view.context()==before,"old context frozen")
	check(j.access_snapshot().regions.f1.level==15,"new context at unlock")
	check(j.access_snapshot().regions.c0.level==14 and initial.regions.c0.level==1,"unvisited first-act region scales to its cap")
	check(j.defeated_for("c0").is_empty() and j.survivors_for("c0").is_empty(),"scaling never introduces state")
	p.global_position=scene._view.position_for(gate)
	check(scene._travel_gate() and j.current()=="f1" and scene._actor==p,"physical next-act travel")
	var back:=_gate(scene._view,"f0")
	p.global_position=scene._view.position_for(back)
	check(scene._travel_gate() and j.current()=="f0","reciprocal act return")
	check(scene._population.defeated_ids().has(member.id) and scene._view.context()==before,"old state preserved")
	check(not j.expand_access(p,scene._population,scene._view),"unchanged level no revision")
	scene.free()
	await process_frame
	print("WORLD_V2_ACT_PROGRESS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
