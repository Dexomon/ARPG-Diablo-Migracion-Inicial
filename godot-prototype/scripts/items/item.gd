extends RefCounted
const Catalog = preload("res://scripts/items/catalog.gd")

# Immutable-by-convention transfer object; stores must validate and copy it.
# Separate schema: never accepted as production Loot 2.0.
static func make(id: String, base_id: String, level: int = 1) -> Dictionary:
	if id.is_empty() or id.length() > 120 or level < 1 or level > 70 or Catalog.base(base_id).is_empty():
		return {}
	return {"schema": "godot-demo-1", "id": id, "base_id": base_id, "required_level": level}

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 4:
		return false
	if value.get("schema") != "godot-demo-1" or not value.get("id") is String or not value.get("base_id") is String or not value.get("required_level") is int:
		return false
	return value == make(value.id, value.base_id, value.required_level)

static func label(value: Dictionary) -> String:
	return Catalog.base(value.base_id).get("name", "?") + " · prueba"
