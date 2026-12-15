extends RefCounted

const Bridge = preload("res://scripts/integration/loot_bridge.gd")
const SOURCES := ["normal", "élite", "jefe", "minijefe", "alijo", "contrato", "fisura", "fisura-extrema"]
var _bridge
var _encounter_id: String
var _seed: int
var _issued: Dictionary = {}
var _source_counts:Dictionary={}
var _pieces:=0

# Fixed per-source cadence, deterministic for the same ordered defeats.
# First ordinary/elite defeat yields a piece, then 1/10 and 1/2 respectively.
# A skipped drop still consumes its event ID; XP/income are separate.
const DROP_EVERY={"normal":10,"élite":2,"jefe":1,"minijefe":1,"alijo":1}
func issue_enemy(reward_id:String,source:String,encounter_level:int,cls:String,player_level:int,difficulty:int=0)->Dictionary:
	if reward_id.strip_edges().is_empty() or _issued.has(reward_id) or source not in DROP_EVERY or not _bridge.ready():return {}
	var count:int=_source_counts.get(source,0)
	if count%int(DROP_EVERY[source])!=0:
		_source_counts[source]=count+1
		_issued[reward_id]=""
		return {}
	# A failed generator is not an acknowledged defeat for loot cadence.
	# Keep the event and its drop opportunity retryable.
	var piece:=issue(reward_id,source,encounter_level,cls,player_level,difficulty)
	if not piece.is_empty():
		_source_counts[source]=count+1
	return piece

func piece_count()->int:return _pieces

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
	_pieces+=1
	return piece

func has_receipt(reward_id: String) -> bool:
	return _issued.has(reward_id)

func count() -> int:
	return _issued.size()
