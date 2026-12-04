extends RefCounted

const Powers := preload("powers_api.gd")
const Loot := preload("api.gd")
const VERSION := "2.0-007G2.1"

static func _set_identity(o: Dictionary) -> Variant:
	if o.slot=="arma" or o.rarity not in ["legendario","mítico"] or o.origin.playerLevel!=70 or o.origin.encounterLevel!=70 or o.origin.difficultyIndex<3: return null
	if Powers._unique(o)!=null: return null
	var rng := Powers._stream(VERSION,o)
	if rng.sample()>=.40: return null
	var own := {}
	var universal := []
	for s in Powers.Catalog.SETS:
		if s.cls==null: universal.append(s)
		elif s.cls==o.origin.cls: own=s
	var choice := rng.sample()
	var s: Dictionary = own if choice<.55 else universal[floori((choice-.55)/.45*universal.size())]
	return {"version":VERSION,"itemId":o.id,"setId":s.id,"name":s.name,"slot":o.slot,"cls":s.cls}

static func set_for(original: Dictionary) -> Variant:
	return _set_identity(original) if Loot.verify_generated(original) else null

static func verify_set(original: Dictionary, metadata: Variant) -> bool:
	return Loot.verify_generated(original) and Loot.equal_fields(_set_identity(original),metadata)

static func resolve_gear_powers(character: Dictionary, conditions: Dictionary = {}) -> Dictionary:
	var powers := Powers.resolve_powers(character,conditions)
	if powers.is_empty(): return {}
	var counts := {}
	for item in character.get("equipment",[]):
		var o: Dictionary = item.original
		if character.level<o.requiredLevel or not Powers.base_compatible(o,character.cls): return {}
		var s: Variant = _set_identity(o)
		if s!=null: counts[s.setId]=counts.get(s.setId,0)+1
	var groups := []
	var definitions := {}
	for s in Powers.Catalog.SETS:
		if not counts.has(s.id): continue
		var compatible: bool = s.cls==null or s.cls==character.cls
		definitions[s.id]=s
		groups.append({"id":s.id,"cls":s.cls,"name":s.name,"equipped":counts[s.id],"pieces":counts[s.id] if compatible else 0,"compatible":compatible,"bonuses":[]})
	var spent: int = powers.spent
	var mods: Array = powers.modifiers.duplicate(true)
	for i in 3:
		for group in groups:
			var b: Dictionary = definitions[group.id].bonuses[i].duplicate()
			b.status="active"
			if not group.compatible: b.status="class"
			elif group.pieces<b.pieces: b.status="pieces"
			elif group.bonuses.any(func(prev):return prev.status=="budget") or spent+b.cost>Powers.BUDGET: b.status="budget"
			else:
				spent+=b.cost
				if b.condition!=null and not conditions.get(b.condition,false): b.status="condition"
			group.bonuses.append(b)
			if b.status=="active":
				mods.append({"id":"set/"+group.id+"/"+str(b.pieces),"category":"set","source":group.id,"stat":b.stat,"value":b.value})
	return {"powers":powers,"sets":groups,"spent":spent,"budget":Powers.BUDGET,"setSpent":spent-powers.spent,"modifiers":mods}
