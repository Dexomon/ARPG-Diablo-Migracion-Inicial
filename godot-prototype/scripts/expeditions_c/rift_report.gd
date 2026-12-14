extends RefCounted
## Presentation only. A terminal victory and a deposited item are independent
## facts. Never infer either one from a change in the character's wallet.
const Catalog = preload("res://scripts/activities/activity_catalog.gd")
const REASONS := {"guardian":"Guardián derrotado","timeout":"Tiempo agotado",
	"abandon":"Retirada voluntaria","player_defeated":"Personaje derrotado"}

static func duration(elapsed_ms: int) -> String:
	var seconds := floori(elapsed_ms/1000.0)
	return "%02d:%02d" % [floori(seconds/60.0),seconds%60]

static func describe(result: Dictionary, receipt: Dictionary) -> Dictionary:
	if result.get("version") != "edran-activity-result-1" or not result.get("context") is Dictionary:
		return {}
	var quote := Catalog.entry_quote(result.context)
	if quote.is_empty() or result.get("activityType") not in ["rift","extreme_rift"]:
		return {}
	var context: Dictionary = quote.context
	for field in ["runId","activityType","tier"]:
		if result.get(field) != context[field]:
			return {}
	if result.get("receiptId") != "activity-result/" + context.runId:
		return {}
	var kind := Catalog.get_type(context.activityType)
	if result.get("source") != kind.source or not REASONS.has(result.get("reason","")):
		return {}
	if not result.get("elapsedMs") is int or result.elapsedMs < 0 or not result.get("won") is bool:
		return {}
	if result.won != (result.reason == "guardian") or not result.get("inTime") is bool:
		return {}
	if result.inTime != (result.won and kind.timed):
		return {}
	if (result.reason == "timeout") != (kind.timed and result.elapsedMs >= quote.timeLimitMs):
		return {}
	var mode := "Extrema · nivel de fisura %d" % context.tier if kind.timed else "Normal"
	var summary := {"won":result.won,"reason":REASONS[result.reason],"mode":mode,
		"duration":duration(result.elapsedMs),"cost":quote.stoneCost,"level":context.level,
		"reward":"Sin premio final","item":"","status":"failed"}
	if not result.won:
		return summary
	summary.status = "unknown"
	summary.reward = "No hay un recibo de premio confirmado"
	if receipt.get("kind") != "rift" or receipt.get("id") != result.receiptId or receipt.get("source") != kind.source:
		return summary
	for key in ["income","loot","pendingItem","complete"]:
		if not receipt.get(key) is bool:
			return summary
	if receipt.loot and not receipt.income:
		return summary
	if (receipt.complete or receipt.pendingItem) and not receipt.loot:
		return summary
	summary.status = "queued"
	summary.reward = "Ingreso acreditado" if receipt.income else "Ingreso en espera"
	summary.item = "Pieza en espera de emisión"
	if receipt.pendingItem:
		summary.status = "pending"
		summary.item = "Pieza pendiente de entrega · liberá espacio en la mochila"
	elif receipt.loot:
		summary.item = "Pieza entregada"
		if receipt.complete:
			summary.status = "paid"
	return summary
