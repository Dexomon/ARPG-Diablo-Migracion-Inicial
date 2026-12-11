extends SceneTree
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var count:=0
	for i in 1000:
		if Enemy.leader_eligible("elite/%03d"%i,{"archetype":"élite"}):count+=1
	check(count>200 and count<500,"deterministic elite subset")
	check(not Enemy.leader_eligible("normal",{"archetype":"normal"}) and not Enemy.leader_eligible("summon/f0/001",{"archetype":"élite"}),"no ordinary or summoned leaders")
	var leader:=Enemy.new()
	leader.regional_leader=true
	root.add_child(leader)
	leader.set_physics_process(false)
	var mob:=Enemy.new()
	root.add_child(mob)
	mob.set_physics_process(false)
	mob.global_position=Vector3(4,0,0)
	var damage:=mob.damage_amount
	var speed:=mob.move_speed
	check(leader._leader_ring.visible and leader.inspection().leader,"visible leader")
	check(mob.effective_damage()==damage and mob.effective_move_speed()==speed,"base stats")
	mob.set_aura_source(leader)
	check(mob.aura_active() and mob.effective_damage()==roundi(damage*1.2) and is_equal_approx(mob.effective_move_speed(),speed*1.25),"aura multiplier")
	mob.set_aura_source(leader)
	check(mob.effective_damage()==roundi(damage*1.2) and mob.damage_amount==damage,"no stacking or base mutation")
	mob.global_position=Vector3(13,0,0)
	check(not mob.aura_active() and mob.effective_damage()==damage,"distance cancels immediately")
	mob.global_position=Vector3(4,0,0)
	check(mob.aura_active(),"returns within radius")
	leader.set_aura_source(mob)
	check(not leader.aura_active(),"leader cannot receive aura")
	leader.receive_hit(leader.health.current)
	check(not mob.aura_active() and mob.effective_move_speed()==speed and not leader._leader_ring.visible,"defeat cancels immediately")
	leader.free()
	check(not mob.aura_active(),"freed source safely ignored")
	mob.free()
	print("ENEMY_LEADERS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
