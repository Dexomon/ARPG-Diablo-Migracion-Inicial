extends SceneTree
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
var casts:=0
var runes:=0
var rejected:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok: failures+=1; push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	for cls in Classes.IDS:
		var scene=load("res://scenes/refuge_start.tscn").instantiate()
		scene.requested_class=cls
		scene.checkpoints_enabled=false
		root.add_child(scene)
		current_scene=scene
		await physics_frame
		var player=scene.player
		var auth=player.skill_authority
		var runtime=player.skill_runtime
		if runtime==null: push_error("no calibrated runtime"); quit(1); return
		var xp:=0.0
		for lv in range(1,70): xp+=player.progression._required(lv,0)
		player.progression.grant("execution-qa",xp)
		ck(player.progression.snapshot().level==70,"level70 "+cls)
		player.set_physics_process(false)
		var mob:=Enemy.new()
		mob.target=player
		scene.add_child(mob)
		mob.set_physics_process(false)
		for skill in Catalog.list_for_class(cls):
			ck(auth.assign(0,skill.id,auth.snapshot().revision),"assign "+skill.id)
			for idx in range(-1,5):
				ck(auth.select_rune(skill.id,idx,auth.snapshot().revision),"select rune")
				runtime.reset()
				player.global_position=Vector3(100,0,100)
				player.heading=Vector3(0,0,1)
				mob.global_position=Vector3(100,0,101.3)
				mob.health.setup(1000000000)
				mob.skill_mark=0
				mob.skill_stun=0
				mob.skill_slow=0
				player.health.current=maxi(1,player.health.maximum/2)
				player.skill_timer=0
				player.attack_timer=0
				player.dodge_timer=0
				player.abilities.resource=100
				await physics_frame
				var q:Dictionary=runtime.inspection(0)
				var plan:=Spec.compose(skill.id,idx)
				var supported:bool=plan.status=="ready_for_adapter"
				var ok:bool=runtime.cast(0)
				ck(ok==supported,"execution "+skill.id+" rune "+str(idx)+" "+plan.reason)
				if supported:
					if idx<0: casts+=1
					else: runes+=1
					ck(player.abilities.resource<=100-q.cost and runtime.inspection(0).remaining>0,"single payment "+skill.id)
					ck(not runtime.cast(0),"duplicate rejected")
					# Exercise scheduled jobs, ticks and physical rays in simulation.
					for step in 220: runtime.tick(.1)
					ck(runtime._zones.is_empty() and runtime._allies.is_empty() and runtime._dots.is_empty() and runtime._orbitals.is_empty() and runtime._boomerangs.is_empty() and runtime._marks.is_empty() and runtime._beacons.is_empty() and runtime._ultimate.is_empty(),"expiry "+skill.id)
				else:
					rejected+=1
					ck(player.abilities.resource==100 and runtime.inspection(0).remaining==0,"pending atomic")
				runtime.reset()
				ck(runtime._flights.is_empty() and runtime._jobs.is_empty() and runtime._zones.is_empty() and runtime._allies.is_empty() and runtime._marks.is_empty() and runtime._infections.is_empty() and runtime._beacons.is_empty() and not runtime.channeling() and runtime._charge_recharge.is_empty(),"cleanup")
		print("PASS CLASS ",cls)
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	print("EXECUTION_GAMEPLAY ",checks-failures,"/",checks,"; casts=",casts,"; runes=",runes,"; rejected=",rejected)
	quit(1 if failures else 0)
