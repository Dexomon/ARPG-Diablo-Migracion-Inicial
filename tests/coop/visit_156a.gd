extends SceneTree
const Cover=preload("res://scripts/front_menu/cover.gd")
const Roster=preload("res://scripts/character/character_roster.gd")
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
		check(world.campaign_guide_origin()==room,"journal origin in "+room)
		var target:String=world.campaign.current().get("targetId","")
		if target in ["mapa","tablon"] and world.interior_view.markers.has(target):
			world.player.global_position=world.interior_view.markers[target].global_position
			if not world._talk_interior(target):return false
			if target=="mapa" and not world._campaign_action({"kind":"service","id":"mapa-routes","revision":world._campaign_context_revision}):return false
			world._close_panels()
		world.player.global_position=world.interior_view.exit_marker.global_position
		if not world._leave_interior():return false
	return world.campaign.current().get("id")=="camp-0-field"

func check_pulse(host,guest)->void:
	const Replica=preload("res://scripts/coop/campaign_enemy.gd")
	const Cast=preload("res://scripts/integration_c/campaign_cast_bar.gd")
	var source=Replica.new()
	var copy=Replica.new()
	for mob in [source,copy]:
		mob.boss=true
		root.add_child(mob)
		mob.set_physics_process(false)
	source.party=host.party
	copy.party=guest.party
	source.target=host.player
	source._begin_phase_pulse()
	source.timer*=0.5
	copy.show_warning(source.warning_frame())
	var frame:=Cast.project(copy.inspection(),Vector3.ZERO)
	check(frame.get("progress")==50 and frame==Cast.project(source.inspection(),Vector3.ZERO),"same guardian pulse progress for both players")
	check(not Cast.project(copy.inspection(),Vector3(9,0,0)).get("inside",true),"guest position outside pulse")
	copy.show_warning([])
	check(Cast.project(copy.inspection(),Vector3.ZERO).is_empty(),"expired remote pulse hidden")
	source.free()
	copy.free()

