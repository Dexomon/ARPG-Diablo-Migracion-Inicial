extends SceneTree
const Link=preload("res://scripts/coop/campaign_link.gd")
var host:=Link.new()
var guests:Array=[]
var shared:="campo/f0/345/1/0"
var rewards:=[0,0,0]
var retired:=[0,0,0]
func _initialize():call_deferred("run")
func wait_for(condition:Callable,ms:=12000)->bool:
	var deadline:=Time.get_ticks_msec()+ms
	while not condition.call() and Time.get_ticks_msec()<deadline:await create_timer(.015).timeout
	return condition.call()
func fail(why:String):
	push_error(why)
	quit(1)
func run():
	var port:=randi_range(34000,47000)
	var hero:={"name":"Ámbar","classId":"guerrero","level":12,"difficulty":1,"appearance":Link.Look.defaults("guerrero")}
	root.add_child(host)
	host.describe=func():return {"journal":[],"zone":"f0"}
	if not host.invite("127.0.0.1",hero,345,port):fail("bind");return
	host.enter(shared)
	for i in range(8192):host._remember(shared,["kill","á".repeat(150)+str(i),"forest-archer"])
	var start:=Time.get_ticks_msec()
	for i in range(3):
		var g:=Link.new()
		root.add_child(g)
		guests.append(g)
		g.live=true
		g.received.connect(func(_id,event):
			if event[0]=="retire":retired[i]+=1
			if event[0]=="kill":rewards[i]+=1)
		g.launched.connect(func():g.enter(shared))
		g._window=Time.get_ticks_msec()
		if not g.open("127.0.0.1",hero,false,host.code,port):fail("open");return
	if not await wait_for(func():return guests.all(func(g):return g.started and g.zones.size()==4 and g.zones.get(g.me)==shared)):
		fail("join timeout");return
	print("join ms ",Time.get_ticks_msec()-start," ",guests.map(func(g):return g._cursor_kills))
	if not guests.all(func(g):return g.history==host.history):fail("history");return
	shared="campo/h0/111/1/0"
	host.enter(shared)
	for g in guests:g.enter(shared)
	if not await wait_for(func():return guests.all(func(g):return g.zones.get(1)==shared and host.zones.get(g.me)==shared)):fail("area");return
	for g in guests:g.peer.close()
	if not await wait_for(func():return guests.all(func(g):return g.recovering) and host.heroes.size()==1):fail("reserve");return
	start=Time.get_ticks_msec()
	for i in range(8192):host.publish(["kill","ruta/élite/"+str(i),"forest-archer"])
	if not await wait_for(func():return guests.all(func(g):return not g.recovering and g.zones.size()==4)):
		fail("resume");return
	print("resume ms ",Time.get_ticks_msec()-start," ",guests.map(func(g):return g._cursor_kills)," silent ",retired," rewards ",rewards)
	if not guests.all(func(g):return g.history==host.history) or retired!=[8192,8192,8192] or rewards!=[0,0,0]:fail("recovery");return
	for g in guests:g.stop()
	host.stop()
	await create_timer(.5).timeout
	quit()
