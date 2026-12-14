extends RefCounted
## Only the position inside the original tile can vary. Movement and pacing
## consume neither the world's RNG nor the reward issuer's sequence.
const Rhythm = preload("res://scripts/expeditions_c/encounter_rhythm.gd")

static func arrange(key: String, rows: Array, seed: int, tile: float, restored: Dictionary) -> Dictionary:
	if not key.begins_with("pack-v2/") or rows.is_empty():
		return {}
	var kind := Rhythm.select_pattern(key,seed,rows)
	var pattern: Dictionary = Rhythm.PATTERNS[kind]
	var center := Vector3.ZERO
	for row in rows:
		center += row.pos
	center /= rows.size()
	var max_offset := maxf(0.0, tile * 0.5 - 1.15)
	var lanes := {}
	var phase := posmod(("%d/%s" % [seed,key]).hash(), 360)
	var axis := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(phase))
	for row in rows:
		var id: String = row.spawn.id
		var index := id.get_slice("/", 3).to_int()
		var side := 1.0 if index % 2 == 0 else -1.0
		var lane := Rhythm.lane(kind,row,index)
		var shift := Vector3.ZERO
		var radial: Vector3 = row.pos - center
		radial.y = 0
		match kind:
			"rush":
				shift = -radial.normalized() * .78
			"pincer", "crescent":
				shift = axis * side * (.88 if absf(lane.side) > .3 else .22)
			"reserve","relay":
				shift = axis * (.9 if lane.delayMs >= 1500 else -.65)
			"escort","breakout":
				if row.spawn.archetype != "élite":
					shift = -radial.normalized() * .65
			"screen":
				shift = radial.normalized() * (.7 if Rhythm.ranged(row.creature) else -.55)
		var patrol := Vector3.ZERO
		if not restored.has(id):
			var tile_center: Vector3 = row.pos
			row.pos += shift * max_offset
			if index % 3 == 1 and row.spawn.archetype not in ["resistente","élite"]:
				patrol = tile_center - axis * side * max_offset * .78 - row.pos
		lane.patrol = patrol
		lanes[id] = lane
	return {"title":pattern.name,"hint":pattern.hint,"lanes":lanes}
