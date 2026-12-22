extends RefCounted

const Catalog := preload("resonance_catalog.gd")
const Loot := preload("api.gd")
const Gems := preload("gems_api.gd")
const Stream := preload("random.gd")
const VERSION := "2.0-007G1.1"
const BUDGET := 100
const FLAGS := ["afterDodge","area","summon","alternating","guard","singleTarget","lowResource"]

static func _stream(version: String,o: Dictionary) -> Stream:
	var text := "["+Stream.quoted(version)+","+Stream.quoted(o.id)+","+str(int(o.origin.seed))+"]"
	return Stream.new(Stream.hash_text(text))

static func base_compatible(o: Dictionary,cls: String) -> bool:
	for b in Loot.Catalog.BASES:
		if b.id==o.baseId: return cls in b.classes
	return false

static func _unique(o: Dictionary) -> Variant:
	if o.rarity not in ["legendario","mítico"]: return null
	var rng := _stream(VERSION,o)
	if rng.sample()>=.35: return null
	var pool := []
	for p in Catalog.UNIQUES:
		if p.slot==o.slot and (p.cls==null or (p.cls==o.origin.cls and base_compatible(o,p.cls))): pool.append(p)
	var power: Dictionary = pool[floori(rng.sample()*pool.size())].duplicate(true)
	var roll := 1.
	if o.quality=="ancestral": roll=.90+.10*rng.sample()
	elif o.quality=="ordinaria": roll=.70+.20*rng.sample()
	power.merge({"version":VERSION,"itemId":o.id,"roll":roll,"value":power.max*roll})
	power.erase("max")
	return power

static func unique_for(original: Dictionary) -> Variant:
	return _unique(original) if Loot.verify_generated(original) else null

static func verify_unique(original: Dictionary, metadata: Variant) -> bool:
	if not Loot.verify_generated(original): return false
	var p: Variant = _unique(original)
	return Loot.equal_fields(p,metadata) or Loot.equal_fields(JSON.parse_string(JSON.stringify(p,"",false,true)),metadata)

static func resolve_powers(character: Dictionary, conditions: Dictionary = {}) -> Dictionary:
	if not Loot.Stats.MAIN.has(character.get("cls")) or not Loot.Curves.integer(character.get("level"),1,70): return {}
	for flag in conditions:
		if flag not in FLAGS or not conditions[flag] is bool: return {}
	var by_slot := {}
	if not character.get("equipment",[]) is Array: return {}
	for input in character.get("equipment",[]):
		var item := Gems.verify_socketed(input)
		if item.is_empty() or by_slot.has(item.original.slot): return {}
		by_slot[item.original.slot]=item.original
	var result := {"spent":0,"budget":BUDGET,"effects":[],"modifiers":[]}
	for slot in Loot.SLOT:
		if not by_slot.has(slot): continue
		var p: Variant = _unique(by_slot[slot])
		if p==null: continue
		p.status="active"
		if p.cls!=null and p.cls!=character.cls: p.status="class"
		elif result.spent+p.cost>BUDGET: p.status="budget"
		else:
			result.spent+=p.cost
			if p.condition!=null and not conditions.get(p.condition,false): p.status="condition"
		result.effects.append(p)
		if p.status=="active":
			result.modifiers.append({"id":"poder/"+p.itemId,"category":"poder","source":p.id,"stat":p.stat,"value":p.value})
	return result
