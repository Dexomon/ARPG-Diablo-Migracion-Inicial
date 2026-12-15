extends SceneTree
const Checkpoint=preload("res://scripts/integration/world_v2_character_checkpoint.gd")
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Battle=preload("res://scripts/integration/combat_bridge.gd")
const Balance=preload("res://scripts/progression/balance_bridge.gd")
const Progress=preload("res://scripts/progression/progression.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:
	var battle:=Battle.new()
	var balance:=Balance.new()
	if not battle.enable() or not balance.enable():quit(1);return
	var p:=Progress.new(balance.required)
	var r:=Rewards.new()
	if not r.configure(p,battle,"guerrero",42,0):quit(1);return
	var path:="user://edran-v2-checkpoint-test-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var journal:=Checkpoint.new(path)
	check(journal.load_latest(battle).is_empty() and not journal.has_files(),"empty isolated journal")
	var profile:=battle.encounter(1,0,"jefe")
	var event:Dictionary={"id":"region/test/boss","archetype":"jefe","activityId":"region","level":1,"elite":false}
	check(r.record(event,profile,0),"canonical character reward")
	check(not journal.save_character(r,"f0",battle) and not journal.save_character(r,"hub/act-4",battle),"non-hub and inaccessible hub rejected")
	check(journal.save_character(r,"hub/act-0",battle),"save isolated character")
	var a:=journal.load_latest(battle)
	check(not a.is_empty() and a.sequence==1 and a.payload.mode=="new-expedition","semantic readback")
	if a.is_empty():quit(1);return
	var next:Rewards=a.rewards
	check(next.inventory.export_state()==r.inventory.export_state() and next.progression_authority().export_state()==p.export_state() and next.workshop.snapshot()==r.workshop.snapshot(),"exact canonical ownership and receipts")
	check(next._id!=r._id and next.inspection().events==0,"new expedition identity")
	check(next.record(event,profile,0) and next.inventory.bag_count()==2 and r.inventory.bag_count()==1,"new expedition can reward same regional id independently")
	check(journal.save_character(next,"hub/act-0",battle),"second verified checkpoint")
	var second:=journal.load_latest(battle)
	check(second.sequence==2 and second.rewards.inventory.bag_count()==2,"latest valid")
	var bad:Dictionary=second.payload.duplicate(true)
	bad.hubId="not-a-hub"
	check(journal._store.save(bad,second.slot),"inject invalid semantic newest in isolated fixture")
	var fallback:=journal.load_latest(battle)
	check(fallback.sequence==2 and fallback.rewards.inventory.bag_count()==2,"semantic fallback preserves valid slot")
	check(journal.save_character(next,"hub/act-0",battle) and journal.load_latest(battle).sequence==4,"preserve valid slot on repair")
	check(not Checkpoint.new("user://edran-character").save_character(r,"hub/act-0",battle),"legacy path rejected")
	for slot in range(2):DirAccess.remove_absolute(journal._store._path(slot))
	DirAccess.remove_absolute(path)
	print("WORLD_V2_CHARACTER_CHECKPOINT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
