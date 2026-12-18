extends RefCounted
## Read-only diagnostic for the pilot. Never accept, spend or start an activity.
const Routes = preload("res://scripts/world_v2/campaign_objective_routes/objective_routes.gd")
const Catalog = preload("res://scripts/activities/activity_catalog.gd")

static func campaign(quest_id: String, access: Dictionary, seed: int, sites: Array, completed: Array) -> Dictionary:
	var q := Routes.Content.get_quest(quest_id)
	if q.is_empty(): return {"reason":"unknown_quest"}
	var ctx: Dictionary=access.regions.get(q.zoneId,{})
	if ctx.is_empty() or q.zoneId not in access.accessible: return {"reason":"region"}
	for id in q.campaignPrerequisites:
		if id not in completed: return {"reason":"prerequisite","missing":id}
	for step in q.steps:
		if step.kind=="inspect" and step.targetId not in sites:
			return {"reason":"site","missing":step.targetId}
	var route := Routes.project(quest_id,seed,ctx.level,ctx.difficultyIndex,access.accessible,sites,completed)
	if route.is_empty(): return {"reason":"route"}
	return {"reason":"npc_binding" if route.reportRequiresHubServiceBinding else "route_only",
		"route":route,"startAllowed":false}

static func _rift(scene, extreme: bool) -> String:
	if not scene._hub_contracts_available(): return "hub"
	if scene._busy(scene._actor): return "busy"
	var serial: int=scene._rift_serial+1
	var level: int=scene._actor.progression.snapshot().level
	var difficulty: int=scene._journey.combat_difficulty()
	var ctx := {"activityType":"extreme_rift" if extreme else "rift","cls":scene._actor.character_class,
		"level":level,"difficultyIndex":difficulty,"unlockedTorment":maxi(0,difficulty-3),"highestRift":0,
		"tier":1 if extreme else 0,"stones":scene._rift_stones,"seed":(int(scene._view.context().seed)^0xF100^serial)&0xffffffff,
		"runId":"pilot-rift/"+str(serial)}
	if not Catalog.entry_quote(ctx).is_empty(): return "quote"
	if extreme:
		if level<Catalog.get_type("extreme_rift").minLevel: return "level"
		if difficulty<3: return "difficulty"
		if ctx.stones<1: return "stone"
	return "invalid_context"

static func inspect(scene, quests: Array, sites: Array, completed: Array) -> Dictionary:
	if not is_instance_valid(scene) or not is_instance_valid(scene._journey) or not is_instance_valid(scene._view) or not is_instance_valid(scene._actor):
		return {}
	var zone: String=scene._journey.current()
	if scene._view.context().zoneId!=zone: return {}
	var access: Dictionary=scene._journey.access_snapshot()
	var reports := {}
	for id in quests:
		if not id is String or reports.has(id): return {}
		reports[id]=campaign(id,access,scene._view.context().seed,sites,completed)
	var board: Dictionary=scene._contracts.snapshot() if is_instance_valid(scene._contracts) else {}
	var contracts := {}
	for offer in board.get("offers",[]):
		if contracts.has(offer.id): return {}
		var reason := "board" if scene._hub_contracts_available() else "hub"
		if offer.id in board.claimed: reason="claimed"
		elif board.active.any(func(row): return row.id==offer.id): reason="active"
		elif board.active.size()>=5: reason="capacity"
		contracts[offer.id]={"reason":reason,"kind":offer.kind,"target":offer.target}
	var site: Dictionary=scene._entrance_site()
	var dungeon := {"reason":"no_entrance"}
	if not site.is_empty():
		var reason := "near" if not scene._near_dungeon().is_empty() else "distance"
		if scene._busy(scene._actor) or is_instance_valid(scene._dungeon) or not is_instance_valid(scene._population):
			reason="busy"
		dungeon={"reason":reason,"siteId":site.siteId,"activityId":scene.DungeonPilot.activity_for_level(scene._view.context().level)}
	return {"zoneId":zone,"revision":scene._journey.revision(),"campaign":reports,"contracts":contracts,
		"dungeon":dungeon,"rift":_rift(scene,false),"extreme_rift":_rift(scene,true),"startAllowed":false}
