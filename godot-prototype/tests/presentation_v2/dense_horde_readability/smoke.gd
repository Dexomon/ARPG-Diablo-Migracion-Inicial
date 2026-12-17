extends SceneTree
const Readout=preload("res://scripts/presentation_v2/dense_horde_readability/horde_readout.gd")
class Actor:
	extends Node3D
	var hp:=50
	var dormant:=false
	var role:="normal"
	var boss:=false
	var windup:=false
	func region_dormant()->bool:return dormant
	func inspection()->Dictionary:
		return {"name":"Actor","hp":hp,"maxHp":50,"archetype":role,"boss":boss,"windup":windup,"guardianId":"g" if boss else ""}
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var camera:=Camera3D.new()
	root.add_child(camera)
	camera.current=true
	camera.position=Vector3(0,0,10)
	var actors:Array=[]
	var packs:={}
	var warnings:={}
	for i in 32:
		var actor:=Actor.new()
		root.add_child(actor)
		actor.position=Vector3(float(i%8-4)*.3,float(i/8-2)*.3,0)
		actor.role="élite" if i%8==0 else "normal"
		actor.boss=i==0
		actor.windup=i%3==0
		var id:=actor.get_instance_id()
		packs[id]="p%d"%(i/8)
		if actor.windup:warnings[id]={"remaining":0.5,"shape":"circle"}
		actors.append(actor)
	await process_frame
	var selected: int=actors[7].get_instance_id()
	var rows:=Readout.capture(actors,camera,selected,warnings,packs)
	check(rows.size()==32,"32 real Node3D projections")
	for count in [12,24,32]:
		var subset:=rows.slice(0,count)
		var view:=Readout.plan(subset,Rect2(0,0,1920,1080))
		check(view.eligible==view.labels.size()+view.omittedIds.size(),"no actor lost")
		check(view.labels.size()<=12 and view.labels[0].id==selected,"selection and budget")
		check(view.keepTelegraphs and view.keepProjectiles and view.keepTargetOutline,"persistent essential visuals")
		check(view.packCounts.size()==ceili(count/8.0),"actual supplied packs")
		check(view.confirmedWarnings.size()==ceili(count/3.0),"warnings not budgeted")
	var dense:Array=[]
	for r in rows:
		var copy:Dictionary=r.duplicate(true)
		copy.position=Vector2(180,100)
		dense.append(copy)
	var skinny:=Readout.plan(dense,Rect2(0,0,360,200),Vector2(136,30),4,[Rect2(0,0,360,24)])
	check(skinny.labels.size()<=4 and skinny.labels[0].id==selected and skinny.omittedIds.size()>20,"narrow overlap")
	check(skinny.confirmedWarnings.size()==11,"all warnings preserved")
	for i in range(skinny.labels.size()):
		check(Rect2(0,0,360,200).encloses(skinny.labels[i].rect),"placed inside viewport")
		for j in range(i):
			check(not skinny.labels[i].rect.intersects(skinny.labels[j].rect),"optional labels don't overlap selected")
	actors[0].position.z=20
	var behind:=Readout.plan(Readout.capture(actors,camera,selected,warnings,packs),Rect2(0,0,1920,1080))
	check(behind.confirmedWarnings.size()==11 and behind.eligible==31,"offscreen warning preserved")
	actors[7].hp=0
	actors[8].dormant=true
	actors[9].queue_free()
	var after:=Readout.capture(actors,camera,selected,warnings,packs)
	check(after.size()==29 and not after.any(func(row):return row.id==selected),"death dormant queued free")
	var newer:=Readout.plan(after,Rect2(0,0,1920,1080))
	check(not newer.labels.any(func(label):return label.id==selected),"stale label cleared")
	check(Readout.plan([],Rect2(0,0,360,200)).labels.is_empty(),"transition empty")
	for actor in actors:
		if is_instance_valid(actor):actor.free()
	camera.free()
	print("GODOT-179D: %d/%d"%[checks-failures,checks])
	quit(1 if failures else 0)
