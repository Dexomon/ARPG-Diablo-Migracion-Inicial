extends SceneTree
const Packs=preload("res://scripts/integration/region_pack_activation.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _pack(prefix:String,count:int,first:float)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for i in range(count):
		rows.append({"pos":Vector3(first+float(i),0,0),"spawn":{"id":"spawn/f0/00/roam/"+prefix+"/"+str(i)}})
	return rows
func _count(rows:Array[Dictionary],key:String)->int:
	return rows.filter(func(row):return Packs.pack_key(row.spawn.id).ends_with("/"+key)).size()
func _initialize()->void:
	var pending:Array[Dictionary]=[]
	pending.append_array(_pack("000",16,8))
	pending.append_array(_pack("001",12,15))
	pending.append_array(_pack("002",9,20))
	pending.append_array(_pack("003",4,25))
	pending.append_array(_pack("004",6,80))
	var original:=pending.duplicate(true)
	var selected:=Packs.select(pending,Vector3.ZERO,42.0,32)
	check(selected.size()==32,"bounded 32 actor batch")
	check(_count(selected,"000")==16 and _count(selected,"001")==12,"nearest complete packs")
	check(_count(selected,"002")==0 and _count(selected,"003")==4,"skip group that does not fit")
	check(_count(selected,"004")==0,"distant group remains pending")
	check(pending==original,"input unchanged")
	var reversed:Array[Dictionary]=pending.duplicate()
	reversed.reverse()
	check(Packs.select(reversed,Vector3.ZERO,42.0,32)==selected,"stable independent of pending order")
	var edge:=_pack("005",6,41.0)
	check(Packs.select(edge,Vector3.ZERO,42.0,32).size()==6,"edge member activates entire group")
	check(Packs.select(edge,Vector3.ZERO,42.0,5).is_empty(),"never split over-budget group")
	check(Packs.select(edge,Vector3.ZERO,40.0,32).is_empty(),"not yet in activation radius")
	check(Packs.select(edge,Vector3.ZERO,42.0,0).is_empty(),"zero budget")
	var event:=_pack("006",8,20.0)
	for row in event:row.spawn["eventId"]="event/f0/00"
	check(Packs.select(event,Vector3.ZERO,68.0,32).is_empty(),"event stays hidden before contact")
	check(Packs.select(event,Vector3(10,0,0),68.0,32).size()==8,"event triggers as full pack near player")
	print("REGION_PACK_ACTIVATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
