extends SceneTree
## Real ENet peers on loopback. No saves, real invitations, or external hosts.
const Net = preload("res://scripts/coop/campaign_link.gd")
var port := randi_range(34000,47000)
var host := Net.new()
var errors := 0
var checks := 0
var hero := {"name":"Ámbar","classId":"guerrero","level":1,"difficulty":0,"appearance":Net.Look.defaults("guerrero")}

func _initialize()->void:
	call_deferred("_run")

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		errors+=1
		push_error(label)

func wait_for(predicate:Callable,ms:int=3600)->bool:
	var end:=Time.get_ticks_msec()+ms
	while not predicate.call() and Time.get_ticks_msec()<end:
		await create_timer(.02).timeout
	return predicate.call()

func guest(code:String)->Net:
	var g:=Net.new()
	root.add_child(g)
	g.live=true
	check(g.open("127.0.0.1",hero,false,code,port),"client opens")
	return g

func refusal(code:String,label:String)->void:
	var g:=guest(code)
	check(await wait_for(func():return g.peer==null),"denial delivered "+label)
	check(g.notice.contains(label) and not g.notice.contains(host.code) and not g.started,"specific denial "+label)
	g.stop()
	g.queue_free()

func _run()->void:
	for bad in ["", "ABCDEF", "0x12345678", "+123456789", "-123456789", "123456789G", "123456789A0"]:
		check(not Net.Link.valid_invite(bad),"invalid invitation")
	check(Net.Link.valid_invite("2Fcb3AD01e"),"case insensitive")
	for reason in [null,42,"remote text",["remote text"]]:
		check(Net.denial_message(reason)==Net.denial_message("invalid"),"local fallback")
	root.add_child(host)
	host.describe=func():return {"journal":[],"zone":"town"}
	check(host.invite("127.0.0.1",hero,345,port),"hosting")
	if errors:
		quit(1)
		return
	check(host._admit(2,["visit",{},0,hero])=="invalid" and host.heroes.size()==1,"invalid handshake types")
	var wrong:="FFFFFFFFFF" if host.code!="FFFFFFFFFF" else "0000000000"
	var old:=guest(host.code)
	old.set_process(false)
	old._sent=true
	var deadline:=Time.get_ticks_msec()+3000
	while old.peer.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED and Time.get_ticks_msec()<deadline:
		old.peer.poll()
		await process_frame
	old._send(1,["visit","OTHER",host.code,hero])
	old.set_process(true)
	check(await wait_for(func():return old.peer==null) and old.notice.contains("Versiones distintas"),"version mismatch")
	old.queue_free()
	await refusal(wrong,"Código incorrecto")
	host.describe=func():return {}
	await refusal(host.code,"anfitrión")
	host.describe=func():return {"journal":[],"zone":"town"}
	# Stop the client between sending visit and handling welcome.
	var pending:=guest(host.code)
	pending.set_process(false)
	var end:=Time.get_ticks_msec()+3500
	while not pending._sent and Time.get_ticks_msec()<end:
		pending._process(.016)
		await process_frame
	if pending.peer!=null:pending.peer.host.flush()
	check(await wait_for(func():return host.heroes.size()==2) and not pending.started,"admitted but not launched")
	pending.stop()
	pending.queue_free()
	check(await wait_for(func():return host.heroes.size()==1),"cancellation reaches host")
	check(host._reserved.is_empty() and host._profiles.size()==1,"cancelled join leaves no reserved seat")
	if not host._reserved.is_empty():
		host.stop()
		quit(1)
		return
	var guests: Array[Net]=[]
	for i in 3:
		guests.append(guest(host.code))
	check(await wait_for(func():return guests.all(func(g):return g.started and g.heroes.size()==4)),"four heroes")
	check(host.capacity()=={"free":0,"reserved":0,"seconds":0},"capacity while full")
	await refusal(host.code,"llena")
	var missing:=guests[0]
	missing.peer.close()
	missing.set_process(false)
	check(await wait_for(func():return host._reserved.size()==1),"interruption reserves seat")
	var room:=host.capacity()
	check(room.free==0 and room.reserved==1 and room.seconds>0 and room.seconds<=25,"seat and grace")
	await refusal(host.code,"reservada")
	await refusal(wrong,"Código incorrecto")
	# Simulate the deadline falling between two heartbeats.
	for key in host._reserved:
		host._reserved[key][0]=Time.get_ticks_msec()-1
	host._heartbeat=Time.get_ticks_msec()+3000
	check(host.capacity()=={"free":1,"reserved":0,"seconds":0},"capacity after expiry")
	var replacement:=guest(host.code)
	check(await wait_for(func():return replacement.started,1500),"expired seat available immediately")
	check(host._reserved.is_empty() and host._profiles.size()==4,"expired profile removed")
	for g in guests+[replacement]:g.stop()
	host.stop()
	await create_timer(.5).timeout
	print("GODOT-160A admission ",checks," checks, ",errors," failures")
	quit(int(errors>0))
