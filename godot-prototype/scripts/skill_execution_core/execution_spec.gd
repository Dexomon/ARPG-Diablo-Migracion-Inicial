extends RefCounted
## 020C: catalog-derived plans; no actor, timer, RNG, resource or damage mutation.
const RuneContract = preload("res://scripts/integration_c/c123_rune_contract.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const TYPES=["aoe","dash","proj","fan","heal","shield","zone","buff"]
const MAPPED_MX=["turret","beam","overload","totem","spiral","absorb","storm","e_barrage","e_chain","e_ring","e_meteor","e_summon","e_blink","e_blackhole","pulse","leap","rain","drain","blades","frostnova","orbit","mark","boomer","recall","charge","contagio","ult_titan","ult_deadly","ult_cata","ult_holy","ult_shadow","ult_plague","ult_thousand"]
const MAPPED_EF=["heal","ward","haste","summon","curse","siphon","knock","pull","zone","chain","barrage","ring","explosion","meteor","blackhole","blink"]
const ELEMENTS=["fire","poison","ice","shock","blood","void"]
const ADDITIVE=["inv","k"]
const FLAGS=["slow","pierce"]
const NUMERIC=["m","r","cost","cd","dur","dist","pct","pw"]
const MX_INFO={
	"orbit":{"durationMs":6000,"legacyDistance":55,"coefficient":.6,"count":"o3","angleSpeed":4,"intervalMs":450},
	"mark":{"durationMs":3000,"legacyDistance":90,"coefficient":6,"trigger":"expiry_or_death"},
	"boomer":{"durationMs":900,"returnMs":400,"speedPx":340,"coefficient":2,"intervalMs":400},
	"turret":{"durationMs":12000,"legacyDistance":260,"coefficient":.9,"intervalMs":700},
	"beam":{"legacyDistance":320,"halfWidthPx":16,"coefficient":3.5},
	"recall":{"durationMs":8000,"legacyDistance":70,"coefficient":2,"trigger":"second_cast"},
	"overload":{"legacyDistance":120,"coefficient":1,"resourceDivisor":12},
	"totem":{"durationMs":10000,"legacyDistance":95,"coefficient":.6,"intervalMs":500,"healFraction":.03},
	"spiral":{"count":14,"intervalMs":120,"angleStep":.55,"coefficient":1.1},
	"charge":{"count":8,"intervalMs":40,"stepPx":24,"legacyDistance":40,"coefficient":1.1,"pushPx":14},
	"absorb":{"durationMs":6000,"shieldFraction":.35,"legacyDistance":110,"coefficient":3},
	"contagio":{"legacyDistance":160,"spreadPx":150,"trigger":"death"},
	"storm":{"count":10,"intervalMs":500,"legacyDistance":300,"impactRadiusPx":45,"coefficient":2.2},
	"e_barrage":{"effect":"barrage","powerScale":1}, "e_summon":{"effect":"summon","powerScale":1},
	"e_chain":{"effect":"chain","powerScale":.5}, "e_ring":{"effect":"ring","powerScale":.5},
	"e_meteor":{"effect":"meteor","powerScale":.5}, "e_blink":{"effect":"blink","powerScale":.5},
	"e_blackhole":{"effect":"blackhole","powerScale":.5},
	"pulse":{"count":3,"intervalMs":300,"legacyDistance":60,"radiusStepPx":35,"coefficient":.8},
	"leap":{"count":6,"intervalMs":50,"legacyDistance":260,"fallbackPx":120,"impactMs":340,"impactRadiusPx":100,"coefficient":1.8},
	"rain":{"count":14,"intervalMs":140,"scatterPx":120,"legacyDistance":42,"coefficient":.7},
	"drain":{"legacyDistance":190,"maxTargets":5,"coefficient":1,"healFraction":.04},
	"blades":{"count":8,"intervalMs":200,"legacyDistance":75,"coefficient":.45},
	"frostnova":{"legacyDistance":170,"coefficient":1,"element":"ice"},
	"ult_titan":{"durationMs":10000,"damageBonus":1,"attackSpeedBonus":.5,"effect":"pulse","powerScale":2.5},
	"ult_deadly":{"durationMs":8000,"critDamageBonus":.4,"damageBonus":.2,"count":30,"intervalMs":100,"scatterPx":150,"legacyDistance":46,"coefficient":1.2},
	"ult_cata":{"count":5,"intervalMs":600,"scatterPx":110,"effect":"meteor","powerScale":.9,"extra":"frostnova"},
	"ult_holy":{"durationMs":10000,"healFraction":.4,"shieldFraction":.5,"damageBonus":.5,"reductionBonus":.15,"effect":"pulse","powerScale":2},
	"ult_shadow":{"durationMs":10000,"attackSpeedBonus":.5,"moveSpeedBonus":.4,"count":40,"intervalMs":250,"legacyDistance":75,"coefficient":.8},
	"ult_plague":{"legacyDistance":320,"coefficient":6,"element":"poison","healFraction":.25,"effect":"summon","powerScale":.5},
	"ult_thousand":{"durationMs":12000,"attackSpeedBonus":1,"damageBonus":.5,"effect":"blades","powerScale":2.5}
}

static func _fx(p:Dictionary)->Array:
	var value:Variant=p.get("fx",[])
	return value.duplicate() if value is Array else [value]
static func _plan(skill:Dictionary,rune:Dictionary)->Dictionary:
	if skill.is_empty(): return {}
	var p:Dictionary=skill.legacyParams.duplicate(true)
	var mods:Dictionary=rune.get("modifiers",{})
	var errors:Array[String]=[]
	for k in mods:
		if k in ADDITIVE: p[k]=p.get(k,0)+mods[k]
		elif k in FLAGS: p[k]=1
		elif k in NUMERIC:
			if k!="cost" and k!="pw": p[k]=p.get(k,0)*mods[k]
		else: errors.append("modifier:"+str(k))
	var mx:String=p.get("mx","")
	var fx:Array=_fx(p)
	var behavior:String=rune.get("behavior","")
	var element: String=rune.get("element","")
	var base_element:=str(p.get("el",""))
	if p.get("el") is float or p.get("el") is int: base_element=""
	if not element.is_empty(): p["el"]=element
	var kind:String=mx if not mx.is_empty() else skill.type
	if not mx.is_empty() and not MAPPED_MX.has(mx): errors.append("mx:"+mx)
	if mx.is_empty() and not TYPES.has(skill.type): errors.append("type:"+skill.type)
	# Channels are implemented by the held-input adapter; preserve the original type.
	for f in fx:
		if f not in MAPPED_EF: errors.append("fx:"+str(f))
	if not behavior.is_empty() and behavior not in MAPPED_EF and behavior!="echo": errors.append("rune:"+behavior)
	if element not in ELEMENTS and not element.is_empty(): errors.append("element:"+element)
	if base_element not in ELEMENTS and not base_element.is_empty(): errors.append("element:"+base_element)
	# Two legacy rune templates have modifiers but no base field. Their
	# explicitly adapted mechanics are not silently discarded or fabricated as parity.
	var heal_over_time:bool=mx.is_empty() and skill.type=="heal" and mods.has("dur")
	var fan_explosion:bool=mx.is_empty() and skill.type=="fan" and mods.has("r")
	if mx.is_empty() and mods.has("dur") and not skill.type in ["buff","shield","zone","heal"]: errors.append("duration_without_timer")
	var operations:Array[Dictionary]=[]
	var info:Dictionary=MX_INFO.get(mx,{}).duplicate(true)
	if mx.is_empty():
		info={"coefficient":p.get("m",0),"legacyDistance":p.get("r",0),"durationMs":roundi(p.get("dur",0)*1000),"target":"nearest" if p.get("at",0) else "self","follow":bool(p.get("follow",0)),"channel":bool(p.get("ch",0))}
		if kind=="zone": info["intervalMs"]=400
		if kind=="heal":
			info["healFraction"]=p.get("pct",0)
			if heal_over_time:
				info["durationMs"]=roundi(1000*float(mods.dur))
				info["ticks"]=6
				info["adaptation"]="heal_over_time_same_total"
		if fan_explosion:
			info["legacyDistance"]=6.0*float(mods.r)
			info["adaptation"]="fan_explosion_radius_from_six_px"
		if kind=="shield": info["shieldFraction"]=.3
		if kind=="dash": info["travelPx"]=p.get("dist",0)
		if kind in ["fan","proj"]: info["count"]=p.get("k",1); info["pierce"]=bool(p.get("pierce",0))
	operations.append({"kind":kind,"trigger":"cast","params":info,"coeffScale":mods.get("pw",1.0)})
	for f in fx: operations.append({"kind":f,"trigger":"cast_extra","params":{"power":"level_scaled"}})
	if not behavior.is_empty(): operations.append({"kind":behavior,"trigger":"rune","params":{"power":"level_scaled"}})
	if not element.is_empty(): operations.append({"kind":"element","trigger":"rune","params":{"element":element,"legacyDistance":110}})
	return {"id":skill.id,"kind":kind,"source":"main.js:361,370,902-915,1063,1181,1394-1416,1650,1801,1920","legacyParams":p,
		"operations":operations,"status":"ready_for_adapter" if errors.is_empty() else "partial","reason":",".join(errors),
		"skill":skill.duplicate(true),"rune":rune.duplicate(true),"powerScale":mods.get("pw",1.0),
		"costScale":mods.get("cost",1.0),"cooldownScale":mods.get("cd",1.0),"element":element,"behavior":behavior,"fx":fx}
static func describe_skill(id:String)->Dictionary:
	return _plan(Catalog.get_skill(id),{})
static func describe_rune(id:String,index:int)->Dictionary:
	var r:=Catalog.get_rune(id,index)
	return {} if r.is_empty() else _plan(Catalog.get_skill(id),r)
static func compose(id:String,index:int=-1)->Dictionary:
	return describe_skill(id) if index==-1 else describe_rune(id,index)
static var _support_cache:Dictionary={}
static func supports(skill:Dictionary,rune:Dictionary={}) -> bool:
	if not RuneContract.valid_pair(skill, rune): return false
	var idx:int=int(rune.get("index",-1))
	var key:String=skill.id+"/"+str(idx)
	if not _support_cache.has(key):
		var plan:=compose(skill.id,idx)
		_support_cache[key]=not plan.is_empty() and plan.status=="ready_for_adapter"
	return _support_cache[key]
