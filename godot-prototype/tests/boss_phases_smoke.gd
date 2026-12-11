extends SceneTree
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
var stages:Array[int]=[]
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var b:=Enemy.new()
	b.boss=true
	b.phases_enabled=true
	root.add_child(b)
	b.set_physics_process(false)
	b.health.setup(100)
	b.boss_phase_changed.connect(func(stage:int):stages.append(stage))
	var damage:int=b.damage_amount
	var speed:float=b.move_speed
	check(b.inspection().phase==1 and b.phase_stage==0,"initial phase")
	check(b.receive_hit(30) and stages.is_empty(),"exact 70 percent not crossed")
	check(b.receive_hit(1) and stages==[1],"below 70 triggers phase two")
	check(b.receive_hit(10) and stages==[1],"phase cannot repeat")
	check(b.receive_hit(20) and stages==[1,2] and b.effective_damage()==roundi(damage*1.25) and is_equal_approx(b.effective_move_speed(),speed*1.4),"below 40 enrage")
	check(b.receive_hit(25) and stages==[1,2,3] and b.shield_remaining==10 and b._phase_pulse_pending,"below 15 shield and warning pulse")
	check(b.receive_hit(5) and b.health.current==14 and b.shield_remaining==5,"final shield absorbs")
	check(b.receive_hit(7) and b.health.current==12 and stages==[1,2,3],"overflow and no repeated phase")
	check(b.receive_hit(20) and not b.health.alive() and not b._phase_pulse_pending,"death cancels pulse")
	b.free()
	var burst:=Enemy.new()
	burst.boss=true
	burst.phases_enabled=true
	root.add_child(burst)
	burst.set_physics_process(false)
	burst.health.setup(100)
	stages.clear()
	burst.boss_phase_changed.connect(func(stage:int):stages.append(stage))
	check(burst.receive_hit(90) and stages==[1,2,3],"large nonlethal hit crosses ordered phases")
	burst.free()
	var training:=Enemy.new()
	training.boss=true
	root.add_child(training)
	training.set_physics_process(false)
	training.health.setup(100)
	check(training.receive_hit(90) and training.phase_stage==0 and training.shield_remaining==0,"training boss unchanged")
	training.free()
	print("BOSS_PHASES: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
