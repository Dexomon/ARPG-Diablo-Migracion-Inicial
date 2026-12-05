extends RefCounted
## Roster legacy por contexto; elegibilidad, patrones y colores son pilotos.
const Regions = preload("res://scripts/region_core/region_catalog.gd")
# BIO.ros final observado en js/main.js, ZR.c/ZR.h. Orden estable.
const FIELD_ROSTERS := [
	["goblin", "wolf", "spider", "archer", "treant", "wolfdark", "cultist"],
	["skeleton", "bat", "mage", "ogre", "scorp", "ghoul", "archerS"],
	["ghost", "golem", "archer", "wolf", "frostwolf", "wraith", "archerS"],
	["skeleton", "golem", "mage", "ghost", "knight", "cultist", "ghoul"],
	["imp", "ogre", "bat", "mage", "lavaImp", "knight", "wraith"]
]
const CAVE_ROSTER := ["spider", "bat", "slime", "skeleton", "scorp", "ghoul"]
const HOUSE_ROSTER := ["ghost", "skeleton", "imp", "goblin", "wraith", "cultist"]
const LIGHT := ["frágil", "normal", "élite"]
const STOUT := ["normal", "resistente", "élite"]
const FLEX := ["frágil", "normal", "resistente", "élite"]
# [nombre, rol, perfiles permitidos, modelKey, patternId, tint].
# Los colores son indicaciones visuales, no atributos ni rareza.
const FAMILIES := {
	"goblin": ["Trasgo", "melee", FLEX, "placeholder", "close-strike", "#77945B"],
	"wolf": ["Lobo", "melee", LIGHT, "placeholder", "close-strike", "#948879"],
	"spider": ["Araña", "melee", LIGHT, "placeholder", "close-strike", "#705D54"],
	"archer": ["Arquero hostil", "ranged", LIGHT, "placeholder", "aimed-line", "#B9A385"],
	"treant": ["Ent corrupto", "melee", STOUT, "placeholder", "wide-sweep", "#4F805C"],
	"wolfdark": ["Huargo", "melee", STOUT, "placeholder", "close-strike", "#65626D"],
	"cultist": ["Cultista hostil", "support", LIGHT, "placeholder", "support-signal", "#985E88"],
	"skeleton": ["Esqueleto", "melee", FLEX, "skeleton", "close-strike", "#D8D0BE"],
	"bat": ["Murciélago", "melee", LIGHT, "placeholder", "close-strike", "#8B789E"],
	"mage": ["Mago hostil", "ranged", LIGHT, "placeholder", "ground-ring", "#8E99C8"],
	"ogre": ["Ogro", "melee", STOUT, "placeholder", "wide-sweep", "#AB8565"],
	"scorp": ["Escorpión", "melee", FLEX, "placeholder", "close-strike", "#BF8B55"],
	"ghoul": ["Gúl", "melee", STOUT, "placeholder", "close-strike", "#82986F"],
	"archerS": ["Esqueleto arquero", "ranged", LIGHT, "placeholder", "aimed-line", "#B9B8C7"],
	"ghost": ["Fantasma", "melee", FLEX, "placeholder", "close-strike", "#9DC6CA"],
	"golem": ["Gólem", "melee", STOUT, "placeholder", "wide-sweep", "#8898A0"],
	"frostwolf": ["Lobo de hielo", "melee", LIGHT, "placeholder", "close-strike", "#B2D1E7"],
	"wraith": ["Espectro", "ranged", LIGHT, "placeholder", "aimed-line", "#9792CF"],
	"knight": ["Caballero caído", "melee", STOUT, "placeholder", "wide-sweep", "#959DA9"],
	"imp": ["Diablillo", "ranged", LIGHT, "placeholder", "aimed-line", "#C47769"],
	"lavaImp": ["Diablillo de lava", "ranged", LIGHT, "placeholder", "ground-ring", "#D08A55"],
	"slime": ["Masa viscosa", "melee", FLEX, "placeholder", "close-strike", "#7AA98E"]
}
# BOSSES legado; una entrada por acto. Sin adoptar BO/REG ni multiplicadores.
const BOSSES := [
	["rey-esqueleto", "Rey Esqueleto", "support", "skeleton_king", "support-signal", "#CFA355"],
	["matriarca-arana", "Matriarca Araña", "ranged", "placeholder", "guardian-wave", "#B98C64"],
	["coloso-magma", "Coloso de Magma", "ranged", "placeholder", "guardian-ring", "#D7905C"],
	["senor-vacio", "Señor del Vacío", "ranged", "placeholder", "guardian-ring", "#AD88C7"],
	["dragon-ancestral", "Dragón Ancestral", "ranged", "placeholder", "guardian-wave", "#D8A46C"]
]


static func _family_roster(act: int) -> Array[String]:
	var result: Array[String] = []
	for roster in [FIELD_ROSTERS[act], CAVE_ROSTER, HOUSE_ROSTER]:
		for key in roster:
			if not result.has(key):
				result.append(key)
	return result


static func _regular(region: Dictionary, key: String) -> Dictionary:
	var row: Array = FAMILIES[key]
	var profiles: Array[String] = []
	for profile in region.enemyArchetypes:
		if profile in row[2]:
			profiles.append(profile)
	return {"id": region.biome + "-" + key, "name": row[0], "actIndex": region.actIndex,
		"biome": region.biome, "role": row[1], "archetypes": profiles, "modelKey": row[3],
		"patternId": row[4], "tint": row[5]}


static func _boss(region: Dictionary) -> Dictionary:
	var row: Array = BOSSES[region.actIndex]
	var profiles: Array[String] = ["jefe"]
	return {"id": region.biome + "-" + row[0], "name": row[1], "actIndex": region.actIndex,
		"biome": region.biome, "role": row[2], "archetypes": profiles, "modelKey": row[3],
		"patternId": row[4], "tint": row[5]}


static func get_creature(id: String) -> Dictionary:
	if id.is_empty() or id.length() > 40:
		return {}
	for act in range(5):
		var region := Regions.get_region("f" + str(act))
		var prefix: String = region.biome + "-"
		if not id.begins_with(prefix):
			continue
		var key := id.substr(prefix.length())
		if key == BOSSES[act][0]:
			return _boss(region)
		if _family_roster(act).has(key):
			return _regular(region, key)
		return {}
	return {}


static func list_creatures() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for act in range(5):
		var region := Regions.get_region("f" + str(act))
		for key in _family_roster(act):
			result.append(_regular(region, key))
		result.append(_boss(region))
	return result


static func list_for_zone(zone_id: String, archetype: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if archetype.length() > 24:
		return result
	var region := Regions.get_region(zone_id)
	if region.is_empty() or not region.enemyArchetypes.has(archetype):
		return result
	if archetype == "jefe":
		if region.kind == "lair":
			result.append(_boss(region))
		return result
	var roster: Array = FIELD_ROSTERS[region.actIndex]
	match region.kind:
		"cave", "mine": roster = CAVE_ROSTER
		"house", "basement": roster = HOUSE_ROSTER
	for key in roster:
		var entry := _regular(region, key)
		if entry.archetypes.has(archetype):
			result.append(entry)
	return result
