extends RefCounted
## The award token is written alongside income. Consumption remains the
## canonical 007E transaction, paired with shop.rifts by WorldV2Rewards.
const PREFIX := "rift-earned/"
const LIMIT := 100

static func pending(shop: Dictionary, economy: Dictionary) -> Dictionary:
	var income := {}
	var paid := {}
	var seen := {}
	var open := {}
	for claim in economy.claims:
		income[claim] = true
	for receipt in economy.receipts:
		if receipt.begins_with("income/"):
			paid[receipt.trim_prefix("income/")] = true
	var used := {}
	for claim in shop.rifts:
		used[claim] = true
	for token in shop.receipts:
		if not token.begins_with(PREFIX):
			continue
		var parts: PackedStringArray = token.split("/", true, 2)
		if parts.size() != 3:
			return {}
		var tier := parts[1].to_int()
		var key := parts[2]
		if str(tier) != parts[1] or tier < 1 or tier > 100:
			return {}
		if not key.begins_with("v2/") or key.length() != 67 or not key.substr(3).is_valid_hex_number(false):
			return {}
		if seen.has(key) or not income.has(key) or not paid.has(key):
			return {}
		seen[key] = true
		if not used.has(key):
			open[key] = tier
			if open.size() > LIMIT:
				return {}
	return {"tiers":open}

static func issue(shop: Dictionary, economy: Dictionary, claim: String, tier: int) -> bool:
	var current := pending(shop, economy)
	if current.is_empty() or tier < 1 or tier > 100:
		return false
	# At capacity the web profile still settles the ordinary reward.
	if current.tiers.size() < LIMIT:
		shop.receipts.append(PREFIX + str(tier) + "/" + claim)
	return true

static func find_gem(shop: Dictionary, gem_id: String) -> Dictionary:
	for gem in shop.loose:
		if gem.id == gem_id:
			return gem
	for piece in shop.items:
		for gem in piece.sockets:
			if gem != null and gem.id == gem_id:
				return gem
	return {}
