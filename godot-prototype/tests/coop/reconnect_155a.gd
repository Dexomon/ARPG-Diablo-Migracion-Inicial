extends SceneTree
const Link=preload("res://scripts/coop/campaign_link.gd")
var links:Array=[]
var errors:=0
var inbox:=[]
func _initialize()->void:call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
	else:print("PASS ",msg)
func settle(condition:Callable)->bool:
	var until:=Time.get_ticks_msec()+3500
	while not condition.call() and Time.get_ticks_msec()<until:
		await create_timer(.015).timeout
	return condition.call()
func _run()->void:
	var port:=randi_range(33000,47000)
	var ip:="127.0.0.1"
	var cls:="guerrero"
	var look:=Link.Look.with_attire(Link.Look.with_sex(Link.Look.defaults(cls),"f"),"vesper")
	var hero:={"classId":cls,"name":"Alba","level":12,"difficulty":1,"appearance":look}
	for i in range(4):
		var link:=Link.new()
		root.add_child(link)
		links.append(link)
		inbox.append([])
		link.received.connect(func(sender,event):inbox[i].append([sender,event]))
	var host=links[0]
	check(not host.open("8.8.8.8",hero,true,"",port),"private networks only")
	check(host.open(ip,hero,true,"",port),"create lobby")
	if errors:quit(1);return
	host.begin()
	check(not host.started,"single player cannot start this lobby")
	links[1].open(ip,hero,false,"0123456789" if host.code!="0123456789" else "9876543210",port)
	check(await settle(func():return links[1].peer==null) and host.heroes.size()==1,"reject bad invitation")
	await create_timer(.5).timeout
	for i in range(1,4):
		hero.level=2
		check(links[i].open(ip,hero,false,host.code,port),"connect "+str(i))
	check(await settle(func():return links.all(func(n):return n.heroes.size()==4)),"four heroes")
	if errors:quit(1);return
	host.begin()
	check(await settle(func():return links.all(func(n):return n.started and n.world_seed==host.world_seed and n.level==12 and n.party_size==4 and n.heroes[1].appearance==look)),"same seed, level and attire")
	for i in range(4):links[i].enter("f0" if i<3 else "town")
	check(await settle(func():return links.all(func(n):return n.zones.get(links[3].me)=="town")),"all zones acknowledged")
	var guest=links[1]
	var stale:Array=host._presence.duplicate(true)
	var bytes:=JSON.stringify(stale).to_utf8_buffer().size()
	check(bytes<512 and not "appearance" in JSON.stringify(stale),"compact party updates without repeating appearances")
	var old_id:int=guest.me
	guest.peer.close()
	check(await settle(func():return guest.recovering and not host.heroes.has(old_id)),"lost transport reserves one seat")
	check(not guest.authority(),"offline guest cannot decide rewards")
	for i in range(19):host.publish(["kill","enemy/%d"%i,"wolf"])
	var extra:=Link.new()
	root.add_child(extra)
	extra.open(ip,hero,false,"0123456789",port)
	check(await settle(func():return extra.peer==null and not guest.recovering and host.heroes.size()==4),"reserved hero returns and strangers are denied")
	check(guest.me!=old_id and guest.heroes[guest.me].appearance==look and host.zones[guest.me]=="f0","fresh connection keeps hero, attire and area")
	var prior:int=guest._revision
	var before_roster:Dictionary=guest.heroes.duplicate(true)
	guest._client(stale)
	var duplicate:Array=host._presence.duplicate(true)
	duplicate[2]=prior+1
	duplicate[3][1][1]=1
	guest._client(duplicate)
	check(guest.heroes==before_roster and guest._revision==prior and guest._seats[guest.me]==old_id,"reject stale or duplicate seat assignments")
	check(guest.history.get("f0",{}).size()==19 and guest._cursor_kills==19 and inbox[1].all(func(k):return k[1][0]=="retire"),"missed defeats retire without XP")
	if errors:quit(1);return
	host.publish(["kill","enemy/next","wolf"])
	check(await settle(func():return guest._cursor_kills==20 and inbox[1][-1][1][0]=="kill"),"live reward stream restored")
	guest._last_rx=Time.get_ticks_msec()-Link.SILENCE_MS-1
	guest._retry()
	links[2]._retry()
	check(await settle(func():return not guest.recovering and not links[2].recovering and host.heroes.size()==4 and guest.zones.size()==4),"two guests reconnect together")
	check(inbox[1].size()==20 and guest._cursor_kills==20,"second recovery does not replay past rewards")
	var mobile=links[3]
	mobile.enter("f0")
	check(await settle(func():return guest.zones.get(mobile.me)=="f0" and mobile.authority()==false),"location changes after reconnect")
	check(guest._seats[guest.me]==old_id and guest.heroes[guest.me].appearance==look,"initial identity remains bound after two reconnects")
	var late=links[3]
	var lost:int=late.me
	late._retry()
	late._until=Time.get_ticks_msec()-1
	check(await settle(func():return late.peer==null and late.authority() and not host.heroes.has(lost)),"expired guest continues locally")
	var token:String=late._ticket
	check(token.is_empty() and late.heroes.size()==1,"secret cleared on fallback")
	var before:int=guest.me
	guest.stop()
	check(await settle(func():return not host.heroes.has(before) and host.heroes.size()==2),"explicit departure frees the seat")
	check(host._reserved.size()==1,"voluntary departure holds no reservation")
	host.stop()
	await create_timer(.5).timeout
	check(links[2].peer==null and not links[2].recovering,"deliberate host exit skips retry")
	print("GODOT-155A recovery failures ",errors)
	quit(1 if errors else 0)
