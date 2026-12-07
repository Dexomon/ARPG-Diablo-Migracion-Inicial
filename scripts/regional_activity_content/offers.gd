extends RefCounted
## Selección de tarjetas desde disponibilidad externa. No acepta ni progresa.
const C := preload("catalog.gd")
const RV := preload("res://scripts/region_core/region_validator.gd")
const Sites := preload("res://scripts/open_world_content/catalog.gd")
const VERSION := "edran-regional-offers-1"
const MAX_OFFERS := 6
const CONTEXT_KEYS := ["visitId","revision","characterLevel","siteAvailability","capabilities","blockedSiteIds","excludedCandidateIds","recentTemplateIds"]

static func _int(v: Variant, lo: int, hi: int) -> bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi

static func _id(v: Variant, limit: int) -> bool:
	if typeof(v)!=TYPE_STRING or v.length()<1 or v.length()>limit: return false
	for i in range(v.length()):
		var c: int=v.unicode_at(i)
		if not (c>=65 and c<=90 or c>=97 and c<=122 or c>=48 and c<=57 or c in [45,47,58,95]): return false
	return true

static func _shape(v: Variant, keys: Array) -> bool:
	if typeof(v)!=TYPE_DICTIONARY or v.size()!=keys.size(): return false
	for k in v:
		if typeof(k)!=TYPE_STRING or k not in keys: return false
	return true

static func _unique_subset(v: Variant, whitelist: Dictionary, limit: int) -> bool:
	if typeof(v)!=TYPE_ARRAY or v.size()>limit: return false
	var seen := {}
	for id in v:
		if not _id(id,128) or not whitelist.has(id) or seen.has(id): return false
		seen[id]=true
	return true

static func _context_ok(layout: Dictionary,a: Dictionary,all_candidates: Array) -> bool:
	if not _shape(a,CONTEXT_KEYS) or not _id(a.visitId,80) or not _int(a.revision,0,9007199254740991) or not _int(a.characterLevel,1,70): return false
	var sites := {}
	for s in Sites.list_for_zone(layout.zoneId): sites[s.id]=true
	var bases := {}
	for spawn in layout.spawns:
		if spawn.archetype not in ["jefe","jefe de acto"]: bases[spawn.id]=true
	var capabilities := {}
	var templates := {}
	for t in C.list_templates():
		templates[t.id]=true
		capabilities["event/"+t.eventSuffix if t.eventSuffix!="" else "proposal/"+t.id]=true
	var known := {}
	for row in all_candidates: known[row.id]=true
	if not _unique_subset(a.capabilities,capabilities,12) or not _unique_subset(a.blockedSiteIds,sites,16) or not _unique_subset(a.recentTemplateIds,templates,12) or not _unique_subset(a.excludedCandidateIds,known,24): return false
	if typeof(a.siteAvailability)!=TYPE_DICTIONARY or a.siteAvailability.size()>16: return false
	for site_id in a.siteAvailability:
		if not _id(site_id,64) or not sites.has(site_id) or not _unique_subset(a.siteAvailability[site_id],bases,48): return false
	return true

static func _sufficient(row: Dictionary, ids: Array, archetypes: Dictionary) -> bool:
	# Sum distinct bases needed across defeat phases. Availability is supplied
	# by A (real alive non-reserved candidates), never inferred from UI.
	var demand := {}
	var total := 0
	for step in row.steps:
		if step.kind=="defeat":
			total+=step.count
			if step.archetype!="": demand[step.archetype]=demand.get(step.archetype,0)+step.count
	if total>ids.size(): return false
	for kind in demand:
		var count:=0
		for id in ids:
			if archetypes[id]==kind: count+=1
		if count<demand[kind]: return false
	return true

static func _rank(seed_value: int,visit: String,id: String) -> int:
	var hash_value := 2166136261
	for byte in ("%d|%s|%s"%[seed_value,visit,id]).to_utf8_buffer():
		hash_value=((hash_value^byte)*16777619)&4294967295
	return (1664525*hash_value+1013904223)&4294967295

