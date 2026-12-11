extends RefCounted
## Candidate presentation. Never generates terrain, colliders, routes or gameplay.
const ROOT := "res://assets/edran_world_v2/"
const BIOMES := ["forest", "ash", "frost", "citadel", "abyss"]
const KINDS := ["vegetation", "rock", "building", "ruin", "path", "landmark", "fence"]
const FOREST_EXTRA := ["root_arch", "willow", "mine_beam", "swamp_walkway"]
const CAP := 128
const Materials = preload("res://scripts/world_texture_presentation/world_materials.gd")
var _manifest: Dictionary = {}
var _meshes: Dictionary = {}
var _materials = Materials.new()

func _init() -> void:
	var file := FileAccess.open(ROOT + "manifest.json", FileAccess.READ)
	if file == null: return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and parsed.get("version") == "edran-act-art-kits-1":
		_manifest = parsed

func lookup(id: String, lod: int = 0) -> Dictionary:
	if lod not in [0, 1]: return {}
	var parts := id.split("/")
	if parts.size() != 3 or parts[0] != "art-v2" or parts[1] not in BIOMES: return {}
	if parts[2] not in KINDS and not (parts[1] == "forest" and parts[2] in FOREST_EXTRA): return {}
	var entry: Dictionary = _manifest.get("entries", {}).get(id, {})
	if entry.is_empty(): return {}
	var row: Dictionary = entry.lods[lod].duplicate(true)
	var expected := "%s_%s_lod%d.obj" % [parts[1], parts[2], lod]
	if row.get("file") != expected: return {}
	row.merge({"id": id, "biome": parts[1], "kind": parts[2], "lod": lod,
		"resourcePath": ROOT + expected, "footprint": entry.footprint.duplicate(),
		"clearance": float(entry.clearance), "walkableDecoration": entry.walkableDecoration}, true)
	return row

func act_style(act_index: int) -> Dictionary:
	var acts: Array = _manifest.get("acts", [])
	if act_index < 0 or act_index >= acts.size(): return {}
	return acts[act_index].duplicate(true)

func _load_mesh(row: Dictionary) -> Mesh:
	var key: String = row.resourcePath
	if not _meshes.has(key):
		_meshes[key] = load(key) as Mesh if ResourceLoader.exists(key, "Mesh") else null
	return _meshes[key]

func _surface(row: Dictionary) -> String:
	match row.kind:
		"vegetation", "willow": return "leaves"
		"building": return "plaster"
		"fence", "mine_beam", "swamp_walkway": return "wood"
		"path": return "ground"
		"root_arch": return "bark"
	return "stone"

func resolve(id: String, lod: int = 0) -> Dictionary:
	var row := lookup(id, lod)
	if row.is_empty(): return {}
	var mesh := _load_mesh(row)
	if mesh == null and lod == 1:
		var full := lookup(id, 0)
		mesh = _load_mesh(full)
		if mesh != null:
			row = full
	row["requestedLod"] = lod
	row["fallback"] = mesh == null
	if mesh == null:
		var box := BoxMesh.new()
		var b: Dictionary = row.bounds
		box.size = Vector3(float(b.max[0])-float(b.min[0]), float(b.max[1]), float(b.max[2])-float(b.min[2]))
		var mat: Dictionary = _materials.resolve(_surface(row), row.biome, false)
		box.material = mat.get("material")
		mesh = box
		row["meshOffset"] = Vector3(0, box.size.y * 0.5, 0)
	else:
		row["meshOffset"] = Vector3.ZERO
	row["mesh"] = mesh
	return row

