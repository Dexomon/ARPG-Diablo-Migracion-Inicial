extends RefCounted
## The packed pixels are visual information only. Nothing travels on this graph.
const STEPS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

## Local street plans measured from each public sector. Each polyline
## starts on the central avenue and stays inside the guild-free central band.
const STREETS := {
	"hub/act-1":[[[0,0],[0,-4],[-5,-4],[-5,3],[5,3],[5,-4],[0,-4]]],
	"hub/act-2":[[[0,0],[-5,0],[-5,-5],[5,-5],[5,0],[0,0]],[[0,0],[0,4]]],
	"hub/act-3":[[[0,0],[0,-5],[-6,-5],[-6,4],[6,4],[6,-5],[0,-5]],
		[[0,0],[0,4]],[[0,0],[-6,0],[6,0]]],
	"hub/act-4":[[[0,0],[0,-5],[3,-5],[3,-2],[6,-2],[6,2],[3,2],[3,5],
		[-3,5],[-3,2],[-6,2],[-6,-2],[-3,-2],[-3,-5],[0,-5]]]
}

static func _avenues(projection: Dictionary, roads: Dictionary, pads: Dictionary) -> void:
	var layout: Dictionary = projection.layout
	for sector in projection.sectors:
		var center := cell(sector)
		for line in STREETS.get(layout.zoneId,[]):
			var previous := center
			for offset in line:
				var end := center+Vector2i(offset[0],offset[1])
				var step := (end-previous).sign()
				while previous != end:
					var other := previous+step
					if pads.has(other) or not open(layout,other):
						break
					_connect(roads,previous,other)
					previous = other
				if previous != end:
					break

static func cell(row: Dictionary) -> Vector2i:
	return Vector2i(row.x, row.y)

static func open(layout: Dictionary, p: Vector2i) -> bool:
	return (p.x >= 0 and p.y >= 0 and p.x < layout.width and p.y < layout.height
		and layout.tiles[p.y][p.x] == 0)

static func _connect(roads: Dictionary, a: Vector2i, b: Vector2i) -> void:
	var i := STEPS.find(b-a)
	if i < 0:
		return
	roads[a] = int(roads.get(a,0)) | (1 << i)
	roads[b] = int(roads.get(b,0)) | (1 << ((i+2)%4))

## Follow the carved polylines, including their loops. A multi-source search
## stitches only public destinations to their closest road. No site spoilers.
static func expedition(projection: Dictionary, services: Dictionary = {}, pads: Dictionary = {}) -> Dictionary:
	var layout: Dictionary = projection.layout
	var start := cell(layout.entrance)
	var roads := {}
	for route in projection.routes:
		var previous := Vector2i(-1,-1)
		for point in route.points:
			var p := cell(point)
			if pads.has(p) or not open(layout,p):
				previous = Vector2i(-1,-1)
				continue
			if previous.x >= 0:
				_connect(roads,previous,p)
			previous = p
	if projection.get("safeHub",false):
		_avenues(projection,roads,pads)
	var targets := {}
	for row in layout.gates+[projection.waypoint]:
		targets[cell(row)] = true
	for post in services.values():
		targets[post.cell] = true
	var queue: Array[Vector2i] = [start]
	var parents := {start:start}
	for p in roads:
		if p != start:
			queue.append(p)
			parents[p] = p
	var at := 0
	while at < queue.size() and not targets.is_empty():
		var p := queue[at]
		at += 1
		if targets.erase(p):
			var q := p
			while parents[q] != q:
				_connect(roads,q,parents[q])
				q = parents[q]
		for step in STEPS:
			var other: Vector2i = p + step
			if not parents.has(other) and not pads.has(other) and open(layout,other):
				parents[other] = p
				queue.append(other)
	return roads

## R/G = reciprocal road and solid neighbours in NESW order.
## B/A = offset from the nearest public square, biased by 8, or 0 outside.
static func mask(layout: Dictionary, roads: Dictionary, centers: Array) -> Image:
	var image := Image.create_empty(layout.width,layout.height,false,Image.FORMAT_RGBA8)
	image.fill(Color(0,0,0,0))
	for y in range(layout.height):
		for x in range(layout.width):
			if layout.tiles[y][x] != 0:
				continue
			var p := Vector2i(x,y)
			var bits := 0
			for i in 4:
				if not open(layout,p+STEPS[i]):
					bits |= 1 << i
			image.set_pixelv(p,Color(float(roads.get(p,0))/255.0,bits/255.0,0,0))
	for center in centers:
		var origin := cell(center)
		for y in range(-3,4):
			for x in range(-3,4):
				var p := origin+Vector2i(x,y)
				if not open(layout,p):
					continue
				var data := image.get_pixelv(p)
				if data.b8 > 0 and Vector2i(data.b8-8,data.a8-8).length_squared() <= x*x+y*y:
					continue
				data.b8 = x+8
				data.a8 = y+8
				image.set_pixelv(p,data)
	return image
