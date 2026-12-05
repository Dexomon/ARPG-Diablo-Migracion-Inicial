extends SceneTree
const A = preload("res://scripts/ambient_audio/ambient_director.gd")
var failures:=0
var checks:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func ctx(z:String,b:String,m:String,t:int,p:bool=false)->Dictionary:
	return {"zoneId":z,"biome":b,"mode":m,"nowMs":t,"paused":p}
func _initialize()->void: call_deferred("run")
func run()->void:
	var a:=A.new()
	root.add_child(a)
	check(a.inspection().players==4,"pool")
	var t:=0
	for zone in A.World.list_zones():
		var biome:String="refuge" if zone.id=="town" else ("interior" if zone.safe else A.Region.get_region(zone.id).biome)
		check(a.set_context(ctx(zone.id,biome,"exploration",t)),zone.id)
		t+=1000
	for zone in ["crypt","ruins","caverns"]:
		check(a.set_context(ctx(zone,"interior","combat",t)),zone)
		t+=1000
	for channel in ["ambience","music"]:
		var ids: Array=["refuge","forest","ash","frost","citadel","abyss","interior"] if channel=="ambience" else A.MODES
		for id in ids:
			var stream=load(A.ROOT+channel+"/"+id+".ogg")
			check(stream is AudioStreamOggVorbis and stream.get_length()>=11.9,"load "+id)
	check(a.set_context(ctx("f0","forest","boss",t)),"boss")
	var starts:int=a.inspection().starts
	check(a.set_context(ctx("f0","forest","boss",t)) and a.inspection().starts==starts,"no restart")
	check(a.advance(t+400),"advance")
	for channel in a.inspection().channels.values():
		for row in channel:
			if not row.id.is_empty(): check(row.loop,"loop flag")
	check(a.advance(t+800),"fade done")
	for channel in a.inspection().channels.values():
		check(channel.filter(func(row):return not row.id.is_empty()).size()==1,"one after fade")
	t+=400
	check(a.set_context(ctx("f1","ash","combat",t+400)),"rapid")
	check(a.set_context(ctx("f2","frost","exploration",t+401)),"rapid2")
	check(a.inspection().players==4,"cap")
	check(not a.set_context(ctx("f2","ash","exploration",t+401)),"bad biome")
	check(not a.set_context(ctx("f2","frost","exploration",t)),"stale")
	check(a.set_context(ctx("f2","frost","exploration",t+401,true)),"paused")
	check(a.configure({"muted":true}),"mute")
	for rows in a.inspection().channels.values():
		for row in rows: check(row.db==-80.0 and row.paused,"silent")
	check(not a.configure({"music":INF}),"bad setting")
	a.clear()
	check(a.inspection().target.music=="" and a.inspection().target.ambience=="","clear")
	a.queue_free()
	await create_timer(0.15).timeout
	print("AMBIENT ",checks-failures,"/",checks)
	quit(1 if failures else 0)
