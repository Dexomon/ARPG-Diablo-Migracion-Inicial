extends RefCounted
## Pure display filters for verified Loot 2.0 views. Never destroys hidden loot.
const RARITIES:=["común","poco común","épico","legendario","mítico"]
const QUALITIES:=["ordinaria","ancestral","primordial"]
const SLOTS:=["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const AFFIXES:=["str","dex","int","vit","health","armor","resistance","additive","critChance","critExtra","attacksPerSecond","reduction","block","cooldown","resourceCost"]
static func default_filter()->Dictionary:
	return {"schema":"edran-filter-1","minRarity":"común","qualities":QUALITIES.duplicate(),"slots":SLOTS.duplicate(),"minIlvl":1,"affixes":[]}
static func _subset(list:Variant,accepted:Array)->bool:
	if not list is Array or list.size()>accepted.size(): return false
	var seen:Dictionary={}
	for value in list:
		if not value is String or value not in accepted or seen.has(value): return false
		seen[value]=true
	return true
static func validate(config:Dictionary)->bool:
	var lv:Variant=config.get("minIlvl")
	return config.size()==6 and config.get("schema")=="edran-filter-1" and config.get("minRarity") in RARITIES and (lv is int or lv is float) and is_finite(lv) and lv>=1 and lv<=130 and floor(lv)==lv and _subset(config.get("qualities"),QUALITIES) and _subset(config.get("slots"),SLOTS) and _subset(config.get("affixes"),AFFIXES)
static func matches(item:Dictionary,config:Dictionary)->bool:
	if not validate(config) or item.get("rulesVersion")!="2.0-007D.1": return false
	var lv:Variant=item.get("ilvl")
	if not (lv is int or lv is float) or not is_finite(lv) or floor(lv)!=lv or lv<1 or lv>130: return false
	if item.get("rarity") not in RARITIES or item.get("quality") not in QUALITIES or item.get("slot") not in SLOTS or not item.get("affixes") is Array: return false
	if RARITIES.find(item.rarity)<RARITIES.find(config.minRarity) or item.quality not in config.qualities or item.slot not in config.slots or lv<config.minIlvl: return false
	var have:Dictionary={}
	for row in item.affixes:
		if not row is Dictionary or row.get("stat") not in AFFIXES or have.has(row.stat): return false
		have[row.stat]=true
	for stat in config.affixes:
		if not have.has(stat): return false
	return true
