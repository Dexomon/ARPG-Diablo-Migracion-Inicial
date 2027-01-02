extends SceneTree
## Normal visits and reconnects over loopback. No saves or campaign scenes.
const Link=preload("res://scripts/coop/campaign_link.gd")
const FIELD:="campo/f0/345/1/0"
const OLD:=8192
var errors:=0
var rewarded:=0
var retired:=0

func _initialize()->void:call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if ok:print("PASS ",msg)
	else:
		errors+=1
		push_error(msg)

func settle(test:Callable,ms:int=8000)->bool:
	var until:=Time.get_ticks_msec()+ms
	while not test.call() and Time.get_ticks_msec()<until:
		await create_timer(.015).timeout
	return test.call()

func check_order()->void:
	var guest:=Link.new()
	guest.me=2
	guest.recovering=true
	guest._client(["catchup",1,[[FIELD,"later","a"]]])
	guest._client(["synced",2])
	check(guest._cursor_kills==0 and not guest._history_ready,"gap does not complete history")
	var first:=["catchup",0,[[FIELD,"first","a"]]]
	guest._client(first)
	guest._client(first)
	guest._client(["synced",2])
	check(guest._cursor_kills==1 and not guest._history_ready,"no duplicate or premature completion")
	guest._client(["catchup",1,[[FIELD,"later","a"]]])
	guest._client(["synced",2])
	guest._client(["catchup",2,[[FIELD,"late","a"]]])
	check(guest._cursor_kills==2 and guest._history_ready,"complete prefix sealed")
	guest.free()

func _run()->void:
	check_order()
	var host:=Link.new()
	var visitor:=Link.new()
	root.add_child(host)
	root.add_child(visitor)
	var port:=randi_range(34000,47000)
	var hero:={"name":"Ámbar","classId":"guerrero","level":12,"difficulty":1,"appearance":Link.Look.defaults("guerrero")}
	host.describe=func():return {"journal":[],"zone":"f0"}
	check(host.invite("127.0.0.1",hero,345,port),"open existing game")
	if errors:quit(1);return
	host.enter(FIELD)
	for i in range(OLD):
		# Force a byte split even when the row count fits the batch.
		var prefix:="á".repeat(150) if i<256 else "mapa/élite/"
		host._remember(FIELD,["kill",prefix+str(i),"forest-archer"])
	visitor.live=true
	visitor.received.connect(func(_id,event):
		if event[0]=="kill":rewarded+=1
		if event[0]=="retire":retired+=1)
	visitor.launched.connect(func():visitor.enter(FIELD))
	visitor._window=Time.get_ticks_msec()
	check(visitor.open("127.0.0.1",hero,false,host.code,port),"visit")
	var joined:=await settle(func():return visitor.started and host.zones.get(visitor.me)==FIELD and visitor.zones.get(visitor.me)==FIELD)
	print("arrival ",visitor._cursor_kills," / ",host._log.size())
	check(joined and visitor._cursor_kills==OLD and visitor.history==host.history,"complete history before play")
	check(rewarded==0 and retired==0,"no historical rewards")
	if errors:quit(1);return
	# Add a different area so the original field stays at its full capacity.
	var next:="campo/h0/175/1/0"
	host.enter(next)
	visitor.enter(next)
	check(await settle(func():return host.zones.get(visitor.me)==next and visitor.zones.get(1)==next),"same new area")
	var seat:=visitor.me
	visitor.peer.close()
	check(await settle(func():return visitor.recovering and not host.heroes.has(seat)),"seat reserved")
	for i in range(OLD):
		host.publish(["kill","viaje/élite/"+str(i),"forest-archer"])
	check(await settle(func():return not visitor.recovering and visitor.me!=seat and visitor.heroes.size()==2),"reconnect")
	print("recovery ",visitor._cursor_kills," / ",host._log.size())
	check(visitor.history==host.history and retired==OLD and rewarded==0,"all missed defeats, silent exactly once")
	if errors:quit(1);return
	host.enter("f1")
	visitor.enter("f1")
	check(await settle(func():return host.zones.get(visitor.me)=="f1" and visitor.zones.get(1)=="f1"),"live area ready")
	host.publish(["kill","after","forest-archer"])
	check(await settle(func():return rewarded==1) and visitor._cursor_kills==2*OLD+1,"one new live reward")
	visitor.stop()
	host.stop()
	await create_timer(.4).timeout
	print("GODOT-158A history failures ",errors)
	quit(int(errors>0))
