extends RefCounted
const Content = preload("res://scripts/quest_content_v2/acts_ii_v/act_content.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Chains = preload("res://scripts/world_v2/event_chains/event_chains.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

## A owns eligibility/quest state; only confirmed accessible sites are resolved.
## Canonical NPC stays legacy i2. Route ends at candidate hub; no hybrid leg.
static func project(quest_id: String,seed: int,level: int,difficulty: int,accessible: Array,site_ids: Array,completed_campaign: Array)->Dictionary:
	var q:=Content.get_quest(quest_id)
	if q.is_empty() or not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,q.act*14+1,(q.act+1)*14) or not Rules.integer(difficulty,0,3) or site_ids.size()>420 or completed_campaign.size()>64:
		return {}
	for req in q.campaignPrerequisites:
		if req not in completed_campaign:
			return {}
	var hub: String="hub/act-"+str(q.act)
	var outbound:=Travel.route(hub,q.zoneId,seed,level,accessible)
	var inbound:=Travel.route(q.zoneId,hub,seed,level,accessible)
	if outbound.is_empty() or inbound.is_empty():
		return {}
	var m:=Fixture.layout(q.zoneId,seed,level,difficulty)
	if m.is_empty() or not Fixture.audit(m).get("valid",false):
		return {}
	var entry: Dictionary={}
	if outbound.nodes.size()<2 or inbound.nodes.size()<2:
		return {}
	var incoming:=World.gate(q.zoneId,outbound.nodes[outbound.nodes.size()-2])
	var outgoing:=World.gate(q.zoneId,inbound.nodes[1])
	var exit: Dictionary={}
	for g in m.gates:
		if g.gateId==incoming.get("id",""):
			entry={"x":g.x,"y":g.y}
		if g.gateId==outgoing.get("id",""):
			exit={"x":g.x,"y":g.y}
	if entry.is_empty() or exit.is_empty():
		return {}
	var steps: Array[Dictionary]=[]
	var current:=Vector2i(entry.x,entry.y)
	for s in q.steps:
		if s.kind=="inspect":
			var site:=Sites.get_site(s.targetId)
			if s.targetId not in site_ids or site.get("zoneId","")!=q.zoneId or site.kind=="secret":
				return {}
			var point: Dictionary={}
			for p in m.sites:
				if p.siteId==s.targetId:
					point={"x":p.x,"y":p.y}
			if point.is_empty():
				return {}
			var route:=Secret._path(m,current,Vector2i(point.x,point.y),{})
			if route.is_empty():
				return {}
			steps.append({"id":s.id,"kind":s.kind,"targetId":s.targetId,"zoneId":s.zoneId,"count":s.count,"cell":point,"path":route})
			current=Vector2i(point.x,point.y)
		elif s.kind=="npc":
			var npc:=Campaign.npc(s.targetId)
			if npc.is_empty() or npc.zoneId!=s.zoneId:
				return {}
			steps.append({"id":s.id,"kind":"npc","targetId":s.targetId,"legacyZoneId":s.zoneId,"count":s.count,"candidateHubId":hub,"requiresServiceBinding":true,"locationResolved":false})
		else:
			return {}
	var return_path:=Secret._path(m,current,Vector2i(exit.x,exit.y),{})
	if return_path.is_empty():
		return {}
	var activities:=Content.activity_references(q.id,seed,level,difficulty)
	var confirmed_refs: Array[Dictionary]=[]
	for a in activities:
		if a.siteId in site_ids:
			confirmed_refs.append({"id":a.id,"siteId":a.siteId,"capability":a.capability})
	return {"questId":q.id,"actIndex":q.act,"zoneId":q.zoneId,"outbound":outbound,"inbound":inbound,"steps":steps,"returnPath":return_path,"activityReferences":confirmed_refs,"reportNpcId":q.npcId,"reportRequiresHubServiceBinding":true,"requiresAuthority":true,"runtimeEnabled":false}
