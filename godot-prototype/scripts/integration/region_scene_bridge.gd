extends RefCounted
## Consumer of B's canonical generation/travel. One transient world per play session.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Content = preload("res://scripts/encounter_core/encounter_content.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Travel = preload("res://scripts/world_core/world_travel.gd")
const Population = preload("res://scripts/integration/region_population.gd")
const Summons=preload("res://scripts/integration/region_summon_ledger.gd")
var summons=Summons.new()
var travel = Travel.new()
var seed: int
var difficulty: int
var party_level:=0
var party_size:=1
# A visitor regenerates previously explored regions with the original parameters.
var visit_layouts:Dictionary={}
var _prepared: Dictionary = {}
var _defeated: Dictionary = {}
var _explored: Dictionary = {}
var _configured := false
var _admin_travel := false
var _admin_unlock := false
var _admin_all_stops := false

func enable_admin(unlock: bool, all_stops: bool = false) -> void:
	_admin_travel = true
	_admin_unlock = unlock
	_admin_all_stops = all_stops
	travel.enable_admin_travel()

func can_enter(destination: String, player_level: int, settlement_jump: bool = false) -> bool:
	var override_access := _admin_unlock or (settlement_jump and _admin_all_stops)
	return eligible(destination,player_level) or (override_access and player_level>=1 and player_level<=70 and not Catalog.get_region(destination).is_empty())
var campaign # optional, actual campaign authority owned by Arena
var _sites_found: Dictionary = {}
var _site_results: Dictionary = {}
var _blessing_used:Dictionary={}
var _boss_reinforced:Dictionary={}
var _random_event_started:Dictionary={}
var _random_event_finished:Dictionary={}
var _treasures:Dictionary={}
var _treasure_pieces:Dictionary={}
var _treasure_claimed:Dictionary={}
const Sites = preload("res://scripts/open_world_content/catalog.gd")

func configure(id: String, world_seed: int, difficulty_index: int) -> bool:
	if _configured or world_seed < 0 or world_seed > 4294967295 or difficulty_index not in [0,1,2,3]: return false
	if not travel.configure(id): return false
	seed = world_seed
	difficulty = difficulty_index
	_configured = true
	return true

func zone() -> String:
	return travel.snapshot().get("currentZone","")

func park_at_refuge() -> void:
	# Gate travel has already committed. H and the transit stone bypass the gate.
	if zone()=="town": return
	var quote: Dictionary = travel.quote_travel("town","waypoint","visit:%d" % (travel.snapshot().revision+1))
	if not quote.is_empty() and travel.commit_travel(quote): return
	# Defeat in a side area has no legal gate to town. Start a fresh route,
	# retaining the world ledgers and invalidating quotes from the old route.
	var route := Travel.new()
	if route.configure("world:"+Crypto.new().generate_random_bytes(16).hex_encode()):
		travel = route
		if _admin_travel: travel.enable_admin_travel()

func visited() -> Array:
	return ["town"]+_prepared.keys()

func _unavailable(layout: Dictionary) -> Array:
	var ids := []
	for spawn in layout.spawns:
		if defeated(spawn.id): ids.append(spawn.id)
	return ids

static func eligible(destination: String, player_level: int) -> bool:
	if destination == "town": return player_level >= 1
	var meta := Catalog.get_region(destination)
	return not meta.is_empty() and player_level >= meta.minLevel and player_level <= 70

