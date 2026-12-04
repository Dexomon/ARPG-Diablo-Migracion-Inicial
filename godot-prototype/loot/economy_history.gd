extends RefCounted

const Gems := preload("gems_api.gd")
const Loot := preload("api.gd")
const Curves := preload("../balance/curves.gd")
const Rules := preload("rules.gd")
const Stream := preload("random.gd")
const VERSION := "2.0-007F.1"
const MATERIALS := ["metal","essence","shards"]

static func create_economy(stock: Dictionary = {}) -> Dictionary:
	var funds := {}
	for key in stock:
		if key not in MATERIALS: return {}
	for key in MATERIALS:
		var value: Variant = stock.get(key)
		if value==null: value=0
		if not Curves.integer(value,0): return {}
		funds[key]=int(value)
	return {"version":VERSION,"stock":funds,"history":[],"receipts":[],"claims":[]}

static func _reforge(rolls: Array, original: Dictionary, locked: Variant, seed_value: int) -> void:
	var rng := Stream.new(seed_value)
	var options: Array = Loot.Catalog.AFFIXES[original.slot].duplicate()
	if locked!=null: options.erase(rolls[locked].stat)
	for i in rolls.size():
		if i==locked: continue
		var stat: String = options.pop_at(floori(rng.sample()*options.size()))
		var roll := 1.
		if original.quality=="ancestral": roll=.75+.24*rng.sample()
		elif original.quality=="ordinaria": roll=.35+.55*rng.sample()
		rolls[i].merge({"stat":stat,"roll":roll,"points":rolls[i].maxPoints*(.5+.5*roll)},true)

static func materialize(item: Dictionary, history: Array = []) -> Dictionary:
	if history.size()>100: return {}
	var wrapper := Gems.verify_socketed(item)
	if wrapper.is_empty(): return {}
	var o: Dictionary = wrapper.original
	var rolls: Array = o.rolls.duplicate(true)
	for i in rolls.size(): rolls[i].points=o.affixes[i].points
	var stars := 0
	var locked: Variant = null
	for op in history:
		if not op is Dictionary: return {}
		match op.get("type"):
			"star":
				if op.size()!=1 or stars==5: return {}
				stars+=1
			"enchant":
				if op.size()!=3 or not Curves.integer(op.get("index"),0,rolls.size()-1): return {}
				var idx := int(op.index)
				if locked!=null and locked!=idx: return {}
				if op.get("stat") not in Loot.Catalog.AFFIXES[o.slot]: return {}
				for r in rolls:
					if r.stat==op.stat: return {}
				locked=idx
				rolls[idx].stat=op.stat
			"reforge":
				if op.size()!=2 or rolls.is_empty() or not Curves.integer(op.get("seed"),0,Stream.MASK): return {}
				_reforge(rolls,o,locked,int(op.seed))
			_: return {}
	var affixes: Array[Dictionary]=[]
	var spent := 0.
	var scale: float = Curves.budget(o.ilvl).health
	for r in rolls:
		var value: float = r.points*Loot.YIELDS[r.stat]
		if r.stat in ["vit","health","armor","resistance"]: value*=scale
		affixes.append({"id":o.id+"/"+r.stat,"stat":r.stat,"points":r.points,"value":value,"category":"afijo","source":o.id})
		spent+=r.points
	return {"stars":stars,"locked":locked,"rolls":rolls,"piece":{"slot":o.slot,"ilvl":o.ilvl,"rarity":o.rarity,
		"id":o.id,"budget":o.budget,"spent":spent,"affixes":affixes,"weapon":o.weapon}}

static func contribution_patch(item: Dictionary, history: Array = []) -> Dictionary:
	var m := materialize(item,history)
	if m.is_empty(): return {}
	var piece: Dictionary = m.piece
	var ids: Array[String]=[]
	for a in item.original.affixes: ids.append(a.id)
	var stars: Array[Dictionary]=[]
	if m.stars>0:
		var stat := "healthPct"
		if piece.slot=="arma": stat="skillDamage"
		elif piece.slot in ["anillo","amuleto"]: stat="additive"
		stars.append({"id":"estrella/"+piece.id,"category":"estrella","source":piece.id,"stat":stat,
			"value":m.stars*(.01 if stat=="healthPct" else .005)})
	return {"originalId":piece.id,"replaceAffixIds":ids,"affixes":piece.affixes,"starContributions":stars}

static func history_for(economy: Dictionary, item_id: String) -> Array:
	if not economy.get("history") is Array: return []
	for h in economy.history:
		if h is Dictionary and h.get("itemId")==item_id and h.get("ops") is Array: return h.ops.duplicate(true)
	return []

static func _shape(input: Dictionary) -> Dictionary:
	if input.get("version")!=VERSION or not input.get("stock") is Dictionary: return {}
	var e := create_economy(input.stock)
	if e.is_empty() or not input.get("history") is Array: return {}
	for key in ["receipts","claims"]:
		if not input.get(key) is Array: return {}
		var seen := {}
		for token in input[key]:
			if not Rules.valid_key(token) or seen.has(token): return {}
			seen[token]=true
			e[key].append(token)
	var seen_items := {}
	for h in input.history:
		if not h is Dictionary or not h.get("itemId") is String or not h.get("ops") is Array: return {}
		if seen_items.has(h.itemId) or h.ops.size()>100: return {}
		seen_items[h.itemId]=true
		e.history.append({"itemId":h.itemId,"ops":h.ops.duplicate(true)})
	return e

static func forget(economy: Dictionary, item_id: String) -> Dictionary:
	var e := _shape(economy)
	if e.is_empty(): return {}
	e.history=e.history.filter(func(h):return h.itemId!=item_id)
	return e

static func _find(shop: Dictionary, item_id: Variant) -> Dictionary:
	for item in shop.items:
		if item.original.id==item_id: return item
	return {}

static func verify_economy(input: Dictionary, shop: Dictionary) -> Dictionary:
	var s := Gems.workshop(shop)
	var e := _shape(input)
	if s.is_empty() or e.is_empty(): return {}
	for h in e.history:
		var item := _find(s,h.itemId)
		if item.is_empty() or materialize(item,h.ops).is_empty(): return {}
		for op in h.ops:
			if op.type=="enchant": op.index=int(op.index)
			elif op.type=="reforge": op.seed=int(op.seed)
	return e
