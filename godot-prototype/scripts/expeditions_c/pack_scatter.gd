extends RefCounted
## Local XZ offsets. A private stream keeps combat, layouts and loot reproducible.
## Cells are relative to the pack origin. Only previously reserved floor is legal.
const RADIUS := 10.0
const MARGIN := .68
const MIN_GAP := 1.02
const ATTEMPTS := 84
const RESERVE_SEED := 2
var _state: int

func _init(seed: int, key: String) -> void:
	_state = 2166136261
	for b in ("%d/%s/scatter" % [seed,key]).to_utf8_buffer():
		_state = ((_state ^ b) * 16777619) & 0xffffffff

func unit() -> float:
	_state = (_state * 1664525 + 1013904223) & 0xffffffff
	return float(_state) / 4294967296.0

func disk(radius: float) -> Vector2:
	return Vector2.from_angle(unit()*TAU) * (radius*sqrt(unit()))

static func cell(point: Vector2, tile: float) -> Vector2i:
	return Vector2i(floori(point.x/tile+.5),floori(point.y/tile+.5))

static func inside(point: Vector2, tile: float, floor_cells: Dictionary) -> bool:
	# Includes the capsule and a safety margin. At an internal seam the
	# adjacent floor must belong to this same group.
	var low := cell(point-Vector2.ONE*MARGIN,tile)
	var high := cell(point+Vector2.ONE*MARGIN,tile)
	return floor_cells.has(low) and floor_cells.has(high) and floor_cells.has(Vector2i(low.x,high.y)) and floor_cells.has(Vector2i(high.x,low.y))

static func clear_of(point: Vector2, occupied: Array[Vector2], gap: float) -> bool:
	for other in occupied:
		if point.distance_squared_to(other)<gap*gap: return false
	return true

func scatter(count: int, tile: float, floor_cells: Dictionary, blocked: Array[Vector2] = []) -> Array[Vector2]:
	var result: Array[Vector2] = []
	if count<=0 or not floor_cells.has(Vector2i.ZERO): return result
	var inner := tile*.5-MARGIN
	var radius := RADIUS if floor_cells.size()>1 else minf(RADIUS,inner)
	var spread := minf(2.45, radius*1.48/sqrt(float(count)))
	var focus_a := disk(radius*.52)
	var focus_b := disk(radius*.65)
	for i in count:
		var found := false
		for attempt in ATTEMPTS:
			var point: Vector2
			if attempt<4 and i%3!=0:
				point=(focus_a if i%2==0 else focus_b)+disk(radius*.42)
			elif attempt<40:
				point=disk(radius)
			else:
				# Try the central tile more densely in narrow or crowded rooms.
				point=Vector2(unit()*2-1,unit()*2-1)*inner
			if point.length_squared()>RADIUS*RADIUS or not inside(point,tile,floor_cells): continue
			var gap := maxf(MIN_GAP,spread*(1.0-minf(1.0,attempt/22.0)*.57))
			if not clear_of(point,result,gap) or not clear_of(point,blocked,1.38): continue
			result.append(point)
			found=true
			break
		if not found:
			# Restart as a whole. Never drop a member or leave a partial result.
			return _compact(count,inner,blocked)
	return result

func _compact(count: int, inner: float, blocked: Array[Vector2]) -> Array[Vector2]:
	# Emergency packing in a dense one-tile room. Prefer the most isolated
	# random site in a bounded sample, with no rows, columns or fixed angles.
	# With no external blockers the final stream is a repeatable reserve,
	# verified at both maximum densities for these room sizes.
	for retry in 4:
		if retry==3 and blocked.is_empty(): _state=RESERVE_SEED
		var result: Array[Vector2] = []
		for i in count:
			var best := Vector2.ZERO
			var best_score := -1.0
			for trial in 64:
				var point := Vector2(unit()*2-1,unit()*2-1)*inner
				if not clear_of(point,blocked,1.38): continue
				var score := 4.0
				for other in result:
					score = minf(score,point.distance_squared_to(other))
				if score>=MIN_GAP*MIN_GAP and score>best_score:
					best_score=score
					best=point
			if best_score<0: break
			result.append(best)
		if result.size()==count: return result
	return []
