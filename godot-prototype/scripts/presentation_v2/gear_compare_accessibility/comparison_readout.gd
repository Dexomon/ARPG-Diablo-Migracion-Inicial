extends RefCounted
## Display-only transformation of comparison.metrics, not equipment math.
const NAMES := ["DPS básico","Vida máxima","Resistencia","Armadura"]
const EPS := 0.00001 # matches A existing comparison threshold

static func _finite(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(v)

static func project(dto: Variant) -> Dictionary:
	var result := {"available":false,"reason":"Comparación no disponible","rows":[]}
	if not dto is Dictionary:
		return result
	if dto.get("available") != true:
		if dto.get("reason") is String and not dto.reason.is_empty():
			result.reason=dto.reason
		return result
	if not dto.get("metrics") is Array:
		return result
	var indexed := {}
	var duplicates := {}
	for m in dto.metrics:
		if not m is Dictionary or m.get("name") not in NAMES or not _finite(m.get("old")) or not _finite(m.get("new")):
			continue
		if indexed.has(m.name):
			duplicates[m.name]=true
		else:
			indexed[m.name]=m
	for name in NAMES:
		if duplicates.has(name) or not indexed.has(name):
			continue
		var m: Dictionary = indexed[name]
		var delta: float = float(m.new)-float(m.old)
		if not is_finite(delta):
			continue
		var direction: int = 1 if delta>EPS else (-1 if delta< -EPS else 0)
		var mark := "+" if direction>0 else ("−" if direction<0 else "=")
		var word := "Aumenta" if direction>0 else ("Disminuye" if direction<0 else "Sin cambio")
		# Absolute display only (no ratio when baseline is zero); exact DTO stored.
		var before := "%.2f" % float(m.old)
		var after := "%.2f" % float(m.new)
		if direction != 0 and before == after:
			# Preserve enough detail when rounding hides the change.
			before = "%.6f" % float(m.old)
			after = "%.6f" % float(m.new)
		var relative := delta/float(m.old)*100.0 if absf(float(m.old))>EPS else NAN
		var change := "%+.1f%%" % relative if is_finite(relative) else "%+.2f" % delta
		var summary := "%s %s · %s %s" % [name,mark,word,change]
		result.rows.append({"name":name,"old":m.old,"new":m.new,"direction":direction,"symbol":mark,"word":word,
			"summary":summary,"caption":"%s\n%s → %s" % [summary,before,after]})
	if result.rows.is_empty():
		return result
	result.available=true
	result.reason=""
	return result
