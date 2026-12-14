extends RefCounted
## Returned activities only. No active instance, no entry/loot side effects.
const Rules=preload("res://scripts/activities/activity_rules.gd")
const Catalog=preload("res://scripts/activities/activity_catalog.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const DungeonPilot=preload("res://scripts/integration/world_v2_dungeon_pilot.gd")
const Generator=preload("res://scripts/dungeons/dungeon_generator.gd")
const FORMAT:="edran-v2-activities-1"

static func capture(journey:Journey,visits:Dictionary,rewards:Rewards,results:Dictionary,rift_results:Dictionary,serial:int,initial_stones:int,stones:int,last:Dictionary)->Dictionary:
	var payload:Dictionary={"schema":FORMAT,"results":results.duplicate(true),"rifts":rift_results.duplicate(true),
		"serial":serial,"initialStones":initial_stones,"stones":stones,"lastRift":last.duplicate(true)}
	return payload if not prepare(payload,journey,visits,rewards).is_empty() else {}

static func prepare(payload:Dictionary,journey:Journey,visits:Dictionary,rewards:Rewards)->Dictionary:
	if not is_instance_valid(journey) or not is_instance_valid(rewards) or not Rules.shape(payload,["schema","results","rifts","serial","initialStones","stones","lastRift"]) or payload.schema!=FORMAT:return {}
	if World.get_hub(journey.current()).is_empty() or journey.combat_difficulty()>3 or not visits.has(journey.current()):return {}
	if not payload.results is Dictionary or not payload.rifts is Dictionary or not payload.lastRift is Dictionary:return {}
	if not Rules.integer(payload.serial,0,Rewards.MAX_EVENTS,true) or not Rules.integer(payload.initialStones,0,1,true) or not Rules.integer(payload.stones,0,1,true):return {}
	var serial:=int(payload.serial)
	var initial:=int(payload.initialStones)
	var stones:=initial
	var ctx:=rewards.checkpoint_context()
	if ctx.is_empty() or ctx.difficulty!=journey.difficulty() or ctx.level<journey.access_snapshot().level:return {}
	var hub_layout:=journey.layout_for(journey.current())
	if hub_layout.is_empty() or ctx.seed!=hub_layout.seed:return {}
	if initial==1 and (ctx.level!=70 or ctx.difficulty!=3):return {}
	if payload.rifts.size()!=serial or payload.results.size()<serial or payload.results.size()>serial+35:return {}
	var results:Dictionary={}
	var rifts:Dictionary={}
	var matched:Dictionary={}
	var last:Dictionary={}
	for i in range(1,serial+1):
		var id:="pilot-rift/"+str(i)
		var raw=payload.rifts.get(id)
		if not raw is Dictionary:return {}
		var result:=_result(raw,id,i,stones,ctx,journey.combat_difficulty())
		if result.is_empty():return {}
		var receipt:String=result.receiptId
		if result.won:
			var row:Dictionary=rewards._receipts.get(receipt,{})
			if row.get("kind")!="rift" or not rewards._completed(row) or row.event!=result:return {}
			matched[receipt]=true
		elif rewards._receipts.has(receipt):return {}
		var status:="completed" if result.won else "abandoned"
		if payload.results.get(id)!=status:return {}
		stones-=1 if result.activityType=="extreme_rift" else 0
		results[id]=status
		rifts[id]=result
		last=result
	if stones!=int(payload.stones):return {}
	# Last debrief is derived from the ordered terminal history, never supplied
	# independently as a second reward authority.
	if serial==0:
		if not payload.lastRift.is_empty():return {}
	else:
		var last_context:Dictionary=last.context
		var last_copy:=_result(payload.lastRift,last.runId,serial,int(last_context.stones),ctx,journey.combat_difficulty())
		if last_copy!=last:return {}
	for id in rewards._receipts:
		if rewards._receipts[id].kind=="rift" and not matched.has(id):return {}
	var dungeon_slots:Dictionary={}
	for zone in visits:
		if not World.get_hub(zone).is_empty():continue
		var layout:=journey.layout_for(zone)
		if layout.is_empty():return {}
		for site in layout.sites:
			if Sites.get_site(site.siteId).get("kind")=="entrance":
				dungeon_slots[site.siteId]={"seed":int(layout.seed)^0xD093,"level":int(layout.level),"difficulty":int(layout.difficultyIndex)}
	var nested_ids:Dictionary={}
	for site_id in payload.results:
		if results.has(site_id):continue
		if not dungeon_slots.has(site_id) or payload.results[site_id] not in ["completed","abandoned"]:return {}
		var slot:Dictionary=dungeon_slots[site_id]
		var activity:=DungeonPilot.activity_for_level(slot.level)
		var layout:=Generator.generate(activity,slot.seed,slot.level,slot.difficulty)
		if layout.is_empty():return {}
		var run_id:="pilot-dungeon/"+str(site_id)+"/"+str(slot.seed)
		for spawn in layout.spawns:
			var id:=run_id+"/"+str(spawn.id)
			var row:Dictionary=rewards._receipts.get(id,{})
			if row.is_empty():
				if payload.results[site_id]=="completed":return {}
				continue
			if row.get("kind")!="enemy" or not rewards._completed(row) or row.event.activityId!=activity or row.event.archetype!=spawn.archetype or row.event.level!=spawn.level or row.difficulty!=journey.combat_difficulty():return {}
			nested_ids[id]=true
		results[site_id]=payload.results[site_id]
	for id in rewards._receipts:
		if id.begins_with("pilot-dungeon/") and not nested_ids.has(id):return {}
		if id.begins_with("pilot-rift/"):
			var parts:PackedStringArray=id.split("/")
			if parts.size()<3 or not rifts.has(parts[0]+"/"+parts[1]):return {}
	return {"results":results,"rifts":rifts,"serial":serial,"initialStones":initial,"stones":stones,"lastRift":last.duplicate(true)}

static func _result(raw:Dictionary,id:String,serial:int,stones:int,ctx:Dictionary,combat:int)->Dictionary:
	if not Rules.shape(raw,["version","runId","receiptId","activityType","source","tier","inTime","won","reason","elapsedMs","context"]) or raw.version!="edran-activity-result-1" or not raw.won is bool or not raw.inTime is bool or not raw.context is Dictionary:return {}
	var c:Dictionary=raw.context.duplicate(true)
	if not Rules.shape(c,Catalog.CONTEXT_KEYS):return {}
	for key in ["level","difficultyIndex","unlockedTorment","highestRift","tier","stones","seed"]:
		if not Rules.integer(c[key],0,Rules.MAX_SEED,true):return {}
		c[key]=int(c[key])
	var quote:=Catalog.entry_quote(c)
	if quote.is_empty() or c.runId!=id or c.cls!=ctx.classId or c.level>ctx.level or c.difficultyIndex!=combat or c.stones!=stones or c.unlockedTorment!=0 or c.highestRift!=0 or c.activityType not in ["rift","extreme_rift"]:return {}
	if c.seed!=((int(ctx.seed)^0xF100^serial)&0xffffffff) or c.tier!=(1 if c.activityType=="extreme_rift" else 0):return {}
	if raw.runId!=id or raw.receiptId!="activity-result/"+id or raw.activityType!=c.activityType or raw.source!=Catalog.get_type(c.activityType).source or not Rules.integer(raw.tier,c.tier,c.tier,true) or not Rules.integer(raw.elapsedMs,0,Rules.MAX_SAFE,true):return {}
	var timed:bool=quote.timeLimitMs>0
	if raw.won:
		if raw.reason!="guardian" or raw.inTime!=timed or (timed and raw.elapsedMs>=quote.timeLimitMs):return {}
	else:
		if raw.inTime or raw.reason not in ["abandon","player_defeated","timeout"]:return {}
		if raw.reason=="timeout":
			if not timed or raw.elapsedMs<quote.timeLimitMs:return {}
		elif timed and raw.elapsedMs>=quote.timeLimitMs:return {}
	var result:=raw.duplicate(true)
	result.context=c
	result.tier=int(raw.tier)
	result.elapsedMs=int(raw.elapsedMs)
	return result
