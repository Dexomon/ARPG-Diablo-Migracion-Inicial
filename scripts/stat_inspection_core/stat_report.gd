extends RefCounted
const Catalog = preload("stat_catalog.gd")
const CAPS := {"critChance":0.6,"critExtra":2,"attacksPerSecond":3,"reduction":0.25,"block":0.30,"dodge":0.25,"cooldown":0.40,"resourceCost":0.35,"physicalMitigation":0.60,"elementalMitigation":0.50}

static func _numeric(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(v) and v >= 0

static func report(preview: Dictionary, progression: Dictionary) -> Dictionary:
	var groups := {}
	var warnings: Array[String] = []
	var by_stat := {}
	var seen := {}
	var mods: Variant = preview.get("contributions",[])
	if not mods is Array:
		warnings.append("contributions inválido")
	else:
		for m in mods:
			if not m is Dictionary or not m.get("id") is String or m.id.is_empty() or not m.get("stat") is String or not m.get("category") is String or not m.get("source") is String or not _numeric(m.get("value")):
				warnings.append("Contribución inválida")
				continue
			if seen.has(m.id):
				warnings.append("ID repetido: " + m.id)
				continue
			seen[m.id] = true
			if not by_stat.has(m.stat):
				by_stat[m.stat] = []
			by_stat[m.stat].append(m.duplicate(true))
	for field in Catalog.ROWS:
		var group: String = field.category
		if not groups.has(group):
			groups[group] = {"id":group,"label":group,"rows":[]}
		var container: Variant = null
		match field.source.get_slice(".",0):
			"effective": container = preview.get("effective")
			"progression": container = progression
			"preview": container = preview
		var value: Variant = container.get(field.id) if container is Dictionary else null
		if value != null and not _numeric(value):
			warnings.append("Valor inválido: " + field.source)
			value = null
		var raw: Variant = preview.raw.get(field.id) if preview.get("raw") is Dictionary else null
		groups[group].rows.append({"id":field.id,"label":field.label,"source":field.source,"unit":field.unit,"status":field.status,"value":value,"raw":raw if _numeric(raw) else null,"cap":CAPS.get(field.id),"contributions":by_stat.get(field.id,[])})
	return {"groups":groups.values(),"warnings":warnings}

static func compare(before: Dictionary, after: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var left := report(before,{}).groups as Array
	var right := report(after,{}).groups as Array
	for g in left.size():
		for i in left[g].rows.size():
			var a: Dictionary = left[g].rows[i]
			var b: Dictionary = right[g].rows[i]
			var delta: Variant = null
			if a.value != null and b.value != null:
				delta = float(b.value) - float(a.value)
			result.append({"id":a.id,"before":a.value,"after":b.value,"delta":delta,"status":a.status})
	return result
