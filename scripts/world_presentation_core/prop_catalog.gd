extends RefCounted
## Dimensiones candidatas en metros (X,Y,Z), nunca collider.
const BIOMES := ["forest","ash","frost","citadel","abyss"]
const ROWS := {
	"root": ["wood", "forest", [0.9,0.18,0.38], "addOb:tree"],
	"fallen_branch": ["wood","forest",[0.85,0.15,0.24],"addOb:tree"],
	"moss_stone": ["stone","forest",[0.55,0.42,0.5],"addOb:rock"],
	"ash_mound": ["soil","ash",[0.7,0.18,0.7],"BIO"],
	"dry_root": ["wood","ash",[0.6,0.22,0.34],"addOb:tree"],
	"sandstone": ["stone","ash",[0.6,0.5,0.6],"addOb:rock"],
	"ice_shard": ["crystal","frost",[0.34,0.85,0.34],"addOb:cave"],
	"frost_stone": ["stone","frost",[0.5,0.4,0.48],"addOb:rock"],
	"snow_mound": ["soil","frost",[0.8,0.22,0.7],"BIO"],
	"broken_column": ["stone","citadel",[0.46,0.9,0.46],"addDoor:ruins"],
	"rubble": ["stone","citadel",[0.7,0.32,0.66],"addOb:rock"],
	"banner_remnant": ["cloth","citadel",[0.4,0.85,0.16],"addFurn:banner"],
	"basalt": ["stone","abyss",[0.52,0.6,0.48],"addOb:rock"],
	"ember_stone": ["stone","abyss",[0.42,0.33,0.42],"BIO"],
	"obsidian_shard": ["crystal","abyss",[0.3,0.8,0.28],"addOb:cave"],
	"ore_remnant": ["crystal","*",[0.5,0.44,0.4],"addOb:cave"],
	"broken_furniture": ["wood","*",[0.65,0.45,0.6],"addFurn"],
	"stone_fragment": ["stone","*",[0.56,0.4,0.5],"addDoor:ruins"]
}

static func get_prop(id: String) -> Dictionary:
	if not ROWS.has(id): return {}
	var row: Array = ROWS[id]
	var biomes: Array[String] = []
	biomes.assign(BIOMES if row[1] == "*" else [row[1]])
	var dimensions: Array[float] = []
	dimensions.assign(row[2])
	return {"id":id,"kind":row[0],"biomes":biomes,"dimensions":dimensions,
		"blocking":false,"visualKey":"decor-" + id,
		"source":"REGION_API; js/main.js:" + row[3] + "; propuesta visual"}
