extends SceneTree
const Steps = preload("res://scripts/integration_c/c115_guardian_steps.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Catalog = preload("res://scripts/campaign_core/campaign_catalog.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_run")

func _box(body: PhysicsBody3D, size: Vector3, pos: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	body.add_child(collider)
	body.position = pos
	root.add_child(body)

func _run() -> void:
	var victim := Enemy.new()
	victim.position = Vector3(0,0,-2)
	root.add_child(victim)
	victim.set_physics_process(false)
	for id: String in Catalog.BOSSES:
		var actor := Enemy.new()
		actor.boss = true
		actor.phases_enabled = true
		actor.creature_content = Enemy.Creatures.get_creature(id)
		actor.creature_content["creatureId"] = id
		actor.set_meta("region_spawn_id","guardian/"+id)
		actor.target = victim
		root.add_child(actor)
		actor.set_physics_process(false)
		var steps := actor._guardian_steps
		check(steps!=null and actor._pack_tactics==null,id+" unique controller")
		if steps==null:
			actor.free()
			continue
		steps.engage(victim.get_instance_id(),.016)
		check(steps.approach(actor,Vector3.FORWARD*18,actor.reach).dot(Vector3.FORWARD)>.70,id+" close")
		check(steps.approach(actor,Vector3.FORWARD*actor.reach,actor.reach)==Vector3.FORWARD,id+" aim")
		actor._begin_attack()
		var frozen := actor.attack_plan.duplicate(true)
		victim.position.x = 15
		actor._physics_process(.016)
		check(actor.attack_plan==frozen and actor.velocity.is_zero_approx(),id+" fixed warning")
		check(not actor._resolve_attack(),id+" evaded")
		check(steps.recovery(actor,actor.timer,.016).is_zero_approx(),id+" follow through")
		var motion := steps.recovery(actor,.15,.016)
		check(motion.is_zero_approx()==(id=="frost-coloso-magma"),id+" post strike")
		actor.receive_hit(actor.health.maximum+1)
		check(actor.state==Enemy.State.DEAD and steps.recovery(actor,.1,.016).is_zero_approx(),id+" death")
		actor.free()
		victim.position.x = 0
	victim.free()
	var body := CharacterBody3D.new()
	_box(body,Vector3(.3,.3,.3),Vector3.ZERO)
	var left := StaticBody3D.new()
	var right := StaticBody3D.new()
	_box(left,Vector3(.1,1,2),Vector3.LEFT*.45)
	_box(right,Vector3(.1,1,2),Vector3.RIGHT*.45)
	await physics_frame
	var pilot := Steps.new()
	check(pilot.configure("field/roam/1/0",{"wanderingBoss":true},false),"existing event")
	pilot.engage(1,.02)
	pilot.after_strike(body,Vector3.FORWARD,3,true)
	check(pilot.recovery(body,.1,.02).is_zero_approx(),"both sides blocked")
	var peak := 0.0
	for frame in 110:
		var velocity := pilot.idle(body,.05,1.0)
		check(velocity.x==0 and velocity.y==0,"safe axis")
		body.move_and_collide(velocity*.05)
		peak = maxf(peak,body.position.length())
	check(absf(peak-Steps.PATROL)<.02 and body.position.length()<.02,"out and back")
	for bad: String in ["","summon/test","pack-v2/test"]:
		check(not Steps.new().configure(bad,{"wanderingBoss":true},false),"excluded "+bad)
	print("C115 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
