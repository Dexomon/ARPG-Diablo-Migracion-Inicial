extends RefCounted

const Rules := preload("rules.gd")
const Catalog := preload("catalog.gd")
const Stream := preload("random.gd")
const Power := preload("../balance/power.gd")
const Curves := preload("../balance/curves.gd")
const Stats := preload("../balance/character.gd")
const VERSION := "2.0-007D.1"
const SLOT := {"arma":20,"casco":11.25,"pecho":11.25,"guantes":11.25,"botas":11.25,"anillo":12.5,"amuleto":12.5}
const COUNTS := {"común":[0,1],"poco común":[2,2],"épico":[3,4],"legendario":[4,4],"mítico":[4,5]}
const YIELDS := {"str":.5,"dex":.5,"int":.5,"vit":.5,"health":2,"armor":2,"resistance":1,"additive":.002,
	"critChance":.001,"critExtra":.004,"attacksPerSecond":.002,"reduction":.0005,"block":.001,"cooldown":.001,"resourceCost":.001}
const SOCKETS := {0:{0:1},1:{0:.7,1:.3},3:{0:.4,1:.3,2:.2,3:.1}}

static func base_catalog() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	result.assign(Catalog.BASES.duplicate(true))
	return result

static func rarity_probabilities(context: Dictionary) -> Dictionary:
	var c := Rules.context(context)
	return {} if c.is_empty() else Rules.probabilities(c)

static func generate(context: Dictionary, seed: int, ordinal: int = 0) -> Dictionary:
	var c := Rules.context(context)
	if c.is_empty() or not Curves.integer(seed,0,Stream.MASK) or not Curves.integer(ordinal,0,Stream.MASK): return {}
	var suffix := Stream.suffix(c,ordinal)
	var rng := Stream.new(seed,suffix)
	var probabilities := Rules.probabilities(c)
	var rarity: String = rng.weighted(probabilities)
	var quality := "ordinaria"
	if rarity=="primordial":
		quality="primordial"
		rarity=rng.weighted({"legendario":probabilities.legendario,"mítico":probabilities.mítico})
	elif rarity in ["legendario","mítico"]:
		var tier: int = c.difficultyIndex-3
		var probability := .10+.005*maxi(0,tier-5) if tier>=1 else 0.
		if rng.sample()<probability: quality="ancestral"
	var smart := rng.sample()<.8
	var slot: String = rng.weighted(SLOT)
	var pool := []
	for b in Catalog.BASES:
		if b.slot==slot and (not smart or c.cls in b.classes): pool.append(b)
	var base: Dictionary = pool[floori(rng.sample()*pool.size())]
	var cap: int = Curves.difficulty(c.difficultyIndex).maxItemLevel if c.difficultyIndex>=4 else c.encounterLevel
	var ilvl := maxi(1,cap-int(rng.weighted({4:10,3:20,2:30,1:25,0:15})))
	var required := maxi(mini(ilvl,70),45 if rarity=="mítico" else 20 if rarity=="legendario" else 1)
	if quality!="ordinaria": required=70
	var limits: Array = COUNTS[rarity]
	var count: int = limits[0]+floori(rng.sample()*(limits[1]-limits[0]+1))
	var budget := Power.piece_budget(slot,rarity)
	var scale := Curves.budget(ilvl)
	var item_id := '["loot"'+suffix
	var allocation := {}
	var rolls := []
	var affixes := []
	var spent := 0.
	var options := {}
	var main: String = Stats.MAIN[c.cls]
	for stat in Catalog.AFFIXES[slot]:
		if smart and stat in ["str","dex","int"] and stat!=main: continue
		options[stat]=3 if smart and stat==main else 1
	for i in count:
		var stat: String = rng.weighted(options)
		options.erase(stat)
		var roll := 1.
		if quality=="ancestral": roll=.75+.24*rng.sample()
		elif quality=="ordinaria": roll=.35+.55*rng.sample()
		var points := budget/count*(.5+.5*roll)
		var value: float = points*YIELDS[stat]
		if stat in ["vit","health","armor","resistance"]: value*=scale.health
		spent+=points
		allocation[stat]=points
		rolls.append({"stat":stat,"roll":roll,"maxPoints":budget/count})
		affixes.append({"id":item_id+"/"+stat,"stat":stat,"points":points,"value":value,"category":"afijo","source":item_id})
	var limit := 3 if slot=="pecho" else 0 if slot in ["guantes","botas"] else 1
	var natural: int = rng.weighted(SOCKETS[limit])
	var sockets := []
	sockets.resize(natural)
	var reference: float = Curves.reference_power(70).dps if slot=="arma" else 0.
	c.merge({"originalItemLevel":ilvl,"seed":seed,"ordinal":ordinal,"rulesVersion":VERSION})
	return {"id":item_id,"slot":slot,"ilvl":ilvl,"rarity":rarity,"budget":budget,"spent":spent,"affixes":affixes,"allocation":allocation,
		"weapon":.20*reference*scale.offense,"schemaVersion":2,"rulesVersion":VERSION,"baseId":base.id,"name":base.name,
		"displayRarity":"Primordial Divino" if quality=="primordial" else rarity,"quality":quality,"requiredLevel":required,
		"smart":smart,"baseAPS":base.aps,"baseWeaponDps":.5*reference*scale.offense,"rolls":rolls,"naturalSockets":natural,
		"sockets":sockets,"maxSockets":3 if limit else 0,"origin":c}

static func verify_generated(item: Dictionary) -> bool:
	var origin: Variant = item.get("origin")
	if item.get("rulesVersion")!=VERSION or not origin is Dictionary: return false
	for k in ["seed","ordinal"]:
		if not Curves.integer(origin.get(k),0,Stream.MASK): return false
	var canonical := generate(origin,int(origin.seed),int(origin.ordinal))
	if canonical.is_empty(): return false
	if equal_fields(canonical,item): return true
	# Godot JSON can decode the last decimal place differently even at full precision.
	# Accept precisely the engine's serialized canonical object, never a tolerance band.
	var wire: Dictionary = JSON.parse_string(JSON.stringify(canonical,"",false,true))
	return equal_fields(wire,item)

# Compare the bounded canonical structure, allowing JSON numbers to represent integers.
static func equal_fields(expected: Variant, actual: Variant) -> bool:
	if expected is int or expected is float:
		return (actual is int or actual is float) and expected==actual
	if typeof(expected)!=typeof(actual): return false
	if expected is Dictionary:
		if expected.size()!=actual.size(): return false
		for k in expected:
			if not actual.has(k) or not equal_fields(expected[k],actual[k]): return false
		return true
	if expected is Array:
		if expected.size()!=actual.size(): return false
		for i in expected.size():
			if not equal_fields(expected[i],actual[i]): return false
		return true
	return expected==actual

static func can_equip(item: Dictionary, character_class: String, level: int) -> bool:
	if not Curves.integer(level,1,70) or not verify_generated(item) or level<item.requiredLevel: return false
	for b in Catalog.BASES:
		if b.id==item.baseId: return character_class in b.classes
	return false
