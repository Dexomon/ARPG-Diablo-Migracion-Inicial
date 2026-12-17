extends RefCounted
## Complete, settled reward/contract session, reconstructed on new objects.
## This never credits income, grants XP, adds pieces or writes a file.
## The world checkpoint must additionally bind journey and activity state.
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Board=preload("res://scripts/activities/contract_board.gd")
const Rules=preload("res://scripts/activities/activity_rules.gd")
const Catalog=preload("res://scripts/activities/activity_catalog.gd")
const DungeonBridge=preload("res://scripts/integration/dungeon_scene_bridge.gd")
const CharacterCheckpoint=preload("res://scripts/integration/world_v2_character_checkpoint.gd")
const FORMAT:="edran-v2-reward-session-1"
const ROW_KEYS:=["id","kind","event","encounterLevel","difficulty","source","level","xp"]

static func capture(rewards:Rewards,board:Board)->Dictionary:
	if not is_instance_valid(rewards) or not is_instance_valid(board) or rewards._busy or not rewards._queue.is_empty() or not rewards._pending.is_empty():return {}
	var profile:=rewards.capture_verified()
	var context:=rewards.checkpoint_context()
	if profile.is_empty() or context.is_empty():return {}
	var rows:Array=[]
	for id in rewards._receipts:
		var row:Dictionary=rewards._receipts[id]
		if not rewards._completed(row):return {}
		if row.kind=="contract" and rewards._contract_boards.get(id)!=board:return {}
		rows.append({"id":id,"kind":row.kind,"event":row.event.duplicate(true),"encounterLevel":row.encounterLevel,
			"difficulty":row.difficulty,"source":row.source,"level":row.level,"xp":row.xp})
	var payload:Dictionary={"schema":FORMAT,"sessionId":rewards.workshop_owner(),"seed":context.seed,
		"difficulty":context.difficulty,"character":profile,"board":board.snapshot(),"receipts":rows}
	var prepared:=prepare(payload,rewards._battle)
	if prepared.is_empty():return {}
	var restored:Rewards=prepared.rewards
	# Compare regenerated loot IDs/cadence and reconstructed receipt rows.
	if restored._issuer._issued!=rewards._issuer._issued or restored._issuer._source_counts!=rewards._issuer._source_counts or restored._issuer.piece_count()!=rewards._issuer.piece_count():return {}
	if restored._receipts!=rewards._receipts or prepared.board.snapshot()!=board.snapshot():return {}
	return payload

static func prepare(payload:Dictionary,battle)->Dictionary:
	if not Rules.shape(payload,["schema","sessionId","seed","difficulty","character","board","receipts"]) or payload.schema!=FORMAT or not payload.sessionId is String:return {}
	if battle==null or not battle.ready() or not Rules.integer(payload.seed,0,Rules.MAX_SEED,true) or not Rules.integer(payload.difficulty,0,3,true):return {}
	if not payload.character is Dictionary or not payload.board is Dictionary or not payload.receipts is Array or payload.receipts.size()>Rewards.MAX_EVENTS:return {}
	var rewards:=Rewards.new()
	if not rewards._restore_character_identity(payload.character,battle,int(payload.seed),int(payload.difficulty),payload.sessionId):return {}
	if not CharacterCheckpoint._complete_ledger(payload.character.workshop):return {}
	var board:=Board.new()
	if not board.restore_state(payload.board):return {}
	var state:=board.snapshot()
	if state.seed!=int(payload.seed) or state.boardId!="pilot/"+str(int(payload.seed)) or state.level>rewards.inventory.level:return {}
	var offers:Dictionary={}
	for offer in state.offers:offers[offer.id]=offer
	var enemy_ids:Dictionary={}
	var claims:Dictionary={}
	var ledger:Dictionary={}
	var last_level:int=state.level
	var economy:Dictionary=rewards.workshop.snapshot().economy
	# Build read-only membership indexes once. The profile reconstructor has
	# already validated both ledgers, including uniqueness and matching income.
	var economy_claims:Dictionary={}
	var economy_receipts:Dictionary={}
	for claim in economy.claims:economy_claims[claim]=true
	for receipt in economy.receipts:economy_receipts[receipt]=true
	for raw in payload.receipts:
		if not Rules.shape(raw,ROW_KEYS) or not Rules.ascii_id(raw.id,128) or ledger.has(raw.id) or not raw.event is Dictionary or not raw.source is String:return {}
		if not Rules.integer(raw.encounterLevel,1,70,true) or not Rules.integer(raw.difficulty,0,3,true) or not Rules.integer(raw.level,last_level,rewards.inventory.level,true):return {}
		if typeof(raw.xp) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(raw.xp)) or raw.xp<0 or raw.xp>Rules.MAX_SAFE:return {}
		var row:Dictionary={"kind":raw.kind,"event":{},"profile":{},"encounterLevel":int(raw.encounterLevel),
			"difficulty":int(raw.difficulty),"source":raw.source,"level":int(raw.level),"xp":float(raw.xp),
			"income":true,"loot":true,"progress":true}
		last_level=row.level
		var needs_income:=true
		var needs_loot:=true
		match raw.kind:
			"enemy":
				var event:=_enemy(raw.event,row,raw.id)
				if event.is_empty():return {}
				row.event=event
				row.profile=battle.encounter(row.encounterLevel,row.difficulty,event.archetype)
				if row.profile.is_empty() or not is_equal_approx(float(battle.xp(row.profile,row.level)),row.xp):return {}
				enemy_ids[raw.id]=true
			"contract":
				var event:=_contract(raw.event,row,raw.id,offers,state.claimed)
				if event.is_empty() or claims.has(event.contractId):return {}
				row.event=event
				row.claimed=true
				claims[event.contractId]=true
				needs_income=event.rewardKind in ["gold","materials"]
				needs_loot=event.rewardKind=="item"
				if (row.xp>0.0)!=(event.rewardKind=="xp"):return {}
			"rift":
				var event:=_rift(raw.event,row,raw.id,rewards.inventory.character_class)
				if event.is_empty() or row.xp!=0.0:return {}
				row.event=event
			_:return {}
		var claim:=rewards._claim_key(raw.id)
		if economy_claims.has(claim)!=needs_income or economy_receipts.has("income/"+claim)!=needs_income:return {}
		if rewards.progression_authority().has_receipt(claim)!=(row.xp>0.0):return {}
		if needs_loot:
			if row.kind=="enemy":
				rewards._issuer.issue_enemy(raw.id,row.source,row.encounterLevel,rewards.inventory.character_class,row.level,row.difficulty)
			else:
				rewards._issuer.issue(raw.id,row.source,row.encounterLevel,rewards.inventory.character_class,row.level,row.difficulty)
			if not rewards._issuer.has_receipt(raw.id):return {}
		ledger[raw.id]=row
	# The same live board receives every defeat and every completed claim.
	# An omitted/rejected receipt must not become a recoverable reward.
	if enemy_ids.size()!=state.eventIds.size() or claims.size()!=state.claimed.size():return {}
	for id in state.eventIds:
		if not enemy_ids.has(id):return {}
	for id in state.claimed:
		if not claims.has(id):return {}
	rewards._receipts=ledger
	for id in ledger:
		if ledger[id].kind=="contract":rewards._contract_boards[id]=board
	return {"rewards":rewards,"board":board}

