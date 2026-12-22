extends RefCounted

const ORDINARY := {
	"rubi": {"weapon":["additive",0.045],"armor":["skillDamage",0.025],"jewelry":["additive",0.03]},
	"zafiro": {"weapon":["resourceGeneration",0.04],"armor":["healthPct",0.03],"jewelry":["resourceGeneration",0.03]},
	"esmeralda": {"weapon":["critExtra",0.05],"armor":["critChance",0.006],"jewelry":["critChance",0.01]},
	"topacio": {"weapon":["resourceCost",0.025],"armor":["cooldown",0.015],"jewelry":["cooldown",0.02]},
	"amatista": {"weapon":["healPerProc",0.0015],"armor":["healPerProc",0.001],"jewelry":["healPerProc",0.0012]},
	"diamante": {"weapon":["reduction",0.006],"armor":["reduction",0.008],"jewelry":["block",0.006]}
}
const LEGENDARY := {
	"coloso": {"stat":"healthPct","base":0.05,"extra":0.1,"condition":null},
	"depredador": {"stat":"additive","base":0.04,"extra":0.12,"condition":"afterDodge"},
	"abismo": {"stat":"skillDamage","base":0.04,"extra":0.12,"condition":"area"},
	"invocador": {"stat":"skillDamage","base":0.04,"extra":0.12,"condition":"summon"},
	"corona": {"stat":"skillDamage","base":0.04,"extra":0.12,"condition":"alternating"},
	"pulso": {"stat":"resourceGeneration","base":0.05,"extra":0.15,"condition":null}
}

const C := preload("../balance/curves.gd")
const LootRules := preload("rules.gd")
const FLAGS := ["afterDodge","area","summon","alternating"]
const FAMILY := {"arma":"weapon","casco":"armor","pecho":"armor","anillo":"jewelry","amuleto":"jewelry"}

static func valid_id(v: Variant) -> bool:
	if not v is String or v.to_utf16_buffer().size()>1024: return false
	for ch in v:
		var cp: int = ch.unicode_at(0)
		if cp not in LootRules.WHITESPACE and not (cp>=8192 and cp<=8202): return true
	return false

static func rank_cost(rank_value: Variant) -> int:
	return 20+2*int(rank_value) if C.integer(rank_value,0,99) else -1

static func gem(input: Variant) -> Dictionary:
	if not input is Dictionary or not valid_id(input.get("id")): return {}
	var kind: Variant = input.get("kind")
	var type: Variant = input.get("type")
	var rank_value: Variant = input.get("rank")
	var xp: Variant = input.get("xp",0)
	if kind=="ordinary" and ORDINARY.has(type):
		if not C.integer(rank_value,1,10) or not C.integer(xp,0,0): return {}
	elif kind=="legendary" and LEGENDARY.has(type):
		if not C.integer(rank_value,0,100): return {}
		if not C.integer(xp,0,0 if rank_value==100 else rank_cost(rank_value)-1): return {}
	else: return {}
	return {"id":input.id,"type":type,"kind":kind,"rank":int(rank_value),"xp":int(xp)}

static func valid_conditions(conditions: Dictionary) -> bool:
	for k in conditions:
		if k not in FLAGS or not conditions[k] is bool: return false
	return true

static func gem_effect(input: Dictionary,slot: String,conditions: Dictionary={}) -> Dictionary:
	var g := gem(input)
	if g.is_empty() or not FAMILY.has(slot) or not valid_conditions(conditions): return {}
	if g.kind=="ordinary":
		var entry: Array = ORDINARY[g.type][FAMILY[slot]]
		return {"stat":entry[0],"value":entry[1]*g.rank/10.0,"active":true}
	var rule: Dictionary = LEGENDARY[g.type]
	var active: bool = rule.condition==null or conditions.get(rule.condition,false)
	return {"stat":rule.stat,"value":rule.base+rule.extra*g.rank/(g.rank+30) if active else 0.,"active":active}
