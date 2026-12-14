extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Fog=preload("res://scripts/integration/world_v2_exploration_checkpoint.gd")
const Events=preload("res://scripts/integration/world_v2_event_checkpoint.gd")
const RegionalEvents=preload("res://scripts/integration/world_v2_regional_events.gd")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const Codec=preload("res://scripts/integration/world_v2_journey_codec.gd")
var checks:=0
var failures:=0

func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
	return ok

func _initialize()->void:call_deferred("_run")

func _gate(view,to:String)->Dictionary:
	for g in view.projection_snapshot().layout.gates:
		if g.toZone==to:return g
	return {}

func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	_exercise(scene)
	scene.free()
	await process_frame
	print("WORLD_V2_EXPLORATION_CHECKPOINT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _exercise(scene)->void:
	var p=scene._actor
	var ev=scene._events
	p.global_position=scene._view.position_for(ev._site)
	scene._map.update_marker(scene._view.cell_at(p.global_position))
	if not check(ev.start(),"actual camp started"):return
	var active:Dictionary=ev.checkpoint_records()
	check(active.is_empty(),"active event export blocked")
	var targets:Array=ev.snapshot().targetIds
	for id in targets:
		for m in scene._view.projection_snapshot().members:
			if m.id!=id:continue
			p.global_position=scene._view.position_for(m)
			scene._map.update_marker(scene._view.cell_at(p.global_position))
			for i in range(3):scene._population.tick()
			var actor=scene._population._live.get(id)
			if is_instance_valid(actor):actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
			break
	if not check(ev.snapshot().status=="success","actual completed camp"):return
	var terminal:Dictionary=ev.snapshot()
	var old_fog:Dictionary=scene._map.explored()
	p.global_position=scene._view.position_for(_gate(scene._view,"hub/act-0"))
	if not check(scene._travel_gate(),"return to refuge"):return
	var world:Dictionary=scene._journey.capture_checkpoint(scene._view,p,scene._population,scene._battle)
	var decoded:=Codec.decode(world,scene._battle)
	if not check(not decoded.is_empty(),"canonical journey"):return
	var fog:=Fog.capture(scene._journey,decoded.visits,scene._explored_regions,scene._map.explored())
	var events:Dictionary=scene._events.checkpoint_records()
	var event_data:=Events.capture(scene._journey,decoded.visits,events.records,events.elapsedMs)
	if not check(not fog.is_empty() and not event_data.is_empty(),"capture fog and completed event"):return
	var fresh:=Journey.new()
	if not check(fresh.restore_checkpoint(world,scene._battle),"fresh journey"):return
	var fog_json=JSON.parse_string(JSON.stringify(fog,"",true,true))
	var events_json=JSON.parse_string(JSON.stringify(event_data,"",true,true))
	var prepared_fog:=Fog.prepare(fog_json,fresh,decoded.visits)
	var prepared_events:=Events.prepare(events_json,fresh,decoded.visits)
	if not check(not prepared_fog.is_empty() and not prepared_events.is_empty(),"JSON normalized"):return
	check(prepared_fog.history.f0==old_fog,"exact fog cells")
	check(prepared_events.records==events.records,"exact terminal event ledger")
	var bad:Dictionary=fog_json.duplicate(true)
	bad.regions.f0.width+=1
	check(Fog.prepare(bad,fresh,decoded.visits).is_empty(),"wrong geometry rejected")
	bad=fog_json.duplicate(true)
	bad.regions.f0.runs.append(bad.regions.f0.runs[0].duplicate())
	check(Fog.prepare(bad,fresh,decoded.visits).is_empty(),"duplicate fog run rejected")
	bad=fog_json.duplicate(true)
	bad.regions.f0.runs=[[0,999999]]
	check(Fog.prepare(bad,fresh,decoded.visits).is_empty(),"outside fog rejected")
	bad=events_json.duplicate(true)
	bad.records.f0.state.progress=0
	check(Events.prepare(bad,fresh,decoded.visits).is_empty(),"forged event progress rejected")
	bad=events_json.duplicate(true)
	bad.records.f0.authority.occurrences["event-receipt/2"].occurrenceId="defeat/foreign"
	check(Events.prepare(bad,fresh,decoded.visits).is_empty(),"event requires matching regional defeat")
	bad=events_json.duplicate(true)
	bad.records.f0.state.status="active"
	check(Events.prepare(bad,fresh,decoded.visits).is_empty(),"active event restore rejected")
	var adapter:=RegionalEvents.new()
	if not check(adapter.install_checkpoint(prepared_events),"fresh event adapter"):return
	check(not adapter.install_checkpoint(prepared_events),"cannot overwrite event ledger")
	scene._journey=fresh
	scene._events=adapter
	scene._explored_regions=prepared_fog.history
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	if not check(scene._travel_gate(),"real travel to restored region"):return
	check(scene._events.snapshot()==terminal and not scene._events.start(),"completed camp persists and cannot repeat")
	var restored:Dictionary=scene._map.explored()
	var contains:=true
	for cell in old_fog:
		if not restored.has(cell):contains=false
	check(contains,"exploration preserved in actual map")
	check(scene._population.inspection().balanced,"population remains canonical")
