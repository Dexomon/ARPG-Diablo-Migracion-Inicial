extends SceneTree
const Room = preload("res://scripts/coop/room.gd")
const Link = Room.Link
const Battle = Room.Battle
const LOCAL := "127.0.0.1"
var checks := 0
var failures := 0

func check(ok: bool, detail: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(detail)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for ip in [LOCAL,"10.4.3.2","192.168.1.40","172.31.0.1","100.95.0.1"]:
		check(Link.private_ip(ip),"privada "+ip)
	for ip in ["","::1","0.0.0.0","example.com","172.32.0.1","100.128.0.1","1.2.3.4","192.168.1.333"]:
		check(not Link.private_ip(ip),"bloquear "+ip)
	var a := Link.new()
	var b := Link.new()
	check(not a.host("0.0.0.0",0) and not b.join(LOCAL,"123",1),"invalid invite")
	for bad in [true,false]:
		var port := 43151 if bad else 43152
		check(a.host(LOCAL,0,port),"host")
		var key := a.code
		if bad: key=("a" if key[0]!="a" else "b")+key.substr(1)
		check(b.join(LOCAL,key,6,port),"join")
		for i in 180:
			a.poll()
			b.poll()
			if b.phase==Link.Phase.LOADING: b.loaded()
			if a.phase==Link.Phase.PLAYING or b.phase==Link.Phase.CLOSED: break
			await process_frame
		if bad:
			check(b.phase==Link.Phase.CLOSED and b.notice.contains("Código") and a.phase!=Link.Phase.PLAYING,"deny wrong code")
			a.stop()
			b.stop()
	check(a.phase==Link.Phase.PLAYING and b.phase==Link.Phase.PLAYING and a.remote_class==6 and b.remote_class==0,"ENet handshake")
	check(a.code.is_empty() and b.code.is_empty(),"drop codes")
	var idle := Battle.Fighter.command(Vector2.ZERO,Vector3.FORWARD,0)
	var move := Battle.Fighter.command(Vector2.UP,Vector3.FORWARD,0)
	b.transmit(move)
	for i in 90:
		a.poll()
		b.poll()
		if not a.controls.is_empty(): break
		await process_frame
	check(a.controls==move,"input")
	a._receive(PackedByteArray([Link.WORLD,0,0,1]),0)
	a._receive(PackedByteArray([Link.INPUT,0,0,0,0,255]),0)
	check(a.controls==move and a.snapshot.is_empty(),"guest cannot set world or unknown buttons")
	var host := Battle.new()
	root.add_child(host)
	host.start(true,0,6)
	for i in 10:
		host.step_host(.016,idle,a.controls)
		await physics_frame
	check(host.heroes[0].position.z>3.9 and host.heroes[1].position.z<3.7,"separate movement")
	check(host.foes[0].health.maximum==87,"duo scaling")
	host.heroes[0].receive_hit(11)
	host.foes[0].health.damage(20)
	var frame := host.world()
	a.transmit(frame)
	for i in 90:
		a.poll()
		b.poll()
		if not b.snapshot.is_empty(): break
		await process_frame
	check(frame==b.snapshot and Battle.valid(frame),"snapshot")
	var malformed := frame.duplicate()
	malformed[2]=255
	check(not Battle.valid(malformed) and not Battle.valid(frame.slice(0,-1)),"reject bad length/wave")
	for wave in 3:
		for enemy in host.foes: enemy.health.damage(enemy.health.current)
		host.step_host(1.8,idle,idle)
		check(Battle.valid(host.world()),"dead actors")
		if wave==1: check(host.foes[0].boss and host.foes[0].health.maximum==418,"boss")
	check(host.result==Battle.Result.VICTORY,"win")
	var won := host.world()
	host._reset()
	for hero in host.heroes: hero.health.damage(100)
	host.step_host(.016,idle,idle)
	check(host.result==Battle.Result.DEFEAT,"loss")
	host._reset()
	check(host.heroes[0].health.current==100 and host.heroes[1].active and host.wave==0,"reset")
	host.free()
	var guest := Battle.new()
	root.add_child(guest)
	guest.start(false,0,6)
	check(guest.receive(b.snapshot) and guest.heroes[0].health.current==89 and guest.foes[0].health.current==67,"replicated damage")
	check(not guest.heroes[1].is_physics_processing() and not guest.foes[0].is_physics_processing(),"no guest simulation")
	check(guest.receive(won) and guest.result==Battle.Result.VICTORY,"replicated win")
	guest.free()
	b.stop()
	a.stop()
	check(a.peer==null and b.peer==null and b.snapshot.is_empty() and a.controls.is_empty(),"clean disconnect")
	var room := Room.new()
	root.add_child(room)
	await process_frame
	check(room.choice.item_count==7 and room.network.item_count>=1,"seven classes")
	room.network.select(room.network.item_count-1)
	room._host()
	check(room.ticket.visible and room.link.phase==Link.Phase.WAITING,"invite visible")
	room._back()
	check(room.ticket.text.is_empty() and room.link.phase==Link.Phase.CLOSED,"cancel room")
	room.free()
	await process_frame
	print("GODOT-151A coop %d/%d"%[checks-failures,checks])
	quit(0 if failures==0 else 1)
