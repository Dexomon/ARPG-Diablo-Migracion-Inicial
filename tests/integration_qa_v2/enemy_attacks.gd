extends SceneTree
## Run in the assembled project with imported assets. No campaign save needed.
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const FX = preload("res://scripts/expeditions_c/enemy_fx.gd")
const Motion = preload("res://scripts/expeditions_c/enemy_motion.gd")
const Enemy = preload("res://scripts/enemy.gd")
var errors := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks+=1
	if ok: return
	errors+=1
	if errors<=10: push_error(label)

func _run() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var fx := FX.new()
	scene.add_child(fx)
	var seen := {}
	for creature in Creatures.list_creatures():
		var family := Motion.family(creature.id,"jefe" in creature.archetypes)
		check(creature.id.ends_with("-"+family),creature.id)
		if seen.has(family): continue
		seen[family]=true
		var spec := Attacks.spec(creature.patternId,"jefe" in creature.archetypes)
		var plan := Attacks.plan(spec,Vector3.ZERO,Vector3.RIGHT*4)
		var original := plan.duplicate(true)
		var style: Array = Motion.STYLES[family]
		for i in range(1,10):
			var t := i*.1
			fx.start_frame()
			fx.prepare(plan,style[1],t)
			check(fx.used>0 and fx.used<FX.LIMIT,"warning "+family)
			fx.start_frame()
			fx.impact(plan,style[1],t)
			check(fx.used>0 and fx.used<FX.LIMIT,"strike "+family)
			check(Motion.gesture(style[0],t).is_finite(),"pose "+family)
		check(plan==original,"art changed plan")
	check(seen.size()==27,"roster")
	var clip := Animation.new()
	var joint := clip.add_track(Animation.TYPE_ROTATION_3D)
	clip.track_set_path(joint,NodePath("body/arm_1"))
	clip.rotation_track_insert_key(joint,0,Quaternion.IDENTITY)
	clip.rotation_track_insert_key(joint,1,Quaternion.IDENTITY)
	var variant_clip := Motion._bake(clip,"draw")
	check(clip.track_get_key_count(joint)==2 and clip.length==1,"original modified")
	check(variant_clip.track_get_key_count(0)==Motion.TIMES.size(),"retimed keys")
	check(not variant_clip.rotation_track_interpolate(0,.57).is_equal_approx(Quaternion.IDENTITY),"draw pose")
	var target := CharacterBody3D.new()
	scene.add_child(target)
	target.position=Vector3.RIGHT*3
	var pair: Array[Enemy] = []
	for id in ["forest-archer","forest-wolf"]:
		var mob := Enemy.new()
		var record := Creatures.get_creature(id)
		mob.creature_content={"creatureId":id,"patternId":record.patternId,"modelKey":record.modelKey,"tint":record.tint}
		mob.target=target
		scene.add_child(mob)
		mob.set_physics_process(false)
		var before := mob.global_transform
		mob._begin_attack()
		mob.timer*=.4
		mob._pose(.016)
		check(mob.global_transform==before and mob.telegraph.visible,"pose moved actor")
		check(mob.visual.animation_player!=null and mob.visual.animation_player.has_animation_library(Motion.LIBRARY),"live attack library")
		pair.append(mob)
	var batch := pair[0]._attack_art
	check(batch==pair[1]._attack_art and batch._swings.size()==2,"shared batch")
	batch.release(pair[0],false,Vector3.ZERO)
	batch.release(pair[0],true,Vector3.ONE)
	check(not batch._swings[pair[0].get_instance_id()].hit,"miss rewritten")
	pair[1].health.damage(pair[1].health.maximum)
	check(batch._swings.size()==1 and not pair[1].telegraph.visible,"death clears warning")
	batch._physics_process(.4)
	batch._physics_process(.1)
	check(batch._swings.is_empty() and not batch.visible,"stale strokes")
	scene.free()
	print("ENEMY_ATTACKS ",checks-errors,"/",checks)
	quit(1 if errors else 0)
