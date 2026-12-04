extends RefCounted

const Data = preload("res://scripts/progression/reference_data.gd")

# Standalone reference from the web oracle; finite table, not a formula.
static func required(phase: String, index: int) -> float:
	if phase == "level" and index >= 1 and index <= Data.LEVEL_XP.size():
		return Data.LEVEL_XP[index - 1]
	if phase == "paragon" and index >= 0 and index < Data.PARAGON_XP.size():
		return Data.PARAGON_XP[index]
	return NAN

static func baseline(character_class: String, level: int) -> Dictionary:
	if not Data.GROUP_BY_CLASS.has(character_class) or level < 1 or level > 70:
		return {}
	var row: Array = Data.PROFILES[Data.GROUP_BY_CLASS[character_class]][level - 1]
	var result := {}
	for i in range(Data.COLUMNS.size()):
		result[Data.COLUMNS[i]] = row[i]
	return result
