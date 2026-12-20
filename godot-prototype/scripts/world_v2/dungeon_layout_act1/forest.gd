extends RefCounted
## 147B. Leave the validated 090B candidate intact for encounters and secrets.
const Base = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Canonical = preload("res://scripts/dungeons/dungeon_generator.gd")
const VERSION := "edran-forest-recesses-1"
const DIRECTIONS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
# (depth, lateral displacement) in a room-local coordinate system.
const SHAPES := {
	"crypt":[[1,0],[2,0],[2,-1],[2,1],[3,0]],
	"ruins":[[1,0],[2,0],[2,1],[2,2],[3,2],[3,3],[2,3]],
	"caverns":[[1,0],[2,0],[2,-1],[2,1],[3,-1],[3,1],[4,1],[4,2]]
}

static func _branch(m: Dictionary, anchor: Vector2i, axis: Vector2i, mirror: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var side := Vector2i(-axis.y,axis.x)*mirror
	for pair in SHAPES[m.activityId]:
		var p: Vector2i = anchor + axis*int(pair[0]) + side*int(pair[1])
		if p.x<=0 or p.y<=0 or p.x>=m.width-1 or p.y>=m.height-1 or m.tiles[p.y][p.x]!=1:
			return []
		# The only contact to the existing floor must be through the mouth.
		# This also excludes routes adjacent to a previously placed branch.
		for step in DIRECTIONS:
			var neighbor: Vector2i = p + step
			if neighbor!=anchor and m.tiles[neighbor.y][neighbor.x]==0:
				return []
		cells.append(p)
	return cells

static func _carve(m: Dictionary, room: Dictionary, seed: int) -> Dictionary:
	var center := Canonical._center(room)
	var start := Base._rank(seed,room.id)
	for i in 4:
		var axis: Vector2i = DIRECTIONS[(start+i)%4]
		var anchor := center
		if axis.x!=0:
			anchor.x = room.x if axis.x<0 else room.x+room.width-1
		else:
			anchor.y = room.y if axis.y<0 else room.y+room.height-1
		for side in [1,-1]:
			var points := _branch(m,anchor,axis,side)
			if points.is_empty():
				continue
			var cells: Array[Dictionary] = []
			for p in points:
				m.tiles[p.y][p.x] = 0
				cells.append(Canonical._point(p))
			return {"roomId":room.id,"mouth":Canonical._point(anchor),"cells":cells}
	return {}

static func generate(id: String,seed: int,level: int,difficulty: int) -> Dictionary:
	var spec := Base.get_spec(id)
	if spec.is_empty() or spec.act!=0 or not SHAPES.has(spec.activityId):
		return {}
	var base := Base.generate(id,seed,level,difficulty)
	if base.is_empty():
		return {}
	var m: Dictionary = base.layout.duplicate(true)
	var branches: Array[Dictionary] = []
	var floor_count: int = base.floorCount
	# No recesses in the arrival and guardian rooms.
	for i in range(1,m.rooms.size()-1):
		var branch := _carve(m,m.rooms[i],seed)
		if not branch.is_empty():
			branches.append(branch)
			floor_count += branch.cells.size()
	if branches.is_empty():
		return {}
	m.version = VERSION
	return {"version":VERSION,"variantId":id,"base":base,"layout":m,
		"branches":branches,"floorCount":floor_count,"runtimeEnabled":false}

static func validate(candidate: Dictionary) -> bool:
	if candidate.get("version")!=VERSION or typeof(candidate.get("variantId"))!=TYPE_STRING:
		return false
	if typeof(candidate.get("layout"))!=TYPE_DICTIONARY:
		return false
	var m: Dictionary = candidate.layout
	for key in ["seed","level","difficultyIndex"]:
		if typeof(m.get(key))!=TYPE_INT:
			return false
	var expected := generate(candidate.variantId,m.seed,m.level,m.difficultyIndex)
	return not expected.is_empty() and expected==candidate

## Context comes from the caller, never from a restored or untrusted candidate.
## Return a V1 layout if the preview was rejected. Never pass V2 to DungeonRun.
static func preview_or_fallback(candidate: Dictionary,id: String,seed: int,level: int,difficulty: int) -> Dictionary:
	var spec := Base.get_spec(id)
	if spec.is_empty() or spec.act!=0:
		return {}
	var expected := generate(id,seed,level,difficulty)
	if not expected.is_empty() and candidate==expected:
		return expected.layout
	return Canonical.generate(spec.activityId,seed,level,difficulty)
