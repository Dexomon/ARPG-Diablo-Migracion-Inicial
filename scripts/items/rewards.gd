extends RefCounted
const Item = preload("res://scripts/items/item.gd")

# Fixed encounter fixtures for the inventory prototype.
# Deliberately does not use actual Loot 2.0 rarity, budget or generation.
static func enemy_drop(id: int, boss: bool) -> Dictionary:
	var choices := ["casco", "guantes", "botas", "anillo"]
	var base_id: String = "mandoble" if boss else choices[posmod(id, choices.size())]
	return Item.make("enemy:%d" % id, base_id)

static func chest_drop(id: String) -> Dictionary:
	return Item.make("chest:" + id, "pecho")
