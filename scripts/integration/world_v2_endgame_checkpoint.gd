extends RefCounted
## Local journal only. No reward, claim, season rotation or rebirth execution.
const Rules=preload("res://scripts/activities/activity_rules.gd")
const State=preload("res://scripts/endgame_core/endgame_state.gd")
const Endgame=preload("res://scripts/integration/world_v2_endgame.gd")
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Board=preload("res://scripts/activities/contract_board.gd")
const FORMAT:="edran-v2-journal-1"

static func capture(ledger:Endgame,rewards:Rewards,board:Board)->Dictionary:
	if not is_instance_valid(ledger) or not ledger.flush():return {}
	var payload:Dictionary={"schema":FORMAT,"state":ledger.snapshot(),"proofs":ledger._proofs.duplicate(true),
		"sources":ledger._seen.duplicate(),"opens":ledger._opens,"closes":ledger._closes,
		"last":ledger._last,"serial":ledger._serial,"rejected":ledger._rejected}
	return payload if not prepare(payload,rewards,board).is_empty() else {}

static func prepare(payload:Dictionary,rewards:Rewards,board:Board)->Dictionary:
	if not is_instance_valid(rewards) or not is_instance_valid(board) or not Rules.shape(payload,["schema","state","proofs","sources","opens","closes","last","serial","rejected"]) or payload.schema!=FORMAT:return {}
	if not payload.state is Dictionary or not payload.proofs is Dictionary or not payload.sources is Dictionary or payload.proofs.size()>State.MAX_RECEIPTS or payload.sources.size()>Endgame.MAX_SOURCES:return {}
	for key in ["opens","closes","last","serial","rejected"]:
		if not Rules.integer(payload[key],0,Rules.MAX_SAFE,true):return {}
	var state:=_normalize_state(payload.state)
	if state.is_empty() or not State._period(state.periodId) or not State._ascii(state.characterId,80):return {}
	var suffix:String=state.characterId.trim_prefix("pilot/")
	if not state.characterId.begins_with("pilot/") or suffix.length()!=16 or not suffix.is_valid_hex_number(false):return {}
	var year:=int(state.periodId.substr(0,4))
	var month:=int(state.periodId.substr(5,2))
	if year<1970 or year>9998:return {}
	var opens:=int(Time.get_unix_time_from_datetime_dict({"year":year,"month":month,"day":1,"hour":0,"minute":0,"second":0}))
	var closes:=int(Time.get_unix_time_from_datetime_dict({"year":year+int(month==12),"month":1 if month==12 else month+1,"day":1,"hour":0,"minute":0,"second":0}))
	if payload.opens!=opens or payload.closes!=closes or payload.last!=state.lastAt or payload.serial!=state.revision or payload.proofs.size()!=state.revision:return {}
	var level:int=rewards.inventory.level
	var proofs:Dictionary={}
	for i in range(1,state.revision+1):
		var id:="pilot-event/"+str(i)
		var raw=payload.proofs.get(id)
		if not Rules.shape(raw,["event","at","level"]) or not Rules.shape(raw.event,["id","kind","target","count","tier"]) or raw.event.id!=id:return {}
		if not Rules.integer(raw.at,opens,closes-1,true) or not Rules.integer(raw.level,1,level,true) or not Rules.integer(raw.event.count,1,1000,true) or not Rules.integer(raw.event.tier,0,100,true):return {}
		var proof:Dictionary=raw.duplicate(true)
		proof.at=int(raw.at)
		proof.level=int(raw.level)
		proof.event.count=int(raw.event.count)
		proof.event.tier=int(raw.event.tier)
		if not State._event(proof.event) or proof.event.kind not in ["defeat","level","activity"]:return {}
		proofs[id]=proof
	var sources:Dictionary={}
	var counts:Dictionary={}
	var board_state:=board.snapshot()
	var offers:Dictionary={}
	for offer in board_state.get("offers",[]):offers[offer.id]=offer
	for source in payload.sources:
		var id=payload.sources[source]
		if not State._ascii(source,160) or not id is String or not proofs.has(id):return {}
		var proof:Dictionary=proofs[id]
		var event:Dictionary=proof.event
		if not _source_matches(source,event,proof.level,rewards,board,offers):return {}
		counts[id]=int(counts.get(id,0))+1
		sources[source]=id
	for id in proofs:
		var event:Dictionary=proofs[id].event
		if counts.get(id,0)!=(event.count if event.kind=="defeat" else 1):return {}
	var auth:Dictionary={"characterId":state.characterId,"activeCharacterId":state.characterId,"periodId":state.periodId,
		"level":level,"opensAt":opens,"closesAt":closes,"now":int(payload.last),"events":proofs,"claims":{}}
	if not State.validate(state,auth):return {}
	var ledger:=Endgame.new()
	ledger._state=state
	ledger._proofs=proofs
	ledger._seen=sources
	ledger._id=state.characterId
	ledger._period=state.periodId
	ledger._opens=opens
	ledger._closes=closes
	ledger._last=int(payload.last)
	ledger._serial=int(payload.serial)
	ledger._rejected=int(payload.rejected)
	return {"ledger":ledger}

static func _normalize_state(raw:Dictionary)->Dictionary:
	if not Rules.shape(raw,["version","characterId","periodId","revision","progress","receipts","claimed","lastAt"]) or not raw.progress is Dictionary or raw.progress.size()>State.MAX_CLAIMS or not raw.receipts is Array or raw.receipts.size()>State.MAX_RECEIPTS or not raw.claimed is Dictionary or not raw.claimed.is_empty():return {}
	if not Rules.integer(raw.revision,0,State.MAX_RECEIPTS,true) or not Rules.integer(raw.lastAt,0,Rules.MAX_SAFE,true):return {}
	var state:=raw.duplicate(true)
	state.revision=int(raw.revision)
	state.lastAt=int(raw.lastAt)
	for id in state.progress:
		if not Rules.integer(state.progress[id],1,225000,true):return {}
		state.progress[id]=int(state.progress[id])
	return state

static func _source_matches(source:String,event:Dictionary,level:int,rewards:Rewards,board:Board,offers:Dictionary)->bool:
	match event.kind:
		"defeat":
			if not source.begins_with("defeat/"):return false
			var id:=source.trim_prefix("defeat/")
			var row:Dictionary=rewards._receipts.get(id,{})
			return row.get("kind")=="enemy" and rewards._completed(row) and row.event.archetype==event.target
		"level":
			return source.begins_with("level/") and event.count==level and rewards.progression_authority().has_receipt(source.trim_prefix("level/"))
		"activity":
			if not source.begins_with("activity/"):return false
			var id:=source.trim_prefix("activity/")
			if event.target=="contract":
				return offers.has(id) and (id in board.snapshot().claimed or not board.quote_claim(id).is_empty())
			var row:Dictionary=rewards._receipts.get("activity-result/"+id,{})
			return row.get("kind")=="rift" and rewards._completed(row) and row.event.activityType==event.target and row.event.tier==event.tier
	return false