func prepare(destination: String, player_level: int, battle, admin_jump: bool = false, settlement_jump: bool = false) -> Dictionary:
	var mode := "settlement" if settlement_jump else ("admin" if admin_jump else "gate")
	if not _configured or (admin_jump and not _admin_travel) or not can_enter(destination,player_level,settlement_jump) or not travel.can_travel(destination,mode) or not battle.ready(): return {}
	var quote: Dictionary = travel.quote_travel(destination,mode,"visit:%d" % (travel.snapshot().revision+1))
	if quote.is_empty(): return {}
	if destination == "town": return {"quote":quote}
	var data: Dictionary = _prepared.get(destination,{})
	var promoted: Array[String] = []
	if data.is_empty():
		var meta := Catalog.get_region(destination)
		var frozen: Dictionary = campaign.elites.frozen(destination) if campaign != null else {}
		if visit_layouts.has(destination):frozen=visit_layouts[destination]
		var layout := Generator.generate(destination,seed if frozen.is_empty() else frozen.seed,clampi(party_level if party_level>0 else player_level,meta.minLevel,meta.maxLevel) if frozen.is_empty() else frozen.level,difficulty if frozen.is_empty() else frozen.difficultyIndex)
		if not Validator.validate(layout): return {}
		var content := Content.compose(layout)
		if content.is_empty() or content.size() != layout.spawns.size(): return {}
		var creatures := {}
		for entry in content: creatures[entry.spawnId] = entry
		var profiles := {}
		var members := Population.compose(layout)
		var pools := {}
		var cursors := {}
		for spawn in members:
			if spawn.id != spawn.baseId:
				var companion := companion_content(layout,spawn,pools,cursors,creatures.get(spawn.baseId,{}))
				if companion.is_empty() and spawn.has("eventId"):
					spawn.archetype="normal"
					companion=companion_content(layout,spawn,pools,cursors,creatures.get(spawn.baseId,{}))
				if companion.is_empty(): return {}
				creatures[spawn.id] = companion
			var profile: Dictionary = battle.encounter(spawn.level,layout.difficultyIndex,spawn.archetype)
			if profile.is_empty(): return {}
			if spawn.get("eventKind","")=="wandering_boss":
				# Keep the canonical encounter profile; the event modifier is separate.
				creatures[spawn.id]["wanderingBoss"]=true
			profiles[spawn.id] = profile
		_reinforce(members,profiles,creatures,maxi(party_size,visit_layouts.get(destination,{}).get("count",1)))
		data = {"layout":layout,"profiles":profiles,"creatures":creatures,"members":members}
	# A quest can become active after visiting this zone. Promote only eligible
	# living members and keep prepare() side-effect free until commit succeeds.
	if campaign!=null and campaign.current().get("id","")=="camp-0-elites" and data.get("eliteOffer",{}).is_empty():
		var offer: Dictionary = campaign.elites.offer(campaign,data.layout,_unavailable(data.layout))
		if offer.get("allowed",false):
			data = data.duplicate(true)
			for placement in offer.placements:
				var profile: Dictionary = battle.encounter(data.layout.level,data.layout.difficultyIndex,"élite")
				var row: Dictionary = campaign.elites.EliteCatalog.get_elite(destination,placement.creatureId)
				if profile.is_empty() or row.is_empty(): return {}
				for member in data.members:
					if member.id!=placement.baseSpawnId: continue
					promoted.append(member.id)
					member.archetype = "élite"
					member["campaignEliteId"] = placement.encounterId
					data.profiles[member.id] = profile
					data.creatures[member.id] = row.merged({"spawnId":member.id,"level":data.layout.level})
			data["eliteOffer"] = offer
	if admin_jump or settlement_jump:
		return {"quote":quote,"promoted":promoted,"layout":data.layout.duplicate(true),"profiles":data.profiles.duplicate(true),"creatures":data.creatures.duplicate(true),"members":data.members.duplicate(true),"arrival":data.layout.entrance.duplicate(true),"eliteOffer":data.get("eliteOffer",{}).duplicate(true)}
	var return_id: String = World.get_gate(zone(),destination).returnGateId
	for gate in data.layout.gates:
		if gate.gateId == return_id:
			return {"quote":quote,"promoted":promoted,"layout":data.layout.duplicate(true),"profiles":data.profiles.duplicate(true),"creatures":data.creatures.duplicate(true),"members":data.members.duplicate(true),"arrival":{"x":gate.x,"y":gate.y},"eliteOffer":data.get("eliteOffer",{}).duplicate(true)}
	return {}

# Extra packs use their own group key and the same canonical profiles.
# Keep event totals, quest proofs and the 32-actor spawn budget intact.
func expand_groups(count:int)->Array:
	party_size=count
	var pending:Array=[]
	for key in _prepared:
		var data:Dictionary=_prepared[key]
		data["group_count"]=maxi(data.get("group_count",1),count)
		var before:int=data.members.size()
		_reinforce(data.members,data.profiles,data.creatures,count)
		if key==zone():pending=data.members.slice(before)
	return pending

