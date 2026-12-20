extends RefCounted

const Core = preload("res://scripts/world_v2/dungeon_layout_act2/tunnels.gd")
const PLAN := {
	"act": 2,
	"version": "edran-ice-galleries-1",
	"motifs": {
		"crypt": [
			{
				"name": "espina helada",
				"rows": [
					"..#..",
					"..###",
					"###..",
					"..#.."
				]
			}
		],
		"ruins": [
			{
				"name": "grieta doble",
				"rows": [
					".#.#.",
					"##.##",
					".###."
				]
			}
		],
		"caverns": [
			{
				"name": "lago fracturado",
				"rows": [
					"..#..",
					"###..",
					"#.###",
					"###.#"
				]
			}
		]
	}
}

## Join two *already connected* interior rooms across a strip of untouched
## ice. Never open a third contact, skip the guardian or enter a side branch.
static func _span(m: Dictionary, a: Vector2i, b: Vector2i) -> Array[Dictionary]:
	var cells: Array[Dictionary] = []
	var step := (b-a).sign()
	if (step.x==0)==(step.y==0):
		return cells
	var p := a+step
	while p!=b:
		if m.tiles[p.y][p.x]!=1:
			return []
		for offset in Core.Axes:
			var q: Vector2i = p+offset
			if m.tiles[q.y][q.x]==0 and q!=a and q!=b:
				return []
		cells.append(Core.V1._point(p))
		p += step
	return cells

static func _shortcut(c: Dictionary) -> Dictionary:
	var m: Dictionary = c.layout
	var links: Dictionary = {}
	for edge in c.base.links:
		links[edge.from+"/"+edge.to] = true
	for i in range(1,m.rooms.size()-2):
		var u: Dictionary = m.rooms[i]
		for j in range(i+1,m.rooms.size()-1):
			var v: Dictionary = m.rooms[j]
			if not links.has(u.id+"/"+v.id):
				continue
			var horizontal: bool = u.x+u.width<=v.x or v.x+v.width<=u.x
			var forward: bool = u.x<v.x if horizontal else u.y<v.y
			var first: Dictionary = u if forward else v
			var last: Dictionary = v if first.id==u.id else u
			var low: int = maxi(u.y,v.y) if horizontal else maxi(u.x,v.x)
			var high: int = mini(u.y+u.height,v.y+v.height) if horizontal else mini(u.x+u.width,v.x+v.width)
			for k in range(low,high):
				var a := Vector2i(first.x+first.width-1,k) if horizontal else Vector2i(k,first.y+first.height-1)
				var b := Vector2i(last.x,k) if horizontal else Vector2i(k,last.y)
				var cells := _span(m,a,b)
				if cells.is_empty():
					continue
				var before := Core.Base.Variants._path(m,a,b)
				if before.size()<=cells.size()+2:
					continue
				for p in cells:
					m.tiles[p.y][p.x] = 0
				c.floorCount += cells.size()
				return {"rooms":[first.id,last.id],"from":Core.V1._point(a),"to":Core.V1._point(b),
					"cells":cells,"savedSteps":before.size()-cells.size()-2}
	return {}

static func generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var result := Core.carve(PLAN,id,seed,level,difficulty)
	if not result.is_empty():
		result["shortcut"] = _shortcut(result)
	return Core.finish(result)

static func validate(candidate: Dictionary) -> bool:
	return Core.validate(candidate,PLAN,generate)

static func preview_or_fallback(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	return Core.preview(candidate,id,seed,level,difficulty,PLAN,generate)
