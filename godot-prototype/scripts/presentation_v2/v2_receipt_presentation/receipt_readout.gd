extends RefCounted
## Read-only projection of WorldV2Rewards.inspection()/activity_receipt().
## Pending items and queued receipts are different counters, not additive.
const COUNTERS := ["events", "completed", "pending", "queued", "pendingLimit", "queueLimit", "pieces", "gold", "bag", "level"]

static func _count(value: Variant) -> Variant:
	if value is int and value >= 0:
		return value
	return null

static func from_snapshot(info: Variant, receipt: Variant = null) -> Dictionary:
	var result := {"available": false, "counts": {}, "receipt": {}, "lines": ["Recompensas no disponibles"], "persistence": "Este panel no verifica el guardado en disco."}
	if not info is Dictionary or info.is_empty():
		return result
	var counts: Dictionary = {}
	for key in COUNTERS:
		var value: Variant = _count(info.get(key))
		if value != null:
			counts[key] = value
	if counts.is_empty():
		return result
	result.available = true
	result.counts = counts
	var lines: Array[String] = []
	var complete: Variant = counts.get("completed")
	var events: Variant = counts.get("events")
	if complete != null and events != null and complete <= events:
		lines.append("Recibos confirmados: %d/%d" % [complete, events])
	elif complete != null and events == null:
		lines.append("Recibos confirmados: %d" % complete)
	for pair in [["queued", "Por resolver"], ["pending", "Objetos pendientes"], ["gold", "Oro"], ["bag", "Objetos en bolsa"], ["level", "Nivel"]]:
		if counts.has(pair[0]):
			lines.append("%s: %d" % [pair[1], counts[pair[0]]])
	if receipt is Dictionary and receipt.get("id") is String and not receipt.id.is_empty() and receipt.get("kind") in ["rift", "contract"]:
		var row := {"id": receipt.id, "kind": receipt.kind}
		for k in ["source", "rewardKind"]:
			if receipt.get(k) is String:
				row[k] = receipt[k]
		for k in ["complete", "pendingItem", "income", "loot"]:
			if receipt.get(k) is bool:
				row[k] = receipt[k]
		result.receipt = row
		var title := "Fisura" if row.kind == "rift" else "Contrato"
		var state := "Estado no disponible"
		if row.has("complete"):
			state = "Confirmado" if row.complete else "Pendiente de resolver"
		if row.get("pendingItem") == true:
			state += " · objeto pendiente de entrega"
		lines.append("%s: %s" % [title, state])
	if lines.is_empty():
		lines.append("Sin detalles de recompensas disponibles")
	result.lines = lines
	return result

static func inspect(rewards: Object, activity_id: String = "") -> Dictionary:
	if not is_instance_valid(rewards) or not rewards.has_method("inspection"):
		return from_snapshot(null)
	var receipt: Variant = null
	if not activity_id.is_empty() and rewards.has_method("activity_receipt"):
		receipt = rewards.call("activity_receipt", activity_id)
	return from_snapshot(rewards.call("inspection"), receipt)
