extends RefCounted
## Consumer of B's canonical generation/travel. A single transient expedition.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Content = preload("res://scripts/encounter_core/encounter_content.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Travel = preload("res://scripts/world_core/world_travel.gd")
const Population = preload("res://scripts/integration/region_population.gd")
var travel = Travel.new()
var seed: int
var difficulty: int
var _prepared: Dictionary = {}
var _defeated: Dictionary = {}
var _explored: Dictionary = {}
var _configured := false
var campaign # optional, actual campaign authority owned by Arena
var _sites_found: Dictionary = {}
var _site_results: Dictionary = {}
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

static func eligible(destination: String, player_level: int) -> bool:
	if destination == "town": return player_level >= 1
	var meta := Catalog.get_region(destination)
	return not meta.is_empty() and player_level >= meta.minLevel and player_level <= 70

func prepare(destination: String, player_level: int, battle) -> Dictionary:
	if not _configured or not eligible(destination,player_level) or not travel.can_travel(destination,"gate") or not battle.ready(): return {}
	var quote: Dictionary = travel.quote_travel(destination,"gate","visit:%d" % (travel.snapshot().revision+1))
	if quote.is_empty(): return {}
	if destination == "town": return {"quote":quote}
	var data: Dictionary = _prepared.get(destination,{})
	if data.is_empty():
		var meta := Catalog.get_region(destination)
		var frozen: Dictionary = campaign.elites.frozen(destination) if campaign != null else {}
		var layout := Generator.generate(destination,seed if frozen.is_empty() else frozen.seed,mini(player_level,meta.maxLevel) if frozen.is_empty() else frozen.level,difficulty if frozen.is_empty() else frozen.difficultyIndex)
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
				if companion.is_empty(): return {}
				creatures[spawn.id] = companion
			var profile: Dictionary = battle.encounter(spawn.level,layout.difficultyIndex,spawn.archetype)
			if profile.is_empty(): return {}
			profiles[spawn.id] = profile
		data = {"layout":layout,"profiles":profiles,"creatures":creatures,"members":members}
		if campaign != null and campaign.current().get("id","") == "camp-0-elites":
			var offer: Dictionary = campaign.elites.offer(campaign,layout)
			if offer.get("allowed",false):
				var valid := true
				for placement in offer.placements:
					var profile: Dictionary = battle.encounter(layout.level,layout.difficultyIndex,"élite")
					if profile.is_empty(): valid = false; break
					var row: Dictionary = campaign.elites.EliteCatalog.get_elite(layout.zoneId,placement.creatureId)
					if row.is_empty(): valid = false; break
					for member in members:
						if member.id != placement.baseSpawnId: continue
						member.archetype = "élite"
						member["campaignEliteId"] = placement.encounterId
						profiles[member.id] = profile
						creatures[member.id] = row.merged({"spawnId":member.id,"level":layout.level})
				if not valid: return {}
				data["eliteOffer"] = offer
	var return_id: String = World.get_gate(zone(),destination).returnGateId
	for gate in data.layout.gates:
		if gate.gateId == return_id:
			return {"quote":quote,"layout":data.layout.duplicate(true),"profiles":data.profiles.duplicate(true),"creatures":data.creatures.duplicate(true),"members":data.members.duplicate(true),"arrival":{"x":gate.x,"y":gate.y},"eliteOffer":data.get("eliteOffer",{}).duplicate(true)}
	return {}

func commit(preparation: Dictionary, player_level: int, battle) -> bool:
	# Verify the entire prepared transition against current authoritative state.
	if not preparation.has("quote") or not preparation.quote is Dictionary or not preparation.quote.get("toZone") is String: return false
	var destination: String = preparation.quote.toZone
	var expected := prepare(destination,player_level,battle)
	if expected.is_empty() or preparation != expected: return false
	var bound := {}
	if destination != "town" and not _prepared.has(destination) and not preparation.get("eliteOffer",{}).is_empty():
		if campaign == null: return false
		bound = campaign.elites.binding_candidate(campaign,expected.layout,expected.eliteOffer)
		if bound.is_empty(): return false
	if not travel.commit_travel(expected.quote): return false
	if not bound.is_empty(): campaign.elites.bindings = bound.bindings
	if destination != "town" and not _prepared.has(destination):
		_prepared[destination] = {"layout":expected.layout.duplicate(true),"profiles":expected.profiles.duplicate(true),"creatures":expected.creatures.duplicate(true),"members":expected.members.duplicate(true),"eliteOffer":expected.get("eliteOffer",{}).duplicate(true)}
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
