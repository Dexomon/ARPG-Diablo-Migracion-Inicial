extends SceneTree
const View=preload("res://scripts/world/region_v2_view.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
const Battle=preload("res://scripts/integration/combat_bridge.gd")
const Player=preload("res://scripts/player.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Inputs=preload("res://scripts/input_actions.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	Inputs.configure()
	var battle:=Battle.new()
	if not battle.enable():
		push_error("canonical Balance missing")
		quit(1)
		return
	var raw:=Fixture.layout("f0",42,1,0)
	var view:=View.new()
	if not view.configure_v2(raw):
		push_error("fixture rejected")
		view.free()
		quit(1)
		return
	root.add_child(view)
	var p:=Player.new()
	root.add_child(p)
	p.set_physics_process(false)
	var pop:=Population.new()
	if not pop.configure(view,p,battle):
		push_error("population rejected")
		pop.free()
		p.free()
		view.free()
		quit(1)
		return
	view.add_child(pop)
	pop.set_physics_process(false)
	_compare_index(pop,view)
	_compare_trail(pop,view)
	var initial:=pop.inspection()
	check(initial.pending==raw.metrics.memberCount and initial.total==initial.pending and initial.balanced,"one pending roster")
	check(Population.pack_key("pack-v2/f0/0/1","f0")=="pack-v2/f0/0" and Population.pack_key("pack-v2/f1/0/1","f0").is_empty(),"exact pack keys")
	var first:Dictionary=raw.packs[0].members[0]
	p.global_position=view.position_for(first)
	var n:=pop.tick()
	_compare_trail(pop,view)
	var now:=pop.inspection()
	check(n>0 and n<=32 and now.active==n and now.pending==initial.pending-n and now.balanced,"bounded real activation")
	check(pop._live_groups.has(raw.packs[0].id) and pop._live_groups[raw.packs[0].id].size()==raw.packs[0].members.size(),"whole group materialized")
	var actor=pop._live[first.id]
	check(actor is Enemy and actor.encounter_profile==battle.encounter(1,0,first.archetype) and actor.creature_content.creatureId==first.creatureId,"real Enemy and exact canonical profile")
	check(actor.path_provider.is_valid() and actor.get_meta("region_spawn_id")==first.id,"identity and navigation")
	check(actor.receive_hit(actor.health.maximum+actor.shield_remaining+1),"actual defeat")
	_compare_trail(pop,view)
	var dead:=pop.inspection()
	check(dead.dead==1 and not pop._live.has(first.id) and dead.balanced and not dead.rewardEnabled,"death counted once without reward")
	pop.tick()
	_compare_index(pop,view)
	_compare_trail(pop,view)
	check(not pop._live.has(first.id) and pop.inspection().balanced,"no respawn")
	check(Enemy.roaming_spawn(first.id) and Enemy.roaming_spawn("f0/roam/1/1") and not Enemy.roaming_spawn("guardian-v2/f0"),"V1 and V2 roaming LOD")
	p.free()
	view.free()
	print("WORLD_V2_POPULATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _compare_index(pop:Population,view:View)->void:
	var probes:Array[Vector3]=[Vector3(-10000,0,-10000),Vector3(10000,0,10000),Vector3.ZERO,Vector3(-32,0,-32),Vector3(32,75,32)]
	for member in view.projection_snapshot().members:
		if probes.size()>=45:break
		probes.append(view.position_for(member))
	var reduced:=false
	for origin in probes:
		var expected:Array[Dictionary]=[]
		var full_checks:=0
		for key in pop._pending:
			var distance:=INF
			for row in pop._pending[key]:
				full_checks+=1
				distance=minf(distance,origin.distance_squared_to(row.pos))
			if distance<=Population.RADIUS*Population.RADIUS:expected.append({"key":key,"distance":distance})
		expected.sort_custom(func(a,b):return a.distance<b.distance if a.distance!=b.distance else a.key<b.key)
		var actual:=pop._nearby_pending(origin)
		check(actual==expected,"exact index parity at "+str(origin))
		check(pop._last_distance_checks<=full_checks,"index cannot exceed full distance checks")
		if pop._last_distance_checks<full_checks:reduced=true
	check(reduced,"index eliminates distant distance checks")
	for cell in pop._buckets:
		for key in pop._buckets[cell]:
			check(pop._pending.has(key) and pop._group_buckets[key].has(cell),"no stale activated pack in index")

# Compare against the previous full-scan implementation, before activation,
# after formation moves fresh actors, and after confirmed deaths.
func _compare_trail(pop: Population, view: View) -> void:
	var archetypes := {"":true,"no-existe":true}
	for row in view.projection_snapshot().members:
		archetypes[row.archetype] = true
	for archetype in archetypes:
		var expected := {}
		for group in pop._pending.values():
			for row in group:
				if archetype.is_empty() or row.spawn.archetype == archetype:
					expected[view.cell_at(row.pos)] = true
		for actor in pop._live.values():
			if is_instance_valid(actor) and actor.health.alive():
				if archetype.is_empty() or actor.encounter_profile.get("archetype") == archetype:
					expected[view.cell_at(actor.global_position)] = true
		check(pop.trail_cells(archetype) == expected,"trail parity "+archetype)
