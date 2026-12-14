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
	check(scene._journey.current()=="f0","initial journey")
	var initial: Dictionary = scene._journey.world_progress(scene._view,p,scene._population)
	check(initial.get("visitedRegions")==1 and initial.get("visitedHubs")==0 and initial.get("regionalDefeats")==0,"initial world progress")
	var gate:=_gate(scene._view,"hub/act-0")
	check(not gate.is_empty(),"hub gate")
	p.global_position=scene._view.arrival_position()
	check(not scene._travel_gate(),"remote travel rejected")
	var members:Array=scene._view.projection_snapshot().members
	var member:Dictionary=members[0]
	p.global_position=scene._view.position_for(member)
	scene._population.tick()
	var enemy=scene._population._live.get(member.id)
	if is_instance_valid(enemy):
		enemy.receive_hit(enemy.health.maximum+enemy.shield_remaining+10)
	check(scene._population.defeated_ids().has(member.id),"defeat recorded")
	p.health.damage(1)
	var hp:int=p.health.current
	p.global_position=scene._view.position_for(gate)
	check(scene._travel_gate(),"contact travel")
	check(scene._journey.current()=="hub/act-0" and scene._actor==p and p.health.current==hp,"same player no heal")
	check(scene._population.inspection().total==0,"safe hub")
	var hub_progress: Dictionary = scene._journey.world_progress(scene._view,p,scene._population)
	check(hub_progress.get("visitedRegions")==1 and hub_progress.get("visitedHubs")==1 and hub_progress.get("regionalDefeats")==1,"history at hub")
	var frozen_level: int = scene._journey.access_snapshot().regions.f0.level
	var state: Dictionary = scene._journey.visit_snapshot(scene._view,p,scene._population)
	check(state.get("current")=="hub/act-0" and state.get("visits",{}).size()==2,"one snapshot per zone")
	if not state.is_empty():
		state.visits.f0.defeated.clear()
		state.contexts.f0.level=0
	check(scene._journey.defeated_for("f0").has(member.id) and scene._journey.access_snapshot().regions.f0.level==frozen_level,"snapshot isolated")
	p.global_position=scene._view.position_for(_gate(scene._view,"town"))
	check(not scene._travel_gate(),"legacy boundary refused")
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	check(scene._travel_gate(),"reciprocal return")
	check(scene._journey.current()=="f0" and scene._journey.revision()==2,"revision")
	check(scene._population.defeated_ids().has(member.id) and scene._population.inspection().balanced,"defeat preserved")
	p.global_position=scene._view.position_for(member)
	scene._population.tick()
	check(not scene._population._live.has(member.id),"no defeated respawn")
	var returned: Dictionary = scene._journey.world_progress(scene._view,p,scene._population)
	check(returned==hub_progress,"revisit does not double count")
	var nested: Dictionary = {"zone":"f0","defeated":scene._population.defeated_ids(),"survivors":scene._population.survivor_states()}
	check(scene._journey.world_progress(null,p,null,nested)==returned,"nested activity preserves regional ledger")
	nested.zone="foreign"
	check(scene._journey.visit_snapshot(null,p,null,nested).is_empty(),"reject foreign return region")
	scene.free()
	await process_frame
	print("WORLD_V2_TRAVEL: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
