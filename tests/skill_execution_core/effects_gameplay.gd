extends SceneTree
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if ok: print("PASS "+msg)
	else: failures+=1; push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var scene=load("res://scenes/refuge_start.tscn").instantiate()
	scene.requested_class="arcanista"
	scene.checkpoints_enabled=false
	root.add_child(scene)
	current_scene=scene
	await physics_frame
	var player=scene.player
	var a=player.skill_authority
	var r=player.skill_runtime
	var xp:=0.0
	for lv in range(1,70): xp+=player.progression._required(lv,0)
	player.progression.grant("effects-qa",xp)
	player.set_physics_process(false)
	player.global_position=Vector3(100,0,100)
	var mob:=Enemy.new()
	mob.target=player
	scene.add_child(mob)
	mob.set_physics_process(false)
	mob.global_position=Vector3(100,0,101)
	mob.health.setup(1000000)
	await physics_frame
	await physics_frame
	var hp:int=mob.health.current
	# Fire rune on Nova: immediate real damage and periodic damage.
	a.select_rune("arcanista/0",1,a.snapshot().revision)
	player.abilities.resource=100
	player.skill_timer=0
	ck(r.cast(0) and mob.health.current<hp and r._dots.size()==1,"fire rune deals damage and assigns DOT")
	hp=mob.health.current
	r.tick(.55)
	ck(mob.health.current<hp,"DOT ticks")
	r.reset()
	mob.skill_slow=0
	a.select_rune("arcanista/0",2,a.snapshot().revision)
	player.abilities.resource=100
	player.skill_timer=0
	ck(r.cast(0) and mob.skill_slow==3,"ice rune slows")
	r.reset()
	a.select_rune("arcanista/0",4,a.snapshot().revision)
	player.abilities.resource=100
	player.skill_timer=0
	ck(r.cast(0) and r._jobs.size()==1,"echo is scheduled")
	hp=mob.health.current
	var res:float=player.abilities.resource
	r.tick(.69)
	ck(mob.health.current==hp,"echo waits")
	r.tick(.02)
	ck(mob.health.current<hp and r._jobs.is_empty() and player.abilities.resource==res,"echo once, no second payment")
	r.reset()
	a.assign(0,"arcanista/3",a.snapshot().revision)
	player.abilities.resource=100
	player.skill_timer=0
	ck(r.cast(0) and r._zones.size()==1,"persistent zone")
	hp=mob.health.current
	r.tick(.9)
	ck(mob.health.current<hp and r._zones.size()==1,"zone damages repeatedly")
	r.tick(5)
	ck(r._zones.is_empty(),"zone expiry")
	r.reset()
	a.assign(0,"arcanista/9",a.snapshot().revision)
	player.abilities.resource=100
	player.skill_timer=0
	ck(r.cast(0) and r._allies.size()==1,"actual turret node")
	hp=mob.health.current
	r.tick(1)
	ck(mob.health.current<hp,"turret attacks")
	r.clear_flights()
	ck(r._allies.is_empty() and r._jobs.is_empty() and r._dots.is_empty(),"transition cleans all temporary effects")
	a.assign(0,"arcanista/6",a.snapshot().revision)
	player.abilities.resource=100
	player.skill_timer=0
	ck(r.cast(0) and r._orbitals.size()==1 and player.abilities.resource<100,"orbital adapter now available")
	root.remove_child(scene)
	scene.queue_free()
	await process_frame
	print("EFFECTS_GAMEPLAY ",checks-failures,"/",checks)
	quit(1 if failures else 0)
