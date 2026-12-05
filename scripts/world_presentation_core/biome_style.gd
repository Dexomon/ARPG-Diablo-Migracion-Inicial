extends RefCounted
## Paletas originales BIO y propuestas de ambiente. No carga recursos.
const ROWS := {
	"forest": ["#1B2F22", "#1F5130", "#6B8F5A", "#14231A", ["root", "fallen_branch", "moss_stone"]],
	"ash": ["#35291D", "#6B5A45", "#C0925A", "#2A2118", ["ash_mound", "dry_root", "sandstone"]],
	"frost": ["#1D2E3A", "#9FC3D6", "#8EC5E6", "#16222B", ["ice_shard", "frost_stone", "snow_mound"]],
	"citadel": ["#26232F", "#5B5670", "#9A8FC4", "#1D1B24", ["broken_column", "rubble", "banner_remnant"]],
	"abyss": ["#391A1A", "#7A2A1A", "#E0603A", "#2A1414", ["basalt", "ember_stone", "obsidian_shard"]]
}

static func get_style(biome: String) -> Dictionary:
	if not ROWS.has(biome): return {}
	var row: Array = ROWS[biome]
	var props: Array[String] = []
	props.assign(row[4])
	return {"id": biome, "groundColor": row[0], "wallColor": row[1],
		"ambientColor": row[2], "fogColor": row[3], "propKeys": props,
		"musicKey": "ambient-" + biome}
