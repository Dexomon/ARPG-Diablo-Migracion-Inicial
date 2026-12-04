extends RefCounted
## Presentación original v2 exportada; nunca autoridad de colisión/balance.
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const PREFIX := "res://assets/edran_creatures/"
const MODELS := ["rey-esqueleto", "matriarca-arana", "coloso-magma", "senor-vacio",
	"dragon-ancestral", "skeleton-crypt", "skeleton-citadel", "goblin-forest", "goblin-ash",
	"spider-cave", "spider-ash", "golem-frost", "golem-abyss", "tharun-civil", "tharun-corona"]
const CLASSES := ["guerrero", "cazador", "arcanista", "paladín", "asesino", "nigromante", "monje"]

static func _asset(key: String, file_key: String, clip_key: String) -> Dictionary:
	if key.is_empty():
		return {"modelKey": "placeholder", "resourcePath": "", "available": false,
			"scale": 1.0, "forwardYaw": 0.0, "clips": {}}
	return {"modelKey": key, "resourcePath": PREFIX + file_key + ".gltf", "available": true,
		"scale": 1.0, "forwardYaw": PI / 2.0, "clips": {
			"idle": clip_key + "_idle", "walk": clip_key + "_walk",
			"attack": clip_key + "_attack", "defeat": clip_key + "_defeat"}}


## Includes models without a hostile species association (e.g. Tharun).
static func model_asset(model_key: String) -> Dictionary:
	if model_key not in MODELS:
		return {}
	return _asset(model_key, model_key, model_key)


static func creature_asset(creature_id: String) -> Dictionary:
	var creature := Creatures.get_creature(creature_id)
	if creature.is_empty():
		return {}
	var family: String = creature_id.substr(creature.biome.length() + 1)
	var key := ""
	if creature.archetypes == ["jefe"] and family in MODELS:
		key = family
	else:
		match family:
			"skeleton":
				key = "skeleton-citadel" if creature.biome == "citadel" else "skeleton-crypt"
			"goblin":
				key = "goblin-ash" if creature.biome == "ash" else "goblin-forest"
			"spider":
				key = "spider-ash" if creature.biome == "ash" else "spider-cave"
			"golem":
				if creature.biome == "frost":
					key = "golem-frost"
				elif creature.biome == "abyss":
					key = "golem-abyss"
	var result := _asset(key, key, key)
	result["creatureId"] = creature_id
	return result


static func list_creature_assets() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for creature in Creatures.list_creatures():
		result.append(creature_asset(creature.id))
	return result


static func class_asset(cls: String) -> Dictionary:
	if cls not in CLASSES:
		return {}
	var key := "paladin" if cls == "paladín" else cls
	var result := _asset("class-" + key, "class-" + key, key)
	result["classId"] = cls
	return result
