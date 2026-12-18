extends RefCounted
const State = preload("res://scripts/regional_event_core/event_state.gd")
const Objectives = preload("res://scripts/world_v2/regional_objective_variants/objectives.gd")
const Paths = Objectives.Routes.Secret
const PEOPLE := ["Los guardabosques de la ribera","Los carreteros del salitre","El relevo de los hielos","Los operarios del canal","Los vigías de obsidiana"]

static func base(m: Dictionary, suffix: String, site: String, available: Array, visit: String) -> Dictionary:
	var zone := Paths.World.get_region(m.get("zoneId",""))
	if zone.is_empty() or site not in available or Paths.Sites.get_site(site).get("zoneId")!=m.zoneId: return {}
	var spec := State.Catalog.get_event("event/%s/%s"%[zone.biome,suffix])
	if spec.is_empty() or m.level<spec.minLevel or State.empty(spec.id,visit,site).is_empty(): return {}
	var matches: Array=m.sites.filter(func(s): return s.siteId==site)
	if matches.size()!=1: return {}
	var p := Paths._cell(m,matches.front())
	if not Paths._floor(m,p): return {}
	return {"act":zone.actIndex,"zone":m.zoneId,"eventId":spec.id,"visitId":visit,"siteId":site,
		"anchor":p,"phases":spec.phases,"runtimeEnabled":false}

static func project(m: Dictionary, available: Array, visit: String, protected: Array=[]) -> Dictionary:
	var task := base(m,"rescue","site/"+m.zoneId+"/shelter",available,visit)
	if task.is_empty(): return {}
	var dest: String= "site/"+m.zoneId+"/camp"
	if dest not in available: return {}
	var blocked := {}
	for p in protected: blocked[p]=true
	for s in m.sites:
		if s.siteId!=dest: continue
		var path := Paths._path(m,task.anchor,Paths._cell(m,s),blocked)
		if path.size()<2: return {}
		task["escort"]=path
		task["brief"]=PEOPLE[task.act]
		task["return"]=path.duplicate(true)
		task["return"].reverse()
		return task
	return {}

static func observe(task: Dictionary, state: Dictionary, authority: Dictionary) -> Dictionary:
	if task.is_empty() or not State.validate(state,authority): return {}
	for key in ["eventId","siteId","visitId"]:
		if task[key]!=state[key]: return {}
	return {"status":state.status,"phase":state.phaseIndex,"progress":state.progress,"runtimeEnabled":false}
