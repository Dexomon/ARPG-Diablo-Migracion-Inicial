extends RefCounted

const Sets := preload("sets_api.gd")
const Powers := preload("powers_api.gd")
const Loot := preload("api.gd")
const Gems := preload("gems_api.gd")
const Economy := preload("economy_api.gd")
const VERSION := "2.0-007G3.1"
const FAMILIES := ["weapon","armor","jewelry"]

static func _family(slot: String) -> String:
	if slot=="arma": return "weapon"
	return "jewelry" if slot in ["anillo","amuleto"] else "armor"

static func _endgame(ctx: Dictionary) -> bool:
	return ctx.playerLevel==70 and ctx.encounterLevel==70 and ctx.difficultyIndex>=3

static func _token(v: Variant) -> bool:
	return Gems.valid_id(v) and v.to_utf16_buffer().size()<=200

static func create_cube() -> Dictionary:
	return {"version":VERSION,"extracted":[],"consumed":[],"assigned":{"weapon":null,"armor":null,"jewelry":null}}

static func verify_cube(input: Dictionary, shop: Variant = null, economy: Variant = null) -> Dictionary:
	if input.size()!=4 or input.get("version")!=VERSION or not input.get("extracted") is Array or not input.get("consumed") is Array: return {}
	if not input.get("assigned") is Dictionary or input.assigned.size()!=3: return {}
	if economy!=null and (not economy is Dictionary or not economy.get("receipts") is Array): return {}
	var cube := create_cube()
	var consumed := {}
	for id in input.consumed:
		if not Gems.valid_id(id) or consumed.has(id): return {}
		consumed[id]=true
		cube.consumed.append(id)
	var unlocked := {}
	var receipts := {}
	for entry in input.extracted:
		if not entry is Dictionary or entry.size()!=2 or not _token(entry.get("receipt")) or not entry.get("original") is Dictionary: return {}
		var o: Dictionary = entry.original
		var p: Variant = Powers.unique_for(o)
		if p==null or not _endgame(o.origin) or not consumed.has(o.id) or unlocked.has(p.id) or receipts.has(entry.receipt): return {}
		if economy!=null and entry.receipt not in economy.receipts: return {}
		receipts[entry.receipt]=true
		unlocked[p.id]=_family(p.slot)
		cube.extracted.append(entry.duplicate(true))
	for f in FAMILIES:
		if not input.assigned.has(f): return {}
		var id: Variant = input.assigned[f]
		if id!=null and unlocked.get(id)!=f: return {}
		cube.assigned[f]=id
	if shop!=null:
		if not shop is Dictionary or not shop.get("items") is Array: return {}
		for item in shop.items:
			if not item is Dictionary or not item.get("original") is Dictionary or consumed.has(item.original.get("id")): return {}
	return cube

static func _unlocked(cube: Dictionary) -> Dictionary:
	var ids := {}
	for entry in cube.extracted: ids[Powers._unique(entry.original).id]=true
	return ids

static func cube_catalog(input: Dictionary) -> Array:
	var cube := verify_cube(input)
	if cube.is_empty(): return []
	var ids := _unlocked(cube)
	var catalog := []
	for u in Powers.Catalog.UNIQUES:
		catalog.append(u.merged({"family":_family(u.slot),"unlocked":ids.has(u.id),"value":u.max*.70,"roll":.70}))
	return catalog

static func resolve_cube_powers(character: Dictionary, cube: Dictionary, conditions: Dictionary = {}) -> Dictionary:
	var catalog := cube_catalog(cube)
	var gear := Sets.resolve_gear_powers(character,conditions)
	if catalog.is_empty() or gear.is_empty(): return {}
	for item in character.get("equipment",[]):
		if item.original.id in cube.consumed: return {}
	var worn := {}
	for effect in gear.powers.effects: worn[effect.id]=true
	var spent: int = gear.spent
	var effects := []
	var mods: Array = gear.modifiers.duplicate(true)
	for family in FAMILIES:
		for p in catalog:
			if p.id!=cube.assigned[family]: continue
			p.status="active"
			if character.level!=70: p.status="level"
			elif p.cls!=null and p.cls!=character.cls: p.status="class"
			elif worn.has(p.id): p.status="duplicate"
			elif spent+p.cost>gear.budget: p.status="budget"
			else:
				spent+=p.cost
				if p.condition!=null and not conditions.get(p.condition,false): p.status="condition"
			effects.append(p)
			if p.status=="active":
				mods.append({"id":"cubo/"+p.id,"category":"cubo","source":p.id,"stat":p.stat,"value":p.value})
	return {"gear":gear,"effects":effects,"modifiers":mods,"spent":spent,"budget":gear.budget,"cubeSpent":spent-gear.spent}
