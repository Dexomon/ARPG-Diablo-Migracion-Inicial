extends "gem_rules.gd"

const Loot := preload("api.gd")
const VERSION := "2.0-007E.1"

static func socketed_item(original: Dictionary) -> Dictionary:
	if not Loot.verify_generated(original): return {}
	var origin: Dictionary = original.origin
	var canonical := Loot.generate(origin,int(origin.seed),int(origin.ordinal))
	return {"version":VERSION,"original":canonical,"added":0,"sockets":canonical.sockets.duplicate()}

static func verify_socketed(input: Variant) -> Dictionary:
	if not input is Dictionary or input.get("version")!=VERSION or not input.get("original") is Dictionary: return {}
	var item := socketed_item(input.original)
	if item.is_empty(): return {}
	var original: Dictionary = item.original
	if not C.integer(input.get("added"),0,original.maxSockets-original.naturalSockets): return {}
	item.added=int(input.added)
	if not input.get("sockets") is Array or input.sockets.size()!=original.naturalSockets+item.added: return {}
	item.sockets=[]
	var ids := {}
	var has_legend := false
	for entry in input.sockets:
		if entry==null:
			item.sockets.append(null)
			continue
		var g := gem(entry)
		if g.is_empty() or ids.has(g.id): return {}
		if g.kind=="legendary":
			if has_legend or original.origin.encounterLevel!=70: return {}
			has_legend=true
		ids[g.id]=true
		item.sockets.append(g)
	return item

static func socket_quote(input: Dictionary, method: Variant="catalyst", catalyst: Variant="universal") -> Dictionary:
	var item := verify_socketed(input)
	if item.is_empty(): return {}
	var n: int = item.sockets.size()
	if n>=item.original.maxSockets: return {}
	var gold := roundi(2000*(1+.05*maxf(0,item.original.ilvl-70))*(1<<n))
	if method=="materials": return {"gold":gold*2,"dust":5*(1<<n)}
	if method!="catalyst" or catalyst not in ["universal",FAMILY[item.original.slot]]: return {}
	return {"gold":gold,catalyst:2 if n==2 else 1}
