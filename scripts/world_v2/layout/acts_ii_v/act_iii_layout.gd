extends RefCounted
const Shared = preload("act_ii_layout.gd")
const Data = preload("act_iii_data.gd")
static func generate_act_iii(zone_id: String,seed: int,level: int,difficulty_index: int) -> Dictionary:
	return Shared.generate_plan(Data.DATA,zone_id,seed,level,difficulty_index,2)
static func validate_act_iii(layout: Dictionary) -> bool:
	for key in ["seed","level","difficultyIndex"]:
		if typeof(layout.get(key))!=TYPE_INT:
			return false
	if typeof(layout.get("zoneId"))!=TYPE_STRING:
		return false
	var expected := generate_act_iii(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)
	return not expected.is_empty() and expected==layout
