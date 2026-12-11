extends RefCounted
## Read-only projection: no new event state, travel, claims, or receipt generation.
const Activity = preload("res://scripts/regional_activity_content/catalog.gd")
const Forest = preload("res://scripts/quest_content_v2/forest_content.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const FAMILIES := {"hunt":"Cacería","rescue":"Rescate","defense":"Defensa","research":"Investigación","elite":"Élite","timed":"Contrarreloj"}
const STATES := {"offered":"Disponible para consultar","active":"En curso","won":"Completada","failed":"Finalizada sin éxito","abandoned":"Abandonada"}
static func legend() -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	for key in FAMILIES:
		out.append({"id":key,"label":FAMILIES[key]})
	return out

## A supplies confirmed rows, not catalog-wide discovery. Fixture is always labelled.
static func project(snapshot: Dictionary) -> Dictionary:
	if not Forest._identity(snapshot.get("characterId")) or snapshot.get("characterId")!=snapshot.get("activeCharacterId"):
		return {}
	if typeof(snapshot.get("revision"))!=TYPE_INT or snapshot.revision<0 or snapshot.revision>9007199254740991:
		return {}
	if typeof(snapshot.get("fixture"))!=TYPE_BOOL or typeof(snapshot.get("rows"))!=TYPE_ARRAY or snapshot.rows.size()>24:
		return {}
	var out: Array[Dictionary]=[]
	var seen := {}
	for row in snapshot.rows:
		if typeof(row)!=TYPE_DICTIONARY or typeof(row.get("candidate"))!=TYPE_DICTIONARY:
			return {}
		var c: Dictionary=row.candidate
		for key in ["seed","level","difficultyIndex"]:
			if typeof(c.get(key))!=TYPE_INT:
				return {}
		for key in ["id","zoneId"]:
			if typeof(c.get(key))!=TYPE_STRING:
				return {}
		var canonical := Activity.get_candidate(c.zoneId,c.seed,c.level,c.difficultyIndex,c.id)
		if canonical.is_empty() or canonical!=c or seen.has(c.id):
			return {}
		if typeof(row.get("status"))!=TYPE_STRING or not STATES.has(row.status):
			return {}
		if typeof(row.get("phaseId"))!=TYPE_STRING or typeof(row.get("progress"))!=TYPE_INT:
			return {}
		var phase: Dictionary={}
		for s in canonical.steps:
			if s.id==row.phaseId:
				phase=s
		if phase.is_empty() or row.progress<0 or row.progress>phase.count:
			return {}
		if row.status=="offered" and (row.progress!=0 or row.phaseId!=canonical.primaryObjectiveId):
			return {}
		if row.status=="won" and (row.phaseId!=canonical.steps.back().id or row.progress!=phase.count):
			return {}
		seen[c.id]=true
		out.append({"id":c.id,"title":c.title,"zone":World.get_region(c.zoneId).get("name",c.zoneId),"family":c.family,"familyLabel":FAMILIES[c.family],"status":row.status,"statusLabel":STATES[row.status],"objective":phase.text,"progress":row.progress,"goal":phase.count,"source":c.source})
	return {"characterId":snapshot.characterId,"revision":snapshot.revision,"fixture":snapshot.fixture,"rows":out}

## Forest's exact confirmed event offers, not a second selection engine.
static func forest_rows(layout: Dictionary,authority: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	for row in Forest.event_offers(layout,authority):
		out.append({"candidate":row.candidate,"status":"offered","phaseId":row.candidate.primaryObjectiveId,"progress":0})
	return out