func _run()->void:
	ProjectSettings.set_setting("edran/calibrated_combat",true)
	ProjectSettings.set_setting("edran/loot2_enabled",true)
	var folder:="user://visit-"+Crypto.new().generate_random_bytes(10).hex_encode()
	var scene:=load("res://scenes/refuge_start.tscn")
	var a=scene.instantiate()
	var b=scene.instantiate()
	check(not Cover.ACTIONS.has("campaign_net"),"single campaign entry")
	var port:=randi_range(33000,47000)
	for w in [a,b]:
		var cls:="guerrero" if w==a else "cazador"
		w.profile_store.directory=folder
		w.requested_class=cls
		check(Roster.create(folder,cls,"Aster" if w==a else "Vega",0 if w==a else 1)==cls,"isolated hero")
		root.add_child(w)
		check(w._save_allowed and w.party==null and w.in_refuge,"ordinary solo game")
		w.pause_menu.friends.port=port
	if errors:quit(1);return
	check(accept_mission(a),"host accepted the mission alone")
	var original=b.campaign
	var xp:float=b.player.progression.snapshot().totalXp
	for w in [a,b]:
		w.player.global_position=w.RefugeView.LOCATIONS.world+Vector3.UP*.1
		check(w._start_region("f0",345 if w==a else 989),"independent solo field")
	if errors:quit(1);return
	var checkpoint:Dictionary=original.export_checkpoint()
	var local=b._world_session
	var map=a._zone
	var session=a.region_journey
	var diary=a.campaign
	a.waypoint_zones.append("f0")
	var targets:Array=get_nodes_in_group("enemies").filter(func(e):return e.get_parent()==map and not e.boss and e.shield_remaining==0 and not "/roam/" in e.get_meta("reward_id"))
	var old_id:String=targets[0].get_meta("reward_id")
	targets[0].receive_hit(999999)
	check(session.defeated(old_id),"solo kill")
	var wounded=targets[1]
	wounded.health.damage(maxi(1,roundi(wounded.health.maximum/3.0)))
	var hp:int=wounded.health.maximum
	var ratio:float=float(wounded.health.current)/hp
	var before:int=a.remaining
	a._toggle_menu(a.pause_menu)
	a.pause_menu.friends_button.pressed.emit()
	var host=a.pause_menu.friends
	host.network.select(host.network.item_count-1)
	check(paused and host.is_visible_in_tree(),"pause friends page")
	host.host_button.pressed.emit()
	check(a.party!=null and not paused and host.ticket.visible and a._zone==map and before==a.remaining,"in-place invitation")
	if errors:quit(1);return
	a._close_panels()
	b._toggle_menu(b.pause_menu)
	b.pause_menu.friends_button.pressed.emit()
	var guest=b.pause_menu.friends
	guest._paste(host.ticket.text)
	guest.invite.text="FFFFFFFFFF" if a.party.code!="FFFFFFFFFF" else "EEEEEEEEEE"
	guest.join_button.pressed.emit()
	check(await settle(func():return guest.link!=null and guest.link.peer==null),"invalid invitation rejected")
	check(b.campaign==original and b.region_journey==local and b.party==null,"failed join leaves solo session intact")
	guest._paste(host.ticket.text)
	guest.join_button.pressed.emit()
	check(await settle(func():return b.party!=null and a.party.allies.size()==1 and b.party.allies.size()==1),"guest entered existing field")
	if errors:quit(1);return
	check(not paused and a._zone==map and a.region_journey==session and a.campaign==diary,"same host scene, journey and journal")
	check(b.region_layout==a.region_layout and b.region_journey.defeated(old_id) and not b.party.actors.has(old_id),"no respawn")
	check(a.remaining>before and b.remaining==a.remaining and wounded.health.maximum>hp and absf(float(wounded.health.current)/wounded.health.maximum-ratio)<.05,"reinforcements and proportional HP")
	check(b.player.progression.snapshot().totalXp==xp and b.campaign.snapshot()==a.campaign.snapshot(),"shared objective without retroactive XP")
	check_pulse(a,b)
	var target:String=wounded.get_meta("reward_id")
	for w in [a,b]:w.player.global_position=wounded.global_position+Vector3(2,0,1)
	check(await settle(func():return a.party.allies[b.party.me].global_position.distance_to(wounded.global_position)<6),"guest movement")
	b._toggle_menu(b.campaign_panel)
	var card=b.campaign_panel._sheet.find_child("FieldGuide",true,false)
	if card==null:
		check(false,"live mission guide")
		quit(1)
		return
	card._toggle.button_pressed=true
	check(card._origin=="f0","guide uses guest location")
	var pick:int=card._species.item_count-1
	check(pick>0,"field offers enemy choices")
	card._species.select(pick)
	card._species.item_selected.emit(pick)
	card._species.grab_focus()
	var advice:String=card._advice.text
	b.party.actors[target].receive_hit(999999)
	check(await settle(func():return session.defeated(target) and b.region_journey.defeated(target) and b.campaign.snapshot()==diary.snapshot()),"guest kill advances host objective")
	card=b.campaign_panel._sheet.find_child("FieldGuide",true,false)
	check(card!=null and card._toggle.button_pressed and card._species.selected==pick and card._species.has_focus() and card._advice.text==advice,"guest keeps open guide, advice and focus after kill")
	b._close_panels()
	check(diary._state.progress.get("camp-0-field-defeats",0)==2,"both defeats count for host")
	check(b.player.progression.snapshot().totalXp>xp and b.waypoint_zones==["f0"] and b.save_character(),"guest earns and saves")
	var saved:Dictionary=b.profile_store.candidates()[0].profile
	var reopened=b.CampaignSession.new()
	check(reopened.configure(checkpoint.state.characterId,saved.campaign) and reopened.export_checkpoint()==checkpoint and saved.get("waypointZones",[]).is_empty() and saved.difficulty==1,"no borrowed state in guest profile")
	b._toggle_menu(b.pause_menu)
	b.pause_menu.friends_button.pressed.emit()
	guest.leave.pressed.emit()
	check(await settle(func():return b.party==null and a.party.heroes.size()==1),"voluntary guest return")
	check(b.in_refuge and b.campaign==original and b._world_session==local and b.next_difficulty==1,"resume own world")
	a._toggle_menu(a.pause_menu)
	a.pause_menu.friends_button.pressed.emit()
	host.leave.pressed.emit()
	check(a.party==null and a._zone==map and a.region_journey.defeated(target),"host closes world in place")
	a._toggle_menu(a.pause_menu)
	check(paused,"solo pause restored")
	a._close_panels()
	await create_timer(.6).timeout
	a.queue_free()
	b.queue_free()
	await process_frame
	await process_frame
	print("GODOT-156A visit failures ",errors)
	quit(1 if errors else 0)
