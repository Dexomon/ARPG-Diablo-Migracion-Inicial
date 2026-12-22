extends "gem_workshop.gd"

static func contributions(equipment: Array, character_class: String, level: Variant, conditions: Dictionary={}) -> Dictionary:
	if not C.integer(level,1,70) or not Loot.Stats.MAIN.has(character_class) or not valid_conditions(conditions): return {}
	var s := workshop({"items":equipment,"loose":[],"wallet":{}})
	if s.is_empty(): return {}
	var result := {"permanent":[],"conditional":[],"effects":[],"contributions":[],"healPerProc":0.0,"legendaryCount":0}
	var occupied := {}
	var legends := {}
	for item in s.items:
		var original: Dictionary = item.original
		if occupied.has(original.slot) or not Loot.can_equip(original,character_class,int(level)): return {}
		occupied[original.slot]=true
		for g in item.sockets:
			if g==null: continue
			var conditional := false
			if g.kind=="legendary":
				if legends.has(g.type) or legends.size()==3 or level!=70: return {}
				legends[g.type]=true
				conditional=LEGENDARY[g.type].condition!=null
			var effect := gem_effect(g,original.slot,conditions)
			result.effects.append(effect.merged({"gemId":g.id}))
			if effect.stat=="healPerProc":
				result.healPerProc+=effect.value
			elif effect.active:
				var mod := {"id":"gema/"+g.id,"category":"gema","source":original.id,"stat":effect.stat,"value":effect.value}
				result.contributions.append(mod)
				result["conditional" if conditional else "permanent"].append(mod.duplicate())
	result.legendaryCount=legends.size()
	return result

static func gem_healing(max_health: float,heal_per_proc: float,procs_per_second: float,coefficient: float=1.) -> float:
	if not C.amount(max_health) or not C.amount(heal_per_proc) or not C.amount(procs_per_second) or not C.amount(coefficient,1): return NAN
	return max_health*minf(.03,heal_per_proc*procs_per_second*coefficient)
