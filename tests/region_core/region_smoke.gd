extends SceneTree
## Prueba independiente y con Balance opcional; nunca carga escena ni guarda.
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const Director = preload("res://scripts/region_core/encounter_director.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const PALETTES := ["forest", "ash", "frost", "citadel", "abyss"]
const KINDS := {"field":"open","cave":"cavern","mine":"cavern","house":"rooms","basement":"rooms","lair":"ruins","ruins":"ruins"}
const ARCHETYPES := ["frágil", "normal", "resistente", "élite", "jefe"]
const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
var passed := 0
var failed := 0
var generated := 0
var seeds := {}
var spawn_count := 0
var gate_count := 0
var prop_count := 0
var minimum_spawns := 48
var maximum_spawns := 0


func _initialize() -> void:
	_catalog()
	_generate()
	_invalid()
	_tampered()
	_director()
	_balance()
	print("REGION_SMOKE: %d/%d, %d fallos; %d layouts, %d semillas distintas, %d puertas, %d spawns (%d..%d), %d props." %
		[passed, passed + failed, failed, generated, seeds.size(), gate_count, spawn_count, minimum_spawns, maximum_spawns, prop_count])
	quit(0 if failed == 0 else 1)


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		if failed <= 35:
			printerr("FAIL: ", label)


func _catalog() -> void:
	var list := Regions.list_regions()
	check(list.size() == 35 and World.validate_catalog(), "35 regiones; grafo válido")
	var ids := {}
	for zone in World.list_zones():
		var region := Regions.get_region(zone.id)
		if zone.safe:
			check(region.is_empty(), "zona segura excluida " + zone.id)
			continue
		check(region.size() == 9 and not ids.has(region.zoneId) and region.zoneId == zone.id, "region shape/id " + zone.id)
		ids[region.zoneId] = true
		check(region.actIndex == zone.actIndex and region.kind == zone.kind and region.layoutKind == KINDS[zone.kind], "región desde grafo")
		check(region.biome == PALETTES[zone.actIndex] and region.paletteId == region.biome, "bioma")
		check(region.minLevel == 1 + 14 * zone.actIndex and region.maxLevel == 14 * (zone.actIndex + 1), "banda")
		check(region.enemyArchetypes.get_typed_builtin() == TYPE_STRING and region.enemyArchetypes.size() >= 3, "perfiles tipados")
		var profiles := {}
		for archetype in region.enemyArchetypes:
			check(archetype in ARCHETYPES and not profiles.has(archetype), "arquetipo exacto")
			profiles[archetype] = true
		check(profiles.has("jefe") == (zone.kind == "lair"), "sólo guaridas tienen jefe")
		check(region == list[ids.size() - 1], "orden del grafo")
	check(ids.size() == 35, "cobertura")
	var copy := Regions.list_regions()
	copy[0].enemyArchetypes.clear()
	copy[0].paletteId = "bad"
	copy.clear()
	check(Regions.list_regions() == list, "catálogo defensivo")


func _point(v: Dictionary) -> Vector2i:
	return Vector2i(v.x, v.y)


func _distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func _geometry(layout: Dictionary, region: Dictionary, context: String) -> void:
	var w: int = layout.width
	var h: int = layout.height
	check(w >= 24 and w <= 64 and h >= 24 and h <= 64 and w * h <= 4096, "límites " + context)
	var floors := {}
	var border_ok := true
	var shape_ok: bool = layout.tiles.size() == h
	for y in range(h):
		if layout.tiles[y].size() != w:
			shape_ok = false
			break
		for x in range(w):
			var tile = layout.tiles[y][x]
			shape_ok = shape_ok and typeof(tile) == TYPE_INT and tile in [0, 1]
			if tile == 0:
				floors[Vector2i(x, y)] = true
				border_ok = border_ok and x > 0 and x < w - 1 and y > 0 and y < h - 1
	check(shape_ok and border_ok and not floors.is_empty(), "tiles/frontera " + context)
	# DFS de puntos (independiente del BFS lineal por índices de producción).
	var initial := _point(layout.entrance)
	var reached := {}
	var stack: Array[Vector2i] = [initial]
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if reached.has(p) or not floors.has(p):
			continue
		reached[p] = true
		for dir in DIRS:
			if floors.has(p + dir) and not reached.has(p + dir):
				stack.append(p + dir)
	check(reached.size() == floors.size() and reached.has(initial), "DFS todos pisos " + context)
	var used := {initial: true}
	var ids := {}
	var reserved: Array[Vector2i] = [initial]
	var neighbors := World.list_neighbors(layout.zoneId)
	check(layout.gates.size() == neighbors.size(), "cantidad puertas " + context)
	for i in range(layout.gates.size()):
		var gate: Dictionary = layout.gates[i]
		var p := _point(gate)
		var forward := World.get_gate(layout.zoneId, gate.toZone)
		var back := World.get_gate(gate.toZone, layout.zoneId)
		check(gate.size() == 4 and gate.toZone == neighbors[i] and gate.gateId == forward.id and forward.returnGateId == back.id and back.returnGateId == gate.gateId, "puerta recíproca " + context)
		check(reached.has(p) and not used.has(p) and not ids.has(gate.gateId), "puerta única/piso " + context)
		ids[gate.gateId] = true
		used[p] = true
		reserved.append(p)
	var bosses := 0
	var mob_positions: Array[Vector2i] = []
	check(layout.spawns.size() > 0 and layout.spawns.size() <= 48, "cap spawns " + context)
	for i in range(layout.spawns.size()):
		var spawn: Dictionary = layout.spawns[i]
		var p := _point(spawn)
		check(spawn.size() == 5 and spawn.id == "spawn/%s/%02d" % [layout.zoneId, i] and not ids.has(spawn.id), "id spawn")
		check(reached.has(p) and not used.has(p), "spawn único transitable")
		check(spawn.level == layout.level and spawn.archetype in region.enemyArchetypes, "arquetipo/nivel")
		var clearance := true
		for a in reserved:
			clearance = clearance and _distance(p, a) >= 4
		for a in mob_positions:
			clearance = clearance and _distance(p, a) >= 2
		check(clearance, "separación spawn " + context)
		if spawn.archetype == "jefe":
			bosses += 1
			check(i == layout.spawns.size() - 1, "jefe último")
		ids[spawn.id] = true
		used[p] = true
		mob_positions.append(p)
	check(bosses == int(region.kind == "lair"), "cantidad de jefes " + context)
	check(layout.props.size() > 0 and layout.props.size() <= 96, "cap props " + context)
	for i in range(layout.props.size()):
		var prop: Dictionary = layout.props[i]
		var p := _point(prop)
		check(prop.size() == 4 and prop.id == "prop/%s/%02d" % [layout.zoneId, i] and not ids.has(prop.id) and prop.kind in Regions._prop_kinds(region), "id/tipo prop")
		var degree := 0
		for dir in DIRS:
			if floors.has(p + dir):
				degree += 1
		var clearance := true
		for a in reserved:
			clearance = clearance and _distance(a, p) >= 3
		check(reached.has(p) and not used.has(p) and degree >= 3 and clearance, "prop no ocupa acceso/paso")
		ids[prop.id] = true
		used[p] = true
	gate_count += layout.gates.size()
	spawn_count += layout.spawns.size()
	prop_count += layout.props.size()
	minimum_spawns = mini(minimum_spawns, layout.spawns.size())
	maximum_spawns = maxi(maximum_spawns, layout.spawns.size())


func _generate() -> void:
	var list := Regions.list_regions()
	for z in range(list.size()):
		var region: Dictionary = list[z]
		var geometries := {}
		# 20 layouts por zona, 16 semillas distintas por zona + cuatro fronteras.
		for j in range(20):
			var s: int = z * 16 + j + 100 if j < 16 else [0, 1, 0x80000000, 0xffffffff][j - 16]
			var level: int = region.minLevel + (j % 14) if j < 19 else region.maxLevel
			var diff := j % 4
			var context := "%s/%d/%d/%d" % [region.zoneId, s, level, diff]
			var layout := Generator.generate(region.zoneId, s, level, diff)
			check(not layout.is_empty(), "generate " + context)
			if layout.is_empty():
				continue
			generated += 1
			seeds[s] = true
			check(layout.size() == 13 and layout.zoneId == region.zoneId and layout.level == level and layout.difficultyIndex == diff and layout.seed == s and layout.paletteId == region.paletteId and layout.version == "edran-region-1", "shape/metadatos " + context)
			check(Validator.validate(layout), "validador " + context)
			_geometry(layout, region, context)
			geometries[JSON.stringify(layout.tiles).sha256_text()] = true
			if j >= 16:
				check(Generator.generate(region.zoneId, s, level, diff) == layout, "determinismo " + context)
		check(geometries.size() >= 15, "variedad real de terreno " + region.zoneId)
		var easy := Generator.generate(region.zoneId, 713, region.minLevel, 0)
		var hard := Generator.generate(region.zoneId, 713, region.maxLevel, 3)
		check(easy.tiles == hard.tiles and easy.gates == hard.gates and easy.entrance == hard.entrance, "geometría independiente de nivel/dificultad")
		check(hard.spawns.size() >= easy.spawns.size(), "presupuesto de dificultad monotónico en muestra")
	check(generated == 700 and seeds.size() == 564, "cobertura 700 layouts 564 seeds")
	var biomes := {}
	for a in range(5):
		var l := Generator.generate("f" + str(a), 713, 1 + 14 * a, 0)
		biomes[JSON.stringify(l.tiles).sha256_text()] = true
	check(biomes.size() == 5, "cinco terrenos distintos misma semilla")
	seed(8871)
	var expected := randi()
	seed(8871)
	var a := Generator.generate("f0", 713, 7, 2)
	check(Validator.validate(a) and randi() == expected, "RNG global intacto")
	randomize()
	check(a == Generator.generate("f0", 713, 7, 2), "independencia RNG global")
	var copy := Generator.generate("f0", 713, 7, 2)
	copy.tiles[0][0] = 0
	copy.entrance.x = -1
	copy.gates[0].toZone = "tampered"
	copy.spawns[0].level = 70
	copy.props[0].kind = "bad"
	check(a == Generator.generate("f0", 713, 7, 2), "layout copias independientes")
	var fingerprint := JSON.stringify(a, "", true, true).sha256_text()
	print("Huella f0/713/7/2: ", fingerprint)
	# Se fija después de medir una ejecución válida, no desde datos externos.
	check(fingerprint == "9a8c836b87fa1a13999a7dbb3cd2d2cbd8326b00f923d44c04511efcf1371ca4", "huella canónica")


func _invalid() -> void:
	for id in ["", "town", "i0", "i1", "i2", "i3", "f5", "F0", "d0", "d9", "f0 ", "x".repeat(8192)]:
		check(Regions.get_region(id).is_empty() and Generator.generate(id, 0, 1, 0).is_empty(), "zona inválida")
	for region in Regions.list_regions():
		for bad in [region.minLevel - 1, region.maxLevel + 1, -1, 0, 71]:
			check(Generator.generate(region.zoneId, 0, bad, 0).is_empty(), "nivel inválido")
		for bad in [-1, 4294967296, 9223372036854775807]:
			check(Generator.generate(region.zoneId, bad, region.minLevel, 0).is_empty(), "semilla inválida")
		for bad in [-1, 4, 23]:
			check(Generator.generate(region.zoneId, 0, region.minLevel, bad).is_empty(), "dificultad inválida")


func _bad(base: Dictionary, key: String, value: Variant, label: String) -> void:
	var copy := base.duplicate(true)
	copy[key] = value
	check(not Validator.validate(copy), label)


func _tampered() -> void:
	var l := Generator.generate("f0", 713, 7, 2)
	check(not Validator.validate({}), "vacío")
	for key in l:
		var copy := l.duplicate(true)
		copy.erase(key)
		check(not Validator.validate(copy), "clave ausente " + key)
	_bad(l, "extra", 999, "clave extra")
	for v in [-1, 0, 23, 65, 1000000000, 56.0, true, NAN, INF, "56"]:
		_bad(l, "width", v, "width inválido")
		_bad(l, "height", v, "height inválido")
	for v in [-1, 4294967296, 713.0, true, "713", 714]:
		_bad(l, "seed", v, "seed inválida/cambiada")
	for v in [0, 15, 70, 7.0, true, "7", 8]:
		_bad(l, "level", v, "nivel inválido/cambiado")
	for v in [-1, 4, 2.0, true, "2", 1]:
		_bad(l, "difficultyIndex", v, "dificultad inválida/cambiada")
	_bad(l, "version", "edran-region-2", "versión")
	_bad(l, "zoneId", "town", "zona segura")
	_bad(l, "paletteId", "abyss", "paleta")
	_bad(l, "tiles", [], "filas ausentes")
	_bad(l, "tiles", PackedInt32Array([1,0]), "tipo tiles")
	var huge: Array = []
	huge.resize(4097)
	for key in ["tiles", "gates", "spawns", "props"]:
		_bad(l, key, huge, "cap previo " + key)
	# Alteraciones en profundidad; estructura de entrada no cambia.
	var copy := l.duplicate(true)
	copy.tiles[0][0] = 0
	check(not Validator.validate(copy), "frontera abierta")
	copy = l.duplicate(true)
	copy.tiles[1] = [1]
	check(not Validator.validate(copy), "fila irregular")
	for value in [0.0, true, -1, 2, "1", {}, []]:
		copy = l.duplicate(true)
		copy.tiles[1][1] = value
		check(not Validator.validate(copy), "tile tipo/dominio")
	copy = l.duplicate(true)
	copy.entrance.x = 0
	check(not Validator.validate(copy), "entrada en muro")
	copy = l.duplicate(true)
	copy.entrance = {"x":l.entrance.x,"y":l.entrance.y,"extra":1}
	check(not Validator.validate(copy), "point extra")
	copy = l.duplicate(true)
	copy.gates.pop_back()
	check(not Validator.validate(copy), "falta puerta")
	copy = l.duplicate(true)
	copy.gates[0].gateId = copy.gates[1].gateId
	check(not Validator.validate(copy), "gate ID duplicado")
	copy = l.duplicate(true)
	copy.gates[0].toZone = "i0"
	check(not Validator.validate(copy), "destino inventado")
	copy = l.duplicate(true)
	copy.gates[0].x = l.entrance.x
	copy.gates[0].y = l.entrance.y
	check(not Validator.validate(copy), "gate ocupa entrada")
	copy = l.duplicate(true)
	copy.spawns[1].id = copy.spawns[0].id
	check(not Validator.validate(copy), "spawn ID duplicado")
	copy = l.duplicate(true)
	copy.spawns[1].x = copy.spawns[0].x
	copy.spawns[1].y = copy.spawns[0].y
	check(not Validator.validate(copy), "spawn posición duplicada")
	copy = l.duplicate(true)
	copy.spawns[0].archetype = "jefe"
	check(not Validator.validate(copy), "jefe fuera de guarida")
	copy = l.duplicate(true)
	copy.spawns[0].archetype = "spider"
	check(not Validator.validate(copy), "especie no arquetipo")
	copy = l.duplicate(true)
	copy.spawns[0].x = l.entrance.x + 1
	copy.spawns[0].y = l.entrance.y
	check(not Validator.validate(copy), "spawn cerca de entrada")
	copy = l.duplicate(true)
	copy.props[0].x = l.gates[0].x
	copy.props[0].y = l.gates[0].y
	check(not Validator.validate(copy), "prop solapa puerta")
	copy = l.duplicate(true)
	copy.props[0].kind = "unsupported"
	check(not Validator.validate(copy), "prop tipo inválido")
	copy = l.duplicate(true)
	copy.props[1].id = copy.props[0].id
	check(not Validator.validate(copy), "prop ID duplicado")
	copy = l.duplicate(true)
	copy.spawns[0].level = 7.0
	check(not Validator.validate(copy), "spawn nivel float")
	copy = l.duplicate(true)
	for dir in DIRS:
		var p: Vector2i = _point(copy.entrance) + dir
		copy.tiles[p.y][p.x] = 1
	check(not Validator.validate(copy), "entrada aislada")
	copy = l.duplicate(true)
	copy.props.pop_back()
	check(not Validator.validate(copy), "dato válido estructuralmente pero no canónico")
	var boss_layout := Generator.generate("l4", 0, 70, 3)
	copy = boss_layout.duplicate(true)
	copy.spawns.pop_back()
	check(not Validator.validate(copy), "guarida sin jefe")
	copy = boss_layout.duplicate(true)
	copy.spawns[0].archetype = "jefe"
	check(not Validator.validate(copy), "dos jefes")
	# Un árbol cíclico no debe provocar recursión en validación.
	copy = l.duplicate(true)
	copy.tiles[0][0] = copy
	check(not Validator.validate(copy), "ciclo anidado")
	copy.tiles[0][0] = 1 # romper ciclo explícitamente


func _director() -> void:
	var context := {"zoneId":"f0","level":7,"difficultyIndex":2}
	var walkable: Array[Dictionary] = []
	for y in range(1, 22):
		for x in range(1, 22):
			walkable.append({"x":x,"y":y})
	var excluded := [{"x":1,"y":1},{"x":21,"y":21}]
	var before := walkable.duplicate(true)
	var a := Director.generate(context, 0xffffffff, walkable, excluded)
	check(not a.is_empty() and a == Director.generate(context, 0xffffffff, walkable, excluded) and walkable == before and excluded == [{"x":1,"y":1},{"x":21,"y":21}], "director puro")
	check(Director.generate(context, -1, walkable, excluded).is_empty(), "director seed")
	check(Director.generate({}, 0, walkable, excluded).is_empty(), "director contexto")
	check(Director.generate(context, 0, [], excluded).is_empty(), "director sin celdas")
	check(Director.generate(context, 0, walkable, [{"x":63,"y":2}]).is_empty(), "director exclusión falsa")
	check(Director.generate(context, 0, walkable, [excluded[0],excluded[0]]).is_empty(), "director exclusión duplicada")
	walkable.append(walkable[0])
	check(Director.generate(context, 0, walkable, excluded).is_empty(), "director celdas duplicadas")
	check(Director.generate(context, 0, [{"x":1.0,"y":1}], excluded).is_empty(), "director tipos")
	check(Director.generate(context, 0, [{"x":1,"y":1}], [{"x":1,"y":1}]).is_empty(), "director sin espacio")


func _balance() -> void:
	if "--require-core" not in OS.get_cmdline_user_args():
		return
	var bridge_script := load("res://scripts/integration/combat_bridge.gd") as Script
	var bridge = bridge_script.new()
	var ready: bool = bridge.enable()
	check(ready, "Bridge 002E disponible")
	if not ready:
		return
	var known := {}
	for region in Regions.list_regions():
		for level in range(region.minLevel, region.maxLevel + 1):
			for difficulty in range(4):
				for archetype in region.enemyArchetypes:
					var key := "%d/%d/%s" % [level, difficulty, archetype]
					if known.has(key):
						continue
					known[key] = true
					var profile: Dictionary = bridge.encounter(level, difficulty, archetype)
					check(not profile.is_empty(), "Balance acepta " + key)
	print("Perfiles matemáticos únicos de 002E: ", known.size())
