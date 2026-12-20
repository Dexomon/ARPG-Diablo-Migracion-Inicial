## Trails to public meeting places. Never add a navigation edge or move an actor.
extends RefCounted

const Paths = preload("res://scripts/landscapes_c/paths.gd")

# Shortest walk to a road, without passing through a road to find another.
# The return leg must join a different stretch and have no shared interior.
static func _leg(layout: Dictionary, roads: Dictionary, occupied: Dictionary,
		start: Vector2i, limit: int, previous: Array[Vector2i]) -> Array[Vector2i]:
	var queue: Array[Vector2i] = [start]
	var parent := {start:start}
	var depth := {start:0}
	var cursor := 0
	while cursor < queue.size():
		var p := queue[cursor]
		cursor += 1
		if depth[p] >= limit:
			continue
		for i in 4:
			var q: Vector2i = p + Paths.STEPS[(i + start.x + start.y) % 4]
			if parent.has(q) or occupied.has(q) or not Paths.open(layout,q):
				continue
			parent[q] = p
			if roads.has(q):
				if not previous.is_empty() and previous.back().distance_squared_to(q) < 9:
					continue
				var route: Array[Vector2i] = [q]
				while route.back() != start:
					route.append(parent[route.back()])
				route.reverse()
				return route
			depth[q] = int(depth[p]) + 1
			queue.append(q)
	return []

static func plan(layout: Dictionary, roads: Dictionary, stops: Array[Vector2i],
		reserved: Dictionary) -> Dictionary:
	var trails := {}
	var occupied := reserved.duplicate()
	for home in stops:
		occupied[home] = true
	for home in stops:
		if roads.has(home) or not Paths.open(layout,home):
			continue
		var route: Array[Vector2i] = []
		for limit in [6,10]:
			route = _leg(layout,roads,occupied,home,limit,route)
			if route.is_empty():
				break
			for i in range(1,route.size()):
				Paths._connect(trails,route[i-1],route[i])
				occupied[route[i]] = true
	return trails

# The low four bits of green still encode the cliffs. Keep red for the
# existing main road and blue/alpha for the local paving coordinates.
static func paint(image: Image, trails: Dictionary) -> void:
	for p in trails:
		var pixel := image.get_pixelv(p)
		pixel.g8 = (pixel.g8 & 15) | (int(trails[p]) << 4)
		image.set_pixelv(p,pixel)
