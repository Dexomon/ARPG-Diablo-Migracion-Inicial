extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Enemy=preload("res://scripts/enemy.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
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
	var row:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(row)
	scene._population.tick()
	var actor=scene._population._live.get(row.id)
	check(is_instance_valid(actor),"live canonical actor")
	if not is_instance_valid(actor):
		scene.free()
		quit(1)
		return
	actor.receive_hit(actor.shield_remaining+1)
	var saved:Dictionary=actor.v2_survivor_state()
	check(saved.hp<saved.maxHp and saved.shield==0,"actual partial damage")
	var bad:=saved.duplicate(true)
	bad.hp=0
	check(not Enemy.validate_v2_survivor(bad,saved.maxHp,actor.boss,actor.shield_enabled),"reject dead snapshot")
	var bad_roster:Dictionary={"foreign/id":saved}
	var rejected:=Population.new()
	check(not rejected.configure(scene._view,p,scene._battle,[],bad_roster),"reject foreign id")
	rejected.free()
	p.global_position=scene._view.position_for(_gate(scene._view,"hub/act-0"))
	check(scene._travel_gate(),"travel")
	check(scene._journey.survivors_for("f0").get(row.id,{})==saved,"actual survivor captured")
	var copy:Dictionary=scene._journey.survivors_for("f0")
	copy[row.id].hp=0
	check(scene._journey.survivors_for("f0")[row.id].hp==saved.hp,"copy isolation")
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	check(scene._travel_gate(),"return")
	p.global_position=saved.position
	scene._population.tick()
	var after=scene._population._live.get(row.id)
	check(is_instance_valid(after) and after.v2_survivor_state()==saved,"exact survivor restored")
	check(scene._population.inspection().balanced,"one population")
	# Restored pending members and moved live actors use the actual current cell.
	var expected := {}
	for group in scene._population._pending.values():
		for entry in group:
			expected[scene._view.cell_at(entry.pos)] = true
	for mob in scene._population._live.values():
		if is_instance_valid(mob) and mob.health.alive():
			expected[scene._view.cell_at(mob.global_position)] = true
	check(scene._population.trail_cells() == expected,"revisit trail matches full scan")
	scene.free()
	await process_frame
	print("WORLD_V2_SURVIVORS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
