extends RefCounted
## Pure appearance lookup shared by the character and the inventory viewer.
const Catalog = preload("res://scripts/items/catalog.gd")
const ASPECTS := ["Alba", "Marea", "Eclipse"]
const DIRECTORY := "res://assets/edran_arsenal_c/"

static func describe(item: Dictionary) -> Dictionary:
	var base := str(item.get("baseId", item.get("base_id", "")))
	var row := Catalog.base(base)
	var id := str(item.get("id", ""))
	if id.is_empty() or row.get("slot") != "arma":
		return {}
	# Stable across locales and clients. No RNG or wall clock.
	var variant_index := 0
	for byte in id.to_utf8_buffer():
		variant_index = (variant_index * 257 + byte) % ASPECTS.size()
	var hands := ["handR"]
	if base in ["garras", "nudillos"]:
		hands.append("handL")
	elif base == "arco":
		hands[0] = "handL"
	return {"path": DIRECTORY + "%s_%d.glb" % [base, variant_index],
		"label": str(row.name) + " · " + ASPECTS[variant_index],
		"hands": hands, "base": base, "style": ASPECTS[variant_index]}

static func scene(path: String) -> PackedScene:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as PackedScene
