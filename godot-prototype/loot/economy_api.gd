extends "economy_history.gd"

const ACTIVITY := {"normal":1,"élite":3,"minijefe":6,"jefe":12,"contrato":15,"alijo":10,"fisura":24,"fisura-extrema":30}

static func salvage_quote(item: Dictionary) -> Dictionary:
	var wrapper := Gems.verify_socketed(item)
	if wrapper.is_empty(): return {}
	var o: Dictionary = wrapper.original
	var k := Rules.NAMES.find(o.rarity)
	var quality := 2 if o.quality=="primordial" else 1 if o.quality=="ancestral" else 0
	return {"gold":10+int(o.ilvl)*(k+1),"metal":1+floori(k/2.),"essence":1+quality if k>=2 else 0,"shards":1 if k>=3 else 0}

static func income_quote(context: Dictionary) -> Dictionary:
	var c := Rules.context(context)
	if c.is_empty(): return {}
	var units: int = ACTIVITY[c.source]
	var multiplier: float = Curves.difficulty(c.difficultyIndex).gold
	return {"gold":roundi((15+3*c.encounterLevel)*multiplier*units),"metal":ceili(units/3.),
		"essence":floori(units/6.),"shards":floori(units/12.),"dust":floori(units/8.)}

static func _scale(ilvl: int) -> float:
	return 1+.03*maxi(0,ilvl-70)

static func economy_quote(economy: Dictionary, shop: Dictionary, command: Dictionary, context: Dictionary = {}) -> Dictionary:
	var e := verify_economy(economy,shop)
	if e.is_empty(): return {}
	return _quote(e,shop,command,context)

static func _quote(e: Dictionary,shop: Dictionary,cmd: Dictionary,context: Dictionary) -> Dictionary:
	match cmd.get("type"):
		"income":
			var gain := income_quote(context)
			return {} if gain.is_empty() else {"gain":gain}
		"fabricate":
			var c := Rules.context(context)
			if c.is_empty() or not Loot.SLOT.has(cmd.get("slot")): return {}
			var cap: int = Curves.difficulty(c.difficultyIndex).maxItemLevel
			return {"cost":{"gold":roundi((500+60*c.encounterLevel)*_scale(cap)),"metal":8,"essence":4,"shards":2}}
	var item := _find(shop,cmd.get("itemId"))
	if item.is_empty(): return {}
	if cmd.get("type")=="salvage": return {"gain":salvage_quote(item)}
	var ops := history_for(e,item.original.id)
	var m := materialize(item,ops)
	if m.is_empty(): return {}
	var i := int(item.original.ilvl)
	var base := roundi((500+40*i)*_scale(i))
	match cmd.get("type"):
		"star":
			var n: int = m.stars+1
			return {"cost":{"gold":base*n,"metal":3*n,"essence":n}}
		"enchant":
			var n := ops.filter(func(op):return op.type=="enchant").size()
			return {"cost":{"gold":base*(2+n),"essence":3,"shards":1}}
		"reforge": return {"cost":{"gold":base*4,"metal":6,"essence":6,"shards":2}}
	return {}

static func _fabricate(context: Dictionary,cmd: Dictionary) -> Dictionary:
	if not Curves.integer(cmd.get("seed"),0,Stream.MASK): return {}
	var c := Rules.context(context.merged({"rewardId":"craft/"+cmd.id,"source":"alijo"},true))
	if c.is_empty(): return {}
	for ordinal in 512:
		var o := Loot.generate(c,int(cmd.seed),ordinal)
		if o.slot!=cmd.slot: continue
		for b in Loot.Catalog.BASES:
			if b.id==o.baseId and c.cls in b.classes: return Gems.socketed_item(o)
	return {}

static func economy_transact(request: Dictionary, command: Dictionary) -> Dictionary:
	if not request.get("shop") is Dictionary or not request.get("economy") is Dictionary: return {}
	var s := Gems.workshop(request.shop)
	var e := verify_economy(request.economy,s)
	if e.is_empty() or not Rules.valid_key(command.get("id")) or command.id in e.receipts: return {}
	var ctx: Variant = request.get("context",{})
	var equipped: Variant = request.get("equipped",[])
	if not ctx is Dictionary or not equipped is Array or not Curves.integer(request.get("capacity",120),1,10000): return {}
	for key in equipped:
		if not key is String: return {}
	var quote := _quote(e,s,command,ctx)
	if quote.is_empty(): return {}
	var changes: Dictionary = quote.get("cost",quote.get("gain"))
	for k in changes:
		var wallet: Dictionary = e.stock if k in MATERIALS else s.wallet
		var amount: int = wallet[k]+(-changes[k] if quote.has("cost") else changes[k])
		if not Curves.integer(amount,0): return {}
		wallet[k]=amount
	match command.type:
		"income":
			if not Rules.valid_key(command.get("claimId")) or command.claimId in e.claims: return {}
			e.claims.append(command.claimId)
		"salvage":
			var item := _find(s,command.itemId)
			if command.itemId in equipped or item.sockets.any(func(g):return g!=null): return {}
			s.items.erase(item)
			e=forget(e,command.itemId)
		"fabricate":
			if s.items.size()>=request.get("capacity",120): return {}
			var item := _fabricate(ctx,command)
			if item.is_empty() or not _find(s,item.original.id).is_empty(): return {}
			s.items.append(item)
		"star","enchant","reforge":
			var op := {"type":command.type}
			if command.type=="enchant": op.merge({"index":command.get("index"),"stat":command.get("stat")})
			elif command.type=="reforge": op.seed=command.get("seed")
			var ops := history_for(e,command.itemId)
			ops.append(op)
			e=forget(e,command.itemId)
			e.history.append({"itemId":command.itemId,"ops":ops})
	e.receipts.append(command.id)
	var checked := verify_economy(e,s)
	if checked.is_empty(): return {}
	return {"shop":s,"economy":checked}.merged(quote)
