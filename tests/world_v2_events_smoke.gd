extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	var ev=scene._events
	var p=scene._actor
	check(is_instance_valid(ev) and ev.snapshot().status=="locked","actual event ready")
	check(not ev.start(),"reject remote contact")
	p.global_position=scene._view.position_for(ev._site)
	check(ev.start() and ev.snapshot().status=="active","contact accept and scout")
	var targets:Array=ev.snapshot().targetIds
	check(targets.size()==8 and ev.snapshot().targetCount==8,"eight exact existing members")
	check(not ev.start(),"reject repeat start")
	check(ev.checkpoint_records().is_empty(),"active event cannot enter checkpoint")
	var unrelated:Dictionary={}
	for m in scene._view.projection_snapshot().members:
		if m.id not in targets and m.archetype!="jefe":
			unrelated=m
			break
	if not unrelated.is_empty():
		p.global_position=scene._view.position_for(unrelated)
		scene._population.tick()
		var other=scene._population._live.get(unrelated.id)
		if is_instance_valid(other):other.receive_hit(other.health.maximum+other.shield_remaining+1)
	check(ev.snapshot().progress==0,"unrelated death not counted")
	for id in targets:
		for m in scene._view.projection_snapshot().members:
			if m.id!=id:continue
			p.global_position=scene._view.position_for(m)
			for i in range(3):scene._population.tick()
			var actor=scene._population._live.get(id)
			if is_instance_valid(actor):actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
			break
	check(ev.snapshot().status=="success" and ev.snapshot().progress==8,"actual event completion")
	check(ev.snapshot().targetIds.is_empty() and scene._population.inspection().balanced,"no duplicate population")
	scene._load_region()
	ev=scene._events
	p=scene._actor
	p.global_position=scene._view.position_for(ev._site)
	check(ev.start(),"fresh sandbox event")
	ev.advance(100.0)
	check(ev.snapshot().status=="failure" and not ev.start(),"actual simulation timeout")
	check(ev.snapshot().targetIds.is_empty(),"timeout releases target membership")
	var terminal:Dictionary=ev.checkpoint_records()
	check(not terminal.is_empty() and terminal.records[ev._zone].state.status=="failure","terminal timeout is checkpoint-ready without travel")
	var before:Dictionary=ev.snapshot()
	# A late signal must not alter a terminal record.
	ev._on_defeat(targets[0])
	check(ev.snapshot()==before,"terminal event cannot credit a late kill")
	scene._load_region()
	ev=scene._events
	p=scene._actor
	p.global_position=scene._view.position_for(ev._site)
	check(ev.start(),"event before rebind")
	ev.bind(scene._view,scene._population,p)
	check(ev.snapshot().status=="failure" and ev.snapshot().targetIds.is_empty(),"rebind abandons old event and releases targets")
	check(not ev.checkpoint_records().is_empty(),"rebound terminal record remains checkpoint-ready")
	scene.free()
	await process_frame
	print("WORLD_V2_EVENTS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
