extends SceneTree
const View:=preload("res://scripts/discovery_view/view.gd")
const HUD:=preload("res://scripts/discovery_view/event_hud.gd")
const Plan:=preload("res://scripts/open_world_content/planner.gd")
const Cat:=preload("res://scripts/open_world_content/catalog.gd")
const Gen:=preload("res://scripts/region_core/region_generator.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
var checks:=0
var failed:=0
var emitted:Array[String]=[]
var calls:Array[Dictionary]=[]
var accepted:=true
var data:Variant={}
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func _initialize()->void:
	call_deferred("run")
func provider()->Variant:
	return data
func action(i:Dictionary)->bool:
	calls.append(i.duplicate(true))
	return accepted
func run()->void:
	var v:=View.new()
	root.add_child(v)
	v.interact_requested.connect(func(id:String):emitted.append(id))
	for region in Regions.list_regions():
		var layout:=Gen.generate(region.zoneId,713,region.minLevel,2)
		var p:=Plan.plan(layout,Cat.list_for_zone(region.zoneId))
		for tile in [3.0,6.0,9.0]:
			var origin:=Vector3(-10,2,5)
			check(v.build(p,tile,origin),"build")
			var r:=v.inspection()
			check(r.sites.size()==p.size() and r.lights<=4 and r.batches<=16,"caps")
			for i in range(p.size()):
				check(r.sites[i].position==origin+Vector3((p[i].x+0.5)*tile,0,(p[i].y+0.5)*tile),"projection")
				check(r.sites[i].kind==Cat.get_site(p[i].siteId).kind,"site kind")
			for child in v.get_child(0).get_children():
				check(child is MultiMeshInstance3D or child is OmniLight3D,"no physics")
				if child is MultiMeshInstance3D:
					check(child.multimesh.mesh!=null and child.multimesh.instance_count>0,"batch")
			for bounds in r.bounds:
				check(bounds.is_finite(),"finite bounds")
				var within:=false
				for row in r.sites:
					var center:Vector3=row.position
					if bounds.position.x>=center.x-tile*0.3 and bounds.end.x<=center.x+tile*0.3 and bounds.position.z>=center.z-tile*0.3 and bounds.end.z<=center.z+tile*0.3:
						within=true
						break
				check(within,"small footprint")
				check(bounds.size.y<=tile*0.4,"low geometry")
			check(v.build(p,tile,origin) and v.inspection()==r,"repeat")
			check(v.request_interaction(p[0].siteId) and emitted[-1]==p[0].siteId,"intent")
			v.hide()
			check(not v.request_interaction(p[0].siteId),"hidden")
			v.show()
			var bad:=p.duplicate(true);bad.append(bad[0])
			check(not v.build(bad,tile,origin) and v.inspection()==r,"invalid atomic")
			r.sites.clear()
			check(v.inspection().sites.size()==p.size(),"copy")
			v.clear()
			check(v.get_child_count()==0 and not v.request_interaction(p[0].siteId),"clear")
	check(not v.build([],NAN,Vector3.ZERO),"bad size")
	check(not v.build([],3,Vector3(INF,0,0)),"bad origin")
	v.free()
	var h:=HUD.new()
	root.add_child(h)
	data={"eventId":"event/forest/clear","visitId":"v1","siteId":"site/f0/camp","status":"locked","phaseIndex":0,"progress":0,"revision":0,"deadlineMs":-1,"nowMs":100,"canAccept":true,"canAbandon":false}
	var before:Dictionary=data.duplicate(true)
	h.configure(provider,action)
	check(h.panel.visible and h.process_mode==Node.PROCESS_MODE_ALWAYS,"hud")
	await process_frame
	for size_ in [Vector2i(960,540),Vector2i(1280,720)]:
		root.content_scale_size=Vector2i.ZERO
		root.size=size_
		await process_frame
		await process_frame
		var rect:Rect2=h.panel.get_global_rect()
		check(rect.position.x>=0 and rect.position.y>=0 and rect.end.x<=size_.x and rect.end.y<=size_.y,"fit")
	var a:Button=h.panel.find_child("Accept",true,false)
	var b:Button=h.panel.find_child("Abandon",true,false)
	var clock:Label=h.panel.find_child("Clock",true,false)
	accepted=false
	a.pressed.emit()
	check(calls.size()==1 and calls[0].kind=="accept","reject")
	accepted=true
	a.pressed.emit()
	a.pressed.emit()
	check(calls.size()==2 and a.disabled,"accepted dedup")
	check(data==before,"no mutate provider")
	data.status="active";data.revision=1;data.deadlineMs=30100;data.canAccept=false;data.canAbandon=true
	h.refresh()
	check(clock.text.contains("30.0") and b.visible and not b.disabled,"timer")
	data.nowMs=15100
	h.refresh()
	check(clock.text.contains("15.0"),"real clock")
	root.get_tree().paused=true
	h.refresh()
	check(clock.text.contains("15.0") and root.get_tree().paused,"pause")
	root.get_tree().paused=false
	b.pressed.emit();b.pressed.emit()
	check(calls.size()==3 and calls[-1].kind=="abandon","abandon once")
	data.nowMs=30100
	h.refresh()
	check(clock.text.contains("0.0") and data.status=="active","no auto timeout")
	data.progress=9
	h.refresh()
	check(not h.panel.visible,"invalid hides")
	data=before.duplicate(true);data.siteId="site/f1/camp"
	h.refresh()
	check(not h.panel.visible,"wrong zone")
	data=null
	h.refresh()
	check(not h.panel.visible,"missing data")
	h.free()
	print("DISCOVERY_VIEW: ",checks-failed,"/",checks)
	quit(int(failed>0))
