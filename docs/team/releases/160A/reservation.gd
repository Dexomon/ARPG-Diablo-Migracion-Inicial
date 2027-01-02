extends SceneTree
const Roster=preload("res://scripts/character/character_roster.gd")
const Net=preload("res://scripts/coop/campaign_link.gd")
var peers:Array[Net]=[]
var page
var hero:={"name":"Vera","classId":"monje","level":1,"difficulty":0,"appearance":Net.Look.defaults("monje")}

func _initialize()->void:
	call_deferred("_run")

func fail(label:String)->void:
	push_error(label)
	quit(1)

func joined()->bool:
	for g in peers:
		if not g.started or g.heroes.size()!=4:return false
	return true

func until(ok:Callable,ms:int=6000)->bool:
	var end:=Time.get_ticks_msec()+ms
	while not ok.call() and Time.get_ticks_msec()<end:
		await create_timer(.025).timeout
	return ok.call()

func make_guest()->Net:
	var net:=Net.new()
	root.add_child(net)
	net.live=true
	net.launched.connect(func():net.enter("refugio/0"))
	if not net.open("127.0.0.1",hero,false,page.link.code,page.port):fail("open")
	return net

func _run()->void:
	var home:="user://timer-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var scene=load("res://scenes/refuge_start.tscn").instantiate()
	scene.profile_store.directory=home
	scene.requested_class="guerrero"
	if Roster.create(home,"guerrero","Aster",0)!="guerrero":fail("profile");return
	root.add_child(scene)
	scene._toggle_menu(scene.pause_menu)
	scene.pause_menu.friends_button.pressed.emit()
	page=scene.pause_menu.friends
	page.network.select(page.network.item_count-1)
	page.port=randi_range(32000,46000)
	page.host_button.pressed.emit()
	if scene.party==null:fail("host");return
	for i in 3:peers.append(make_guest())
	if not await until(joined) or not page.capacity_label.text.contains("llena"):fail("full");return
	var lost:=peers.pop_back() as Net
	lost.peer.close()
	lost.set_process(false)
	if not await until(func():return page.link.capacity().reserved==1):fail("reservation");return
	var start:=Time.get_ticks_msec()
	print("Initial: ",page.capacity_label.text)
	var blocked:=make_guest()
	if not await until(func():return blocked.peer==null) or not blocked.notice.contains("reservada"):fail("reservation bypassed");return
	var last:=25
	var ticks:=0
	while page.link.capacity().reserved>0 and Time.get_ticks_msec()-start<28500:
		var remaining:int=page.link.capacity().seconds
		if remaining>last or page.link.capacity().free!=0:fail("clock");return
		if remaining!=last:ticks+=1
		last=remaining
		await create_timer(.18).timeout
	if not await until(func():return page.capacity_label.text.contains("libres · 1"),1500):fail("display");return
	var elapsed:=Time.get_ticks_msec()-start
	print("Released after ",elapsed," ms, ",ticks," decrements. ",page.capacity_label.text)
	if elapsed<24800 or elapsed>27000 or ticks<22:fail("duration");return
	peers.append(make_guest())
	if not await until(joined) or not page.capacity_label.text.contains("llena"):fail("re-entry");return
	for g in peers:g.stop()
	if not await until(func():return page.link.heroes.size()==1):fail("leave");return
	if page.link.capacity().free!=3 or not page.link._reserved.is_empty():fail("residual");return
	page.leave.pressed.emit()
	scene.queue_free()
	await create_timer(.6).timeout
	print("PASS 25s grace period in live UI")
	quit()
