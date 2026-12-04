extends RefCounted
## 021C — experimental values, not applied to the player. Source: pilot labels;
## values intentionally proposed, not a legacy numerical oracle.
const Atlas=preload("res://scripts/passives/atlas_catalog.gd")
# Ratio stats and absolute stats are explicitly separated.
const UNITS={"str":"points","dex":"points","int":"points","vit":"points","armor":"points","resistance":"points","additive":"ratio","healthPct":"ratio","skillDamage":"ratio","critChance":"ratio","critExtra":"ratio","attacksPerSecond":"absolute_aps","resourceGeneration":"ratio","resourceCost":"ratio","cooldown":"ratio","block":"ratio","dodge":"ratio","reduction":"ratio","jewelSocket":"socket"}
const MAGNITUDES={"str":3.0,"dex":3.0,"int":3.0,"vit":3.0,"armor":6.0,"resistance":3.0,"additive":.012,"healthPct":.015,"skillDamage":.015,"critChance":.003,"critExtra":.012,"attacksPerSecond":.012,"resourceGeneration":.02,"resourceCost":.005,"cooldown":.005,"block":.004,"dodge":.004,"reduction":.003,"jewelSocket":1.0}
# Deliberate role-oriented sequences, one entry per node, aligned with its label.
const PATHS={
	"hierro":["str","str","armor","critChance","vit","attacksPerSecond","additive","block","skillDamage","jewelSocket","critChance","block"],
	"rastreo":["dex","dodge","critChance","critExtra","armor","dodge","skillDamage","additive","skillDamage","jewelSocket","critChance","critExtra"],
	"canal":["resourceGeneration","skillDamage","int","resourceCost","cooldown","resourceGeneration","skillDamage","cooldown","skillDamage","jewelSocket","skillDamage","resourceCost"],
	"egida":["block","armor","vit","block","resourceGeneration","resistance","reduction","healthPct","block","jewelSocket","block","reduction"],
	"sigilo":["dex","dodge","critChance","critExtra","dodge","resourceGeneration","critChance","skillDamage","additive","jewelSocket","critExtra","critChance"],
	"vinculos":["int","healthPct","skillDamage","cooldown","resourceGeneration","vit","healthPct","skillDamage","skillDamage","jewelSocket","skillDamage","healthPct"],
	"cadencia":["dex","attacksPerSecond","resourceGeneration","additive","dodge","resourceCost","attacksPerSecond","skillDamage","cooldown","jewelSocket","critChance","attacksPerSecond"],
	"vitalidad":["vit","healthPct","vit","resourceGeneration","healthPct","vit","healthPct","healthPct","healthPct","jewelSocket","healthPct","healthPct","vit","healthPct","resourceGeneration","healthPct","vit","healthPct"],
	"resguardo":["armor","resistance","block","armor","resistance","dodge","reduction","block","reduction","jewelSocket","reduction","reduction","armor","resourceGeneration","armor","resistance","block","reduction"]
}
static func _mod(stat:String,scale:float)->Dictionary:
	return {"stat":stat,"operator":"add","unit":UNITS[stat],"value":MAGNITUDES[stat]*scale}
static func proposed_node(id:String)->Dictionary:
	var node:Dictionary={}
	for candidate in Atlas.NODES:
		if candidate.id==id: node=candidate; break
	if node.is_empty() or node.has("root"): return {}
	var p:=id.split("-")
	var stat:String=PATHS[p[0]][p[1].to_int()-1]
	var scale:float=2.0 if node.kind=="notable" else (2.5 if node.kind=="especialización" else (3.5 if node.kind=="clave" else 1.0))
	var mod:=_mod(stat,scale)
	var options:Dictionary={}
	var condition:="always"
	if node.kind=="engarce": condition="requires_verified_jewel"
	elif node.kind=="maestría":
		condition="chosen_mastery_only"
		options={"precisión":_mod(stat,2.0),"continuidad":_mod("resourceGeneration",2.0)}
		mod.value=0.0
	elif node.kind=="especialización":
		condition="skill_cast" if stat=="skillDamage" else "always"
	elif node.kind=="clave": condition="always"
	return {"id":id,"label":node.label,"discipline":node.discipline,"kind":node.kind,"cost":node.cost,
		"stat":mod.stat,"operator":mod.operator,"unit":mod.unit,"value":mod.value,"condition":condition,
		"counterweight":"Coste %d de Atlas; límite de 3 claves; elección excluyente de maestría."%node.cost,
		"source":"Intención de "+node.label+" (Atlas piloto PAS-01), magnitud propuesta 021C",
		"status":"experimental_not_active","options":options}
static func list_proposals()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for n in Atlas.NODES:
		if not n.has("root"): out.append(proposed_node(n.id))
	return out
static func validate_proposal(row:Dictionary)->bool:
	if not row.get("id") is String: return false
	var expected:=proposed_node(row.id)
	return not expected.is_empty() and expected==row
# This is explicitly an offline preview, never a combat modifier provider.
static func preview(ids:Array,chosen:Dictionary={},level:int=1)->Dictionary:
	if level<1 or level>70 or ids.size()>120: return {}
	var seen:Dictionary={}
	var total:Dictionary={}
	var spent:=0
	var keys:=0
	for id in ids:
		if not id is String or seen.has(id): return {}
		var row:=proposed_node(id)
		if row.is_empty(): return {}
		seen[id]=true
		spent+=row.cost
		keys+=int(row.kind=="clave")
		if spent>level or keys>3: return {}
		if row.kind=="engarce": continue
		var stat:String=row.stat
		var value:float=row.value
		if row.kind=="maestría":
			if not chosen.has(id): continue
			if chosen[id] not in row.options: return {}
			var choice:Dictionary=row.options[chosen[id]]
			stat=choice.stat
			value=choice.value
		total[stat]=total.get(stat,0.0)+value
	for id in chosen:
		if not seen.has(id) or proposed_node(id).kind!="maestría": return {}
	return {"status":"proposal_only","spent":spent,"rawDeltas":total,"notValidatedRoute":true}
