extends SceneTree
const Stash = preload("../../scripts/stash_view/stash_view.gd")
const Activity = preload("../../scripts/activity_view/activity_view.gd")
var stash := Stash.new()
var activity := Activity.new()
var stock := {}
var offers := {}
var persisted := {}
var fail_write := true
var calls := 0
var errors := 0
func ck(b:bool, label:String)->void:
	if not b: errors+=1;push_error(label)
func move(cmd:Dictionary)->bool:
	calls+=1
	stash.submit()
	if cmd != Stash.Adapter.plan(stock,cmd.itemId,cmd.from):return false
	var candidate:=stock.duplicate(true)
	var item:Dictionary=candidate.inventory.pop_back()
	candidate.stash.append(item)
	candidate.revision+=1
	if fail_write:return false
	persisted=candidate.duplicate(true)
	stock=candidate
	return true
func transact(cmd:Dictionary)->bool:
	var row:Dictionary=offers.offers[0]
	if cmd != activity.intent(row,cmd.kind) or cmd.revision!=offers.revision:return false
	match cmd.kind:
		"start":
			offers.receipts.append(cmd.receiptId)
			offers.activeId=cmd.runId
			row.status="active"
		"claim":
			offers.receipts.append(cmd.receiptId)
			row.status="claimed"
		"abandon":
			row.status="failed"
			offers.activeId=""
	offers.revision+=1
	return true
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.add_child(stash);root.add_child(activity)
	var piece:={"id":"item","ownerId":"demo","equipped":false,"quality":"ordinaria","slot":"arma","rulesVersion":"2.0-007D.1","affixes":[],"ilvl":1,"rarity":"común"}
	stock={"characterId":"demo","revision":0,"capacity":1,"atRefuge":true,"filter":Stash.Adapter.Filter.default_filter(),"inventory":[piece],"stash":[]}
	stash.configure(func():return stock,move);stash.toggle()
	var cmd:=Stash.Adapter.plan(stock,"item","bag")
	var old:=stock.duplicate(true)
	stash.choose(cmd,"");stash.submit();ck(stock==old and persisted.is_empty() and calls==1,"fallo atómico")
	fail_write=false;stash.choose(cmd,"");stash.submit();stash.submit()
	stock=persisted.duplicate(true)
	ck(stock.stash==[piece] and stock.inventory.is_empty() and not move(cmd),"recarga y replay")
	for i in 100:
		var copy:=piece.duplicate(true);copy.id=str(i);old.stash.append(copy)
	ck(Stash.Adapter.plan(old,"item","bag").is_empty(),"alijo lleno")
	var context:={"activityType":"rift","cls":"monje","level":70,"difficultyIndex":3,"unlockedTorment":0,"highestRift":0,"tier":0,"stones":0,"seed":1,"runId":"r"}
	var o:={"context":context,"progress":0,"status":"offered"}
	offers={"characterId":"demo","revision":0,"offers":[o],"receipts":[],"activeId":"","nowMs":0,"paused":false}
	activity.configure(func():return offers,transact);activity.toggle()
	for kind in ["quote","start","abandon"]:
		cmd=activity.intent(o,kind);ck(not cmd.is_empty(),kind)
		activity.choose(cmd,kind);activity.submit()
	ck(o.status=="failed" and offers.receipts.size()==1,"abandono")
	# Victory is injected by the mock authority, never granted by the panel.
	o.status="won";o.claimReceipt="activity-result/r";offers.revision+=1;activity.refresh()
	cmd=activity.intent(o,"claim");activity.choose(cmd,"");activity.submit();activity.submit()
	ck(offers.receipts.count("activity-result/r")==1 and o.status=="claimed" and not transact(cmd),"claim único")
	print("mock transaction failures=",errors);quit(int(errors!=0))
