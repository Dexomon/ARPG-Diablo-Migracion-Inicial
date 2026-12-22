extends "cube_state.gd"

const COSTS := {"extract":{"gold":6000,"essence":5,"shards":3},"ascend":{"gold":12000,"metal":12,"essence":8,"shards":4},
	"transmute":{"gold":10000,"metal":6,"essence":8,"shards":4},"distill":{"gold":2000,"metal":12,"essence":4}}

static func _prepare(input: Dictionary,cmd: Dictionary) -> Dictionary:
	for key in ["shop","economy","cube","context"]:
		if not input.get(key) is Dictionary: return {}
	var shop := Gems.workshop(input.shop)
	var economy := Economy.verify_economy(input.economy,shop)
	var cube := verify_cube(input.cube,shop,economy)
	var ctx := Loot.Rules.context(input.context)
	if shop.is_empty() or economy.is_empty() or cube.is_empty() or ctx.is_empty(): return {}
	var equipped: Variant = input.get("equipped",[])
	if not equipped is Array or not Loot.Curves.integer(input.get("capacity",120),1,10000) or shop.items.size()>input.get("capacity",120): return {}
	var seen := {}
	for id in equipped:
		if seen.has(id) or Economy._find(shop,id).is_empty(): return {}
		seen[id]=true
	var type: Variant = cmd.get("type")
	if type!="clear" and not _endgame(ctx): return {}
	var item := {}
	var target_set: Variant=null
	match type:
		"extract","ascend","transmute":
			item=Economy._find(shop,cmd.get("itemId"))
			if item.is_empty() or seen.has(cmd.itemId) or item.sockets.any(func(g):return g!=null): return {}
			var o: Dictionary = item.original
			if not _endgame(o.origin) or not Powers.base_compatible(o,ctx.cls): return {}
			if type=="extract":
				var p: Variant=Powers._unique(o)
				if p==null or (p.cls!=null and p.cls!=ctx.cls) or _unlocked(cube).has(p.id): return {}
			elif type=="ascend":
				if o.rarity!="épico": return {}
			else:
				target_set=Sets._set_identity(o)
				if target_set==null or (target_set.cls!=null and target_set.cls!=ctx.cls): return {}
				if cmd.get("slot") not in Powers.Catalog.SETS[0].slots or cmd.slot==o.slot: return {}
		"assign","clear":
			if cmd.get("family") not in FAMILIES: return {}
			if type=="clear":
				if cube.assigned[cmd.family]==null: return {}
			else:
				if not _unlocked(cube).has(cmd.get("powerId")) or cube.assigned[cmd.family]==cmd.powerId: return {}
				for u in Powers.Catalog.UNIQUES:
					if u.id==cmd.powerId and (_family(u.slot)!=cmd.family or (u.cls!=null and u.cls!=ctx.cls)): return {}
		"distill": pass
		_: return {}
	var cost: Dictionary=COSTS.get(type,{}).duplicate()
	var affordable := true
	for k in cost:
		var wallet: Dictionary=economy.stock if k in Economy.MATERIALS else shop.wallet
		if wallet[k]<cost[k]: affordable=false
	return {"shop":shop,"economy":economy,"cube":cube,"ctx":ctx,"item":item,"targetSet":target_set,
		"cost":cost,"gain":{"shards":2} if type=="distill" else {},"affordable":affordable}

static func cube_quote(input: Dictionary, command: Dictionary) -> Dictionary:
	var p := _prepare(input,command)
	return {} if p.is_empty() else {"cost":p.cost,"gain":p.gain,"affordable":p.affordable}

static func _replacement(p: Dictionary,cmd: Dictionary) -> Dictionary:
	if not Loot.Curves.integer(cmd.get("seed"),0,Loot.Stream.MASK): return {}
	var ctx: Dictionary=p.ctx.merged({"rewardId":"cube/"+cmd.id,"source":"alijo"},true)
	for n in 8192:
		var candidate := Loot.generate(ctx,int(cmd.seed),n)
		if cmd.type=="ascend":
			if candidate.slot==p.item.original.slot and candidate.rarity in ["legendario","mítico"] and Powers.base_compatible(candidate,ctx.cls): return candidate
		elif candidate.slot==cmd.slot:
			var s: Variant=Sets._set_identity(candidate)
			if s!=null and s.setId==p.targetSet.setId: return candidate
	return {}

static func cube_transact(input: Dictionary, command: Dictionary) -> Dictionary:
	if not _token(command.get("id")): return {}
	var p := _prepare(input,command)
	if p.is_empty() or not p.affordable or command.id in p.economy.receipts or command.id in p.shop.receipts: return {}
	for k in p.cost:
		var wallet: Dictionary=p.economy.stock if k in Economy.MATERIALS else p.shop.wallet
		wallet[k]-=p.cost[k]
	for k in p.gain:
		var wallet: Dictionary=p.economy.stock if k in Economy.MATERIALS else p.shop.wallet
		if not Loot.Curves.integer(wallet[k]+p.gain[k],0): return {}
		wallet[k]+=p.gain[k]
	var output: Variant=null
	match command.type:
		"extract","ascend","transmute":
			var o: Dictionary=p.item.original
			if command.type=="extract":
				p.cube.extracted.append({"original":o.duplicate(true),"receipt":command.id})
			else:
				output=_replacement(p,command)
				if output.is_empty() or output.id in p.cube.consumed or not Economy._find(p.shop,output.id).is_empty(): return {}
			p.cube.consumed.append(o.id)
			p.shop.items.erase(p.item)
			p.economy=Economy.forget(p.economy,o.id)
			if output!=null: p.shop.items.append(Gems.socketed_item(output))
		"assign": p.cube.assigned[command.family]=command.powerId
		"clear": p.cube.assigned[command.family]=null
	p.economy.receipts.append(command.id)
	var cube := verify_cube(p.cube,p.shop,p.economy)
	if cube.is_empty(): return {}
	return {"cube":cube,"shop":p.shop,"economy":p.economy,"cost":p.cost,"gain":p.gain,"output":output}
