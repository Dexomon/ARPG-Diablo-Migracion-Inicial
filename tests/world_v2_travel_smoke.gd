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
	p.global_position=scene._view.position_for(_gate(scene._view,"town"))
	check(not scene._travel_gate(),"legacy boundary refused")
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	check(scene._travel_gate(),"reciprocal return")
	check(scene._journey.current()=="f0" and scene._journey.revision()==2,"revision")
	check(scene._population.defeated_ids().has(member.id) and scene._population.inspection().balanced,"defeat preserved")
	p.global_position=scene._view.position_for(member)
	scene._population.tick()
	check(not scene._population._live.has(member.id),"no defeated respawn")
	scene.free()
	await process_frame
	print("WORLD_V2_TRAVEL: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
