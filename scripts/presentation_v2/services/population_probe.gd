extends RefCounted
## Adapter for #158; no reference to Arena, no state changes.
const KEYS := ["remaining","pending","active","dormant","liveNodes","peakLiveNodes","lastBatch","lastTickUsec"]
static func validate(snapshot: Variant) -> Dictionary:
	if not snapshot is Dictionary or not snapshot.get("zoneId") is String or snapshot.zoneId.is_empty(): return {}
	if not snapshot.get("balanced") is bool or not snapshot.balanced: return {}
	var out := {"zoneId":snapshot.zoneId,"balanced":true}
	for key in KEYS:
		var value: Variant = snapshot.get(key)
		if not value is int or value < 0: return {}
		out[key] = value
	if out.liveNodes != out.active + out.dormant or out.remaining != out.liveNodes + out.pending or out.peakLiveNodes < out.liveNodes: return {}
	return out

static func from_provider(provider: Callable) -> Dictionary:
	if not provider.is_valid(): return {}
	return validate(provider.call())

static func fixture(logical: int, active: int, dormant: int = 0) -> Dictionary:
	if logical not in [640,832] or active not in [32,64,128,256] or dormant < 0 or active+dormant>logical: return {}
	return validate({"zoneId":"f0","remaining":logical,"pending":logical-active-dormant,"active":active,"dormant":dormant,"liveNodes":active+dormant,"peakLiveNodes":active+dormant,"lastBatch":0,"lastTickUsec":0,"balanced":true})