func _reinforce(members:Array,profiles:Dictionary,creatures:Dictionary,count:int)->void:
	if count<=1:return
	var index:=0
	var extra:Array[Dictionary]=[]
	for spawn in members:
		if "/roam/" not in spawn.id or spawn.get("reinforcement",false) or spawn.has("eventId") or spawn.archetype!="normal":continue
		index+=1
		if index%4>=count-1:continue
		var row:Dictionary=spawn.duplicate(true)
		row.id=spawn.id.get_base_dir()+"p/"+spawn.id.get_file()
		if profiles.has(row.id):continue
		row["reinforcement"]=true
		row.offsetX=float(row.offsetX)*.62+.28
		row.offsetZ=float(row.offsetZ)*.62-.28
		profiles[row.id]=profiles[spawn.id].duplicate(true)
		creatures[row.id]=creatures[spawn.id].duplicate(true)
		creatures[row.id].spawnId=row.id
		extra.append(row)
	members.append_array(extra)

func commit(preparation: Dictionary, player_level: int, battle) -> bool:
	# Verify the entire prepared transition against current authoritative state.
	if not preparation.has("quote") or not preparation.quote is Dictionary or not preparation.quote.get("toZone") is String: return false
	var destination: String = preparation.quote.toZone
	var expected := prepare(destination,player_level,battle,preparation.quote.get("mode")=="admin",preparation.quote.get("mode")=="settlement")
	if expected.is_empty() or preparation != expected: return false
	var bound := {}
	if destination!="town" and _prepared.get(destination,{}).get("eliteOffer",{}).is_empty() and not expected.eliteOffer.is_empty():
		if campaign == null: return false
		bound = campaign.elites.binding_candidate(campaign,expected.layout,expected.eliteOffer,_unavailable(expected.layout))
		if bound.is_empty(): return false
	if not travel.commit_travel(expected.quote): return false
	if not bound.is_empty(): campaign.elites.bindings = bound.bindings
	if destination!="town" and (not _prepared.has(destination) or not bound.is_empty()):
		_prepared[destination] = {"group_count":maxi(party_size,visit_layouts.get(destination,{}).get("count",1)),"layout":expected.layout.duplicate(true),"profiles":expected.profiles.duplicate(true),"creatures":expected.creatures.duplicate(true),"members":expected.members.duplicate(true),"eliteOffer":expected.get("eliteOffer",{}).duplicate(true)}
	return true

func defeated(spawn_id: String) -> bool:
	return _defeated.has(spawn_id)

func record_defeat(spawn_id: String) -> bool:
	if not _prepared.has(zone()) or _defeated.has(spawn_id): return false
	for spawn in _prepared[zone()].members:
		if spawn.id == spawn_id:
			_defeated[spawn_id] = true
			return true
	return false

## Local fog of war: reveal nearby cells along unobstructed rays. Expedition only.
func exploration() -> Dictionary:
	return _explored.get(zone(),{}).duplicate()

func reveal(cell: Vector2i) -> bool:
	var current := zone()
	if not _prepared.has(current): return false
	var layout: Dictionary = _prepared[current].layout
	if not _inside(layout,cell) or layout.tiles[cell.y][cell.x] != 0: return false
	if not _explored.has(current): _explored[current] = {}
	var known: Dictionary = _explored[current]
	var changed := false
	var radius := 3
	for dy in range(-radius,radius+1):
		for dx in range(-radius,radius+1):
			var end := cell+Vector2i(dx,dy)
			if dx*dx+dy*dy > radius*radius or not _inside(layout,end): continue
			var steps := maxi(absi(dx),absi(dy))
			for i in range(1,steps+1):
				var point := Vector2i(roundi(cell.x+float(dx)*i/steps),roundi(cell.y+float(dy)*i/steps))
				if not known.has(point):
					known[point] = true
					changed = true
				if layout.tiles[point.y][point.x] != 0: break
	if not known.has(cell):
		known[cell] = true
		changed = true
	return changed