static func select(layout: Dictionary, authority: Dictionary, limit: int = MAX_OFFERS) -> Dictionary:
	if limit<1 or limit>MAX_OFFERS or not RV.validate(layout): return {}
	# Exclusion IDs may refer to a higher basic difficulty in this same zone.
	var all_candidates := C.list_for_zone(layout.zoneId,layout.seed,layout.level,3)
	if not _context_ok(layout,authority,all_candidates): return {}
	var rows := C.list_for_zone(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)
	var archetypes := {}
	for spawn in layout.spawns: archetypes[spawn.id]=spawn.archetype
	var pool: Array[Dictionary]=[]
	for row in rows:
		if authority.characterLevel<row.minLevel or row.capability not in authority.capabilities or not authority.siteAvailability.has(row.siteId) or row.siteId in authority.blockedSiteIds or row.id in authority.excludedCandidateIds or row.templateId in authority.recentTemplateIds:
			continue
		if _sufficient(row,authority.siteAvailability[row.siteId],archetypes):
			pool.append(row)
	pool.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
		var x:=_rank(layout.seed,authority.visitId,a.id)
		var y:=_rank(layout.seed,authority.visitId,b.id)
		return a.id<b.id if x==y else x<y)
	var selected: Array[Dictionary]=[]
	var families := {}
	var occupied := {}
	for row in pool:
		if families.has(row.family) or occupied.has(row.siteId): continue
		families[row.family]=true
		occupied[row.siteId]=true
		# Stable within visit, not a receipt; revision is separate.
		selected.append({"offerId":"regional-offer/"+("%d:%s|%s"%[authority.visitId.length(),authority.visitId,row.id]).sha256_text(),"candidate":row})
		if selected.size()==limit: break
	return {"version":VERSION,"visitId":authority.visitId,"revision":authority.revision,
		"zoneId":layout.zoneId,"seed":layout.seed,"offers":selected}

# Compare against bounded canonical tree; no recursion controlled solely by input.
static func _exact(actual: Variant, expected: Variant) -> bool:
	if typeof(actual)!=typeof(expected): return false
	if expected is Dictionary:
		if actual.size()!=expected.size(): return false
		for key in actual:
			if typeof(key)!=TYPE_STRING or not expected.has(key): return false
		for key in expected:
			if not _exact(actual[key],expected[key]): return false
		return true
	if expected is Array:
		if actual.size()!=expected.size(): return false
		for i in range(expected.size()):
			if not _exact(actual[i],expected[i]): return false
		return true
	return actual==expected

static func validate_selection(layout: Dictionary, authority: Dictionary, selection: Dictionary, limit: int = MAX_OFFERS) -> bool:
	var expected:=select(layout,authority,limit)
	return not expected.is_empty() and _exact(selection,expected)

static func objective_view(zone_id: String, seed_value: int, level: int, difficulty_index: int, candidate_id: String, phase_id: String, progress: int) -> Dictionary:
	# The phase/progress must come from A/EventState, never from a click.
	var row:=C.get_candidate(zone_id,seed_value,level,difficulty_index,candidate_id)
	if row.is_empty() or not _id(phase_id,40): return {}
	var steps: Array=row.steps
	for i in range(steps.size()):
		var s:Dictionary=steps[i]
		if s.id!=phase_id: continue
		if progress<0 or progress>s.count: return {}
		var chain:Array[Dictionary]=[]
		for j in range(steps.size()):
			chain.append({"id":steps[j].id,"text":steps[j].text,"count":steps[j].count,
				"after":"" if j==0 else steps[j-1].id})
		return {"candidateId":row.id,"chain":chain,"primary":s.duplicate(true),"progress":progress,
			"nextObjectiveId":steps[i+1].id if i+1<steps.size() else ""}
	return {}
