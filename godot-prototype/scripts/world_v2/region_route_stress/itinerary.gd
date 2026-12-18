extends RefCounted
const Waypoint = preload("res://scripts/world_v2/waypoint_route_acceptance/waypoint_acceptance.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")

static func compare(hub: String, target: String, seed: int, level: int, access: Array, contexts: Dictionary) -> Dictionary:
	if World.get_hub(hub).is_empty() or World.get_region(target).is_empty() or not Travel._valid_access(access):
		return {}
	var ideal := World.route(hub,target,seed)
	var out := Travel.route(hub,target,seed,level,access)
	var back := Travel.route(target,hub,seed,level,access)
	var report := {"seed":seed,"level":level,"hub":hub,"target":target,"optimal":ideal,
		"outbound":out.get("nodes",[]),"return":back.get("nodes",[]),"issues":[],"legs":[],"travelAllowed":false}
	if out.is_empty() or back.is_empty():
		var reason := "access"
		for id in ideal:
			if Travel._meta(id).get("minLevel",1)>level:
				reason="level"
				break
		report.issues.append({"reason":reason,"zoneId":target})
		return report
	var paths := {}
	for leg in out.legs+back.legs:
		for id in [leg.from,leg.to]:
			if paths.has(id): continue
			var result := Waypoint.project(id,seed,level,contexts,access,[],[])
			paths[id]={}
			if not result.ok:
				var m := Travel._layout(id,seed,contexts)
				var terrain := not m.is_empty()
				if terrain:
					var stone := Vector2i(m.waypoint.x,m.waypoint.y)
					for p in m.gates+[m.entrance]:
						if Waypoint.Secret._path(m,stone,Vector2i(p.x,p.y),{}).is_empty():
							terrain=false
							break
				report.issues.append({"reason":result.reason,"zoneId":id,"clearWithoutMembers":terrain})
				continue
			for route in result.gatePaths:
				paths[id][route.gateId]=route
		var a: Dictionary=paths[leg.from].get(leg.id,{})
		var b: Dictionary=paths[leg.to].get(leg.returnGateId,{})
		if a.is_empty() or b.is_empty() or a.toZone!=leg.to or b.toZone!=leg.from:
			report.issues.append({"reason":"unverified_gate","gateId":leg.id})
			continue
		report.legs.append({"gateId":leg.id,"reverse":leg.returnGateId,"departure":a.toGate.back(),
			"arrival":b.fromGate.front(),"stepsViaStones":a.toGate.size()+b.fromGate.size()-2})
	return report
