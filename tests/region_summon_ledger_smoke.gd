extends SceneTree
const Ledger=preload("res://scripts/integration/region_summon_ledger.gd")
var n:=0
var fail:=0
var dead:Dictionary={}
func check(ok:bool,label:String)->void:
	n+=1
	if not ok:fail+=1;push_error(label)
func defeated(id:String)->bool:return dead.has(id)
func _initialize()->void:
	var l:=Ledger.new()
	check(Ledger.eligible("owner","forest-cultist") and not Ledger.eligible("summon/f0/001","forest-cultist"),"cultist and no recursion")
	check(l.due("f0","owner",0.0,defeated)==[0],"first slot immediately due")
	var id:=l.next_id("f0","owner",0)
	check(l.commit("f0","owner",0,id) and not l.commit("f0","owner",0,id),"unique accepted member")
	check(l.due("f0","owner",2.0,defeated)==[1],"second after 2s")
	check(l.commit("f0","owner",1,l.next_id("f0","owner",1)),"second registered")
	check(l.due("f0","owner",2.0,defeated)==[2],"third after 4s")
	check(l.commit("f0","owner",2,l.next_id("f0","owner",2)) and l.due("f0","owner",60.0,defeated).is_empty(),"three live, no additions")
	dead[id]=true
	check(l.due("f0","owner",1.0,defeated).is_empty(),"death starts replenishment")
	check(l.due("f0","owner",14.9,defeated).is_empty(),"not before 15s")
	check(l.due("f0","owner",.2,defeated)==[0],"replenishment due")
	var next:=l.next_id("f0","owner",0)
	check(next!=id and l.commit("f0","owner",0,next),"replacement unique")
	dead[next]=true
	l.due("f0","owner",0,defeated)
	l.due("f0","owner",15,defeated)
	next=l.next_id("f0","owner",0)
	check(l.commit("f0","owner",0,next),"last replacement")
	dead[next]=true
	l.due("f0","owner",0,defeated)
	check(l.due("f0","owner",15,defeated).is_empty(),"finite reward budget")
	print("REGION_SUMMON_LEDGER: ",n-fail,"/",n)
	quit(int(fail>0))
