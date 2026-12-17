extends SceneTree
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Checkpoint=preload("res://scripts/integration/world_v2_reward_checkpoint.gd")
const Board=preload("res://scripts/activities/contract_board.gd")
const Battle=preload("res://scripts/integration/combat_bridge.gd")
const Balance=preload("res://scripts/progression/balance_bridge.gd")
const Progress=preload("res://scripts/progression/progression.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
	return ok
func _initialize()->void:
	_run()
	print("WORLD_V2_REWARD_CHECKPOINT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _event(index:int,kind:String,activity:String)->Dictionary:
	return {"id":"checkpoint/"+str(index),"archetype":kind,"activityId":activity,"level":1,"elite":kind=="élite"}

func _record(rewards:Rewards,board:Board,battle,event:Dictionary)->bool:
	return board.record_defeat(event) and rewards.record(event,battle.encounter(1,0,event.archetype),0)

func _run()->void:
	var battle:=Battle.new()
	var balance:=Balance.new()
	if not check(battle.enable() and balance.enable(),"canonical core"):return
	var progress:=Progress.new(balance.required)
	var rewards:=Rewards.new()
	var board:=Board.new()
	if not check(rewards.configure(progress,battle,"guerrero",42,0) and board.configure(42,"pilot/42",1),"new expedition"):return
	var offer:Dictionary=board.snapshot().offers[0]
	check(board.accept(offer.id),"accept actual contract")
	for i in range(10):
		check(_record(rewards,board,battle,_event(i,"normal","region")),"record regular defeat")
	# Complete the real offer with matching events, without changing its goal.
	var index:=10
	while board.quote_claim(offer.id).is_empty() and index<60:
		var kind:String="élite" if offer.kind=="elite" else (offer.target if offer.kind=="archetype" else "normal")
		var activity:String=offer.target if offer.kind=="activity" else "region"
		if not check(_record(rewards,board,battle,_event(index,kind,activity)),"record matching defeat"):return
		index+=1
	if not check(rewards.record_contract(board,offer.id,0),"settled contract"):return
	check(board.accept(board.snapshot().offers[1].id),"second active contract")
	var before:=rewards.inspection()
	var owner:=rewards.workshop_owner()
	var payload:=Checkpoint.capture(rewards,board)
	if not check(not payload.is_empty(),"capture verified ledger"):return
	var parsed=JSON.parse_string(JSON.stringify(payload,"",true,true))
	if not check(parsed is Dictionary,"JSON-safe proof"):return
	var loaded:=Checkpoint.prepare(parsed,battle)
	if not check(not loaded.is_empty(),"reconstruct settled session"):return
	var restored:Rewards=loaded.rewards
	var restored_board:Board=loaded.board
	check(restored.workshop_owner()==owner,"same session identity")
	check(restored.inspection()==before and restored_board.snapshot()==board.snapshot(),"economy/cadence/contract continuity")
	check(restored.inventory.export_state()==rewards.inventory.export_state() and restored.progression_authority().export_state()==progress.export_state() and restored.workshop.snapshot()==rewards.workshop.snapshot(),"authorities equal")
	check(restored.record_contract(restored_board,offer.id,0) and restored.inspection()==before,"claimed contract replay inert")
	var first:=_event(0,"normal","region")
	check(not restored_board.record_defeat(first) and restored.record(first,battle.encounter(1,0,"normal"),0) and restored.inspection()==before,"defeat replay inert")
	for i in range(index,index+12):
		var next:=_event(i,"normal","region")
		check(_record(rewards,board,battle,next) and _record(restored,restored_board,battle,next),"continue deterministic stream")
	check(restored._issuer._issued==rewards._issuer._issued and restored._issuer._source_counts==rewards._issuer._source_counts and restored.inspection()==rewards.inspection(),"next drops identical")
	check(restored_board.snapshot()==board.snapshot(),"active contract progress continues")
	var bad:Dictionary=parsed.duplicate(true)
	bad.receipts.remove_at(0)
	check(Checkpoint.prepare(bad,battle).is_empty(),"missing enemy proof rejected")
	bad=parsed.duplicate(true)
	bad.receipts.append(bad.receipts[0].duplicate(true))
	check(Checkpoint.prepare(bad,battle).is_empty(),"duplicate receipt rejected")
	bad=parsed.duplicate(true)
	bad.receipts[0].xp+=1000
	check(Checkpoint.prepare(bad,battle).is_empty(),"incorrect XP proof rejected")
	bad=parsed.duplicate(true)
	var missing_claim:=restored._claim_key(bad.receipts[0].id)
	bad.character.workshop.economy.claims.erase(missing_claim)
	bad.character.workshop.economy.receipts.erase("income/"+missing_claim)
	bad.character.workshop.shop.receipts.erase("income/"+missing_claim)
	check(Checkpoint.prepare(bad,battle).is_empty(),"missing indexed income evidence rejected")
	bad=parsed.duplicate(true)
	bad.sessionId="v2-pilot/0000000000000000"
	check(Checkpoint.prepare(bad,battle).is_empty(),"foreign identity cannot bind receipts")
	bad=parsed.duplicate(true)
	bad.board.claimed.clear()
	check(Checkpoint.prepare(bad,battle).is_empty(),"missing claimed contract rejected")
	check(rewards.workshop_owner()==owner,"source authority untouched by failed restores")
