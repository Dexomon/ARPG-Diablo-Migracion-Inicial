extends RefCounted
## Per-visit, per-tick diagnostic. Supply only groups still within radius.
## 'distance' follows Population._nearby_pending (squared world units).
var _ages := {}

func order(nearby: Array, budget: int) -> Array:
	var next := {}
	var result := []
	if budget<=0: return []
	for group in nearby:
		if not group is Dictionary or not group.get("key") is String or group.key.is_empty() or next.has(group.key):
			return []
		if typeof(group.get("size"))!=TYPE_INT or group.size<=0 or group.size>budget: return []
		if typeof(group.get("distance")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(group.distance) or group.distance<0: return []
		var age := int(_ages.get(group.key,-1))+1
		next[group.key]=age
		result.append({"key":group.key,"ticks":age,"meters":sqrt(group.distance),"members":group.size})
	_ages=next
	result.sort_custom(func(a,b):
		if a.ticks!=b.ticks: return a.ticks>b.ticks
		if a.meters!=b.meters: return a.meters<b.meters
		return a.key<b.key)
	return result

# Proposal only. The runtime still validates the formation before spawning.
static func select(ordered: Array, budget: int) -> Array:
	var keys := []
	for item in ordered:
		if item.members<=budget:
			keys.append(item.key)
			budget-=item.members
	return keys
