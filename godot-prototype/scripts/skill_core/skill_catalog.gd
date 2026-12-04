extends RefCounted

static var _catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://scripts/skill_core/catalog.json"))

static func canonical(cls: String) -> String:
	return "paladin" if cls == "paladín" else cls

static func _entry(id: String) -> Dictionary:
	var parts := id.split("/")
	if parts.size() != 2 or not _catalog.has(parts[0]) or not parts[1].is_valid_int():
		return {}
	var i := parts[1].to_int()
	var pool: Array = _catalog[parts[0]].skills
	return pool[i] if i >= 0 and i < pool.size() and str(i) == parts[1] else {}

static func get_skill(id: String) -> Dictionary:
	return _entry(id).get("skill", {}).duplicate(true)

static func list_for_class(cls: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in _catalog.get(canonical(cls), {}).get("skills", []):
		result.append(row.skill.duplicate(true))
	return result

static func default_bar(cls: String) -> Array[String]:
	var bar: Array[String] = []
	for skill in list_for_class(cls).slice(0, 6):
		bar.append(skill.id)
	return bar

static func get_rune(skill_id: String, index: int) -> Dictionary:
	var runes: Array = _entry(skill_id).get("runes", [])
	return runes[index].duplicate(true) if index >= 0 and index < runes.size() else {}

static func resource(cls: String) -> Dictionary:
	return _catalog.get(canonical(cls), {}).get("resource", {}).duplicate(true)
