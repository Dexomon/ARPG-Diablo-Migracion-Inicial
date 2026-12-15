extends SceneTree
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Battle=preload("res://scripts/integration/combat_bridge.gd")
const Balance=preload("res://scripts/progression/balance_bridge.gd")
const Progress=preload("res://scripts/progression/progression.gd")
const Board=preload("res://scripts/activities/contract_board.gd")
const Catalog=preload("res://scripts/activities/contract_catalog.gd")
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
	var rewards:=Rewards.new()
	if not rewards.configure(p,battle,"guerrero",42,0):quit(1);return
	var kinds:Dictionary={}
	for seed in range(50):
		var board:=Board.new()
		board.configure(seed,"claim/"+str(seed),1)
		for offer in board.snapshot().offers:
			if kinds.has(offer.rewardKind):continue
			var id:String=offer.id
			check(not rewards.record_contract(board,id,0),"unaccepted rejected")
			board.accept(id)
			check(not rewards.record_contract(board,id,0),"unfinished rejected")
			for i in range(offer.goal):
				var arch:String="élite" if offer.kind=="elite" else (offer.target if offer.kind=="archetype" else "normal")
				var activity:String=offer.target if offer.kind=="activity" else "region"
				board.record_defeat({"id":"test/"+str(i)+"/"+id,"archetype":arch,"activityId":activity,"level":1,"elite":arch=="élite"})
			var old:=rewards.inspection()
			var xp_before:=p.snapshot()
			var expected:float=xp_before.required*.6
			check(rewards.record_contract(board,id,0),"confirmed completed "+offer.rewardKind)
			var after:=rewards.inspection()
			check(id in board.snapshot().claimed and board.quote_claim(id).is_empty(),"claimed only after settlement")
			check(rewards.activity_receipt("contract-result/"+id).complete,"complete receipt")
			if offer.rewardKind=="item":
				check(after.pieces==old.pieces+1 and after.gold==old.gold and p.snapshot().totalXp==xp_before.totalXp,"item only")
			elif offer.rewardKind=="xp":
				check(is_equal_approx(p.snapshot().totalXp-xp_before.totalXp,expected) and after.pieces==old.pieces and after.gold==old.gold,"legacy fraction, canonical threshold")
			else:
				check(after.gold>old.gold and after.pieces==old.pieces and p.snapshot().totalXp==xp_before.totalXp,"canonical income package")
			var stable:=p.export_state()
			check(rewards.record_contract(board,id,0) and rewards.inspection()==after and p.export_state()==stable,"idempotent claim")
			kinds[offer.rewardKind]=true
		if kinds.size()==4:break
	check(kinds.size()==4,"four reward kinds")
	check(not rewards.capture_verified().is_empty(),"verified reconstructed character")
	print("WORLD_V2_CONTRACT_REWARDS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
