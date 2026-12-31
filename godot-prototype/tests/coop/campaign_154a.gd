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
	links[1].publish(["hit","wolf",10])
	links[2].publish(["kill","forged","wolf"])
	host.publish(["kill","wolf","wolf"])
	check(await settle(func():return inbox[0].size()==1 and inbox[1].size()==1 and inbox[2].size()==1),"hit to owner and defeat to both companions")
	if errors:quit(1);return
	check(inbox[0]==[[links[1].me,["hit","wolf",10.0]]] and inbox[1][0][1]==["kill","wolf","wolf"] and inbox[3].is_empty(),"sender, forged defeat and area isolation")
	host.enter("town")
	check(await settle(func():return links[1].authority()!=links[2].authority() and not links[3].authority()),"one simulation per area after travel")
	host.stop()
	check(await settle(func():return links.all(func(n):return n.peer==null and n.authority())),"continue locally after host leaves")
	quit(1 if errors else 0)
