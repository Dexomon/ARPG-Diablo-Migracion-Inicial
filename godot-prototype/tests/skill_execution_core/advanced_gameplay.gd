extends SceneTree
const Enemy=preload("res://scripts/enemy.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
var checks:=0
var failures:=0
var scene
var p
var r
var a
var mob
var other
func ck(ok:bool,label:String)->void:
	checks+=1
	if ok: print("PASS "+label)
	else: failures+=1; push_error("FAIL "+label)
func _initialize()->void: call_deferred("_run")
func setup(cls:String)->void:
	scene=load("res://scenes/refuge_start.tscn").instantiate()
	scene.requested_class=cls
	scene.checkpoints_enabled=false
	root.add_child(scene)
	current_scene=scene
	await physics_frame
	p=scene.player
	r=p.skill_runtime
	a=p.skill_authority
	p.set_physics_process(false)
	var xp:=0.0
	for lv in range(1,70): xp+=p.progression._required(lv,0)
	p.progression.grant("advanced-test",xp)
	p.global_position=Vector3(100,0,100)
	p.heading=Vector3.FORWARD
	mob=spawn(Vector3(100,0,102))
	other=spawn(Vector3(102,0,102))
	await physics_frame
	await physics_frame
func spawn(point:Vector3):
	var e:=Enemy.new()
	e.target=p
	e.position=point
	scene.add_child(e)
	e.set_physics_process(false)
	e.health.setup(100000000)
	return e
func choose(id:String,slot:int=0)->void:
	r.reset()
	p.skill_timer=0
	p.attack_timer=0
	p.dodge_timer=0
	p.abilities.resource=100
	p.health.current=maxi(1,p.health.maximum/2)
	a.assign(slot,id,a.snapshot().revision)
	a.select_rune(id,-1,a.snapshot().revision)
func teardown()->void:
	root.remove_child(scene)
	scene.queue_free()
	await process_frame
func _run()->void:
	await setup("guerrero")
	choose("guerrero/0")
	var q:Dictionary=r.inspection(0)
	var cost:float=q.cost
	var cd:float=q.cooldownSeconds
	ck(r.cast(0) and r.inspection(0).charges==1 and p.abilities.resource==100-cost,"charge 1/2 and payment")
	ck(not r.cast(0),"cannot double on same frame")
	r.tick(.36); p.skill_timer=0
	ck(r.cast(0) and r.inspection(0).charges==0 and p.abilities.resource==100-2*cost,"charge 0/2 and second debit")
	p.skill_timer=0
	ck(not r.cast(0),"cannot spend third charge")
	a.assign(2,"guerrero/0",a.snapshot().revision)
	ck(not r.inspection(2).allowed,"move to other slot cannot bypass debt")
	r.tick(cd)
	ck(r.inspection(2).allowed==false,"ordinary slot waits for both sequential charges")
	a.assign(0,"guerrero/0",a.snapshot().revision)
	ck(r.inspection(0).charges==1,"first charge recovers")
	r.tick(cd)
	ck(r.inspection(0).charges==2 and r.inspection(0).rechargeRemaining==0,"both recover sequentially")
	choose("guerrero/3")
	Input.action_press("skill_1")
	ck(r.cast(0) and r.channeling(),"held channel starts")
	var res:float=p.abilities.resource
	r.tick(.29)
	ck(p.abilities.resource==res,"no early channel debit")
	r.tick(.02)
	ck(is_equal_approx(p.abilities.resource,res-r.inspection(0).cost/3.0) and r._zones.size()==1,"one pulse; no extra persistent zone")
	res=p.abilities.resource
	paused=true
	r.tick(1)
	ck(p.abilities.resource==res and r.channeling(),"pause freezes held channel")
	paused=false
	Input.action_release("skill_1")
	r.tick(.01)
	ck(not r.channeling() and p.abilities.resource==res and r.inspection(0).remaining>0,"release ends channel and starts cooldown")
	choose("guerrero/3")
	Input.action_press("skill_1")
	ck(r.cast(0),"second channel fixture")
	p.abilities.resource=0
	r.tick(.31)
	ck(not r.channeling() and p.abilities.resource==0 and r.inspection(0).remaining>0,"resource exhaustion ends channel before negative debit")
	Input.action_release("skill_1")
	choose("guerrero/5")
	a.select_rune("guerrero/5",0,a.snapshot().revision)
	var old_life:int=p.health.current
	var heal_total:int=maxi(1,roundi(p.health.maximum*.35))
	ck(r.cast(0) and p.health.current==old_life and r._jobs.size()==6,"prolonged heal adapted to six timed pulses")
	r.tick(.29)
	ck(p.health.current==old_life,"prolonged heal waits")
	r.tick(1.52)
	ck(p.health.current==mini(p.health.maximum,old_life+heal_total) and r._jobs.is_empty(),"same total heal exactly, no extra rounding")
	choose("guerrero/6")
	var hp:int=mob.health.current
	ck(r.cast(0) and r._orbitals.size()==1,"orbit spawns real markers")
	r.tick(1)
	ck(mob.health.current<hp,"orbital contact applies damage")
	r.tick(6)
	ck(r._orbitals.is_empty(),"orbit expires")
	choose("guerrero/7")
	hp=mob.health.current
	ck(r.cast(0) and r._marks.size()==1 and mob.health.current==hp,"mark is delayed")
	r.tick(2.99)
	ck(mob.health.current==hp,"mark not early")
	r.tick(.02)
	ck(mob.health.current<hp and r._marks.is_empty(),"mark detonates once")
	choose("guerrero/7")
	ck(r.cast(0),"mark reapplied")
	hp=other.health.current
	mob.receive_hit(1000000000)
	r.tick(.01)
	ck(other.health.current<hp and r._marks.is_empty(),"death detonation hits neighbor")
	mob=spawn(Vector3(100,0,102))
	await physics_frame
	choose("guerrero/8")
	var origin:Vector3=p.global_position
	ck(r.cast(0),"charge accepted")
	r.tick(.35)
	ck(p.global_position.distance_to(origin)>.5 and r._jobs.is_empty(),"charge moves with collision and bounded sequence")
	await teardown()
	await setup("cazador")
	choose("cazador/2")
	a.select_rune("cazador/2",1,a.snapshot().revision)
	ck(r.cast(0) and r._flights.size()==7 and r._flights[0].radius>.9,"fan explosive rune produces real impact radii")
	r.reset()
	choose("cazador/6")
	hp=mob.health.current
	ck(r.cast(0) and r._boomerangs.size()==1,"boomerang launched")
	r.tick(.39)
	ck(mob.health.current<hp,"outgoing contact")
	hp=mob.health.current
	r.tick(.5)
	ck(mob.health.current<hp and r._boomerangs.size()<=1,"returning contact")
	r.tick(.2)
	ck(r._boomerangs.is_empty(),"boomerang expires")
	choose("cazador/9")
	origin=p.global_position
	ck(r.cast(0) and r._beacons.size()==1,"beacon placed")
	res=p.abilities.resource
	p.global_position=origin+Vector3(-3,0,0)
	await physics_frame
	p.skill_timer=0
	ck(r.inspection(0).reason=="return" and r.inspection(0).cost==0,"second activation advertised")
	ck(r.cast(0) and p.global_position.distance_to(origin)<.05 and p.abilities.resource==res and r._beacons.is_empty(),"return uses stored position and no second debit")
	choose("cazador/9")
	ck(r.cast(0),"second beacon fixture")
	p.global_position=origin+Vector3(-3,0,0)
	var wall:=StaticBody3D.new()
	wall.collision_layer=1
	var collision:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(.4,2,4)
	collision.shape=shape
	wall.add_child(collision)
	wall.position=origin+Vector3(-1.5,1,0)
	scene.add_child(wall)
	await physics_frame
	await physics_frame
	p.skill_timer=0
	res=p.abilities.resource
	ck(not r.cast(0) and p.abilities.resource==res and r._beacons.size()==1,"wall blocks return atomically")
	wall.queue_free()
	await physics_frame
	p.global_position=origin
	r.tick(8.01)
	ck(r._beacons.is_empty(),"abandoned beacon expires")
	choose("cazador/11")
	mob.global_position=Vector3(100,0,104)
	other.global_position=Vector3(100,0,107)
	await physics_frame
	ck(r.cast(0) and r._infections.size()==1,"initial contagion targets in radius")
	mob.receive_hit(1000000000)
	r.tick(.01)
	ck(r._infections.has(other.get_instance_id()) and r._dots.has(other.get_instance_id()),"contagion spreads poison on death")
	r.clear_flights()
	ck(r._infections.is_empty() and r._dots.is_empty() and r._beacons.is_empty(),"transition drops contagion")
	await teardown()
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		await setup(cls)
		choose(Catalog.canonical(cls)+"/15",5)
		var base:Dictionary=p.stat_preview.duplicate(true)
		hp=mob.health.current
		var life:int=p.health.current
		q=r.inspection(5)
		ck(q.allowed and q.cooldownSeconds>0 and r.cast(5) and r.inspection(5).remaining>0,"ultimate cast "+cls)
		match cls:
			"guerrero": ck(r.damage_multiplier()==2 and r.attack_speed_multiplier()==1.5 and r._jobs.size()==3,"titan effect")
			"cazador": ck(r.crit_bonus()==.4 and r._jobs.size()==30,"deadly thirty impacts")
			"arcanista": ck(mob.health.current<hp and r._jobs.size()==5,"cataclysm nova and meteors")
			"paladín": ck(p.health.current>life and r.shield>0 and r.defense_multiplier()==.85,"holy healing shield reduction")
			"asesino": ck(r.movement_multiplier()==1.4 and r._jobs.size()==40,"shadow speed and blades")
			"nigromante": ck(mob.health.current<hp and p.health.current>life and r._allies.size()==1,"plague damage heal summon")
			"monje": ck(r.damage_multiplier()==1.5 and r.attack_speed_multiplier()==2 and r._jobs.size()==8,"thousand fists")
		ck(p.stat_preview==base,"temporary changes not written to permanent stats "+cls)
		r.tick(13)
		ck(r._ultimate.is_empty() and r.damage_multiplier()==1 and r.attack_speed_multiplier()==1,"ultimate expires "+cls)
		r.clear_flights()
		ck(r._allies.is_empty() and r._jobs.is_empty() and r.shield==0,"ultimate cleanup "+cls)
		await teardown()
	print("ADVANCED_GAMEPLAY ",checks-failures,"/",checks)
	quit(1 if failures else 0)
