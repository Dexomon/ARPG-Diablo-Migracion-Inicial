extends SceneTree
var checks := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS: ",label)
	else:
		failures += 1
		push_error("FAIL: "+label)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var scene := (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	scene.calibrated_requested = true
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene=scene
	scene.player.set_physics_process(false)
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	var av = scene.audiovisual
	scene._update_audiovisual(0.25)
	verify(av.ambient.inspection().target.ambience=="refuge","training ambient is refuge")
	verify(av.ambient.inspection().target.music=="combat","nearby training mobs select combat theme")
	var starts:int=av.ambient.inspection().starts
	scene._update_audiovisual(0.25)
	verify(av.ambient.inspection().starts==starts,"steady context does not restart streams")
	var enemy=get_nodes_in_group("enemies")[0]
	var hp:int=enemy.health.current
	verify(scene.player._hit_calibrated(enemy) and enemy.health.current<hp,"confirmed hit still damages")
	verify(av.sfx.inspection().played>0 and av.effects.inspection().accepted>0,"confirmed hit feeds audio and VFX")
	var clock:int=av.sfx.inspection().clock
	var played:int=av.sfx.inspection().played
	paused=true
	scene._update_audiovisual(0.5)
	av.emit_event("melee",Vector3.ZERO)
	verify(av.sfx.inspection().clock==clock and av.sfx.inspection().played==played and av.ambient.inspection().settings.paused,"no effects or clock progress while paused")
	paused=false
	scene._update_audiovisual(0.25)
	verify(not av.ambient.inspection().settings.paused and av.sfx.inspection().clock>clock,"resume")
	if enemy.health.alive(): enemy.receive_hit(enemy.health.maximum)
	var awarded:int=scene.session.kills
	var death_events:int=av.sfx.inspection().played
	scene._on_enemy_defeated(enemy)
	verify(scene.session.kills==awarded and av.sfx.inspection().played==death_events,"duplicate defeat emits no reward or audio")
	av.clear_world()
	verify(av.sfx.inspection().voices==0,"clear voices on travel")
	scene._go_refuge()
	verify(scene.in_refuge or scene._go_refuge(),"travel to refuge")
	scene._update_audiovisual(0.25)
	verify(av.ambient.inspection().target.music=="exploration","safe refuge selects exploration theme")
	for cue in av.Audio.KINDS:
		for id in av.Audio.KINDS[cue]:
			verify(ResourceLoader.exists(av.Audio.ROOT+id+".wav"),"imported cue "+id)
	for channel in ["music","ambience"]:
		var ids := ["exploration","combat","boss"] if channel=="music" else ["refuge","interior","forest","ash","frost","citadel","abyss"]
		for id in ids:
			verify(ResourceLoader.exists(av.Ambient.ROOT+channel+"/"+id+".ogg"),"imported "+id)
	verify(av.sfx.inspection().missing==0 and av.ambient.inspection().missing==0,"no missing streams")
	root.remove_child(scene)
	scene.free()
	print("AUDIOVISUAL_GAMEPLAY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
