extends RefCounted
## One local landmark design per region in acts II–V. Select exposed rock
## shelves near existing roads independently of the generator's random stream.
const Paths = preload("res://scripts/landscapes_c/paths.gd")
const Library = preload("res://assets/edran_landscapes_c/vistas.glb")
const MODELS := {
	"f1":"sundial", "c1":"echo", "h1":"caravan", "l1":"split_sun",
	"r1":"aqueduct", "m1":"salt_pit", "s1":"glasshouse",
	"f2":"wind_pass", "c2":"glacier", "h2":"watch", "l2":"diadem",
	"r2":"viaduct", "m2":"furnace", "s2":"telescope",
	"f3":"kiln", "c3":"sluice", "h3":"masks", "l3":"throne",
	"r3":"archive", "m3":"smelter", "s3":"rose",
	"f4":"fracture", "c4":"labyrinth", "h4":"covenant", "l4":"riven",
	"r4":"islands", "m4":"veins", "s4":"titan"
}
const FACES := [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
const MIN_GAP := 7
const LIMIT := 14
## A moving part is authored separately, sharing the base transform.
## Motion, pivot x/y, angular speed or frequency, amplitude.
const MOTION := {
	"sundial":[1,0.0,2.87,0.092,0.0],
	"sluice":[1,-0.13,1.65,-0.54,0.0],
	"labyrinth":[1,0.0,2.47,0.22,0.0],
	"telescope":[2,0.0,2.26,0.47,0.18],
	"diadem":[3,0.0,0.0,1.64,0.11],
	"fracture":[3,0.0,0.0,1.23,0.16],
	"covenant":[3,0.0,0.0,1.77,0.12],
	"islands":[3,0.0,0.0,0.93,0.13]
}

static func cache_meshes(meshes: Dictionary) -> void:
	var root := Library.instantiate()
	for child in root.find_children("*","MeshInstance3D",true,false):
		var piece := child as MeshInstance3D
		meshes[str(piece.name)] = piece.mesh
	root.free()

## Only use wall tops with an opening towards the camera or a side lane.
## Limit repetition even along very long, straight corridors. The same seed
## changes the order of equally good shelves without changing any route.
static func plan(layout: Dictionary, roads: Dictionary, reserved: Dictionary) -> Dictionary:
	if not MODELS.has(layout.zoneId):
		return {}
	var candidates: Array[Dictionary] = []
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			var p := Vector2i(x,y)
			if layout.tiles[y][x] != 1 or reserved.has(p):
				continue
			var best := -1
			var facing := Vector2i.ZERO
			for face in FACES:
				if not Paths.open(layout,p+face):
					continue
				var score := 2 if face == Vector2i.DOWN else 0
				for n in range(1,5):
					var q: Vector2i = p+face*n
					if not Paths.open(layout,q):
						break
					if roads.has(q):
						score += 10-n
						break
				if score > best:
					facing = face
					best = score
			if best >= 0:
				var rank := ("%s/%s/%d/%d"%[layout.zoneId,layout.seed,x,y]).hash()
				candidates.append({"cell":p,"face":facing,"score":best,"rank":rank})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if a.score != b.score:
			return a.score > b.score
		if a.rank != b.rank:
			return a.rank < b.rank
		return a.cell < b.cell)
	var out := {}
	var limit := clampi(ceili(float(roads.size())/28.0),1,LIMIT)
	for row in candidates:
		var cell: Vector2i = row.cell
		var spaced := true
		for other in out:
			if cell.distance_squared_to(other) < MIN_GAP*MIN_GAP:
				spaced = false
				break
		if spaced:
			out[cell] = row.face
			if out.size() >= limit:
				break
	return out
