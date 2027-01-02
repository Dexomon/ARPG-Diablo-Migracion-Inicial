extends SceneTree

const Visit = preload("res://scripts/coop/visit.gd")
const Roster = preload("res://scripts/character/character_roster.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
var idx := int(OS.get_environment("AC_PLAYER"))
var port := int(OS.get_environment("AC_PORT"))
var folder := OS.get_environment("AC_DIR")
var w
var link := Visit.new()

func _initialize() -> void:
	call_deferred("_run")

func fail(reason:String) -> void:
	push_error("P%d %s"%[idx,reason])
	quit(1)

func until(ok:Callable,ms:int=24000)->bool:
	var end:=Time.get_ticks_msec()+ms
	while not ok.call() and Time.get_ticks_msec()<end:
		await create_timer(.035).timeout
	return ok.call()

func write(key:String,value:String="ok")->void:
	var f:=FileAccess.open(folder+"/"+key+".tmp",FileAccess.WRITE)
	f.store_string(value)
	f.close()
	DirAccess.rename_absolute(folder+"/"+key+".tmp",folder+"/"+key)

func ready_file(key:String)->bool:
	return FileAccess.file_exists(folder+"/"+key)

func xp()->float:
	return w.player.progression.snapshot().totalXp

func _run()->void:
	if folder.is_empty() or port<1 or idx<0 or idx>3:
		fail("use four.py")
		return
	var cls:String=Classes.IDS[(idx+int(OS.get_environment("AC_OFFSET")))%Classes.IDS.size()]
	var path:="user://net-test-"+Crypto.new().generate_random_bytes(12).hex_encode()
	if Roster.create(path,cls,["Aster","Vega","Nyra","Miro"][idx],0)!=cls:fail("create");return
	w=load("res://scenes/refuge_start.tscn").instantiate()
	w.profile_store.directory=path
	w.requested_class=cls
	root.add_child(w)
	root.add_child(link)
	var own=w.campaign
	var checkpoint:Dictionary=own.export_checkpoint()
	var before:=xp()
	if idx==0:
		w.player.global_position=w.RefugeView.LOCATIONS.world+Vector3.UP*.1
		if not w._start_region("f0",345):fail("field");return
		if not link.host_world(w,"127.0.0.1",port):fail("host");return
		w.waypoint_zones.append("f0")
		write("invite",link.code)
	else:
		if not await until(func():return ready_file("invite")):fail("no host");return
		if not link.visit_world(w,"127.0.0.1",FileAccess.get_file_as_string(folder+"/invite"),port):fail("visit");return
	if not await until(func():return link.heroes.size()==4 and link.allies.size()==3 and w.region_layout.get("zoneId")=="f0"):fail("roster "+link.notice);return
	if w.waypoint_zones!=["f0"]:fail("host discovery not received");return
	print("P",idx," ",cls," in ",link.here," heroes ",link.heroes.size()," allies ",link.allies.size())
	write("ready"+str(idx))
	if not await until(func():return [0,1,2,3].all(func(i):return ready_file("ready"+str(i)))):fail("ready timeout");return
	if idx==1:
		var old:=link.me
		link.peer.close()
		if not await until(func():return link.recovering):fail("retry start");return
		if not await until(func():return not link.recovering and link.me!=old and link.heroes.size()==4):fail("retry end");return
	if idx==0:
		if not await until(func():return link.heroes.size()==3 and link._reserved.size()==1):fail("reserved");return
		var targets:Array=link.actors.values().filter(func(e):return is_instance_valid(e) and e.get_parent()==w._zone and not e.boss and e.shield_remaining==0 and not "/roam/" in e.get_meta("reward_id"))
		if targets.size()<2:fail("targets");return
		write("first",targets[0].get_meta("reward_id"))
		targets[0].receive_hit(999999)
		if not await until(func():return link.allies.size()==3 and link.heroes.size()==4):fail("no recovery");return
	if not await until(func():return ready_file("first") and w.region_journey.defeated(FileAccess.get_file_as_string(folder+"/first"))):fail("missing defeat");return
	var after:=xp()
	print("P",idx," xp in outage ",after-before)
	if (idx==1 and after!=before) or (idx!=1 and after<=before):fail("offline xp");return
	write("synced"+str(idx))
	if idx==0:
		if not await until(func():return [1,2,3].all(func(i):return ready_file("synced"+str(i)))):fail("acks");return
		var alive:Array=link.actors.values().filter(func(e):return is_instance_valid(e) and e.get_parent()==w._zone and e.health.alive() and not e.boss and e.shield_remaining==0 and not "/roam/" in e.get_meta("reward_id"))
		if alive.is_empty():fail("second target");return
		write("second",alive[0].get_meta("reward_id"))
		alive[0].receive_hit(999999)
	if not await until(func():return xp()>after):fail("live xp");return
	var second:=FileAccess.get_file_as_string(folder+"/second")
	if not w.region_journey.defeated(second) or link.history.get(link.here,{}).size()!=2:fail("receipts");return
	var earned:=xp()
	print("P",idx," live xp ",earned-after," receipts ",link.history[link.here].size())
	write("ack"+str(idx))
	if idx==0:
		if not await until(func():return [1,2,3].all(func(i):return ready_file("ack"+str(i)))):fail("all paid");return
		link.publish(["kill",second,"repeat"])
		write("repeat")
	if not await until(func():return ready_file("repeat")):fail("duplicate timeout");return
	await create_timer(.4).timeout
	if xp()!=earned or link.history.get(link.here,{}).size()!=2:fail("duplicate");return
	if not w.save_character():fail("save");return
	var saved:Dictionary=w.profile_store.candidates()[0].profile
	if idx>0:
		# JSON numbers are decoded as floats. Compare restored campaign state.
		var restored=w.CampaignSession.new()
		if not restored.configure(checkpoint.state.characterId,saved.campaign):fail("invalid checkpoint");return
		if not saved.get("waypointZones",[]).is_empty() or restored.export_checkpoint()!=checkpoint:fail("guest checkpoint");return
		print("P",idx," own checkpoint confirmed")
	if idx==0:
		if not await until(func():return link.heroes.size()==1):fail("departures");return
	link.finish()
	if w.party!=null or w.campaign!=own or (idx>0 and (not w.in_refuge or not w.waypoint_zones.is_empty() or own.export_checkpoint()!=checkpoint)):fail("home");return
	await create_timer(.5).timeout
	w.queue_free()
	await process_frame
	await process_frame
	print("PASS P",idx," restored")
	quit()
