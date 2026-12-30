extends SceneTree
const Room = preload("res://scripts/coop/room.gd")
const Battle = Room.Battle
const Link = Room.Link
const Fighter = Battle.Fighter
const LOCAL := "127.0.0.1"
var checks := 0
var failures := 0

func check(ok: bool, reason: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(reason)

func _initialize() -> void:
	run.call_deferred()

func connected(host: Link, guest: Link) -> bool:
	for tick in 220:
		host.poll()
		guest.poll()
		if guest.phase==Link.Phase.LOADING: guest.loaded()
		if host.phase==Link.Phase.PLAYING and guest.phase==Link.Phase.PLAYING: return true
		await process_frame
	return false

func _command(seq: int, x: int, flags: int) -> PackedByteArray:
	var packet := PackedByteArray([Link.INPUT,x,127,127,0,flags,0,0,0])
	packet.encode_u16(6,seq)
	return packet

func run() -> void:
	var a := Link.new()
	var b := Link.new()
	check(a.host(LOCAL,0,43153),"bind loopback")
	check(b.join(LOCAL,a.code,3,43153),"join")
	check(await connected(a,b),"pair")
	var now := Time.get_ticks_msec()
	a._receive(_command(65535,16,0),now)
	a._receive(_command(0,52,0),now)
	a._receive(_command(65534,22,16),now)
	check(a.controls[1]==52 and a.controls[5]==16,"late dodge without reversing movement")
	a.controls[5]=0
	a._receive(_command(65534,22,16),now)
	a._receive(_command(1,82,128),now)
	check(a.controls[1]==52 and a.controls[5]==0,"duplicate and invalid flags")
	a.attempt=1
	a._receive(_command(1,99,1),now)
	check(a.controls[1]==52,"old round")
	a.attempt=0
	a._last=Time.get_ticks_msec()-1100
	a.poll()
	check(a.paused() and a.controls.is_empty(),"stall")
	var key := a._key.duplicate()
	check(key.size()==16 and key==b._key,"resume credential")
	b.peer.close()
	b.poll()
	a.poll()
	if not a.recovering(): a._retry(Time.get_ticks_msec())
	check(a.recovering() and b.recovering() and a.paused(),"pause on disconnect")
	a._retry_at=0
	b._retry_at=0
	check(await connected(a,b),"resume over ENet")
	check(a._key==key and a.remote_class==3 and b.remote_class==0 and a.controls.is_empty(),"preserve identity without replay")
	var idle := Fighter.command(Vector2.ZERO,Vector3.FORWARD,0)
	b.transmit(idle)
	for tick in 80:
		a.poll()
		b.poll()
		if a.controls==idle: break
		await process_frame
	check(a.controls==idle,"input after resuming")
	a._retry(Time.get_ticks_msec())
	a.phase=Link.Phase.JOINING
	var fake := b._greeting(Link.RESUME)
	fake[-1]^=1
	a._receive(fake,Time.get_ticks_msec())
	check(a._reject>0 and a._key==key and a.phase!=Link.Phase.LOADING,"wrong peer")
	a._until=Time.get_ticks_msec()-1
	a.poll()
	check(a.phase==Link.Phase.CLOSED and a._key.is_empty(),"expiry cleans secret")
	b.stop()
	check(a.host(LOCAL,0,43154) and b.join(LOCAL,a.code,1,43154) and await connected(a,b),"second room")
	b.leave()
	for tick in 60:
		a.poll()
		if a.phase==Link.Phase.CLOSED: break
		await process_frame
	check(a.phase==Link.Phase.CLOSED and not a.recovering(),"intentional exit")
	a.stop()
	var room := Room.new()
	root.add_child(room)
	room._paste("192.168.2.30 a1b2c3d4e5")
	check(room.address.text=="192.168.2.30" and room.invite.text=="a1b2c3d4e5","paste invitation")
	room.free()
	var host := Battle.new()
	root.add_child(host)
	host.start(true,0,1)
	await physics_frame
	var help := Fighter.command(Vector2.ZERO,Vector3.FORWARD,Fighter.HELP)
	var p := host.heroes[0]
	var q := host.heroes[1]
	host.countdown=1.0
	host.step_host(.1,idle,idle)
	check(not p.is_physics_processing() and not host.foes[0].is_physics_processing(),"countdown")
	host.countdown=0
	q.position=Vector3(7,0,3)
	q.health.damage(100)
	host.step_host(.4,help,idle)
	check(host.rescue==0,"too far")
	q.position=p.position+Vector3.RIGHT
	host.step_host(.5,help,idle)
	check(host.rescue>0,"rescue starts")
	var down := host.world()
	p.receive_hit(10)
	host.step_host(.2,help,idle)
	check(host.rescue==0,"damage interrupts")
	host.step_host(.7,help,idle)
	host.step_host(.2,idle,idle)
	check(host.rescue==0,"release interrupts")
	host.step_host(1.51,help,idle)
	check(q.health.current==40 and q.active and host.rescue_used,"revive")
	var saved := host.world()
	q.health.damage(100)
	host.step_host(1.6,help,idle)
	check(not q.health.alive(),"one rescue per wave")
	for foe in host.foes: foe.health.damage(100)
	host.step_host(1.8,idle,idle)
	check(host.wave==1 and q.health.current==40 and p.health.current==100 and not host.rescue_used,"rest after wave")
	var enemy := host.foes[0]
	p.position=enemy.position+Vector3(0,0,3)
	q.position=enemy.position+Vector3(0,0,4)
	enemy.target=p
	enemy._begin_attack()
	var line := host.world()
	check(Battle.valid(line) and line.size()<=192,"frame fits")
	var origin: Vector3=enemy.attack_plan.origin
	var center: Vector3=enemy.attack_plan.center
	enemy._resolve_attack()
	check(p.health.current==87 and q.health.current==27,"line hits both once")
	enemy._begin_attack()
	q.position+=Vector3.RIGHT*2
	enemy._resolve_attack()
	check(p.health.current==74 and q.health.current==27,"leave area")
	host.suspend()
	check(not p.is_physics_processing() and not enemy.is_physics_processing(),"pause all")
	host._new_wave(2)
	var boss := host.foes[0]
	boss.target=p
	boss._begin_attack()
	var ring := host.world()
	boss._resolve_attack()
	boss._begin_attack()
	var disk := host.world()
	check(Battle.valid(ring) and Battle.valid(disk),"both boss patterns fit")
	host.free()
	var guest := Battle.new()
	root.add_child(guest)
	guest.start(false,0,1)
	check(guest.receive(down) and not guest.heroes[1].health.alive() and guest.rescue>0,"replicate down")
	guest.step_guest(.1)
	check(guest.receive(saved) and guest.heroes[1].health.current==40 and guest.heroes[1].active,"replicate rescue")
	check(guest.receive(line) and guest.foes[0].telegraph.visible,"warning on replica")
	var plan: Dictionary=guest.foes[0].attack_plan
	check(origin.distance_to(plan.origin)<.02 and center.distance_to(plan.center)<.02,"same frozen aim")
	check(guest.foes[0].is_in_group("enemies") and not guest.foes[0].is_physics_processing(),"cursor sees replica without local AI")
	line.encode_s16(Battle.HEADER+Battle.STEP*2+14,3100)
	check(not guest.receive(line),"reject out of bounds telegraph")
	check(guest.receive(ring) and guest.foes[0].attack_plan.shape=="circle","replicated ring")
	check(guest.receive(disk) and guest.foes[0].attack_plan.shape=="disk","replicated melee")
	guest.free()
	await process_frame
	print("GODOT-152A coop %d/%d"%[checks-failures,checks])
	quit(0 if failures==0 else 1)
