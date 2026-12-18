extends RefCounted
const Data = preload("chain_data.gd")
const Variants = preload("res://scripts/world_v2/regional_event_variants/event_data.gd")
const Placement = preload("res://scripts/world_v2/event_placement_adapter/event_placement.gd")
const Regional = preload("res://scripts/regional_activity_content/catalog.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func get_chain(id: String)->Dictionary:
	for row in Data.DATA:
		if row.id==id:
			return row.duplicate(true)
	return {}

## All eligibility and accessible sites provided by A; no discovery inference.
static func plan(id: String,seed: int,level: int,difficulty: int,accessible: Array,site_ids: Array,capabilities: Array)->Dictionary:
	var chain:=get_chain(id)
	if chain.is_empty() or not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,chain.act*14+1,(chain.act+1)*14) or not Rules.integer(difficulty,0,3) or site_ids.size()>35*12 or capabilities.size()>32:
		return {}
	var stages: Array[Dictionary]=[]
	var previous: String=chain.stages[0].zoneId
	for stage in chain.stages:
		if stage.siteId not in site_ids:
			return {}
		var route:=Travel.route(previous,stage.zoneId,seed,level,accessible)
		if route.is_empty():
			return {}
		var row: Dictionary=stage.duplicate(true)
		row["route"]=route.nodes
		var m:=Fixture.layout(stage.zoneId,seed,level,difficulty)
		if m.is_empty():
			return {}
		var anchor: Dictionary={}
		for s in m.sites:
			if s.siteId==stage.siteId:
				anchor={"x":s.x,"y":s.y}
		if anchor.is_empty():
			return {}
		row["cell"]=anchor
		if stage.kind=="activity":
			var family: String=""
			for v in Variants.DATA:
				if v.id==stage.variantId and v.zoneId==stage.zoneId:
					family=v.family
			if family.is_empty():
				return {}
			var projected:=Placement.project(m,[],0,[stage.siteId],[],[],[family])
			if not projected.get("ok",false) or projected.regionalVariant.get("id","")!=stage.variantId:
				return {}
			var candidate:=Regional.get_candidate(stage.zoneId,seed,level,difficulty,"regional/%s/%s"%[stage.templateId,stage.siteId])
			if candidate.is_empty() or candidate.capability not in capabilities:
				return {}
			row["candidateId"]=candidate.id
			row["objectiveIds"]=[]
			for step in candidate.steps:
				row.objectiveIds.append(step.id)
		stages.append(row)
		previous=stage.zoneId
	return {"id":chain.id,"stages":stages,"seed":seed,"level":level,"difficultyIndex":difficulty,"runtimeEnabled":false,"requiresAuthority":true}

## Replay only confirmed evidence prefix, not a quest/event state machine.
## A authenticates every evidence ID and completion, failure or cancellation.
static func simulate(chain: Dictionary,evidence: Array,accessible: Array)->Dictionary:
	if chain.is_empty() or typeof(chain.get("stages"))!=TYPE_ARRAY or chain.stages.size()<2 or chain.stages.size()>4 or evidence.size()>chain.stages.size():
		return {}
	var seen: Dictionary={}
	for i in range(evidence.size()):
		var v: Variant=evidence[i]
		var stage: Dictionary=chain.stages[i]
		if typeof(v)!=TYPE_DICTIONARY or not Rules.ascii_id(v.get("evidenceId"),128) or seen.has(v.evidenceId) or v.get("confirmed")!=true or v.get("stageId")!=stage.id or v.get("siteId")!=stage.siteId or v.get("candidateId","")!=stage.get("candidateId","") or v.get("status") not in ["complete","failed","abandoned"]:
			return {}
		seen[v.evidenceId]=true
		if v.status!="complete":
			if i!=evidence.size()-1:
				return {}
			return {"status":"cancelled","reason":v.status,"confirmedPrefix":i,"runtimeEnabled":false}
	for stage in chain.stages:
		if stage.zoneId not in accessible:
			return {"status":"cancelled","reason":"access_lost","confirmedPrefix":evidence.size(),"runtimeEnabled":false}
	return {"status":"complete" if evidence.size()==chain.stages.size() else "pending","confirmedPrefix":evidence.size(),"nextStageId":"" if evidence.size()==chain.stages.size() else chain.stages[evidence.size()].id,"runtimeEnabled":false}