static func _inside(layout: Dictionary, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < layout.width and cell.y < layout.height


## Discoveries and outcomes are expedition-local, never profile currency.
func discover_site(id: String) -> bool:
	var site := Sites.get_site(id)
	if site.is_empty() or site.zoneId != zone() or _sites_found.has(id): return false
	_sites_found[id] = true
	return true

func discovered_sites() -> Dictionary:
	return _sites_found.duplicate()

# Blessing and event receipts are independent: activating a healing fountain
# must not complete the shelter rescue, nor consume a hidden-site investigation.
func blessing_claimed(id:String)->bool:
	return _blessing_used.has(id)

func claim_blessing(id:String)->bool:
	var site:=Sites.get_site(id)
	if site.is_empty() or site.zoneId!=zone() or site.kind not in ["shelter","secret"] or _blessing_used.has(id):return false
	_blessing_used[id]=true
	discover_site(id)
	return true

func site_result(id: String) -> String:
	return _site_results.get(id,"")

func finish_site(id: String, status: String) -> bool:
	if not _sites_found.has(id) or Sites.get_site(id).get("zoneId","") != zone() or _site_results.has(id) or status not in ["success","failure"]: return false
	_site_results[id] = status
	return true

## Members share a coherent faction; allowed regional roster only.
## Canonical boss/elite identity is unchanged. No arbitrary biome-wide mixing.
const FACTIONS=[
	["goblin","ogre","archer","cultist","mage"],
	["wolf","wolfdark","frostwolf"],
	["spider","scorp"],
	["skeleton","archerS","ghoul","ghost","wraith","knight"],
	["imp","lavaImp"],
	["treant","golem"],
	["bat"],
	["slime"]
]
static func faction(id:String)->int:
	var key:=id.get_slice("-",1)
	for i in range(FACTIONS.size()):
		if key in FACTIONS[i]:return i
	return -1

static func companion_content(layout: Dictionary,member: Dictionary,pools: Dictionary,cursors: Dictionary,anchor:Dictionary={}) -> Dictionary:
	var archetype: String = member.archetype
	var group:=faction(str(anchor.get("creatureId","")))
	var key:="%s/%d"%[archetype,group]
	if not pools.has(key):
		var pool:=Creatures.list_for_zone(layout.zoneId,archetype)
		var coherent:Array[Dictionary]=[]
		for row in pool:
			if group<0 or faction(row.id)==group:coherent.append(row)
		# If no matching role is legal, repeat anchor species only when legal.
		# Caller selects a compatible profile for roaming members before this.
		if coherent.is_empty():return {}
		pools[key]=coherent
		cursors[key]=int(layout.seed)%coherent.size()
	var candidates:Array=pools[key]
	var index:int=cursors[key]
	var row:Dictionary=candidates[index%candidates.size()]
	cursors[key]=index+1
	return {"spawnId":member.id,"creatureId":row.id,"role":row.role,"modelKey":row.modelKey,"patternId":row.patternId,"tint":row.tint,"archetype":archetype,"level":member.level}

# Only Arena can supply a living owner from the current scene. Register the
# new member in the same expedition ledger before spawning a node.
func register_summon(owner_id:String,slot:int,cell:Vector2i,battle)->Dictionary:
	var current:=zone()
	var data:Dictionary=_prepared.get(current,{})
	if data.is_empty() or defeated(owner_id) or not data.creatures.has(owner_id) or not data.profiles.has(owner_id):return {}
	var owner:Dictionary=data.creatures[owner_id]
	if not Summons.eligible(owner_id,str(owner.creatureId)) or owner.archetype=="jefe":return {}
	var id:=summons.next_id(current,owner_id,slot)
	if id.is_empty() or data.creatures.has(id) or not _inside(data.layout,cell) or data.layout.tiles[cell.y][cell.x]!=0:return {}
	for row in data.layout.gates+data.layout.props+[data.layout.entrance]:
		if Vector2i(row.x,row.y)==cell:return {}
	var pool:Array[Dictionary]=[]
	for row in Creatures.list_for_zone(current,"normal"):
		if row.role!="support" and faction(row.id)==faction(str(owner.creatureId)):pool.append(row)
	if pool.is_empty():return {}
	var creature:Dictionary=pool[posmod(id.hash(),pool.size())]
	var level:int=data.profiles[owner_id].level
	var profile:Dictionary=battle.encounter(level,data.layout.difficultyIndex,"normal")
	if profile.is_empty():return {}
	var angle:=TAU*float(slot)/3.0
	var member:Dictionary={"id":id,"baseId":id,"archetype":"normal","level":level,"x":cell.x,"y":cell.y,"offsetX":cos(angle)*1.4,"offsetZ":sin(angle)*1.4,"summonedBy":owner_id}
	var content:Dictionary={"spawnId":id,"creatureId":creature.id,"role":creature.role,"modelKey":creature.modelKey,"patternId":creature.patternId,"tint":creature.tint,"archetype":"normal","level":level}
	if not summons.commit(current,owner_id,slot,id):return {}
	data.members.append(member)
	data.profiles[id]=profile
	data.creatures[id]=content
	return {"spawn":member,"profile":profile,"creature":content}

func start_random_event(event_id:String)->bool:
	if _random_event_started.has(event_id) or not _prepared.has(zone()):return false
	for row in _prepared[zone()].members:
		if row.get("eventId","")==event_id and not defeated(row.id):
			_random_event_started[event_id]=true
			return true
	return false

func complete_random_event(spawn_id:String)->String:
	if not _prepared.has(zone()) or not defeated(spawn_id):return ""
	var members:Array=_prepared[zone()].members
	var event_id:=""
	for row in members:
		if row.id==spawn_id:
			event_id=str(row.get("eventId",""))
			break
	if event_id.is_empty() or not _random_event_started.has(event_id) or _random_event_finished.has(event_id):return ""
	for row in members:
		if row.get("eventId","")==event_id and not defeated(row.id):return ""
	_random_event_finished[event_id]=true
	return event_id

# Treasure identity and pending piece survive regional travel within an expedition.
func register_treasure(id:String,spec:Dictionary)->bool:
	if id.is_empty() or spec.get("zone","")!=zone() or spec.get("kind","") not in ["guarded_chest","buried","wandering_merchant"]:return false
	if _treasures.has(id):return _treasures[id]==spec
	_treasures[id]=spec.duplicate(true)
	return true

func treasure_available(id:String)->bool:
	if not _treasures.has(id) or _treasures[id].zone!=zone() or _treasure_claimed.has(id):return false
	return _treasures[id].kind in ["buried","wandering_merchant"] or _random_event_finished.has(_treasures[id].eventId)

func treasure_claimed(id:String)->bool:return _treasure_claimed.has(id)

func treasure_payload(id:String,provider:Callable)->Dictionary:
	if not treasure_available(id) or not provider.is_valid():return {}
	if not _treasure_pieces.has(id):
		var piece:Dictionary=provider.call()
		if piece.is_empty():return {}
		_treasure_pieces[id]=piece.duplicate(true)
	return _treasure_pieces[id].duplicate(true)

func claim_treasure(id:String)->bool:
	if not treasure_available(id) or not _treasure_pieces.has(id):return false
	_treasure_claimed[id]=true
	_treasure_pieces.erase(id)
	return true

# Four normal regional companions, once per guardian/expedition. Register all
# members before scene creation, preserving ordinary defeat receipts and travel.
func boss_reinforced(id:String)->bool:return _boss_reinforced.has(id)

func register_boss_reinforcements(owner_id:String,cells:Array[Vector2i],battle)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var current:=zone()
	var data:Dictionary=_prepared.get(current,{})
	if data.is_empty() or defeated(owner_id) or boss_reinforced(owner_id) or cells.size()!=4:return out
	if not data.profiles.has(owner_id) or data.profiles[owner_id].archetype!="jefe":return out
	var seen:Dictionary={}
	for cell in cells:
		if seen.has(cell) or not _inside(data.layout,cell) or data.layout.tiles[cell.y][cell.x]!=0:return []
		for row in data.layout.gates+data.layout.props+[data.layout.entrance]:
			if Vector2i(row.x,row.y)==cell:return []
		seen[cell]=true
	var pool:=Creatures.list_for_zone(current,"normal")
	if pool.is_empty():return out
	var level:int=data.profiles[owner_id].level
	var profile:Dictionary=battle.encounter(level,data.layout.difficultyIndex,"normal")
	if profile.is_empty():return out
	for i in range(4):
		var id:="summon/%s/guardian/%s/%d"%[current,owner_id.sha256_text().substr(0,16),i]
		if data.creatures.has(id):return []
		var row:Dictionary=pool[posmod(id.hash(),pool.size())]
		var member:Dictionary={"id":id,"baseId":id,"archetype":"normal","level":level,"x":cells[i].x,"y":cells[i].y,"offsetX":0.0,"offsetZ":0.0,"summonedBy":owner_id}
		var content:Dictionary={"spawnId":id,"creatureId":row.id,"role":row.role,"modelKey":row.modelKey,"patternId":row.patternId,"tint":row.tint,"archetype":"normal","level":level}
		out.append({"spawn":member,"profile":profile.duplicate(true),"creature":content})
	for row in out:
		data.members.append(row.spawn)
		data.profiles[row.spawn.id]=row.profile
		data.creatures[row.spawn.id]=row.creature
	_boss_reinforced[owner_id]=true
	return out
