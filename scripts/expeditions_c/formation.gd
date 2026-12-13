extends RefCounted
## Per-pack immutable intent. Layout cells, identities and budgets belong to
## World V2. Only the position *inside* each reserved tile is varied.
const TITLES := ["Avalancha", "Ataque en pinza", "Segunda línea", "Escolta de élite"]
const HINTS := ["Primer frente compacto", "Avance por ambos flancos", "La retaguardia espera", "La guardia protege al élite"]

static func arrange(key: String, rows: Array, seed: int, tile: float, restored: Dictionary) -> Dictionary:
	if not key.begins_with("pack-v2/") or rows.is_empty():
		return {}
	var kind := posmod(("%s/%d" % [key, seed]).hash(), 3)
	var center := Vector3.ZERO
	for row in rows:
		center += row.pos
		if row.spawn.archetype == "élite":
			kind = 3
	center /= rows.size()
	var max_offset := maxf(0.0, tile * 0.5 - 1.15)
	var lanes := {}
	var phase := posmod(("%d/%s" % [seed,key]).hash(), 360)
	var axis := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(phase))
	for row in rows:
		var id: String = row.spawn.id
		var index := id.get_slice("/", 3).to_int()
		var side := 1.0 if index % 2 == 0 else -1.0
		var resistant: bool = row.spawn.archetype == "resistente"
		var lateral := 0.0
		var wait := 0.0
		var shift := Vector3.ZERO
		var radial: Vector3 = row.pos - center
		radial.y = 0
		match kind:
			0:
				shift = -radial.normalized() * 0.78
				wait = 0.09 * (index % 4)
			1:
				shift = axis * side * 0.88
				lateral = side * (0.75 if not resistant else 0.20)
				wait = 0.65 if side > 0 else 0.0
			2:
				var reserve := index % 3 == 2 or resistant
				shift = axis * (0.9 if reserve else -0.65)
				wait = 2.45 if reserve else 0.0
				lateral = side * 0.38 if reserve else 0.0
			3:
				if row.spawn.archetype == "élite":
					wait = 1.2
				else:
					shift = -radial.normalized() * 0.65
					lateral = 0.0 if resistant else side * 0.55
					wait = 0.0 if resistant else 0.85
		var patrol := Vector3.ZERO
		if not restored.has(id):
			var tile_center: Vector3 = row.pos
			row.pos += shift * max_offset
			if index % 3 == 1 and not resistant and row.spawn.archetype != "élite":
				# Both ends of a scout's route belong to its assigned cell.
				patrol = tile_center - axis * side * max_offset * 0.78 - row.pos
		lanes[id] = {"wait":wait, "side":lateral, "patrol":patrol}
	return {"title":TITLES[kind], "hint":HINTS[kind], "lanes":lanes}
