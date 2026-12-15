extends RefCounted
## Versioned regional journey DTO. Validation constructs no scene nodes,
## grants no rewards and writes no files. A complete checkpoint must bind
## this DTO to the same character, session and activity receipts.
const Rules=preload("res://scripts/activities/activity_rules.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Hubs=preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Adapter=preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const HubProjection=preload("res://scripts/integration/world_v2_hub_projection.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
const FORMAT:="edran-v2-journey-1"
const KEYS:=["current","seed","level","difficulty","combatDifficulty","revision","contexts","accessible","visits"]
const SURVIVOR_KEYS:=["hp","maxHp","shield","shieldMax","phase","pulse","position"]
const MAX_REGIONS:=35
const MAX_ZONES:=40

static func encode(state:Dictionary,battle)->Dictionary:
	if not Rules.shape(state,KEYS) or not state.visits is Dictionary or state.visits.size()>MAX_ZONES:return {}
	var payload:=state.duplicate(true)
	for zone in payload.visits:
		var visit=payload.visits[zone]
		if not Rules.shape(visit,["defeated","survivors"]) or not visit.survivors is Dictionary or visit.survivors.size()>Adapter.MAX_MEMBERS:return {}
		for id in visit.survivors:
			var row=visit.survivors[id]
			if not Rules.shape(row,SURVIVOR_KEYS) or not row.position is Vector3 or not row.position.is_finite():return {}
			var pos:Vector3=row.position
			row.position=[pos.x,pos.y,pos.z]
	payload["schema"]=FORMAT
	return payload if not decode(payload,battle).is_empty() else {}

static func decode(payload:Dictionary,battle)->Dictionary:
	if not Rules.shape(payload,KEYS+["schema"]) or payload.schema!=FORMAT or battle==null or not battle.ready():return {}
	if not payload.current is String or not Rules.integer(payload.seed,0,Rules.MAX_SEED,true) or not Rules.integer(payload.level,1,70,true) or not Rules.integer(payload.difficulty,0,3,true) or not Rules.integer(payload.combatDifficulty,0,23,true) or not Rules.integer(payload.revision,0,Rules.MAX_SAFE,true):return {}
	var seed:=int(payload.seed)
	var level:=int(payload.level)
	var difficulty:=int(payload.difficulty)
	var combat:=int(payload.combatDifficulty)
	if combat>3 and (level!=70 or difficulty!=3):return {}
	if not payload.contexts is Dictionary or payload.contexts.size()>MAX_REGIONS or not payload.accessible is Array or payload.accessible.size()>MAX_ZONES or not payload.visits is Dictionary or payload.visits.size()>MAX_ZONES:return {}
	var contexts:Dictionary={}
	var allowed:Dictionary={}
	for region in World.list_regions():
		var id:String=region.id
		var meta:=Regions.get_region(id)
		if meta.is_empty():return {}
		if level<int(meta.minLevel):continue
		var c=payload.contexts.get(id)
		if not Rules.shape(c,["level","difficultyIndex"]) or not Rules.integer(c.level,int(meta.minLevel),mini(level,int(meta.maxLevel)),true) or not Rules.integer(c.difficultyIndex,difficulty,difficulty,true):return {}
		contexts[id]={"level":int(c.level),"difficultyIndex":difficulty}
		allowed[id]=true
	if contexts.size()!=payload.contexts.size():return {}
	for hub in World.list_hubs():
		if allowed.has(hub.entryZone):allowed[hub.id]=true
	if payload.accessible.size()!=allowed.size():return {}
	var seen:Dictionary={}
	for id in payload.accessible:
		if not id is String or not allowed.has(id) or seen.has(id):return {}
		seen[id]=true
	if not allowed.has(payload.current) or not payload.visits.has(payload.current) or int(payload.revision)<payload.visits.size()-1:return {}
	var visits:Dictionary={}
	for zone in payload.visits:
		if not zone is String or not allowed.has(zone):return {}
		var row=payload.visits[zone]
		if not Rules.shape(row,["defeated","survivors"]) or not row.defeated is Array or not row.survivors is Dictionary or row.defeated.size()+row.survivors.size()>Adapter.MAX_MEMBERS:return {}
		if not World.get_hub(zone).is_empty():
			if not row.defeated.is_empty() or not row.survivors.is_empty():return {}
			var hub_projection:=HubProjection.project(Hubs.generate_hub(zone,seed))
			if not hub_projection.get("ok",false):return {}
			visits[zone]={"defeated":[],"survivors":{}}
			continue
		# Regenerate the frozen map, never trust saved tile or member data.
		var projection:=Adapter.project(Fixture.layout(zone,seed,contexts[zone].level,difficulty),"")
		if not projection.get("ok",false):return {}
		var visit:=_visit(row,projection,battle,combat)
		if visit.is_empty():return {}
		visits[zone]=visit
	return {"current":payload.current,"seed":seed,"level":level,"difficulty":difficulty,"combatDifficulty":combat,
		"revision":int(payload.revision),"contexts":contexts,"accessible":payload.accessible.duplicate(),"visits":visits}

static func _visit(row:Dictionary,p:Dictionary,battle,combat:int)->Dictionary:
	var members:Dictionary={}
	for member in p.members:members[member.id]=member
	var dead:Dictionary={}
	for id in row.defeated:
		if not id is String or not members.has(id) or dead.has(id):return {}
		dead[id]=true
	var survivors:Dictionary={}
	var profiles:Dictionary={}
	for id in row.survivors:
		if not id is String or not members.has(id) or dead.has(id):return {}
		var saved=_survivor(row.survivors[id],p)
		if saved.is_empty():return {}
		var kind:String=members[id].archetype
		if not profiles.has(kind):
			var profile:Dictionary=battle.encounter(p.layout.level,combat,kind)
			if profile.is_empty() or profile.get("level")!=p.layout.level or profile.get("difficultyIndex")!=combat or profile.get("archetype")!=kind:return {}
			profiles[kind]=profile
		if not Population.validate_survivor_profile(saved,id,kind,p.creatures[id],profiles[kind]):return {}
		survivors[id]=saved
	return {"defeated":row.defeated.duplicate(),"survivors":survivors}

static func _survivor(raw:Variant,p:Dictionary)->Dictionary:
	if not Rules.shape(raw,SURVIVOR_KEYS) or not raw.pulse is bool or not raw.position is Array or raw.position.size()!=3:return {}
	var out:Dictionary={}
	for key in ["hp","maxHp","shield","shieldMax","phase"]:
		if not Rules.integer(raw[key],0,Rules.MAX_SAFE,true):return {}
		out[key]=int(raw[key])
	for n in raw.position:
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(n)) or absf(float(n))>1000000.0:return {}
	var pos:=Vector3(raw.position[0],raw.position[1],raw.position[2])
	var origin:=Vector3(p.origin.x,p.origin.y,p.origin.z)
	var local:=pos-origin
	var cell:=Vector2i(floori(local.x/float(p.tileSize)),floori(local.z/float(p.tileSize)))
	if absf(pos.y)>2.0 or cell.x<0 or cell.y<0 or cell.x>=p.layout.width or cell.y>=p.layout.height or p.layout.tiles[cell.y][cell.x]!=0:return {}
	out["pulse"]=raw.pulse
	out["position"]=pos
	return out
