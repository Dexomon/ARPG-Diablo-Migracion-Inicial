extends RefCounted

const C := preload("curves.gd")
const Combat := preload("combat.gd")
const WEIGHTS := {"casco":0.20,"pecho":0.40,"guantes":0.15,"botas":0.25}
const POINTS := {"arma":100,"casco":70,"pecho":100,"guantes":70,"botas":60,"anillo":60,"amuleto":80}
const RARITY := {"común":1.0,"poco común":1.08,"épico":1.20,"legendario":1.30,"mítico":1.40}

static func piece_budget(slot: String, rarity: String) -> float:
	if not POINTS.has(slot) or not RARITY.has(rarity): return NAN
	return POINTS[slot]*RARITY[rarity]

# Adaptador numérico de 007C2 para una pieza ya autorizada por el consumidor.
static func base_stats(slot: String, ilvl: Variant, aps: float) -> Dictionary:
	var q := C.budget(ilvl)
	if q.is_empty() or not POINTS.has(slot) or not C.amount(aps,3) or aps < 0.5: return {}
	var ref := C.reference_power(70)
	var w: float = WEIGHTS.get(slot,0.)
	var k := Combat.constant_k(70)
	return {"weapon":ref.dps * 0.5 * q.offense / aps if slot=="arma" else 0.,
		"health":w*ref.health*0.5*q.health,"armor":w*k*0.25*minf(q.health,3),
		"resistance":w*k*0.2*minf(q.health,3)}
