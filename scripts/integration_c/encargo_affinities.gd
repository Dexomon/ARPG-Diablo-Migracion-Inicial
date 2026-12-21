extends RefCounted
## Design sandbox. Operates on an isolated reference value, never on player stats.
## Absolute percentage of the reference. Positive means beneficial, including costs.
const METRICS := {
	"life":["Vida máxima",3,1],
	"armor":["Armadura",6,1],
	"resist":["Resistencia",6,1],
	"dodge":["Índice de esquiva",6,1],
	"hit":["Daño básico",3,1],
	"spell":["Daño de habilidades",2,1],
	"crit":["Daño crítico adicional",4,1],
	"speed":["Ataques por segundo",2,1],
	"restore":["Recurso generado",5,1],
	"heal":["Curación de poción",5,1],
	"cost":["Coste de recurso",3,-1],
	"recovery":["Tiempo de recarga",2,-1],
	"sprint":["Gasto al correr",5,-1]
}
## First three strengths, last three tradeoffs. No permanent penalties to XP or loot.
const PROPOSALS := {
	"human":[],
	"orvel":["armor","life","hit","speed","dodge","sprint"],
	"lethari":["crit","dodge","recovery","life","armor","heal"],
	"sairen":["resist","restore","sprint","armor","hit","crit"],
	"khorai":["armor","sprint","cost","dodge","recovery","heal"],
	"avarim":["dodge","speed","sprint","life","armor","hit"],
	"nethren":["life","resist","heal","speed","sprint","cost"],
	"demares":["spell","resist","cost","life","heal","hit"],
	"gharok":["hit","life","crit","resist","cost","recovery"],
	"mavari":["speed","dodge","crit","armor","resist","heal"],
	"drakhen":["spell","armor","resist","cost","sprint","speed"],
	"durgan":["armor","hit","heal","dodge","sprint","spell"],
	"tharun":["life","hit","armor","speed","dodge","recovery"],
	"zareth":["dodge","restore","resist","life","heal","crit"],
	"grivak":["recovery","cost","speed","life","hit","resist"],
	"vaelun":["sprint","dodge","heal","armor","crit","spell"],
	"kireth":["armor","speed","restore","heal","crit","sprint"],
	"elyndar":["heal","life","restore","speed","sprint","hit"]
}

static func changes(key: String) -> Dictionary:
	if not PROPOSALS.has(key):
		return {}
	var result := {}
	for i in PROPOSALS[key].size():
		var id: String = PROPOSALS[key][i]
		var metric: Array = METRICS[id]
		result[id] = int(metric[1])*int(metric[2])*(1 if i<3 else -1)
	return result

static func preview(key: String, reference: Dictionary) -> Dictionary:
	# Fractions are relative, including critical damage. No rounding or caps here.
	var percentages := changes(key)
	if not PROPOSALS.has(key) or reference.is_empty():
		return {}
	var values := {}
	for id in reference:
		var v: Variant = reference[id]
		if not METRICS.has(id) or not (v is int or v is float) or not is_finite(v) or v<0:
			return {}
		var adjusted := float(v)*(1.0+float(percentages.get(id,0))/100.0)
		if not is_finite(adjusted):
			return {}
		values[id] = v if key == "human" else adjusted
	return values

static func describe(key: String, strengths: bool) -> String:
	var rows := PackedStringArray()
	if not PROPOSALS.has(key):
		return ""
	if key=="human": return ""
	var start := 0 if strengths else 3
	var percentages := changes(key)
	for i in range(start,start+3):
		var id: String = PROPOSALS[key][i]
		var percent: int = percentages[id]
		rows.append("%s  %s%d%%"%[METRICS[id][0],"+" if percent>0 else "−",absi(percent)])
	return "\n".join(rows)
