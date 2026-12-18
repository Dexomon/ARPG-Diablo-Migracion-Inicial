extends SceneTree
const Revisit = preload("res://scripts/world_v2/mixed_pack_revisit_placement/revisit.gd")
const Population = preload("res://scripts/integration/world_v2_population.gd")
const Battle = preload("res://scripts/integration/combat_bridge.gd")
const Player = preload("res://scripts/player.gd")
const Inputs = preload("res://scripts/input_actions.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	Inputs.configure()
	var battle := Battle.new()
	if not battle.enable():
		quit(1)
		return
	var player := Player.new()
	root.add_child(player)
	var view := Population.View.new()
	var m := Fixture.layout("f0",42,1,0)
	if not view.configure_v2(m):
		quit(1)
		return
	root.add_child(view)
	var ok := _exercise(m,view,player,battle)
	if is_instance_valid(view): view.free()
	player.free()
	print("176B mixed=",ok)
	quit(0 if ok else 1)

func _exercise(m: Dictionary, view, player, battle) -> bool:
	var original := Population.new()
	if not original.configure(view,player,battle): return false
	view.add_child(original)
	var pack: Dictionary=m.packs[0]
	var dead: String=pack.members[0].id
	var hurt: String=pack.members[1].id
	player.global_position=view.position_for(pack.members[0])
	original.tick()
	var actor=original._live[hurt]
	actor.receive_hit(actor.shield_remaining+1)
	actor.global_position+=Vector3(.6,0,-.5)
	var killed=original._live[dead]
	killed.receive_hit(killed.health.maximum+killed.shield_remaining+1)
	var saved := {hurt:actor.v2_survivor_state()}
	var deaths := original.defeated_ids()
	if dead not in deaths or actor.health.current>=actor.health.maximum: return false
	# A partial fixture retains one verified survivor. Other members were pending.
	view.free()
	var again := Population.View.new()
	if not again.configure_v2(m): return false
	root.add_child(again)
	var pop := Population.new()
	if not pop.configure(again,player,battle,deaths,saved): return false
	again.add_child(pop)
	var ok := _verify(again,pop,pack,saved,deaths,dead,hurt,player)
	again.free()
	return ok

func _verify(view,pop,pack,saved,deaths,dead,hurt,player) -> bool:
	var rows: Array=pop._pending[pack.id]
	var before := rows.duplicate(true)
	var saved_before: Dictionary=saved.duplicate(true)
	var neighbours: Array[Vector3]=[player.global_position,rows[-1].pos]
	var arrange := Population.Formation.arrange
	var plan := Revisit.preview(view,pack.id,rows,saved,deaths,neighbours,arrange)
	if not plan.get("ok",false) or plan.positions.has(dead) or plan.positions[hurt]!=saved[hurt].position: return false
	if plan!=Revisit.preview(view,pack.id,rows,saved,deaths,neighbours,arrange): return false
	if not Revisit.preview(view,pack.id,rows,saved,[hurt],neighbours,arrange).is_empty(): return false
	var m: Dictionary=view.projection_snapshot().layout
	for point in [view.position_for(m.gates[0]),view.tile_center(Vector2i.ZERO)]:
		var bad := rows.duplicate(true)
		var displaced: Dictionary=saved.duplicate(true)
		displaced[hurt].position=point
		bad[0].pos=point
		var negative := Revisit.preview(view,pack.id,bad,displaced,deaths,neighbours,arrange)
		if negative.get("ok",true): return false
	if rows!=before or saved!=saved_before: return false
	pop.tick()
	print("176B members=",rows.size()," dead=",deaths," survivor=",hurt)
	return pop.inspection().balanced and not pop._live.has(dead) and pop._live[hurt].v2_survivor_state()==saved[hurt]
