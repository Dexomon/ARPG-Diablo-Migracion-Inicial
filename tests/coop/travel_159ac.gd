extends SceneTree
## Two independent saves. Only the host may publish the shared journal.
const Visit = preload("res://scripts/coop/visit.gd")
const Roster = preload("res://scripts/character/character_roster.gd")
var errors := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ",label)
	else:
		errors += 1
		push_error(label)

func wait_for(condition: Callable) -> bool:
	var until := Time.get_ticks_msec()+8000
	while not condition.call() and Time.get_ticks_msec()<until:
		await create_timer(.03).timeout
	return condition.call()

func _run() -> void:
	var folder := "user://atlas-"+Crypto.new().generate_random_bytes(10).hex_encode()
	var world := load("res://scenes/refuge_start.tscn") as PackedScene
	var a = world.instantiate()
	var b = world.instantiate()
	for w in [a,b]:
		var cls := "guerrero" if w==a else "cazador"
		w.profile_store.directory = folder
		w.requested_class = cls
		check(Roster.create(folder,cls,"Aster" if w==a else "Vega",0)==cls,"create "+cls)
		root.add_child(w)
		check(w.in_refuge and w._save_allowed,"solo start")
	var host := Visit.new()
	var guest := Visit.new()
	root.add_child(host)
	root.add_child(guest)
	var port := randi_range(34000,47000)
	check(host.host_world(a,"127.0.0.1",port),"invite from refuge")
	check(guest.visit_world(b,"127.0.0.1",host.code,port),"accept")
	check(await wait_for(func():return b.party==guest and host.allies.size()==1 and guest.allies.size()==1),"two players in one refuge")
	if errors:
		quit(1)
		return
	b.player.global_position = b.waypoint_node.global_position+Vector3.UP*.1
	check(b._interact(),"guest opens stone")
	var panel = b.waypoint_panel
	var towns = panel.network
	var routes = panel.view
	towns._pick("village/c0")
	check(towns._go.disabled and not routes._rows["waypoint/f0"].unlocked,"initially locked")
	var old: int = towns._model.revision
	a.waypoint_zones.append("f0")
	a.settlement_transit.append("village/c0")
	check(await wait_for(func():return b.waypoint_zones.has("f0") and b.settlement_transit.has("village/c0")),"host publishes discoveries")
	check(towns._model.revision>old and towns._selected=="village/c0" and not towns._go.disabled,"village refresh keeps selection")
	check(routes._rows["waypoint/f0"].unlocked,"stone refresh without reopening")
	check(towns._model.revision>old and not b._network_request({"id":"village/c0","revision":old}).ok,"old confirmation invalidated")
	if not b.in_refuge:
		quit(1)
		return
	panel.tabs.current_tab = 1
	routes.select_waypoint("waypoint/f0")
	routes._travel.pressed.emit()
	check(routes._pending=="travel","arm travel")
	a.settlement_transit.append("village/h0")
	check(await wait_for(func():return b.settlement_transit.has("village/h0")),"second discovery")
	check(routes._pending.is_empty() and routes._selected=="waypoint/f0" and b.in_refuge,"discovery disarms stale travel")
	b._close_panels()
	for w in [a,b]:
		w._refuge_act = 0 if w==a else 1
		w.player.global_position = w.RefugeView.LOCATIONS.i0+Vector3.UP*.1
		check(w._enter_interior("i0"),"enter same service in two acts")
	check(host._place()!=guest._place(),"independent interiors by act")
	await create_timer(.35).timeout
	check(host.allies.is_empty() and guest.allies.is_empty(),"no phantom allies")
	b._refuge_act = 0
	check(await wait_for(func():return host.allies.size()==1 and guest.allies.size()==1),"reunited in same interior")
	check(Visit.location_name(host.here).contains("Acto 1"),"interior display name")
	check(Visit.location_name("campo/f0/345/1/0")=="Sendero de las Raíces","canonical party location")
	check(Visit.location_name("campo/untrusted")=="En tránsito","ignore unknown labels")
	# A third transport keeps the room active while the guest disconnects.
	var observer := preload("res://scripts/coop/campaign_link.gd").new()
	root.add_child(observer)
	observer.live = true
	observer.launched.connect(func():observer.enter("refugio/0"))
	check(observer.open("127.0.0.1",guest.heroes[guest.me],false,host.code,port),"third player")
	check(await wait_for(func():return observer.started and guest.heroes.size()==3),"third player ready")
	guest.peer.close()
	check(await wait_for(func():return guest.recovering and host.heroes.size()==2),"disconnect")
	a._transitioning = true
	a.waypoint_zones.append("f1")
	await create_timer(.15).timeout
	check(await wait_for(func():return not guest.recovering and host.heroes.size()==3),"resume while host is busy")
	a._transitioning = false
	await create_timer(.3).timeout
	check(b.waypoint_zones.has("f1"),"journal recovered even when new visits disabled")
	check(b.save_character(),"save during visit")
	observer.stop()
	observer.queue_free()
	guest.finish()
	check(b.in_refuge and b.waypoint_zones.is_empty() and b.settlement_transit.is_empty(),"private discoveries restored")
	host.finish()
	a.queue_free()
	b.queue_free()
	await create_timer(.45).timeout
	print("159AC travel failures ",errors)
	quit(int(errors>0))
