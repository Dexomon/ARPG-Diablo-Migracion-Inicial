extends RefCounted
## Cinco ofertas procedurales de intención de premio, no cantidades.
const Rules := preload("activity_rules.gd")
const Dungeons := preload("../dungeons/dungeon_catalog.gd")
const OFFER_KEYS := ["id", "kind", "target", "goal", "rewardKind", "level"]
const REWARDS := ["gold", "materials", "item", "xp"]
const TARGETS := ["frágil", "normal", "resistente", "élite"]


static func generate_offers(seed: int, board_id: String, level: int) -> Array[Dictionary]:
	if not Rules.integer(seed, 0, Rules.MAX_SEED) or not Rules.ascii_id(board_id, 48) or not Rules.integer(level, 1, 70):
		return []
	var rng := Rules.LocalRng.new(seed)
	var activities: Array[String] = []
	for activity in Dungeons.list_activities():
		if level >= activity.minLevel:
			activities.append(activity.id)
	var offers: Array[Dictionary] = []
	for i in range(5):
		var kind := ""
		var target := ""
		var goal := 0
		match rng.between(0, 2):
			0:
				kind = "archetype"
				target = TARGETS[rng.between(0, TARGETS.size() - 1)]
				goal = rng.between(1, 6) * 5
			1:
				kind = "elite"
				target = "élite"
				goal = rng.between(1, 6) * 2
			2:
				kind = "activity"
				target = activities[rng.between(0, activities.size() - 1)]
				goal = rng.between(2, 8) * 5
		offers.append({"id": "contract/%s/%d" % [board_id, i], "kind": kind, "target": target,
			"goal": goal, "rewardKind": REWARDS[rng.between(0, 3)], "level": level})
	return offers


static func validate_offers(offers: Array, seed: int, board_id: String, level: int) -> bool:
	return not _normalize_offers(offers, seed, board_id, level, false).is_empty()


# Sólo restore_state admite números JSON integrales. Acotar y validar cada
# hoja antes de comparar o copiar una entrada que podría ser cíclica.
static func _normalize_offers(offers: Array, seed: int, board_id: String, level: int, json: bool) -> Array[Dictionary]:
	if offers.size() != 5:
		return []
	var expected := generate_offers(seed, board_id, level)
	if expected.is_empty():
		return []
	for i in range(5):
		var offer: Variant = offers[i]
		if not Rules.shape(offer, OFFER_KEYS):
			return []
		for key in ["id", "kind", "target", "rewardKind"]:
			if typeof(offer[key]) != TYPE_STRING or offer[key].length() > 64 or offer[key] != expected[i][key]:
				return []
		if not Rules.integer(offer.goal, 1, 40, json) or not Rules.integer(offer.level, 1, 70, json):
			return []
		if int(offer.goal) != expected[i].goal or int(offer.level) != expected[i].level:
			return []
	return expected
