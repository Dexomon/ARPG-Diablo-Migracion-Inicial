extends RefCounted
## Unit offers supplied by A. All prices and expiry use integer units.
const ACTIONS := ["buy", "sell", "buyback"]

static func _text(v: Variant) -> bool:
	return v is String and not v.strip_edges().is_empty()

static func _natural(v: Variant) -> bool:
	return v is int and v >= 0

static func valid(model: Dictionary) -> bool:
	for field in ["characterId","merchantId","currency"]:
		if not _text(model.get(field)): return false
	for field in ["revision","balance","freeSlots"]:
		if not _natural(model.get(field)): return false
	if not model.get("fixture") is bool or not model.get("offers") is Array or not model.get("receipts") is Array: return false
	var receipts := {}
	for id in model.receipts:
		if not _text(id) or receipts.has(id): return false
		receipts[id] = true
	var seen := {}
	var instances := {}
	for row in model.offers:
		if not row is Dictionary or row.get("action") not in ACTIONS: return false
		for field in ["id","itemId","name","slot"]:
			if not _text(row.get(field)): return false
		for field in ["price","stock","expiresAt"]:
			if not _natural(row.get(field)): return false
		if not row.get("protected") is bool or seen.has(row.id) or instances.has(row.itemId): return false
		if row.action != "buy" and row.stock > 1: return false
		seen[row.id] = true
		instances[row.itemId] = true
	return true

static func quote(model: Dictionary, offer_id: String, now: int) -> Dictionary:
	if now < 0 or not valid(model): return {"error":"invalid"}
	for row in model.offers:
		if row.id != offer_id: continue
		if now >= row.expiresAt: return {"error":"expired"}
		if row.stock == 0: return {"error":"empty"}
		if row.action == "sell":
			if row.protected: return {"error":"protected"}
			if model.balance > 9223372036854775807 - row.price: return {"error":"overflow"}
		else:
			if model.balance < row.price: return {"error":"funds"}
			if model.freeSlots == 0: return {"error":"capacity"}
		return {"characterId":model.characterId,"merchantId":model.merchantId,"revision":model.revision,
			"offerId":row.id,"itemId":row.itemId,"action":row.action,"price":row.price,
			"currency":model.currency,"expiresAt":row.expiresAt,"fixture":model.fixture}
	return {"error":"unknown"}

static func intent(model: Dictionary, preview: Dictionary, now: int, receipt: String) -> Dictionary:
	var fresh := quote(model,str(preview.get("offerId","")),now)
	if fresh.has("error") or fresh != preview or not _text(receipt) or receipt in model.receipts: return {}
	return {"receipt":receipt,"quote":fresh}
