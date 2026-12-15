extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const Codec=preload("res://scripts/integration/world_v2_journey_codec.gd")
var checks:=0
var failures:=0

func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
	return ok

func _initialize()->void:call_deferred("_run")

func _gate(view,to:String)->Dictionary:
	for g in view.projection_snapshot().layout.gates:
		if g.toZone==to:return g
	return {}

func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	_exercise(scene)
	scene.free()
	await process_frame
	print("WORLD_V2_JOURNEY_CODEC: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _exercise(scene)->void:
	var p=scene._actor
	var members:Array=scene._view.projection_snapshot().members
	if not check(members.size()>1,"canonical regional members"):return
	var dead:Dictionary=members[0]
	var survivor:Dictionary=members[1]
	p.global_position=scene._view.position_for(dead)
	scene._population.tick()
	var killed=scene._population._live.get(dead.id)
	var alive=scene._population._live.get(survivor.id)
	if not check(is_instance_valid(killed) and is_instance_valid(alive),"actual spawned pair"):return
	alive.receive_hit(alive.shield_remaining+1)
	var survivor_state:Dictionary=alive.v2_survivor_state()
	killed.receive_hit(killed.health.maximum+killed.shield_remaining+1)
	check(scene._population.defeated_ids().has(dead.id),"real defeat")
	check(scene._journey.capture_checkpoint(scene._view,p,scene._population,scene._battle).is_empty(),"no checkpoint outside refuge")
	p.global_position=scene._view.position_for(_gate(scene._view,"hub/act-0"))
	if not check(scene._travel_gate(),"enter refuge"):return
	var original:Dictionary=scene._journey.visit_snapshot(scene._view,p,scene._population)
	var payload:Dictionary=scene._journey.capture_checkpoint(scene._view,p,scene._population,scene._battle)
	if not check(payload.get("schema")==Codec.FORMAT,"versioned capture"):return
	var json=JSON.parse_string(JSON.stringify(payload,"",true,true))
	if not check(json is Dictionary,"JSON round trip"):return
	var decoded:=Codec.decode(json,scene._battle)
	if not check(decoded==original,"normalized exact world snapshot"):return
	check(decoded.visits.f0.survivors[survivor.id]==survivor_state,"real partial HP/shield/position preserved")
	var bad:Dictionary=json.duplicate(true)
	bad.visits.f0.defeated.append(dead.id)
	check(Codec.decode(bad,scene._battle).is_empty(),"duplicate defeat rejected")
	bad=json.duplicate(true)
	bad.visits.f0.defeated.append(survivor.id)
	check(Codec.decode(bad,scene._battle).is_empty(),"dead/live overlap rejected")
	bad=json.duplicate(true)
	bad.visits.f0.survivors[survivor.id].maxHp+=1
	check(Codec.decode(bad,scene._battle).is_empty(),"noncanonical HP rejected")
	bad=json.duplicate(true)
	bad.visits.f0.survivors[survivor.id].position=[1000000,0,1000000]
	check(Codec.decode(bad,scene._battle).is_empty(),"outside map rejected")
	bad=json.duplicate(true)
	bad.visits.f0.survivors["foreign/id"]=bad.visits.f0.survivors[survivor.id].duplicate(true)
	check(Codec.decode(bad,scene._battle).is_empty(),"foreign actor rejected")
	bad=json.duplicate(true)
	bad.visits["hub/act-0"].defeated.append(dead.id)
	check(Codec.decode(bad,scene._battle).is_empty(),"safe hub has no enemies")
	bad=json.duplicate(true)
	bad.contexts.erase("f0")
	check(Codec.decode(bad,scene._battle).is_empty(),"missing frozen context rejected")
	bad=json.duplicate(true)
	bad.accessible.append("f0")
	check(Codec.decode(bad,scene._battle).is_empty(),"duplicate access rejected")
	bad=json.duplicate(true)
	bad.revision=0
	check(Codec.decode(bad,scene._battle).is_empty(),"impossible visit revision")
	var restored:=Journey.new()
	check(not restored.restore_checkpoint(bad,scene._battle) and restored.current().is_empty(),"failed restore atomic")
	if not check(restored.restore_checkpoint(json,scene._battle),"fresh journey reconstructs"):return
	check(not restored.restore_checkpoint(json,scene._battle),"cannot overwrite a running journey")
	check(restored.defeated_for("f0").has(dead.id) and restored.survivors_for("f0")[survivor.id]==survivor_state,"restored visit ledger")
	# Test the reconstructed journey against the real map and population
	# with rewards disabled. Production restore must bind every authority.
	scene._journey=restored
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	if not check(scene._travel_gate(),"actual return with restored journey"):return
	p.global_position=survivor_state.position
	scene._population.tick()
	var after=scene._population._live.get(survivor.id)
	check(not scene._population._live.has(dead.id) and scene._population.defeated_ids().has(dead.id),"defeated member not respawned")
	check(is_instance_valid(after) and after.v2_survivor_state()==survivor_state,"survivor returns unchanged")
	check(scene._population.inspection().balanced,"single balanced population")
