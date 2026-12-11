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
	var initial:=pop.inspection()
	check(initial.pending==raw.metrics.memberCount and initial.total==initial.pending and initial.balanced,"one pending roster")
	check(Population.pack_key("pack-v2/f0/0/1","f0")=="pack-v2/f0/0" and Population.pack_key("pack-v2/f1/0/1","f0").is_empty(),"exact pack keys")
	var first:Dictionary=raw.packs[0].members[0]
	p.global_position=view.position_for(first)
	var n:=pop.tick()
	var now:=pop.inspection()
	check(n>0 and n<=32 and now.active==n and now.pending==initial.pending-n and now.balanced,"bounded real activation")
	check(pop._live_groups.has(raw.packs[0].id) and pop._live_groups[raw.packs[0].id].size()==raw.packs[0].members.size(),"whole group materialized")
	var actor=pop._live[first.id]
	check(actor is Enemy and actor.encounter_profile==battle.encounter(1,0,first.archetype) and actor.creature_content.creatureId==first.creatureId,"real Enemy and exact canonical profile")
	check(actor.path_provider.is_valid() and actor.get_meta("region_spawn_id")==first.id,"identity and navigation")
	check(actor.receive_hit(actor.health.maximum+actor.shield_remaining+1),"actual defeat")
	var dead:=pop.inspection()
	check(dead.dead==1 and not pop._live.has(first.id) and dead.balanced and not dead.rewardEnabled,"death counted once without reward")
	pop.tick()
	check(not pop._live.has(first.id) and pop.inspection().balanced,"no respawn")
	check(Enemy.roaming_spawn(first.id) and Enemy.roaming_spawn("f0/roam/1/1") and not Enemy.roaming_spawn("guardian-v2/f0"),"V1 and V2 roaming LOD")
	p.free()
	view.free()
	print("WORLD_V2_POPULATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
