extends RefCounted
## Metadatos técnicos; WorldCatalog conserva la autoridad del grafo.
const World = preload("res://scripts/world_core/world_catalog.gd")
const PALETTES := ["forest", "ash", "frost", "citadel", "abyss"]
const LAYOUTS := {
	"field": "open", "cave": "cavern", "mine": "cavern",
	"house": "rooms", "basement": "rooms", "lair": "ruins", "ruins": "ruins"
}
# Perfiles matemáticos, no familias, especies ni estadísticas de combate.
const PROFILES := [
	["frágil", "normal", "resistente"],
	["frágil", "normal", "élite"],
	["normal", "resistente", "élite"],
	["normal", "resistente", "élite"],
	["frágil", "normal", "resistente", "élite"]
]
const PROPS := [
	["root", "fallen_branch", "moss_stone"],
	["ash_mound", "dry_root", "sandstone"],
	["ice_shard", "frost_stone", "snow_mound"],
	["broken_column", "rubble", "banner_remnant"],
	["basalt", "ember_stone", "obsidian_shard"]
]


static func get_region(zone_id: String) -> Dictionary:
	var zone := World.get_zone(zone_id)
	if zone.is_empty() or zone.safe:
		return {}
	var act: int = zone.actIndex
	if not LAYOUTS.has(zone.kind) or act < 0 or act >= PALETTES.size():
		return {}
	var profiles: Array[String] = []
	profiles.assign(PROFILES[act])
	if zone.kind == "lair":
		profiles.append("jefe")
	return {"zoneId": zone.id, "actIndex": act, "kind": zone.kind,
		"biome": PALETTES[act], "minLevel": act * 14 + 1, "maxLevel": (act + 1) * 14,
		"layoutKind": LAYOUTS[zone.kind], "enemyArchetypes": profiles, "paletteId": PALETTES[act]}


static func list_regions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for zone in World.list_zones():
		if not zone.safe:
			result.append(get_region(zone.id))
	return result


static func _eligible(region: Dictionary, seed: int, level: int, difficulty: int) -> bool:
	return not region.is_empty() and seed >= 0 and seed <= 4294967295 \
		and level >= region.minLevel and level <= region.maxLevel and difficulty >= 0 and difficulty <= 3


static func _prop_kinds(region: Dictionary) -> Array[String]:
	var kinds: Array[String] = []
	kinds.assign(PROPS[region.actIndex])
	match region.layoutKind:
		"cavern": kinds.append("ore_remnant")
		"rooms": kinds.append("broken_furniture")
		"ruins": kinds.append("stone_fragment")
	return kinds
