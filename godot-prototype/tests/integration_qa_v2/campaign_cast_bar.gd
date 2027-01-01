extends SceneTree
const Bar = preload("res://scripts/integration_c/campaign_cast_bar.gd")
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const HUD = preload("res://scripts/hud.gd")
const Enemy = preload("res://scripts/enemy.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var hud := HUD.new()
	root.add_child(hud)
	var bar := hud._cast_bar
	var actor := Enemy.new()
	actor.boss = true
	actor.phases_enabled = true
	actor.set_meta("region_spawn_id","spawn/l0/00")
	root.add_child(actor)
	actor.set_physics_process(false)
	actor.creature_content["creatureId"] = "forest-rey-esqueleto"
	var ally := CharacterBody3D.new()
	root.add_child(ally)
	ally.position = Vector3(0,0,2)
	actor.target = ally
	hud._observer_position = Vector3(0,0,2)
	for pattern in ["close-strike","wide-sweep","aimed-line","ground-ring","guardian-ring","guardian-wave","support-signal","pulse"]:
		if pattern=="pulse":
			actor._begin_phase_pulse()
		else:
			actor.attack_spec = Attacks.spec(pattern,true)
			actor._begin_attack()
		var info := actor.inspection()
		var original := actor.attack_plan.duplicate(true)
		var kind: String = "pulse" if pattern=="pulse" else actor.attack_plan.shape
		for x in range(-11,12):
			for z in range(-11,12):
				var pos := Vector3(x,.002,z)
				var result := Bar.project(info,pos)
				check(result.get("inside")==Attacks.contains(original,pos),pattern+" local geometry")
		hud._observer_position = original.center
		hud.show_target(info)
		check(bar.visible and bar._inside and bar._kind==kind,"in "+pattern)
		check(bar.mouse_filter==Control.MOUSE_FILTER_IGNORE,"pointer")
		hud._observer_position = Vector3(20,0,0)
		hud.show_target(info)
		check(bar.visible and not bar._inside and bar._caption.contains("Fuera"),"outside "+pattern)
		check(actor.attack_plan==original,"display preserves plan")
		info.cast.plan.center = Vector3(2,0,2)
		check(actor.attack_plan==original,"isolated snapshot")
		actor.timer = .001
		hud.show_target(actor.inspection())
		check(bar._clock=="0,1 s" and bar._progress>95,"last tick")
		actor._phase_pulse_attack = false
		actor.state = Enemy.State.RECOVERY
		hud.show_target(actor.inspection())
		check(not bar.visible,"recover")
	actor._begin_phase_pulse()
	hud._observer_position = Vector3.ZERO
	hud.show_target(actor.inspection())
	hud.set_streak({"count":25,"remaining":4.0,"multiplier":1.5})
	await process_frame
	await process_frame
	check(bar.visible and hud._guardian_status.visible,"pulse and emblem")
	check(hud._target_panel.get_global_rect().end.y<=hud._streak_panel.get_global_rect().position.y,"streak below target")
	var bad := actor.inspection()
	bad.cast.remaining = NAN
	check(Bar.project(bad,Vector3.ZERO).is_empty(),"bad timer")
	check(Bar.project(actor.inspection(),Vector3.INF).is_empty(),"missing observer")
	hud.show_target({})
	check(not bar.visible and bar._caption.is_empty(),"no focus")
	hud.show_target(actor.inspection())
	actor.receive_hit(actor.health.maximum+1)
	hud.show_target(actor.inspection())
	check(not bar.visible,"death")
	actor.free()
	ally.free()
	hud.free()
	print("Campaign cast bar ",checks," checks, ",failures," failures")
	quit(int(failures>0))
