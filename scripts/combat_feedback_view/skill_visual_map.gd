extends RefCounted
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const CLASSES=["guerrero","cazador","arcanista","paladin","asesino","nigromante","monje"]
const FAMILIES={
	"melee":["single","melee","knock","blades"],
	"projectile":["proj","fan","spiral","e_barrage","boomer","barrage","rain","meteor","e_meteor"],
	"area":["aoe","zone","overload","storm","e_ring","ring","explosion","blackhole","e_blackhole","pulse","frostnova","ult_cata","ult_titan"],
	"dash":["dash","e_blink","blink","leap","charge","recall"],
	"beam":["beam","drain","chain","e_chain","siphon"],
	"guard":["shield","absorb","ward"],
	"heal":["heal"],
	"summon":["summon","e_summon","totem","turret"],
	"status":["buff","haste","curse","pull","orbit","mark","contagio","ult_deadly","ult_holy","ult_shadow","ult_plague","ult_thousand","echo"],
	"element":["element"]
}
static func family(kind:String)->String:
	for f in FAMILIES:
		if kind in FAMILIES[f]: return f
	return ""
static func describe(skill_id:String,rune_index:int=-1)->Dictionary:
	var plan:=Spec.compose(skill_id,rune_index)
	if plan.is_empty(): return {}
	var operations:= []
	for op in plan.operations:
		var f:=family(op.kind)
		if f.is_empty(): return {}
		if bool(op.params.get("channel",false)) and f not in ["heal","guard"]: f="beam" if f=="beam" else "area"
		operations.append({"kind":op.kind,"family":f,"trigger":op.trigger})
	return {"skillId":skill_id,"runeIndex":rune_index,"operations":operations,"element":str(plan.legacyParams.get("el","")) if plan.legacyParams.get("el","") is String else "","status":plan.status}
