extends "passive_graph.gd"

const Catalog := preload("atlas_catalog.gd")

static func create(definition: Dictionary) -> RefCounted:
	var instance := new()
	return instance if instance._build(definition) else null

static func pilot() -> RefCounted:
	return create(Catalog.definition())

static func _pairs(input: Variant) -> Variant:
	if not input is Array: return null
	var result := []
	var seen := {}
	for pair in input:
		if not pair is Array or pair.size()!=2 or not P.text(pair[0]) or not P.text(pair[1]) or seen.has(pair[0]): return null
		seen[pair[0]]=true
		result.append(pair.duplicate())
	result.sort_custom(func(a,b):return P.before(a[0],b[0]))
	return result

func _normalize(s: Dictionary,a: Dictionary) -> Dictionary:
	if s.get("version")!=3 or not P.natural(s.get("version")) or s.get("atlas")!=_id or s.get("hash")!=_hash: return {}
	if not _roots.has(s.get("cls")) or P.atlas_class(a.get("cls"))!=s.cls or not P.natural(s.get("revision")): return {}
	if not P.identity(a.get("characterId")) or a.characterId!=s.get("characterId"): return {}
	var earned: Variant=P.receipts(s.get("earned"))
	var backed: Variant=P.receipts(a.get("earned"))
	if earned==null or backed==null: return {}
	for token in earned:
		if token not in backed: return {}
	var allocated: Variant=P.ordered(s.get("allocated"))
	var plan_ids: Variant=P.ordered(s.get("plan"))
	if allocated==null or plan_ids==null: return {}
	var spent := 0
	var keys := 0
	var selected := {}
	for key in allocated:
		var n: Dictionary=_nodes.get(key,{})
		if n.is_empty() or n.has("root"): return {}
		selected[key]=true
		keys+=int(n.kind=="clave")
		spent+=n.cost
		if keys>3 or spent>earned.size(): return {}
	if _reachable(_roots[s.cls],selected)!=1+allocated.size(): return {}
	var masteries: Variant=_pairs(s.get("masteries"))
	var jewels: Variant=_pairs(s.get("jewels"))
	var owned: Variant=P.ordered(a.get("jewels",[]))
	if masteries==null or jewels==null or owned==null: return {}
	for pair in masteries:
		if not selected.has(pair[0]): return {}
		var node: Dictionary=_nodes[pair[0]]
		if pair[1] not in node.options: return {}
		for req in node.requirements:
			if not selected.has(req): return {}
	var used := {}
	for pair in jewels:
		if not selected.has(pair[0]) or _nodes[pair[0]].kind!="engarce" or pair[1] not in owned or used.has(pair[1]): return {}
		used[pair[1]]=true
	for key in plan_ids:
		if not _nodes.has(key) or _nodes[key].has("root"): return {}
	return {"version":3,"atlas":_id,"hash":_hash,"characterId":a.characterId,"cls":s.cls,"revision":int(s.revision),
		"allocated":allocated,"earned":earned,"masteries":masteries,"jewels":jewels,"plan":plan_ids}

func empty(cls: Variant,a: Dictionary) -> Dictionary:
	return _normalize({"version":3,"atlas":_id,"hash":_hash,"cls":P.atlas_class(cls),"characterId":a.get("characterId"),
		"revision":0,"allocated":[],"earned":a.get("earned"),"masteries":[],"jewels":[],"plan":[]},a)

func _change(s: Dictionary,a: Dictionary,op: String,key: Variant=null,value: Variant=null) -> Dictionary:
	var next := _normalize(s,a)
	if next.is_empty() or next.revision==P.MAX_SAFE: return {}
	match op:
		"sync": next.earned=a.earned
		"allocate": next.allocated.append(key)
		"refund":
			if key not in next.allocated: return {}
			next.allocated.erase(key)
			for field in ["masteries","jewels"]: next[field]=next[field].filter(func(p):return p[0]!=key)
		"reset":
			for field in ["allocated","jewels","masteries"]: next[field]=[]
		"plan": next.plan=value
		"masteries","jewels":
			if not P.text(key): return {}
			next[op]=next[op].filter(func(p):return p[0]!=key)
			if value!=null: next[op].append([key,value])
	next.revision+=1
	return _normalize(next,a)

func sync_points(s: Dictionary,a: Dictionary) -> Dictionary:
	return _change(s,a,"sync")

func allocate(s: Dictionary,key: Variant,a: Dictionary) -> Dictionary:
	return _change(s,a,"allocate",key)

func refund(s: Dictionary,key: Variant,a: Dictionary) -> Dictionary:
	return _change(s,a,"refund",key)

func reset(s: Dictionary,a: Dictionary) -> Dictionary:
	return _change(s,a,"reset")

func plan(s: Dictionary,ids: Variant,a: Dictionary) -> Dictionary:
	return _change(s,a,"plan",null,ids)

func mastery(s: Dictionary,key: Variant,choice: Variant,a: Dictionary) -> Dictionary:
	return _change(s,a,"masteries",key,choice)

func socket(s: Dictionary,key: Variant,jewel: Variant,a: Dictionary) -> Dictionary:
	return _change(s,a,"jewels",key,jewel)

func balance(s: Dictionary,a: Dictionary) -> Dictionary:
	if _normalize(s,a).is_empty(): return {}
	var spent := 0
	for key in s.allocated: spent+=_nodes[key].cost
	return {"spent":spent,"remaining":s.earned.size()-spent}

func quote(s: Dictionary,target: Variant,a: Dictionary) -> Dictionary:
	var funds := balance(s,a)
	if funds.is_empty() or not _nodes.has(target) or _nodes[target].has("root"): return {}
	var selected := {}
	var slots := 3
	for key in s.allocated:
		selected[key]=true
		slots-=int(_nodes[key].kind=="clave")
	var route := _route(_roots[s.cls],target,selected,slots)
	if not route.is_empty(): route.affordable=route.cost<=funds.remaining
	return route

func serialize(s: Dictionary,a: Dictionary) -> String:
	var checked := _normalize(s,a)
	return "" if checked.is_empty() else JSON.stringify(checked,"",false)

func deserialize(raw: String,a: Dictionary,expected_revision: Variant=null) -> Dictionary:
	var parsed: Variant=JSON.parse_string(raw)
	if not parsed is Dictionary: return {}
	var checked := _normalize(parsed,a)
	if expected_revision!=null and (not P.natural(expected_revision) or checked.get("revision")!=expected_revision): return {}
	return checked
