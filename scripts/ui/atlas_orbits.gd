extends RefCounted
## Positions only. The authority owns all nodes, links, costs and effects.
const PETAL := [[0,766],[-94,700],[-134,615],[-123,494],[-157,413],[-108,355],[-55,468],[-42,386],[47,386],[128,444],[139,555],[42,512],[67,647]]
const INNER := [[13,66],[112,15],[57,-46],[-16,-84],[-107,-33],[-76,10],[-63,70],[-41,160],[-52,218],[10,228],[60,181]]
const OUTER := [[148,282],[80,319],[3,336],[-69,326],[-132,289],[-126,392],[-78,460],[0,484],[78,460],[136,410],[131,350]]

static func point(region: int, index: int, has_root: bool) -> Vector2:
	var slot := index if has_root else index+1
	if region in [8,9] and slot <= 18:
		if slot <= 7:
			var angle := (slot-4)*PI/4.0+(-.13 if region==8 else .13)
			return Vector2.UP.rotated(angle)*(167.0 if region==8 else 263.0)
		var pair: Array = (INNER if region==8 else OUTER)[slot-8]
		return Vector2(pair[0],pair[1])
	if region<=7 and slot<PETAL.size():
		var leaf: Array = PETAL[slot]
		return Vector2(leaf[0],-leaf[1]).rotated((region-4)*PI/4.0)
	# Later catalogues grow outward with no fixed canvas size. Further
	# bands have more sectors, keeping neighbouring wells separated.
	return Vector2.INF

static func extend_ring(index: int) -> Vector2:
	var radius := 900.0
	while true:
		var capacity := floori(TAU*radius/90.0)
		if index < capacity:
			return Vector2.UP.rotated(TAU*index/capacity)*radius
		index -= capacity
		radius += 100.0
	return Vector2.ZERO
