extends SceneTree
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Battle=preload("res://scripts/integration/combat_bridge.gd")
const Balance=preload("res://scripts/progression/balance_bridge.gd")
const Progress=preload("res://scripts/progression/progression.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func event(id:String)->Dictionary:return {"id":id,"archetype":"jefe","activityId":"region","level":1,"elite":false}
func _initialize()->void:
	var battle:=Battle.new()
	var balance:=Balance.new()
	if not battle.enable() or not balance.enable():quit(1);return
	var p:=Progress.new(balance.required)
	var rewards:=Rewards.new(1)
	if not rewards.configure(p,battle,"guerrero",42,0):quit(1);return
	var observed: Array[bool]=[]
	var observe:=func():
		var actual:=0
		for row in rewards._receipts.values():
			if rewards._completed(row):actual+=1
		observed.append(rewards.inspection().completed==actual)
	rewards.workshop.changed.connect(observe)
	var observe_progress:=func(_result):observe.call()
	p.changed.connect(observe_progress)
	rewards.inventory.capacity=1
	var profile:=battle.encounter(1,0,"jefe")
	check(rewards.record(event("boss/1"),profile,0),"first canonical drop")
	check(rewards.record(event("boss/2"),profile,0),"second canonical drop retained")
	var before:=rewards.inspection()
	var before_xp:=p.export_state()
	check(before.bag==1 and before.pending==1 and before.completed==2,"overflow fixture")
	check(not rewards.record(event("boss/3"),profile,0),"third queued")
	check(not rewards.record(event("boss/4"),profile,0),"fourth queued")
	var queued:=rewards.inspection()
	check(queued.queued==2 and queued.completed==2 and queued.gold==before.gold and p.export_state()==before_xp,"no out of order income or xp")
	check(rewards._receipts["boss/3"].level==0 and rewards._receipts["boss/4"].level==0,"deferred context frozen only on settlement")
	check(rewards.capture_verified().is_empty(),"unsettled checkpoint refused")
	var bad:=event("boss/3")
	bad.elite=true
	check(not rewards.record(bad,profile,0) and rewards.inspection()==queued,"reject altered receipt")
	rewards.inventory.capacity=60
	check(rewards.retry_pending()==2,"bounded FIFO drain")
	var after:=rewards.inspection()
	check(after.completed==4 and after.queued==0 and after.pending==0 and after.bag==4 and after.pieces==4,"each piece exactly once")
	var stable:=p.export_state()
	check(rewards.record(event("boss/3"),profile,0) and rewards.inspection()==after and p.export_state()==stable,"duplicate replay inert")
	var long_id:="region/"+"x".repeat(121)
	check(long_id.length()==128 and rewards.record(event(long_id),profile,0),"maximum canonical event ID")
	check(rewards.inspection().completed==5 and not rewards.capture_verified().is_empty(),"verified reconstruction after overflow")
	check(not observed.is_empty() and not observed.has(false),"constant-time inspection matches scan during synchronous authority signals")
	rewards.workshop.changed.disconnect(observe)
	p.changed.disconnect(observe_progress)
	print("WORLD_V2_REWARD_QUEUE: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