static func _enemy(e:Dictionary,row:Dictionary,id:String)->Dictionary:
	if not Rules.shape(e,["id","archetype","activityId","level","elite"]) or e.id!=id or not Rules.member(e.archetype,Rules.ARCHETYPES) or not Rules.member(e.activityId,Rules.LOCATIONS):return {}
	if not Rules.integer(e.level,row.encounterLevel,row.encounterLevel,true) or not e.elite is bool or e.elite!=(e.archetype=="élite") or row.source!=DungeonBridge.loot_source(e.archetype):return {}
	var event:=e.duplicate(true)
	event.level=int(e.level)
	return event

static func _contract(e:Dictionary,row:Dictionary,id:String,offers:Dictionary,claimed:Array)->Dictionary:
	if not Rules.shape(e,["receiptId","contractId","source","rewardKind","level"]) or not e.contractId is String or e.contractId not in claimed:return {}
	var offer:Dictionary=offers.get(e.contractId,{})
	if offer.is_empty() or e.receiptId!=id or id!="contract-result/"+e.contractId or e.source!="contrato" or row.source!=e.source or e.rewardKind!=offer.rewardKind:return {}
	if not Rules.integer(e.level,offer.level,offer.level,true) or row.encounterLevel!=int(e.level):return {}
	var event:=e.duplicate(true)
	event.level=int(e.level)
	return event

static func _rift(e:Dictionary,row:Dictionary,id:String,cls:String)->Dictionary:
	if not Rules.shape(e,["version","runId","receiptId","activityType","source","tier","inTime","won","reason","elapsedMs","context"]) or e.version!="edran-activity-result-1" or e.won!=true or e.reason!="guardian" or not e.context is Dictionary:return {}
	var c:Dictionary=e.context.duplicate(true)
	if not Rules.shape(c,Catalog.CONTEXT_KEYS):return {}
	for key in ["level","difficultyIndex","unlockedTorment","highestRift","tier","stones","seed"]:
		if not Rules.integer(c[key],0,Rules.MAX_SEED,true):return {}
		c[key]=int(c[key])
	var quote:=Catalog.entry_quote(c)
	if quote.is_empty() or c.cls!=cls or c.activityType not in ["rift","extreme_rift"] or c.level!=row.encounterLevel or c.difficultyIndex!=row.difficulty:return {}
	if e.runId!=c.runId or e.receiptId!=id or id!="activity-result/"+c.runId or e.activityType!=c.activityType or e.source!=Catalog.get_type(c.activityType).source or e.source!=row.source or not Rules.integer(e.tier,c.tier,c.tier,true):return {}
	if not e.inTime is bool or e.inTime!=(quote.timeLimitMs>0) or not Rules.integer(e.elapsedMs,0,Rules.MAX_SAFE,true) or (e.inTime and e.elapsedMs>=quote.timeLimitMs):return {}
	var event:=e.duplicate(true)
	event.context=c
	event.tier=int(e.tier)
	event.elapsedMs=int(e.elapsedMs)
	return event
