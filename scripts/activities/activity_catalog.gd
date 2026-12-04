extends RefCounted
## Cotizaciones sin efectos: el consumo de piedras es externo.
const Rules := preload("activity_rules.gd")
const CONTEXT_KEYS := ["activityType", "cls", "level", "difficultyIndex", "unlockedTorment",
	"highestRift", "tier", "stones", "seed", "runId"]
const EXTREME_LIMIT_MS := 900000


static func get_type(activity_type: String) -> Dictionary:
	match activity_type:
		"contract":
			return {"id": "contract", "name": "Contrato", "minLevel": 1,
				"timed": false, "requiresStone": false, "source": "contrato"}
		"rift":
			return {"id": "rift", "name": "Fisura", "minLevel": 1,
				"timed": false, "requiresStone": false, "source": "fisura"}
		"extreme_rift":
			return {"id": "extreme_rift", "name": "Fisura extrema", "minLevel": 70,
				"timed": true, "requiresStone": true, "source": "fisura-extrema"}
		_:
			return {}


static func list_types() -> Array[Dictionary]:
	return [get_type("contract"), get_type("rift"), get_type("extreme_rift")]


static func entry_quote(context: Dictionary) -> Dictionary:
	if not Rules.shape(context, CONTEXT_KEYS):
		return {}
	if not Rules.member(context.activityType, ["contract", "rift", "extreme_rift"]):
		return {}
	if not Rules.member(context.cls, Rules.CLASSES) or not Rules.ascii_id(context.runId, 80):
		return {}
	if not Rules.integer(context.level, 1, 70) or not Rules.integer(context.difficultyIndex, 0, 23):
		return {}
	if not Rules.integer(context.unlockedTorment, 0, 20) or not Rules.integer(context.highestRift, 0, 100):
		return {}
	if not Rules.integer(context.tier, 0, 100) or not Rules.integer(context.stones, 0, 1000000):
		return {}
	if not Rules.integer(context.seed, 0, Rules.MAX_SEED):
		return {}
	if context.level < 70 and (context.unlockedTorment != 0 or context.highestRift != 0 or context.difficultyIndex > 3):
		return {}
	if context.difficultyIndex >= 4 and context.difficultyIndex > context.unlockedTorment + 3:
		return {}
	var extreme: bool = context.activityType == "extreme_rift"
	if extreme:
		if context.level != 70 or context.difficultyIndex < 3 or context.stones < 1:
			return {}
		if context.tier < 1 or context.tier > mini(100, int(context.highestRift) + 1):
			return {}
	elif context.tier != 0:
		return {}
	return {"version": "edran-activity-1", "context": context.duplicate(true),
		"stoneCost": 1 if extreme else 0, "timeLimitMs": EXTREME_LIMIT_MS if extreme else 0,
		"receiptId": "activity-entry/" + context.runId}
