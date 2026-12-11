extends SceneTree
const Catalog=preload("res://scripts/presentation_v2/loot_services/presentation_catalog.gd")
const Service=preload("res://scripts/presentation_v2/loot_services/service_view.gd")
const Pool=preload("res://scripts/presentation_v2/loot_services/ground_marker_pool.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var view:=Service.new()
	root.add_child(view)
	for biome in ["forest","ash","frost","citadel","abyss"]:
		for key in ["smith","merchant","jeweler","stash","board"]:
			var p:={"targetId":biome+"/"+key,"revision":0,"visualKey":key,"biome":biome,"state":"unknown"}
			for state in Catalog.STATES:
				p.revision+=1
				p.state=state
				check(view.configure(p),"service "+key)
				check(view.inspection().geometry,"geometry")
				check(view.inspection().children==3,"bounded")
				check(view.inspection().iconAvailable,"imported icon")
				check(view.configure(p),"idempotent")
				var bad:=p.duplicate()
				bad.state="made_up"
				check(not view.configure(bad),"invalid")
			view.clear()
			check(view.get_child_count()==2,"cleanup")
	view.free()
	var pool:=Pool.new()
	root.add_child(pool)
	var rows:Array=[]
	for i in range(100):
		rows.append({"id":"qa/"+str(i),"baseId":"casco","slot":"casco","rarity":Catalog.STYLE_ORDER[i%5],"quality":"ordinaria","displayName":"Casco de prueba","position":Vector3(i%10,0,floori(float(i)/10.0)),"state":"focused" if i==0 else ("collected" if i==1 else "available")})
	var snapshot:={"visitId":"fixture","revision":1,"viewOrigin":Vector3.ZERO,"entries":rows}
	for q in ["low","standard","high"]:
		check(pool.configure({"quality":q,"highContrast":true,"reducedMotion":true}),"quality")
		check(pool.set_snapshot(snapshot),"snapshot")
		var r:Dictionary=pool.inspection().render
		check(r.active==Catalog.LIMITS[q],"cap")
		check(r.ids[0]=="qa/0","focus priority")
		check("qa/1" not in r.ids,"collected")
		check(r.omitted==99-int(Catalog.LIMITS[q]),"omitted")
		check(pool.get_child_count()==64,"fixed pool")
	var bad:=snapshot.duplicate(true)
	bad.revision=2
	bad.entries.append(bad.entries[0])
	check(not pool.set_snapshot(bad),"duplicate atomic")
	check(pool.inspection().render.active==64,"unchanged")
	snapshot.revision=2
	snapshot.entries[0].state="collected"
	check(pool.set_snapshot(snapshot),"new revision")
	check("qa/0" not in pool.inspection().render.ids,"confirmed collection")
	pool.clear()
	check(pool.inspection().render.is_empty(),"clear")
	check(pool.get_child_count()==64,"pool retained")
	pool.free()
	print("LOOT_SERVICES_SMOKE ",checks-failures,"/",checks)
	quit(1 if failures else 0)
