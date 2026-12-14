extends RefCounted
## 007I1 receiveReward. Roll against the stable event ID, identify the owned
## instance by expedition claim so the same regional ID can recur after load.
const CAPACITY := 200
const ORDINARY := ["rubi", "zafiro", "esmeralda", "topacio", "amatista", "diamante"]
const LEGENDARY := ["coloso", "depredador", "abismo", "invocador", "corona", "pulso"]
const CHANCE := {"normal":0.05, "élite":0.20, "minijefe":0.50, "jefe":1.0, "fisura":1.0, "fisura-extrema":1.0}
const MASK := 0xffffffff

static func _hash(seed: int, label: String) -> int:
	var n := seed ^ 2166136261
	# The JS for-of loop takes the leading UTF-16 unit of each codepoint.
	for ch in label:
		var unit := ch.unicode_at(0)
		if unit >= 0x10000:
			unit = 0xd800 + ((unit - 0x10000) >> 10)
		n = ((n ^ unit) * 16777619) & MASK
	# Signed multipliers keep imul's low 32 bits within int64 at each step.
	n = ((n ^ (n >> 16)) * -2048144789) & MASK
	n = ((n ^ (n >> 13)) * -1028477387) & MASK
	return n ^ (n >> 16)

static func _missing(shop: Dictionary) -> Array:
	var types := LEGENDARY.duplicate()
	for gem in shop.loose:
		if gem.kind == "legendary":
			types.erase(gem.type)
	for piece in shop.items:
		for gem in piece.sockets:
			if gem != null and gem.kind == "legendary":
				types.erase(gem.type)
	return types

# Inputs are already canonical after economy_transact. Capacity is shared by
# both drops. As in the web source, ordinary rolls are processed first.
static func roll(shop: Dictionary, context: Dictionary, seed: int, claim: String) -> Array[Dictionary]:
	var drops: Array[Dictionary] = []
	var source: String = context.source
	if not CHANCE.has(source) or shop.loose.size() >= CAPACITY:
		return drops
	var id: String = context.rewardId
	if float(_hash(seed, id + "/gem")) / 4294967296.0 < CHANCE[source]:
		var kind: String = ORDINARY[_hash(seed, id + "/type") % ORDINARY.size()]
		var bonus := 1 if source in ["jefe", "fisura", "fisura-extrema"] else 0
		var rank := mini(8, 1 + floori(context.difficultyIndex * 0.30) + bonus)
		drops.append({"id":"gem/" + claim, "kind":"ordinary", "type":kind, "rank":rank, "xp":0})
	if source != "fisura-extrema" or context.playerLevel != 70 or context.difficultyIndex < 3:
		return drops
	if shop.loose.size() + drops.size() < CAPACITY:
		var available := _missing(shop)
		if not available.is_empty():
			var chosen: String = available[_hash(seed, id + "/legendary") % available.size()]
			drops.append({"id":"legendary/" + claim, "kind":"legendary", "type":chosen, "rank":0, "xp":0})
	return drops
