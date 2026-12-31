extends SceneTree
const Party=preload("res://scripts/coop/campaign.gd")
const Lobby=preload("res://scripts/coop/lobby.gd")
var errors:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
	else:print("PASS ",msg)
func settle(condition:Callable)->bool:
	var until:=Time.get_ticks_msec()+6000
	while not condition.call() and Time.get_ticks_msec()<until:
		await create_timer(.035).timeout
	return condition.call()
func accept_mission(world)->bool:
	for room in ["i0","i1","i2","i3","i2"]:
		world.player.global_position=world.RefugeView.LOCATIONS[room]+Vector3.UP*.1
		if not world._enter_interior(room):return false
		var target:String=world.campaign.current().get("targetId","")
		if target in ["mapa","tablon"] and world.interior_view.markers.has(target):
			world.player.global_position=world.interior_view.markers[target].global_position
			if not world._talk_interior(target) or paused:return false
			if target=="mapa" and not world._campaign_action({"kind":"service","id":"mapa-routes","revision":world._campaign_context_revision}):return false
			world._close_panels()
		world.player.global_position=world.interior_view.exit_marker.global_position
		if not world._leave_interior():return false
	return world.campaign.current().get("id")=="camp-0-field"

func _run()->void:
	ProjectSettings.set_setting("edran/calibrated_combat",true)
	ProjectSettings.set_setting("edran/loot2_enabled",true)
	var port:=randi_range(33000,47000)
	var hero:={"status":"saved","classId":"guerrero","name":"Alba","level":1,"difficulty":0}
	var canceled:=Lobby.new()
	root.add_child(canceled)
	canceled.queue_free()
	await process_frame
	await process_frame
	check(root.get_node_or_null("EdranParty")==null,"cancel before launching does not leave a party")
	var lobby:=Lobby.new()
	lobby.rows={"hero1":hero}
	root.add_child(lobby)
	var host=lobby.link
	var guest:=Party.new()
	root.add_child(guest)
	var ip:="127.0.0.1"
	check(host.open(ip,hero,true,"",port) and guest.open(ip,hero,false,host.code,port),"start private group")
	check(await settle(func():return host.heroes.size()==2 and not lobby.start.disabled),"ready button")
	if errors:quit(1);return
	lobby.start.pressed.emit()
	check(await settle(func():return guest.started and lobby.transferred),"both ready")
	lobby.queue_free()
	var scene:=load("res://scenes/refuge_start.tscn")
	var a=scene.instantiate()
	a.checkpoints_enabled=false
	root.add_child(a)
	host.name="HostTest"
	guest.name="EdranParty"
	var b=scene.instantiate()
	b.checkpoints_enabled=false
	root.add_child(b)
	check(await settle(func():return host.allies.size()==1 and guest.allies.size()==1),"two real refuge scenes with visible allies")
	for world in [a,b]:
		check(world.calibrated and world.in_refuge and world.campaign!=null,"ordinary campaign")
		check(accept_mission(world),"visit interiors, consult guide and accept captain mission")
		world.player.global_position=world.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
		check(world._interact() and not paused and world.region_panel.panel.visible,"map without global pause")
		world.region_panel._cards[0].pressed.emit()
		world.region_panel._cards[0].pressed.emit()
		check(world.region_journey!=null,"Act I")
	if errors:quit(1);return
	check(await settle(func():return host.here.begins_with("campo/") and host.here==guest.here and host.allies.size()==1 and guest.allies.size()==1),"shared field")
	var baseline:int=a.RegionBridge.Population.compose(a.region_layout).size()
	print("World test: solo ",baseline," duo ",a.remaining)
	check(a.region_layout==b.region_layout and a.remaining==b.remaining and a.remaining>baseline,"same map with extra roaming members")
	var candidates:Array=host.actors.keys().filter(func(k):return guest.actors.has(k) and not host.actors[k].boss and not "/roam/" in k and host.actors[k].shield_remaining==0)
	if candidates.is_empty():push_error("no actor");quit(1);return
	var id:String=candidates[0]
	var e=host.actors[id]
	var f=guest.actors[id]
	check(e.health.maximum==f.health.maximum and e.health.maximum>e.encounter_profile.health and e.damage_amount>=roundi(e.encounter_profile.damage),"party stats")
	for world in [a,b]:world.player.global_position=e.global_position+Vector3(2,0,1)
	check(await settle(func():return host.allies[guest.me].global_position.distance_to(e.global_position)<6),"movement")
	var xp:float=b.player.progression.snapshot().totalXp
	var first_hp:int=e.health.current
	f.receive_hit(1)
	check(await settle(func():return e.health.current<first_hp and e.health.current==f.health.current),"remote damage and HP replication")
	f.receive_hit(100000)
	check(await settle(func():return a.region_journey.defeated(id) and b.region_journey.defeated(id)),"same defeat")
	check(a.campaign._state.progress.get("camp-0-field-defeats")==1 and b.campaign._state.progress.get("camp-0-field-defeats")==1,"both journals record the group defeat")
	var earned:float=b.player.progression.snapshot().totalXp
	check(earned>xp and a.player.progression.snapshot().totalXp==earned,"shared canonical XP")
	host.publish(["kill",id,"invalid"])
	await create_timer(.15).timeout
	check(b.player.progression.snapshot().totalXp==earned,"no replay")
	var transport:int=guest.me
	current_scene=b
	guest.peer.close()
	check(await settle(func():return guest.recovering and not host.heroes.has(transport)),"forced disconnect holds local guest")
	check(not paused and not b.can_process() and not b.player.can_process() and a.can_process(),"local arena suspended during retry")
	var missed:String=candidates[2]
	host.actors[missed].receive_hit(100000)
	check(await settle(func():return not guest.recovering and guest.me!=transport and b.region_journey.defeated(missed) and host.allies.has(guest.me)),"same character returns to current map")
	check(not paused and b.can_process() and b.player.can_process() and b.player.progression.snapshot().totalXp==earned,"resume without retroactive XP")
	check(b.campaign._state.progress.get("camp-0-field-defeats")==1 and a.campaign._state.progress.get("camp-0-field-defeats")==2,"no off-line journal progress")
	current_scene=null
	guest.enter("refugio/0")
	guest.set_process(false)
	check(await settle(func():return host.allies.is_empty()),"guest leaves area")
	var other:String=candidates[1]
	host.actors[other].receive_hit(100000)
	guest.set_process(true)
	check(await settle(func():return b.region_journey.defeated(other)),"late arrival does not respawn the defeated enemy")
	check(b.player.progression.snapshot().totalXp==earned,"no retroactive XP")
	a.queue_free()
	b.queue_free()
	await process_frame
	await process_frame
	print("GODOT-154A world failures ",errors)
	quit(1 if errors else 0)