## All positions in the caller's local metre coordinates, yaw restricted to quarter turns.
## B/A provide reserved XZ rectangles (paths, gates, actors and POIs). No authority inferred.
func plan_sector(placements: Array, reserved: Array, lod: int = 0) -> Dictionary:
	if lod not in [0, 1] or placements.size() > CAP or reserved.size() > 1024: return {}
	for r in reserved:
		if not r is Rect2 or not r.position.is_finite() or not r.size.is_finite() or r.size.x <= 0 or r.size.y <= 0: return {}
	var used: Array[Rect2] = []
	var ground_used: Array[Rect2] = []
	var accepted: Array[Dictionary] = []
	var omitted: Array[Dictionary] = []
	var ids: Dictionary = {}
	for raw in placements:
		if not raw is Dictionary or not raw.get("id") is String or not raw.get("kitId") is String or not raw.get("position") is Vector3 or not raw.get("quarterTurns", 0) is int: return {}
		var pid: String = raw.id
		var pos: Vector3 = raw.position
		var turns: int = raw.get("quarterTurns", 0)
		if pid.is_empty() or pid.length() > 128 or ids.has(pid) or not pos.is_finite() or turns < 0 or turns > 3: return {}
		ids[pid] = true
		var row := lookup(raw.kitId, lod)
		if row.is_empty(): return {}
		var size := Vector2(float(row.footprint[0]), float(row.footprint[1]))
		if turns % 2 == 1: size = Vector2(size.y, size.x)
		var rect := Rect2(Vector2(pos.x,pos.z)-size*0.5,size).grow(float(row.clearance))
		var blocked := false
		# Flat path decals may overlap the authority's route reservation, but not another decal.
		var occupied := ground_used if row.walkableDecoration else used
		for other in occupied:
			if rect.intersects(other): blocked = true
		if not row.walkableDecoration:
			for other in reserved:
				if rect.intersects(other): blocked = true
			for other in ground_used:
				if rect.intersects(other): blocked = true
		else:
			for other in used:
				if rect.intersects(other): blocked = true
		if blocked:
			omitted.append({"id": pid, "reason": "reserved_or_overlap"})
			continue
		occupied.append(rect)
		accepted.append({"id": pid, "kitId": raw.kitId, "position": pos, "quarterTurns": turns, "rect": rect})
	return {"accepted": accepted, "omitted": omitted, "lod": lod}

func build_sector(placements: Array, reserved: Array, lod: int = 0) -> Node3D:
	var plan := plan_sector(placements, reserved, lod)
	if plan.is_empty(): return null
	var root := Node3D.new()
	root.name = "ArtSectorV2"
	var groups: Dictionary = {}
	for entry in plan.accepted:
		if not groups.has(entry.kitId): groups[entry.kitId] = []
		groups[entry.kitId].append(entry)
	var tris := 0
	var fallbacks := 0
	for id in groups:
		var row := resolve(id, lod)
		if row.is_empty():
			root.free()
			return null
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = row.mesh
		batch.instance_count = groups[id].size()
		for i in range(batch.instance_count):
			var entry: Dictionary = groups[id][i]
			var basis := Basis(Vector3.UP, float(entry.quarterTurns) * PI / 2.0)
			batch.set_instance_transform(i, Transform3D(basis, entry.position + basis * row.meshOffset))
		var view := MultiMeshInstance3D.new()
		view.multimesh = batch
		if lod == 1: view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(view)
		tris += (12 if row.fallback else int(row.triangles)) * batch.instance_count
		if row.fallback: fallbacks += batch.instance_count
	root.set_meta("report", {"instances":plan.accepted.size(), "omitted":plan.omitted, "batches":groups.size(),
		"triangleEstimate":tris, "fallbacks":fallbacks, "lod":lod})
	return root

func make_environment(act_index: int) -> Environment:
	var row := act_style(act_index)
	if row.is_empty(): return null
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(row.sky).darkened(0.7)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(row.ambient)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(row.ambient)
	env.fog_density = float(row.fogDensity)
	return env

func inspection() -> Dictionary:
	return {"cachedMeshes": _meshes.size(), "meshCap": 78, "sectorCap": CAP}

func clear() -> void:
	_meshes.clear()
	_materials.clear()
