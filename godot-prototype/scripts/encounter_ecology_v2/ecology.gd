extends RefCounted
## Composición read-only para slots físicos ya reservados por A.
const Data = preload("res://scripts/encounter_ecology_v2/ecology_data.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner = preload("res://scripts/open_world_content/planner.gd")
const Waypoints = preload("res://scripts/waypoint_core/projection.gd")
const VERSION := "edran-encounter-ecology-2-candidate"

static func family(key: String) -> Dictionary:
	return Data.DATA.families.get(key, {}).duplicate(true)

static func list_families() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for key in Data.DATA.families:
		result.append(family(key))
	return result

static func variant(id: String) -> Dictionary:
	return Data.DATA.variants.get(id, {}).duplicate(true)

static func list_variants() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in Data.DATA.variants:
		result.append(variant(id))
	return result

static func guardian(zone_id: String) -> Dictionary:
	for row in Data.DATA.bosses:
		if row.zoneId == zone_id:
			return row.duplicate(true)
	return {}

# Igual que 048A: sólo campos pueden usar toda la unión de familias locales.
static func roster(zone_id: String, archetype: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var region := Regions.get_region(zone_id)
	if region.is_empty() or archetype == "jefe" or archetype not in region.enemyArchetypes:
		return result
	var rows := Creatures.list_for_zone(zone_id, archetype)
	if region.kind == "field":
		rows = Creatures.list_creatures()
	for row in rows:
		if row.biome != region.biome or archetype not in row.archetypes:
			continue
		var key: String = row.id.substr(region.biome.length()+1)
		var spec := variant("ecology/" + region.biome + "/" + key + "/local")
		if not spec.is_empty() and archetype in spec.archetypes:
			result.append(spec)
	result.sort_custom(func(a: Dictionary,b: Dictionary)->bool: return a.creatureId < b.creatureId)
	return result

static func _safe_id(id: String) -> bool:
	if id.is_empty() or id.length() > 128:
		return false
	for c in id:
		if not "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789:/_-".contains(c):
			return false
	return true

static func _hash(value: String) -> int:
	var h := 2166136261
	for b in value.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 4294967295
	return h

static func _keys(row: Variant, keys: Array) -> bool:
	if typeof(row) != TYPE_DICTIONARY or row.size() != keys.size():
		return false
	for key in keys:
		if not row.has(key):
			return false
	return true

static func _floor(layout: Dictionary, row: Dictionary) -> bool:
	if typeof(row.x) != TYPE_INT or typeof(row.y) != TYPE_INT:
		return false
	return row.x > 0 and row.y > 0 and row.x < layout.width-1 and row.y < layout.height-1 and layout.tiles[row.y][row.x] == 0

static func _reserve(blocked: Dictionary, row: Dictionary, radius: int) -> void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			if absi(x)+absi(y)<=radius:
				blocked[Vector2i(row.x+x,row.y+y)] = true

static func _numeric(value: Variant) -> bool:
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(value))

# Sólo puntos de suelo candidatos, no certifica colisión real.
static func safe_cells(layout: Dictionary, extra_reserved: Array = []) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if extra_reserved.size() > 256 or not Validator.validate(layout):
		return result
	var blocked := {}
	for row in [layout.entrance]+layout.gates:
		_reserve(blocked,row,1)
	for row in layout.props+layout.spawns:
		_reserve(blocked,row,0)
	var sites := SitePlanner.plan(layout,Sites.list_for_zone(layout.zoneId))
	for row in sites:
		_reserve(blocked,row,2)
	if Regions.get_region(layout.zoneId).kind == "field":
		var stone := Waypoints.project_region(layout,sites)
		if stone.is_empty():
			return result
		_reserve(blocked,stone.cell,2)
	for row in extra_reserved:
		if not _keys(row,["x","y","radius"]) or not _floor(layout,row) or typeof(row.radius)!=TYPE_INT or row.radius<0 or row.radius>4:
			return result
		_reserve(blocked,row,row.radius)
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			if layout.tiles[y][x]==0 and not blocked.has(Vector2i(x,y)):
				result.append(Vector2i(x,y))
	return result

static func compose_pack(layout: Dictionary, pack_id: String, slots: Array, extra_reserved: Array = [], kind: String = "auto") -> Dictionary:
	if not _safe_id(pack_id) or slots.size()<6 or slots.size()>15 or (kind!="auto" and not Data.DATA.templates.has(kind)):
		return {}
	var cells := safe_cells(layout,extra_reserved)
	if cells.is_empty():
		return {}
	var eligible := {}
	for cell in cells:
		eligible[cell]=true
	var region := Regions.get_region(layout.zoneId)
	var tile := 9.0 if region.kind=="field" else 6.0
	var ids := {}
	var positions: Array[Vector2] = []
	var pools := {}
	var elite_count := 0
	for s in layout.spawns:
		ids[s.id]=true
	for slot in slots:
		if not _keys(slot,["id","x","y","offsetX","offsetZ","archetype","level"]):
			return {}
		if typeof(slot.id)!=TYPE_STRING or not _safe_id(slot.id) or ids.has(slot.id) or not _floor(layout,slot) or not eligible.has(Vector2i(slot.x,slot.y)):
			return {}
		if typeof(slot.level)!=TYPE_INT or slot.level!=layout.level or typeof(slot.archetype)!=TYPE_STRING or slot.archetype=="jefe" or slot.archetype not in region.enemyArchetypes:
			return {}
		if not _numeric(slot.offsetX) or not _numeric(slot.offsetZ) or absf(float(slot.offsetX))>tile*.45 or absf(float(slot.offsetZ))>tile*.45:
			return {}
		var point := Vector2(float(slot.x)*tile+float(slot.offsetX),float(slot.y)*tile+float(slot.offsetZ))
		for other in positions:
			if point.distance_squared_to(other)<1.44:
				return {}
		positions.append(point)
		ids[slot.id]=true
		if slot.archetype=="élite":
			elite_count+=1
		if not pools.has(slot.archetype):
			pools[slot.archetype]=roster(layout.zoneId,slot.archetype)
			if pools[slot.archetype].is_empty():
				return {}
	if elite_count>1:
		return {}
	if kind=="auto":
		var choices := ["mixed","pack","swarm","ranged","guard"]
		kind="elite" if elite_count==1 else choices[_hash(str(layout.seed)+"|"+pack_id)%choices.size()]
	if (kind=="elite") != (elite_count==1):
		return {}
	var template: Dictionary = Data.DATA.templates[kind]
	var counts := {}
	var role_counts := {}
	var members: Array[Dictionary] = []
	for i in range(slots.size()):
		var slot: Dictionary = slots[i]
		var best: Dictionary = {}
		var best_score := 2147483647
		for spec in pools[slot.archetype]:
			var f := family(spec.familyKey)
			var score := int(counts.get(spec.familyKey,0))*120 + (0 if f.preferredGroup in template.preferredGroups else 45) + (0 if spec.role in template.preferredRoles else 18) + int(role_counts.get(spec.role,0))*7 + _hash("%d|%s|%d|%s"%[layout.seed,pack_id,i,spec.creatureId])%31
			if score < best_score:
				best_score=score
				best=spec
		if best.is_empty():
			return {}
		counts[best.familyKey]=int(counts.get(best.familyKey,0))+1
		role_counts[best.role]=int(role_counts.get(best.role,0))+1
		members.append({"slotId":slot.id,"creatureId":best.creatureId,"variantId":best.id,"familyKey":best.familyKey,"role":best.role,"modelKey":best.modelKey,"patternId":best.patternId,"formationRole":best.formationRole,"archetype":slot.archetype,"level":slot.level})
	return {"version":VERSION,"zoneId":layout.zoneId,"seed":layout.seed,"packId":pack_id,"kind":kind,"members":members,"familyCount":counts.size(),"roleCount":role_counts.size()}
