extends SceneTree
const Enemy = preload("res://scripts/enemy.gd")
var failures := 0
var checks := 0
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var mob:=Enemy.new()
	mob.set_meta("region_spawn_id","test/roam/001/0")
	root.add_child(mob)
	mob.global_position=Vector3(60,0,0)
	check(not mob.regional_pursuit(22.0),"unengaged regional actor outside acquire radius")
	check(mob.regional_pursuit(18.0) and mob.regional_pursuit(26.0),"engaged regional pursuit retained")
	check(not mob.regional_pursuit(29.0) and not mob.regional_pursuit(22.0),"retention resets beyond limit")
	check(not mob.alert_region(Vector3.ZERO),"far pack alert rejected")
	check(mob.alert_region(Vector3(35,0,0)) and mob.regional_pursuit(25.0),"near pack alert acquires pursuit")
	var hp: int=mob.health.current
	var pos:=mob.global_position
	var identity:=mob.get_instance_id()
	check(mob.update_region_dormancy(Vector3.ZERO) and not mob.is_physics_processing(),"far idle sleeps")
	check(not mob.regional_pursuit(22.0),"sleep clears pursuit latch")
	check(mob.health.current==hp and mob.global_position==pos and mob.get_instance_id()==identity and mob.is_in_group("enemies"),"identity, HP and collision actor preserved")
	check(mob.update_region_dormancy(Vector3(19,0,0)),"hysteresis between thresholds")
	check(not mob.update_region_dormancy(Vector3(25,0,0)) and mob.is_physics_processing(),"wake near player")
	mob.state=Enemy.State.WINDUP
	mob.attack_plan={"test":true}
	check(not mob.update_region_dormancy(Vector3.ZERO),"windup never sleeps")
	mob.attack_plan.clear()
	mob.state=Enemy.State.RECOVERY
	check(not mob.update_region_dormancy(Vector3.ZERO),"recovery never sleeps")
	mob.state=Enemy.State.IDLE
	mob.skill_mark=2.0
	check(not mob.update_region_dormancy(Vector3.ZERO),"status timer never sleeps")
	mob.skill_mark=0.0
	check(mob.update_region_dormancy(Vector3.ZERO),"sleep again")
	mob.skill_slow=1.0
	check(not mob.update_region_dormancy(Vector3.ZERO) and mob.is_physics_processing(),"externally applied status wakes")
	mob.skill_slow=0.0
	check(mob.update_region_dormancy(Vector3.ZERO),"sleep before hit")
	check(mob.receive_hit(1) and mob.health.current==hp-1 and not mob.region_dormant(),"direct hit wakes and damages same actor")
	mob.set_physics_process(false)
	check(not mob.update_region_dormancy(Vector3.ZERO) and not mob.is_physics_processing(),"do not override other physics owner")
	mob.free()
	var boss:=Enemy.new()
	boss.boss=true
	boss.set_meta("region_spawn_id","test/boss")
	root.add_child(boss)
	boss.global_position=Vector3(100,0,0)
	check(not boss.update_region_dormancy(Vector3.ZERO),"boss exempt")
	boss.free()
	var training:=Enemy.new()
	root.add_child(training)
	training.global_position=Vector3(100,0,0)
	check(not training.update_region_dormancy(Vector3.ZERO),"training/dungeon unaffected")
	check(training.regional_pursuit(13.0) and not training.regional_pursuit(14.0) and not training.alert_region(Vector3.ZERO),"training acquisition unchanged")
	training.free()
	print("REGION_DORMANCY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
