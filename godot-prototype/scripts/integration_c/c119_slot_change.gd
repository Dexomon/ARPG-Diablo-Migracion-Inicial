extends RefCounted
## Name a swap or replacement only after the regular loadout accepted it.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")

static func describe(slots: Array, slot: int, id: String) -> Dictionary:
	if slot < 0 or slot >= slots.size(): return {}
	var source := slots.find(id)
	var displaced := Catalog.get_skill(slots[slot])
	if displaced.is_empty(): return {}
	if source == slot:
		return {"kind":"same", "action":"Equipada", "hint":"Ya está en la ranura %d." % (slot + 1)}
	if source >= 0:
		return {"kind":"swap", "action":"Intercambiar %d ↔ %d" % [source + 1, slot + 1],
			"hint":"%s pasará a la ranura %d." % [displaced.name, source + 1]}
	return {"kind":"replace", "action":"Equipar en %d" % (slot + 1),
		"hint":"Reemplaza a %s. Podés volver a elegirla en el grimorio." % displaced.name}
