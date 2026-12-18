extends RefCounted
const Circles = preload("res://scripts/world_v2/faction_reputation_objectives/commissions.gd")

static func graph(act: int) -> Dictionary:
	var group := Circles.catalog(act)
	if group.is_empty(): return {}
	var edges := {}
	for i in 2:
		var order: Dictionary=group.orders[i]
		var end: String=order.id+"/return"
		edges[order.id]=[order.choices[0].id,order.choices[1].id]
		for choice in order.choices:
			edges[choice.id]=[end]
		edges[end]=[group.orders[1].id] if i==0 else []
	return edges

# Ordered evidence from A, one branch per order. A blocked next order does
# not prevent return or invalidate the previous confirmed return.
static func project(act: int, eligible: Array, decisions: Array, returns: Array, hubs: Array) -> Dictionary:
	var group := Circles.catalog(act)
	var links := graph(act)
	if links.is_empty() or decisions.size()>2 or returns.size()>decisions.size() or decisions.size()>returns.size()+1: return {}
	var history := []
	for i in 2:
		var order: Dictionary=group.orders[i]
		if i==decisions.size():
			return {"state":"choose" if order.id in eligible and order.hub in hubs else "waiting","order":order.id,"history":history}
		if decisions[i] not in links[order.id]: return {}
		history.append(decisions[i])
		if i==returns.size():
			return {"state":"return" if order.hub in hubs else "waiting_for_hub","hub":order.hub,"history":history}
		var receipt: Variant=returns[i]
		if not Circles.Tasks.Routes.Rules.shape(receipt,["order","hub"]) or receipt.order!=order.id or receipt.hub!=order.hub: return {}
	return {"state":"complete","history":history}
