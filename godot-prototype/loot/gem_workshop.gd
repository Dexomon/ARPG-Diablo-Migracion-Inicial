extends "gem_sockets.gd"

const CURRENCIES := ["gold","dust","weapon","armor","jewelry","universal"]

static func workshop(input: Dictionary) -> Dictionary:
	if not input.get("items") is Array or not input.get("loose") is Array or not input.get("wallet") is Dictionary: return {}
	var state := {"items":[],"loose":[],"wallet":{},"receipts":[],"rifts":[]}
	var pieces := {}
	var ids := {}
	for entry in input.items:
		var item := verify_socketed(entry)
		if item.is_empty() or pieces.has(item.original.id): return {}
		pieces[item.original.id]=true
		for g in item.sockets:
			if g==null: continue
			if ids.has(g.id): return {}
			ids[g.id]=true
		state.items.append(item)
	for entry in input.loose:
		var g := gem(entry)
		if g.is_empty() or ids.has(g.id): return {}
		ids[g.id]=true
		state.loose.append(g)
	for k in input.wallet:
		if k not in CURRENCIES: return {}
	for k in CURRENCIES:
		var v: Variant = input.wallet.get(k,0)
		if v==null: v=0
		if not C.integer(v,0): return {}
		state.wallet[k]=int(v)
	for key in ["receipts","rifts"]:
		var entries: Variant = input.get(key,[])
		if not entries is Array: return {}
		var seen := {}
		for token in entries:
			if not valid_id(token) or seen.has(token): return {}
			seen[token]=true
			state[key].append(token)
	return state

static func _loose(state: Dictionary,token: Variant) -> int:
	for i in state.loose.size():
		if state.loose[i].id==token: return i
	return -1

static func _rift(state: Dictionary,cmd: Dictionary) -> bool:
	if not valid_id(cmd.get("riftId")) or cmd.riftId in state.rifts: return false
	if not C.integer(cmd.get("tier"),1,100) or not cmd.get("inTime") is bool: return false
	var target := {}
	var i := _loose(state,cmd.get("gemId"))
	if i>=0: target=state.loose[i]
	else:
		for item in state.items:
			for g in item.sockets:
				if g!=null and g.id==cmd.get("gemId"): target=g
	if target.get("kind")!="legendary" or target.rank==100: return false
	target.xp+=floori((10+cmd.tier)*(1.25 if cmd.inTime else 1.0))
	while target.rank<100 and target.xp>=rank_cost(target.rank):
		target.xp-=rank_cost(target.rank)
		target.rank+=1
	if target.rank==100: target.xp=0
	state.rifts.append(cmd.riftId)
	return true

static func transact(input: Dictionary,cmd: Dictionary) -> Dictionary:
	var s := workshop(input)
	if s.is_empty() or not valid_id(cmd.get("id")) or cmd.id in s.receipts: return {}
	var cost := {}
	match cmd.get("type"):
		"riftXp":
			if not _rift(s,cmd): return {}
		"combine":
			var tokens: Variant = cmd.get("gemIds")
			if not tokens is Array or tokens.size()!=3: return {}
			var first := {}
			for token in tokens:
				var i := _loose(s,token)
				if i<0: return {}
				var g: Dictionary = s.loose.pop_at(i)
				if g.kind!="ordinary" or g.rank==10: return {}
				if first.is_empty(): first=g
				if first.type!=g.type or first.rank!=g.rank: return {}
			cost={"gold":100*first.rank}
			first.id="combine/"+cmd.id
			first.rank+=1
			s.loose.append(first)
		"add","insert","remove":
			var item := {}
			for entry in s.items:
				if entry.original.id==cmd.get("itemId"): item=entry
			if item.is_empty(): return {}
			if cmd.type=="add":
				cost=socket_quote(item,cmd.get("method","catalyst"),cmd.get("catalyst","universal"))
				if cost.is_empty(): return {}
				item.added+=1
				item.sockets.append(null)
			else:
				if not C.integer(cmd.get("index"),0,item.sockets.size()-1): return {}
				var n := int(cmd.index)
				if cmd.type=="insert":
					var i := _loose(s,cmd.get("gemId"))
					if i<0 or item.sockets[n]!=null: return {}
					item.sockets[n]=s.loose.pop_at(i)
				else:
					if item.sockets[n]==null: return {}
					s.loose.append(item.sockets[n])
					item.sockets[n]=null
		_: return {}
	for k in cost:
		if s.wallet[k]<cost[k]: return {}
		s.wallet[k]-=cost[k]
	s.receipts.append(cmd.id)
	var checked := workshop(s)
	return {} if checked.is_empty() else {"state":checked,"cost":cost}
