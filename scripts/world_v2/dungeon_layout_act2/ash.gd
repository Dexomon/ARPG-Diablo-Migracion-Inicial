extends RefCounted

const Core = preload("res://scripts/world_v2/dungeon_layout_act2/tunnels.gd")
const PLAN := {
	"act": 1,
	"version": "edran-ash-galleries-1",
	"motifs": {
		"crypt": [
			{
				"name": "pozo de arrastre",
				"rows": [
					"..#..",
					"..#..",
					"#####",
					"#...#"
				]
			}
		],
		"ruins": [
			{
				"name": "vías de retorno",
				"rows": [
					".#.#.",
					".#.#.",
					".###.",
					"..#.."
				]
			}
		],
		"caverns": [
			{
				"name": "bóveda de escoria",
				"rows": [
					"..#..",
					".###.",
					"##.##",
					".###."
				]
			}
		]
	}
}

static func generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var result := Core.carve(PLAN,id,seed,level,difficulty)
	return Core.finish(result)

static func validate(candidate: Dictionary) -> bool:
	return Core.validate(candidate,PLAN,generate)

static func preview_or_fallback(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	return Core.preview(candidate,id,seed,level,difficulty,PLAN,generate)
