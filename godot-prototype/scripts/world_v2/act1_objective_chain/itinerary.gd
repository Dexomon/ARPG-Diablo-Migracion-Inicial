extends RefCounted
const Adventure = preload("res://scripts/world_v2/adventure_contract_pool/pool.gd")
const Travel = Adventure.Adapter.Travel
const NPC = preload("res://scripts/world_npc_core/catalog.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const STOPS := ["hub","f/tower","h/tower","h/enclave","c/tower","m/camp","r/ruin","r/altar","s/ruin","f/trail","l","hub"]
const DETOURS := {2:"shelter",5:"tower",7:"enclave"}

static func build(act: int, briefs: Array, npc: String) -> Array:
	if briefs.size()!=12 or NPC.get_character(npc).is_empty() or act not in range(5): return []
	var hub := "hub/act-"+str(act)
	var result := []
	for i in STOPS.size():
		var stop: PackedStringArray=STOPS[i].split("/")
		var zone: String=hub if stop[0]=="hub" else stop[0]+str(act)
		var kind := "inspect"
		var target := ""
		var extra := ""
		if zone==hub:
			kind="brief" if i==0 else "report"
			target=npc if i==0 else "tablon"
		elif i==10:
			kind="guardian"
			target=Campaign.BOSSES[act]
			if Adventure.Adapter.Plans.Ecology.guardian(zone).get("creatureId")!=target: return []
		else:
			target="site/%s/%s"%[zone,stop[1]]
			if Sites.get_site(target).get("zoneId")!=zone: return []
			if DETOURS.has(i):
				extra="site/%s/%s"%[zone,DETOURS[i]]
				if Sites.get_site(extra).get("zoneId")!=zone: return []
		var id := "chapter/%d/%02d"%[act,i]
		var prior := "" if act==0 and i==0 else ("chapter/%d/11"%(act-1) if i==0 else "chapter/%d/%02d"%[act,i-1])
		result.append({"id":id,"act":act,"step":i,"kind":kind,"zone":zone,"target":target,"detour":extra,
			"minLevel":Travel._meta(zone).minLevel,"brief":briefs[i],"requires":prior,"hub":hub})
	return result

# An optional local stop cannot replace the required target. No task grant.
static func plan(task: Dictionary, seed: int, level: int, access: Array, targets: Array, via: bool=false) -> Dictionary:
	if task.is_empty() or task.target not in targets or level<task.minLevel: return {}
	if via and (task.detour=="" or task.detour not in targets): return {}
	var out := Travel.route(task.hub,task.zone,seed,level,access)
	var back := Travel.route(task.zone,task.hub,seed,level,access)
	if out.is_empty() or back.is_empty(): return {}
	var stops := [task.target]
	if via: stops.push_front(task.detour)
	return {"id":task.id,"out":out.nodes,"contacts":stops,"back":back.nodes,"runtimeEnabled":false}
