extends RefCounted

const Core = preload("res://scripts/world_v2/dungeon_layout_act2/tunnels.gd")
const PLAN := {
	"act": 4,
	"version": "edran-abyss-galleries-1",
	"motifs": {
		"crypt": [
			{
				"name": "altar de sombras",
				"rows": [
					"..#..",
					"#####",
					"..#..",
					".###."
				]
			},
			{
				"name": "cuerno de sombra",
				"rows": [
					".#.",
					"##."
				]
			}
		],
		"ruins": [
			{
				"name": "fosa de ecos",
				"rows": [
					".#.#.",
					"##.##",
					"#...#",
					"#####"
				]
			},
			{
				"name": "eco menor",
				"rows": [
					".#.",
					"###"
				]
			}
		],
		"caverns": [
			{
				"name": "ojo del abismo",
				"rows": [
					"..#..",
					".###.",
					"##.##",
					"#...#",
					"#####"
				]
			},
			{
				"name": "pupila",
				"rows": [
					".#.",
					"###",
					".#."
				]
			}
		]
	}
}

## Return the actual room boundary crossings, not arbitrary coordinates.
## The inner 3x3 footprint is a clearance check, never a second boss spawn.
static func _chamber(c: Dictionary) -> Dictionary:
	var m: Dictionary = c.layout
	var room: Dictionary = m.rooms.back()
	var boss := Core.at(c.guardian.cell)
	var gates: Array[Dictionary] = []
	for y in range(-1,2):
		for x in range(-1,2):
			var cell := boss+Vector2i(x,y)
			if not Core.inside(room,cell) or m.tiles[cell.y][cell.x]!=0:
				return {}
	for y in range(room.y,room.y+room.height):
		for x in range(room.x,room.x+room.width):
			var p := Vector2i(x,y)
			for axis in Core.Axes:
				var q: Vector2i = p+axis
				if not Core.inside(room,q) and m.tiles[q.y][q.x]==0:
					gates.append({"outside":Core.V1._point(q),"inside":Core.V1._point(p)})
	if gates.is_empty():
		return {}
	var route: Array = c.visitPath
	var k := route.find(c.guardian.cell)
	if k<1:
		return {}
	var first := k
	while first>0 and Core.inside(room,Core.at(route[first-1])):
		first -= 1
	if first==0:
		return {}
	var selected := {"outside":route[first-1],"inside":route[first]}
	if not gates.has(selected):
		return {}
	for i in range(first,route.size()):
		if not Core.inside(room,Core.at(route[i])):
			return {}
	return {"roomId":room.id,"gates":gates,"entry":selected.duplicate(true),
		"approach":route.slice(first,k+1,1,true),"toExit":route.slice(k,route.size(),1,true)}

static func generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var result := Core.carve(PLAN,id,seed,level,difficulty)
	if Core.finish(result).is_empty():
		return {}
	var chamber := _chamber(result)
	if chamber.is_empty():
		return {}
	result["bossChamber"] = chamber
	return result

static func validate(candidate: Dictionary) -> bool:
	return Core.validate(candidate,PLAN,generate)

static func preview_or_fallback(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	return Core.preview(candidate,id,seed,level,difficulty,PLAN,generate)
