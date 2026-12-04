extends RefCounted

const Bridge = preload("res://scripts/integration/loot_bridge.gd")
const SOURCES := ["normal", "élite", "jefe", "minijefe", "alijo"]
var _bridge
var _encounter_id: String
var _seed: int
var _issued: Dictionary = {}

func _init(bridge, encounter_id: String, seed: int) -> void:
	_bridge = bridge
	_encounter_id = encounter_id
	_seed = seed

# One rewardId per source event in this arena run. Only Arena calls this;
# picks/chests transfer the same immutable piece, never reroll it.
func issue(reward_id: String, source: String, encounter_level: int, cls: String, player_level: int, difficulty: int = 0) -> Dictionary:
	if reward_id.strip_edges().is_empty() or _issued.has(reward_id) or source not in SOURCES or not _bridge.ready():
		return {}
	var context := {"encounterId":_encounter_id, "rewardId":reward_id, "source":source,
		"encounterLevel":encounter_level, "difficultyIndex":difficulty, "cls":cls, "playerLevel":player_level,
		"unlockedTorment":0, "highestRift":0}
	var piece: Dictionary = _bridge.generate(context, _seed, 0)
	if piece.is_empty():
		return {}
	_issued[reward_id] = piece.id
	return piece

func has_receipt(reward_id: String) -> bool:
	return _issued.has(reward_id)

func count() -> int:
	return _issued.size()
