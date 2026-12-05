extends RefCounted
## 023C: no item, earned XP, cooldown or wallet mutations. Exact candidate.
const Skills=preload("res://scripts/skill_core/skill_loadout.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Atlas=preload("res://scripts/passives/passive_atlas.gd")
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
const BRANCHES=["ofensiva","defensiva","utilidad","dominio"]
const MAX_REV=9007199254740991
static func _natural(v:Variant,maximum:int)->bool:
	return (v is int or v is float) and is_finite(v) and floor(v)==v and v>=0 and v<=maximum
static func _id(v:Variant)->bool:
	return v is String and not v.strip_edges().is_empty() and v.length()<=128
static func capture(character_id:String,cls:String,skills:Dictionary,passives:Dictionary,paragon:Dictionary)->Dictionary:
	if not _id(character_id) or skills.get("characterId")!=character_id or passives.get("characterId")!=character_id or Catalog.canonical(cls)!=skills.get("cls") or skills.get("cls")!=passives.get("cls"): return {}
	for key in ["slots","runes"]:
		if not skills.has(key): return {}
	for key in ["allocated","masteries","plan","jewels","hash","atlas"]:
		if not passives.has(key): return {}
	var value={"schema":"edran-preset-1","characterId":character_id,"cls":skills.cls,
		"slots":skills.slots,"runes":skills.runes,"allocated":passives.allocated,"masteries":passives.masteries,
		"plan":passives.plan,"jewels":passives.jewels,"atlas":passives.atlas,"atlasHash":passives.hash,"paragon":paragon}
	return value.duplicate(true)
static func _skills(p:Dictionary,a:Dictionary)->Dictionary:
	if not _natural(a.get("skillRevision"),MAX_REV-1): return {}
	var candidate={"schema":"edran-skills-1","characterId":p.characterId,"cls":p.cls,"revision":int(a.skillRevision)+1,"slots":p.get("slots"),"runes":p.get("runes")}
	if not candidate.runes is Dictionary: return {}
	candidate=candidate.duplicate(true)
	for id in candidate.runes:
		if not _natural(candidate.runes[id],4): return {}
		candidate.runes[id]=int(candidate.runes[id])
	if not Skills.validate(candidate,{"characterId":a.characterId,"cls":a.cls,"level":int(a.level)}): return {}
	for i in candidate.slots.size():
		var id:String=candidate.slots[i]
		var s:=Catalog.get_skill(id)
		if s.unlockLevel>a.level or not Spec.supports(s,Catalog.get_rune(id,candidate.runes.get(id,-1))):
			var current:Variant=a.get("currentSkills")
			if not current is Dictionary or not Skills.validate(current,{"characterId":a.characterId,"cls":a.cls,"level":int(a.level)}) or current.revision!=a.skillRevision or current.slots[i]!=id or current.runes.get(id,-1)!=candidate.runes.get(id,-1): return {}
	return candidate
static func _atlas(p:Dictionary,a:Dictionary)->Dictionary:
	if not _natural(a.get("atlasRevision"),MAX_REV-1) or not a.get("earned") is Array or not a.get("ownedJewels") is Array: return {}
	var atlas=Atlas.pilot()
	var authority={"characterId":a.characterId,"cls":a.cls,"earned":a.earned,"jewels":a.ownedJewels}
	var candidate={"version":3,"atlas":p.get("atlas"),"hash":p.get("atlasHash"),"characterId":a.characterId,"cls":p.cls,
		"revision":int(a.atlasRevision)+1,"allocated":p.get("allocated"),"earned":a.earned,"masteries":p.get("masteries"),"jewels":p.get("jewels"),"plan":p.get("plan")}
	var raw:String=atlas.serialize(candidate,authority)
	return atlas.deserialize(raw,authority) if not raw.is_empty() else {}
static func _paragon(p:Dictionary,a:Dictionary)->Dictionary:
	if not _natural(a.get("paragonRank"),MAX_REV) or not p.get("paragon") is Dictionary or p.paragon.size()!=4: return {}
	var remaining:int=int(a.paragonRank) if a.level==70 else 0
	var out:Dictionary={}
	for id in BRANCHES:
		if not _natural(p.paragon.get(id),remaining): return {}
		out[id]=int(p.paragon[id])
		remaining-=out[id]
	return out
static func quote(preset:Dictionary,authority:Dictionary)->Dictionary:
	var q={"allowed":false,"reason":"invalid","changes":{},"warnings":[]}
	if preset.get("schema")!="edran-preset-1" or preset.size()!=12 or not _id(authority.get("characterId")) or preset.get("characterId")!=authority.characterId or not authority.get("cls") is String or preset.get("cls")!=Catalog.canonical(authority.cls): return q
	if not _natural(authority.get("level"),70) or authority.level<1: return q
	if not is_same(authority.get("inRefuge"),true): q.reason="refuge_required"; return q
	var s:=_skills(preset,authority)
	if s.is_empty(): q.reason="skill_locked_or_pending"; return q
	var a:=_atlas(preset,authority)
	if a.is_empty(): q.reason="atlas_invalid"; return q
	var g:=_paragon(preset,authority)
	if g.is_empty(): q.reason="paragon_budget"; return q
	q.allowed=true
	q.reason="ok"
	q.warnings=["El preset no modifica inventario, XP, recargas ni concede puntos. Aplicación sólo mediante transacción de A."]
	q.changes={"skills":s,"passives":a,"paragon":g,"expectedSkillRevision":int(authority.skillRevision),"expectedAtlasRevision":int(authority.atlasRevision)}
	return q
static func validate(preset:Dictionary,authority:Dictionary)->bool:
	return quote(preset,authority).allowed
