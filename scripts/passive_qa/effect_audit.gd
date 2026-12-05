extends RefCounted

const Atlas := preload("../passives/passive_atlas.gd")

# Sólo se compara contra el catálogo congelado. Nunca se exponen estas referencias.
static var _pilot: Dictionary
static var _by_id: Dictionary

static func _load_pilot() -> void:
	if not _pilot.is_empty(): return
	_pilot=Atlas.pilot().snapshot()
	for node in _pilot.nodes: _by_id[node.id]=node

# Igualdad de datos JSON: un entero integral leído como float conserva su valor.
static func _same(a: Variant,b: Variant) -> bool:
	if b is int: return (a is float or a is int) and a==b
	if typeof(a)!=typeof(b): return false
	if b is Dictionary:
		if a.size()!=b.size(): return false
		for key in b:
			if not a.has(key) or not _same(a[key],b[key]): return false
	elif b is Array:
		if a.size()!=b.size(): return false
		for i in b.size():
			if not _same(a[i],b[i]): return false
	else: return a==b
	return true

static func audit_node(node: Dictionary) -> Dictionary:
	_load_pilot()
	var id: String=node.id if node.get("id") is String else ""
	var report := {"nodeId":id,"status":"invalid","reason":"unknown_or_changed","sources":[]}
	if _by_id.has(id) and _same(node,_by_id[id]):
		report.status="unmapped"
		report.reason="free_root" if node.has("root") else "no_effect_rule"
	return report

static func audit_atlas(snapshot: Dictionary) -> Dictionary:
	_load_pilot()
	# Requerir el snapshot completo, incluidas las aristas, sus regiones y las raíces.
	var result := {"nodeId":"","status":"invalid","reason":"snapshot_mismatch","sources":[],"nodes":[]}
	if not _same(snapshot,_pilot): return result
	for n in snapshot.nodes: result.nodes.append(audit_node(n))
	result.status="unmapped"
	result.reason="no_effect_rule"
	return result
