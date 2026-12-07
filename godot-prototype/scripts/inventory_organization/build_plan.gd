extends RefCounted
const Presets = preload("../build_core/preset_rules.gd")
const Filter = preload("../stash_core/filter_rules.gd")
const MAX_REV := 9007199254740991

static func compare(model:Dictionary,row:Dictionary)->Dictionary:
	var result:={"allowed":false,"revision":model.get("revision"),"changes":[],"missing":[],"illegal":[]}
	var a:Variant=model.get("authority")
	if not a is Dictionary or not model.get("characterId") is String or model.characterId!=a.get("characterId") or not model.get("revision") is int or model.revision<0 or model.revision>MAX_REV:
		result.illegal.append("Autoridad o revisión inválida")
		return result
	for key in ["current","currentGear","gearById"]:
		if not model.get(key) is Dictionary:
			result.illegal.append("Falta "+key)
			return result
	if not row.get("preset") is Dictionary or not row.get("gear") is Dictionary:
		result.illegal.append("Configuración incompleta")
		return result
	for p in [model.current,row.preset]:
		var q:=Presets.quote(p,a)
		if not q.allowed:
			result.illegal.append(("Actual: " if p==model.current else "Objetivo: ")+q.reason)
			return result
	for field in ["slots","runes","allocated","masteries","jewels","plan","paragon"]:
		_diff(result,field,model.current[field],row.preset[field])
	# A supplies a verified compatibility assessment per instance.
	for gear in [model.currentGear,row.gear]:
		var seen:={}
		for slot in gear:
			var id:Variant=gear[slot]
			if slot not in Filter.SLOTS or not id is String or id.is_empty() or seen.has(id):
				result.illegal.append("Referencia de equipo inválida: "+str(slot))
				continue
			seen[id]=true
			if not model.gearById.has(id):
				if id not in result.missing:result.missing.append(id)
				continue
			var item:Variant=model.gearById[id]
			if not item is Dictionary or item.get("id")!=id or item.get("ownerId")!=model.characterId or item.get("slot")!=slot or not is_same(item.get("canEquip"),true):
				result.illegal.append("Pieza incompatible: "+id)
	for slot in Filter.SLOTS:
		_diff(result,"equipo/"+slot,model.currentGear.get(slot),row.gear.get(slot))
	result.allowed=result.illegal.is_empty() and result.missing.is_empty()
	return result

static func _diff(out:Dictionary,field:String,before:Variant,after:Variant)->void:
	if before!=after:
		out.changes.append({"field":field,"before":before,"after":after}.duplicate(true))
