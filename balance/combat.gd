extends RefCounted

const C := preload("curves.gd")

static func attack(input: Dictionary) -> Dictionary:
	var a := {"flat":0., "coefficient":1., "mainStat":0., "additive":0., "special":1.,
		"critChance":0., "critExtra":0., "attacksPerSecond":input.get("hitsPerSecond", 1.), "hitsPerAttack":1}
	a.merge(input, true)
	for key in ["weapon","flat","coefficient","mainStat","additive","special"]:
		if not C.amount(a.get(key)): return {}
	if not C.amount(a.critChance, 0.6) or not C.amount(a.critExtra, 2) or not C.amount(a.attacksPerSecond, 3): return {}
	if not C.integer(a.hitsPerAttack, 1) or a.get("hitsPerSecond", a.attacksPerSecond) != a.attacksPerSecond: return {}
	var raw: float = (float(a.weapon) + a.flat) * a.coefficient * (1 + (a.additive + 0.0025 * a.mainStat)) * a.special
	var critical: float = raw * (1 + a.critExtra)
	var expected: float = raw * (1 + a.critChance * a.critExtra)
	var dps: float = expected * a.attacksPerSecond * a.hitsPerAttack
	if not is_finite(critical) or not is_finite(dps): return {}
	return {"raw":raw, "critical":critical, "expected":expected, "dps":dps}

static func constant_k(level: Variant) -> float:
	return 100 * pow(1.04, level - 1) if C.integer(level, 1, 70) else NAN

static func mitigation(level: Variant, rating: Variant, kind: String) -> float:
	if not C.integer(level, 1, 70) or not C.amount(rating) or kind not in ["physical","elemental"]: return NAN
	return minf(0.6 if kind == "physical" else 0.5, rating / (rating + constant_k(level)))

static func defense(input: Dictionary) -> Dictionary:
	var a := {"physical":0., "elemental":0., "armor":0., "resistance":0., "reduction":0., "block":0., "dodge":0., "shield":0.}
	a.merge(input, true)
	for key in ["physical","elemental","armor","resistance","shield","health"]:
		if not C.amount(a.get(key)): return {}
	if not C.integer(a.get("level"),1,70) or not C.amount(a.reduction,0.25) or not C.amount(a.block,0.3) or not C.amount(a.dodge,0.25): return {}
	var incoming: float = float(a.physical) + a.elemental
	if not is_finite(incoming) or incoming == 0: return {}
	var after: float = a.physical * (1 - mitigation(a.level,a.armor,"physical")) + a.elemental * (1 - mitigation(a.level,a.resistance,"elemental"))
	var hit: float = after * (1 - a.reduction)
	var blocked := hit * 0.7
	var loss := maxf(0,hit - a.shield)
	var block_loss := maxf(0,blocked - a.shield)
	var fraction: float = after / incoming * (1-a.reduction) * (1-a.dodge) * (1-0.3*a.block)
	var ehp: float = (float(a.health)+a.shield)/fraction
	if not is_finite(ehp): return {}
	return {"hit":hit,"blockedHit":blocked,"normalLoss":loss,"blockedLoss":block_loss,
		"expectedLoss":(1-a.dodge)*((1-a.block)*loss+a.block*block_loss),"effectiveHealth":ehp}
