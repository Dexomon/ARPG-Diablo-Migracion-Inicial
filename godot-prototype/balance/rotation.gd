extends RefCounted

const Combat := preload("combat.gd")
const C := preload("curves.gd")

static func simulate(stats: Dictionary, mode: String, seconds: float, uptime: float) -> Dictionary:
	if mode not in ["basic","main","mixed","multi"] or not C.amount(seconds,3600) or seconds < 1 or not C.amount(uptime,1) or uptime < 0.01: return {}
	for key in ["weapon","flat","additive","skillDamage","resourceGeneration","critChance","critExtra","attacksPerSecond","cooldown","resourceCost"]:
		if not C.amount(stats.get(key)): return {}
	if stats.attacksPerSecond<=0 or stats.cooldown>0.4 or stats.resourceCost>0.35: return {}
	var a := {"weapon":stats.weapon,"flat":stats.flat,"additive":stats.additive+stats.skillDamage,
		"critChance":stats.critChance,"critExtra":stats.critExtra,"attacksPerSecond":stats.attacksPerSecond,"coefficient":1.3}
	var basic := Combat.attack(a)
	var hits := 4 if mode=="multi" else 1
	a.coefficient = 3.3 / hits
	a.hitsPerAttack = hits
	var main := Combat.attack(a)
	if basic.is_empty() or main.is_empty(): return {}
	var step: float = 1.0 / stats.attacksPerSecond / uptime
	var resource := 100.0 if mode=="main" else 0.0
	var cost: float = 30*(1-stats.resourceCost)
	var gain: float = 20*(1+stats.resourceGeneration)
	if not is_finite(gain): return {}
	var ready := 0.0
	var total := 0.0
	var basics := 0
	var mains := 0
	var idle := 0
	for i in range(floori(seconds/step+1e-10)):
		var t := i*step
		if mode!="basic" and resource>=cost and t+1e-10>=ready:
			resource-=cost
			total+=main.expected*hits
			mains+=1
			ready=t+(1.5 if mode=="multi" else 0.)*(1-stats.cooldown)
		elif mode=="main":
			idle+=1
		else:
			resource=minf(100,resource+gain)
			total+=basic.expected
			basics+=1
	if not is_finite(total): return {}
	return {"dps":total/seconds,"total":total,"seconds":seconds,"basicUses":basics,"mainUses":mains,"idle":idle,"resource":resource}
