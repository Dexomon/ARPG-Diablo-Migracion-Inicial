extends RefCounted
## Metres relative to each V2 courtyard, or relative to the campaign plaza.
## [party size, stop, stop, ...]. Routes close on their first point.
const MARKET := [
	[3,[-4,5],[-8,8],[-4,13],[3,10],[4,5]],
	[1,[6,-2],[13,2],[14,11],[12,21],[6,25],[6,14],[9,7]],
	[2,[-7,-3],[-12,-7],[-11,-20],[-5,-32],[4,-34],[9,-21],[6,-8]],
	[2,[-9,23],[-13,32],[-6,38],[0,35],[7,38],[12,31],[0,24]],
	[1,[-17,19],[-21,15],[-22,4],[-17,-4],[-15,8]]
]
const OUTER := [
	[2,[-5,31],[-9,23],[-4,13],[6,14],[8,23],[4,31]],
	[3,[-4,-3],[-10,-9],[-7,-19],[4,-18],[9,-8],[4,2]],
	[1,[-30,-37],[-18,-30],[0,-36],[16,-34],[30,-37],[19,-24],[1,-26],[-20,-23]]
]
const REFUGE := [
	[3,[3,3],[8,3],[8,-3],[4,-3]],
	[2,[-8,3],[-11,2],[-11,-3],[-8,-3]],
	[1,[-7,13],[-10,13],[-11,16],[-7,16]],
	[2,[8,13.6],[10,13.6],[11,16],[8,16]],
	[1,[-5,-13],[0,-14],[5,-13],[2,-17],[-5,-17]]
]
const QUARTERS := [
	[2,[-24,0],[-23,-5],[-23,-14],[-25,-16],[-23,-4]],
	[2,[24,1],[23,-5],[23,-14],[25,-16],[23,-4]],
	[2,[-22,20],[-22,27],[-13,28],[-18,29],[-22,26]],
	[2,[22,20],[22,27],[13,28],[18,29],[22,26]],
	[1,[-5,27],[0,25],[6,27],[0,29]],
	[1,[-18,-20],[-10,-19],[0,-20],[13,-19],[19,-20],[0,-18]]
]

# Guard the whole strip including shoulder room for the group on either side.
static func _clear(point: Vector3, view, layout: Dictionary, reserved: Dictionary, keep: Array[Vector3]) -> bool:
	for anchor in keep:
		if point.distance_squared_to(anchor) < 4.5*4.5:
			return false
	for dx in [-1.8,1.8]:
		for dz in [-1.8,1.8]:
			var cell: Vector2i = view.cell_at(point+Vector3(dx,0,dz))
			if cell.x<0 or cell.y<0 or cell.x>=layout.width or cell.y>=layout.height:
				return false
			if layout.tiles[cell.y][cell.x]!=0 or reserved.has(cell):
				return false
	return true

static func hub_routes(view, directory) -> Array:
	var projection: Dictionary = view.projection_snapshot()
	if not projection.get("safeHub",false):
		return []
	var layout: Dictionary = projection.layout
	var keep: Array[Vector3] = []
	for p in layout.gates+[projection.waypoint,layout.entrance]:
		keep.append(view.tile_center(Vector2i(p.x,p.y)))
	for d in directory.destinations.values():
		keep.append(view.tile_center(d.cell))
	var result := []
	for i in projection.sectors.size():
		var sector: Dictionary = projection.sectors[i]
		var center: Vector3 = view.tile_center(Vector2i(sector.x,sector.y))
		for line in (MARKET if i==1 else OUTER):
			var points := stops(line,center)
			var clear := true
			for step in points.size():
				var a := points[step-1]
				var b := points[step]
				var segments := maxi(1,ceili(a.distance_to(b)/.7))
				for j in segments:
					if not _clear(a.lerp(b,j/float(segments)),view,layout,directory.reserved,keep):
						clear = false
						break
				if not clear:
					break
			if clear:
				result.append([line[0],points])
	return result

static func stops(line: Array, center: Vector3) -> PackedVector3Array:
	var points := PackedVector3Array()
	for i in range(1,line.size()):
		points.append(center + Vector3(line[i][0],.012,line[i][1]))
	return points
