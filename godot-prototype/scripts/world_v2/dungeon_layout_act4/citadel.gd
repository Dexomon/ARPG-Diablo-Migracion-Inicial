extends RefCounted

const Core = preload("res://scripts/world_v2/dungeon_layout_act2/tunnels.gd")
const PLAN := {
	"act": 3,
	"version": "edran-citadel-galleries-1",
	"motifs": {
		"crypt": [
			{
				"name": "garita",
				"rows": [
					"..#..",
					".###.",
					".###."
				]
			},
			{
				"name": "barbacana",
				"rows": [
					".#.#.",
					".###.",
					".#.#."
				]
			}
		],
		"ruins": [
			{
				"name": "patio de ronda",
				"rows": [
					"#...#",
					"#####",
					"#...#",
					"#####"
				]
			},
			{
				"name": "armería lateral",
				"rows": [
					"..#..",
					"..#..",
					".###.",
					".###."
				]
			}
		],
		"caverns": [
			{
				"name": "aljibe",
				"rows": [
					"..#..",
					"#####",
					"##.##",
					".###."
				]
			},
			{
				"name": "bifurcación",
				"rows": [
					".#.#.",
					".#.#.",
					"#####",
					"..#.."
				]
			}
		]
	}
}

## The two ends may meet inside the original room. Force the detour through
## new tiles only, so the shortest route cannot cut straight across the room.
static func _gallery(m: Dictionary, branch: Dictionary) -> Array[Dictionary]:
	var isolated: Dictionary = {"width":m.width,"height":m.height,"tiles":[]}
	for y in m.height:
		var row: Array = []
		row.resize(m.width)
		row.fill(1)
		isolated.tiles.append(row)
	for p in branch.cells+branch.mouths:
		isolated.tiles[p.y][p.x] = 0
	var entry := Core.at(branch.mouths.front())
	var end := Core.at(branch.cells.back())
	if branch.mouths.size()==2:
		end = Core.at(branch.mouths.back())
	return Core.Base.Variants._path(isolated,entry,end)

static func generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var result := Core.carve(PLAN,id,seed,level,difficulty)
	if result.is_empty():
		return {}
	for branch in result.branches:
		var path := _gallery(result.layout,branch)
		if path.size()<3:
			return {}
		branch["galleryPath"] = path
		branch["through"] = branch.mouths.size()==2
	return Core.finish(result)

static func validate(candidate: Dictionary) -> bool:
	return Core.validate(candidate,PLAN,generate)

static func preview_or_fallback(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	return Core.preview(candidate,id,seed,level,difficulty,PLAN,generate)
