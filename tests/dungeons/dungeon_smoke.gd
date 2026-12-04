extends SceneTree
## Sin escenas, sin guardados, sin núcleo externo. Código de salida 1 al fallar.
const Catalog := preload("res://scripts/dungeons/dungeon_catalog.gd")
const Generator := preload("res://scripts/dungeons/dungeon_generator.gd")
const Validator := preload("res://scripts/dungeons/dungeon_validator.gd")
const Run := preload("res://scripts/dungeons/dungeon_run.gd")

var _passed := 0
var _failed := 0
var _layouts := 0


func _initialize() -> void:
	_test_catalog()
	_test_generation()
	_test_invalid_requests()
	_test_malformed_layouts()
	_test_run()
	_test_balance_if_requested()
	print("GODOT-006A: %d comprobaciones aprobadas, %d fallidas; %d layouts válidos ensayados." %
		[_passed, _failed, _layouts])
	quit(0 if _failed == 0 else 1)


func _check(condition: bool, context: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		if _failed <= 25:
			printerr("FAIL: ", context)


func _test_catalog() -> void:
	var entries := Catalog.list_activities()
	_check(entries.size() == 3, "tres actividades")
	var ids: Array[String] = []
	for activity in entries:
		ids.append(activity.id)
		_check(Catalog.get_activity(activity.id) == activity, "consulta por ID")
		_check(activity.name.length() > 0 and activity.minRoomSize <= activity.maxRoomSize,
			"catálogo coherente")
		_check(activity.bossArchetype == "jefe", "arquetipo jefe")
		_check(activity.enemyArchetypes.get_typed_builtin() == TYPE_STRING, "array tipado de arquetipos")
		for archetype in activity.enemyArchetypes:
			_check(archetype in ["frágil", "normal", "resistente", "élite", "minijefe"], "arquetipo del catálogo")
	_check(ids == ["crypt", "ruins", "caverns"], "IDs y orden de catálogo")
	_check(Catalog.get_activity("unknown").is_empty(), "actividad desconocida")
	entries[0].enemyArchetypes.clear()
	entries[0].name = "alterada"
	entries.clear()
	_check(Catalog.get_activity("crypt").enemyArchetypes.size() == 2, "copia defensiva del catálogo")
	_check(Catalog.list_activities()[0].name != "alterada", "copia defensiva de lista")


func _test_generation() -> void:
	# 100 semillas distintas por actividad/dificultad, más tres fronteras.
	# Varía también nivel hasta 70. Independientemente se calcula BFS.
	for activity in Catalog.list_activities():
		for difficulty in range(4):
			var distinct: Dictionary = {}
			var seeds := range(100)
			seeds.append_array([0x80000000, 0xfffffffe, 0xffffffff])
			for i in range(seeds.size()):
				var seed: int = seeds[i]
				var level: int = activity.minLevel + (i % (71 - int(activity.minLevel)))
				if i == seeds.size() - 1:
					level = 70
				var layout := Generator.generate(activity.id, seed, level, difficulty)
				var context := "%s seed=%d level=%d difficulty=%d" % [activity.id, seed, level, difficulty]
				_check(not layout.is_empty(), "generación " + context)
				if layout.is_empty():
					continue
				_layouts += 1
				_check(layout.seed == seed and layout.level == level and layout.activityId == activity.id
					and layout.difficultyIndex == difficulty, "metadatos " + context)
				_check(Validator.validate(layout), "validador " + context)
				_check(Generator.generate(activity.id, seed, level, difficulty) == layout,
					"determinismo " + context)
				_check(_independent_geometry(layout, activity), "BFS/geometría independiente " + context)
				# Excluye metadatos: la geometría realmente debe variar.
				distinct[JSON.stringify(layout.rooms)] = true
			_check(distinct.size() > 90, "variación real " + activity.id)
	# RNG global no se consulta ni se altera.
	seed(8871)
	var expected := randi()
	seed(8871)
	var a := Generator.generate("crypt", 713, 7, 2)
	_check(randi() == expected, "generador no altera RNG global")
	randomize()
	_check(a == Generator.generate("crypt", 713, 7, 2), "independencia del RNG global")
	# Semilla/versión fija: huella del diseño para detectar cambios accidentales.
	var fingerprint := JSON.stringify(a, "", true, true).sha256_text()
	_check(fingerprint == "d9ce0680f1acf5373b57801f87b964637ef897939147013b0df7fb981464c2e4",
		"huella canónica de versión edran-dungeon-1")
	print("Huella canónica crypt/713/7/2: ", fingerprint)
	var copy := Generator.generate("crypt", 713, 7, 2)
	copy.tiles[0][0] = 0
	copy.rooms[0].x = 0
	copy.spawns[0].archetype = "alterado"
	_check(a == Generator.generate("crypt", 713, 7, 2), "generaciones no comparten estructuras")


func _independent_geometry(layout: Dictionary, activity: Dictionary) -> bool:
	var w: int = layout.width
	var h: int = layout.height
	if w > 64 or h > 64 or w < 3 or h < 3:
		return false
	if layout.tiles.size() != h or layout.rooms.size() != activity.roomCount:
		return false
	var floors := 0
	for y in range(h):
		if layout.tiles[y].size() != w:
			return false
		for x in range(w):
			var tile: Variant = layout.tiles[y][x]
			if typeof(tile) != TYPE_INT or tile not in [0, 1]:
				return false
			if tile == 0:
				if x in [0, w - 1] or y in [0, h - 1]:
					return false
				floors += 1

	# BFS independiente por índices lineales y bitmap, sin usar el validador.
	var start: int = layout.entrance.y * w + layout.entrance.x
	var finish: int = layout.exit.y * w + layout.exit.x
	if start == finish or start < 0 or start >= w * h or finish < 0 or finish >= w * h:
		return false
	if layout.tiles[layout.entrance.y][layout.entrance.x] != 0 or layout.tiles[layout.exit.y][layout.exit.x] != 0:
		return false
	var queue := PackedInt32Array([start])
	var visited := PackedByteArray()
	visited.resize(w * h)
	visited[start] = 1
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		# El borde es todo de muro: vecinos de suelo siempre caben.
		for next in [current - 1, current + 1, current - w, current + w]:
			@warning_ignore("integer_division")
			var y: int = next / w
			if visited[next] == 0 and layout.tiles[y][next % w] == 0:
				visited[next] = 1
				queue.append(next)
	if head != floors or visited[finish] != 1:
		return false

	var used: Dictionary = {start: true, finish: true}
	var room_cells: Dictionary = {}
	var ids: Dictionary = {}
	for room in layout.rooms:
		if ids.has(room.id) or room.width < activity.minRoomSize or room.width > activity.maxRoomSize:
			return false
		if room.height < activity.minRoomSize or room.height > activity.maxRoomSize:
			return false
		ids[room.id] = true
		for y in range(room.y, room.y + room.height):
			for x in range(room.x, room.x + room.width):
				var cell: int = y * w + x
				if x <= 0 or y <= 0 or x >= w - 1 or y >= h - 1:
					return false
				if room_cells.has(cell) or visited[cell] != 1:
					return false
				room_cells[cell] = room.id
	if room_cells.size() >= floors:
		return false
	if room_cells.get(start) != layout.rooms[0].id or room_cells.get(finish) != layout.rooms[-1].id:
		return false
	var bosses := 0
	var room_count: Dictionary = {}
	for spawn in layout.spawns:
		var at: int = spawn.y * w + spawn.x
		if at < 0 or at >= w * h or used.has(at) or ids.has(spawn.id) or visited[at] != 1:
			return false
		used[at] = true
		ids[spawn.id] = true
		if not room_cells.has(at):
			return false
		var room_id: String = room_cells[at]
		if spawn.boss:
			bosses += 1
			if spawn.archetype != activity.bossArchetype or room_id != layout.rooms[-1].id:
				return false
			if spawn.level != mini(70, layout.level + 1):
				return false
		else:
			if not activity.enemyArchetypes.has(spawn.archetype) or spawn.level != layout.level:
				return false
			if room_id == layout.rooms[0].id or room_id == layout.rooms[-1].id:
				return false
			room_count[room_id] = int(room_count.get(room_id, 0)) + 1
	for i in range(1, layout.rooms.size() - 1):
		if room_count.get(layout.rooms[i].id) != 2 + layout.difficultyIndex:
			return false
	return bosses == 1 and layout.spawns.size() == (layout.rooms.size() - 2) * (2 + layout.difficultyIndex) + 1


func _test_invalid_requests() -> void:
	for args in [
		["", 0, 1, 0], ["CRYPT", 0, 1, 0], ["unknown", 0, 1, 0],
		["crypt", -1, 1, 0], ["crypt", 4294967296, 1, 0],
		["crypt", 9223372036854775807, 1, 0], ["crypt", 0, 0, 0],
		["crypt", 0, 71, 0], ["crypt", 0, 1, -1], ["crypt", 0, 1, 4],
		["ruins", 0, 9, 0], ["caverns", 0, 19, 0]]:
		_check(Generator.generate(args[0], args[1], args[2], args[3]).is_empty(), "solicitud inválida %s" % [args])


func _test_malformed_layouts() -> void:
	var good := Generator.generate("ruins", 0x12345678, 30, 3)
	var original := good.duplicate(true)
	_check(not Validator.validate({}), "layout vacío")
	for field in good.keys():
		var missing := good.duplicate(true)
		missing.erase(field)
		_check(not Validator.validate(missing), "campo ausente " + field)
	for case in [
		["version", "edran-dungeon-2"], ["activityId", "other"], ["activityId", "crypt"],
		["seed", -1], ["seed", 4294967296], ["seed", float(good.seed)], ["seed", good.seed + 1],
		["level", 0], ["level", 71], ["level", 9], ["level", true],
		["difficultyIndex", -1], ["difficultyIndex", 4], ["difficultyIndex", 3.0],
		["width", 9223372036854775807], ["width", 0], ["height", -1], ["height", 65],
		["tiles", {}], ["tiles", []], ["rooms", []], ["spawns", []],
		["entrance", null], ["exit", []]]:
		var changed := good.duplicate(true)
		changed[case[0]] = case[1]
		_check(not Validator.validate(changed), "campo adulterado %s" % [case])

	var bad := good.duplicate(true)
	bad["extra"] = true
	_check(not Validator.validate(bad), "campo extra")
	bad = good.duplicate(true)
	bad.tiles[1].resize(5000)
	_check(not Validator.validate(bad), "fila excesiva")
	bad = good.duplicate(true)
	bad.tiles.resize(5000)
	_check(not Validator.validate(bad), "array excesivo")
	bad = good.duplicate(true)
	bad.rooms.resize(5000)
	_check(not Validator.validate(bad), "habitaciones excesivas")
	bad = good.duplicate(true)
	bad.spawns.resize(5000)
	_check(not Validator.validate(bad), "spawns excesivos")
	bad = good.duplicate(true)
	bad.tiles[0][0] = 1.0
	_check(not Validator.validate(bad), "tile float")
	bad = good.duplicate(true)
	bad.tiles[0][0] = 2
	_check(not Validator.validate(bad), "tile fuera de enum")
	bad = good.duplicate(true)
	bad.tiles[0][0] = 0
	_check(not Validator.validate(bad), "borde abierto")
	bad = good.duplicate(true)
	bad.rooms[1].id = bad.rooms[0].id
	_check(not Validator.validate(bad), "ID de habitación duplicado")
	bad = good.duplicate(true)
	bad.rooms[1].x = bad.rooms[0].x
	bad.rooms[1].y = bad.rooms[0].y
	_check(not Validator.validate(bad), "habitación solapada")
	bad = good.duplicate(true)
	bad.rooms[0].width = 9223372036854775807
	_check(not Validator.validate(bad), "habitación desbordada")
	bad = good.duplicate(true)
	bad.exit = bad.entrance.duplicate()
	_check(not Validator.validate(bad), "salida igual a entrada")
	bad = good.duplicate(true)
	bad.exit = {"x": 1, "y": 1}
	_check(not Validator.validate(bad), "salida fuera de sala")
	bad = good.duplicate(true)
	bad.spawns[1].id = bad.spawns[0].id
	_check(not Validator.validate(bad), "ID duplicado")
	bad = good.duplicate(true)
	bad.spawns[0].id = bad.rooms[0].id
	_check(not Validator.validate(bad), "ID de spawn coincide con habitación")
	bad = good.duplicate(true)
	bad.spawns[1].x = bad.spawns[0].x
	bad.spawns[1].y = bad.spawns[0].y
	_check(not Validator.validate(bad), "posición duplicada")
	bad = good.duplicate(true)
	bad.spawns[0].x = bad.entrance.x
	bad.spawns[0].y = bad.entrance.y
	_check(not Validator.validate(bad), "spawn en entrada")
	bad = good.duplicate(true)
	bad.spawns[-1].x = bad.exit.x
	bad.spawns[-1].y = bad.exit.y
	_check(not Validator.validate(bad), "jefe en salida")
	bad = good.duplicate(true)
	bad.spawns[0].x = -1
	_check(not Validator.validate(bad), "spawn fuera de mapa")
	bad = good.duplicate(true)
	bad.spawns[0].x = 1
	bad.spawns[0].y = 1
	_check(not Validator.validate(bad), "spawn en muro")
	bad = good.duplicate(true)
	bad.spawns[0].archetype = "jefe"
	_check(not Validator.validate(bad), "arquetipo incorrecto")
	bad = good.duplicate(true)
	bad.spawns[-1].boss = false
	_check(not Validator.validate(bad), "sin jefe")
	bad = good.duplicate(true)
	bad.spawns[0].boss = true
	_check(not Validator.validate(bad), "dos jefes")
	bad = good.duplicate(true)
	bad.spawns[0].boss = 0
	_check(not Validator.validate(bad), "boss no booleano")
	bad = good.duplicate(true)
	bad.spawns[-1].level = 30
	_check(not Validator.validate(bad), "nivel jefe incorrecto")
	bad = good.duplicate(true)
	bad.spawns[0].id = "otro-id-valido"
	_check(not Validator.validate(bad), "ID no canónico aunque único")
	bad = good.duplicate(true)
	bad.spawns.reverse()
	_check(not Validator.validate(bad), "orden no canónico")
	# Bloquea únicamente el perímetro exterior de la primera habitación;
	# conserva el suelo de todas las habitaciones y las coordenadas.
	bad = good.duplicate(true)
	var first: Dictionary = bad.rooms[0]
	for y in range(first.y - 1, first.y + first.height + 1):
		for x in range(first.x - 1, first.x + first.width + 1):
			if x in [first.x - 1, first.x + first.width] or y in [first.y - 1, first.y + first.height]:
				bad.tiles[y][x] = 1
	_check(not Validator.validate(bad), "entrada aislada por corredores bloqueados")
	# Aísla un único piso en una pared separada del resto.
	bad = good.duplicate(true)
	var isolated := false
	for y in range(1, bad.height - 1):
		for x in range(1, bad.width - 1):
			if bad.tiles[y][x] == 1 and bad.tiles[y - 1][x] == 1 and bad.tiles[y + 1][x] == 1 \
				and bad.tiles[y][x - 1] == 1 and bad.tiles[y][x + 1] == 1:
				bad.tiles[y][x] = 0
				isolated = true
				break
		if isolated:
			break
	_check(isolated and not Validator.validate(bad), "piso aislado")
	bad = good.duplicate(true)
	var cycle: Array = []
	cycle.append(cycle)
	bad.tiles[0][0] = cycle
	_check(not Validator.validate(bad), "entrada cíclica rechazada sin recursión")
	cycle.clear()
	_check(Validator.validate(good) and good == original, "validador no muta input")


func _test_run() -> void:
	var run := Run.new()
	var layout := Generator.generate("caverns", 0xffffffff, 70, 3)
	var canonical := layout.duplicate(true)
	_check(run.snapshot().is_empty() and not run.can_exit(), "run vacío")
	_check(not run.complete() and not run.record_defeat("x"), "run sin configurar")
	_check(not run.configure({}, "expedition"), "layout inválido")
	_check(not run.configure(layout, "") and not run.configure(layout, "   "), "run_id vacío")
	_check(not run.configure(layout, "x".repeat(129)), "run_id excesivo")
	_check(not run.configure(layout, "😀".repeat(65)), "run_id UTF-16 excesivo")
	_check(run.snapshot().is_empty(), "configuración fallida atómica")
	_check(run.configure(layout, "expedition-01"), "configurar")
	_check(not run.configure(layout, "expedition-02"), "configurar dos veces")
	var initial := run.snapshot()
	_check(initial.runId == "expedition-01" and initial.layout == canonical, "identidad y layout")
	_check(initial.pendingSpawnIds.size() == 36 and initial.defeatedSpawnIds.is_empty(), "objetivos máximos")
	_check(not initial.exitUnlocked and not initial.completed and not run.complete(), "salida bloqueada")
	layout.spawns.clear()
	layout.tiles[0][0] = 0
	initial.layout.rooms.clear()
	initial.pendingSpawnIds.clear()
	initial.defeatedSpawnIds.append("fake")
	_check(run.snapshot().layout == canonical and run.snapshot().pendingSpawnIds.size() == 36,
		"copias defensivas run")
	_check(run.snapshot().defeatedSpawnIds.is_empty(), "lista defensiva")
	_check(not run.record_defeat("unknown") and not run.record_defeat(""), "muerte sin ID válido")
	# Jefe primero: matarlo no concede salida hasta derrotar al resto.
	var boss: String = canonical.spawns[-1].id
	_check(run.record_defeat(boss), "derrota jefe primero")
	_check(not run.record_defeat(boss) and not run.can_exit(), "jefe repetido y salida bloqueada")
	for i in range(canonical.spawns.size() - 1):
		var id: String = canonical.spawns[i].id
		_check(not run.can_exit() and not run.complete(), "salida no anticipada")
		_check(run.record_defeat(id), "derrota única " + id)
		_check(not run.record_defeat(id), "derrota repetida " + id)
		_check(run.snapshot().pendingSpawnIds.size() == canonical.spawns.size() - i - 2,
			"contador pendiente")
	var ready := run.snapshot()
	_check(ready.pendingSpawnIds.is_empty() and ready.defeatedSpawnIds.size() == 36, "objetivos completos")
	_check(ready.defeatedSpawnIds[0] == boss and ready.exitUnlocked and run.can_exit(), "salida habilitada")
	_check(run.complete(), "finalizar")
	_check(not run.complete() and not run.can_exit() and not run.record_defeat(boss), "finalización repetida")
	_check(run.snapshot().completed and not run.snapshot().exitUnlocked, "snapshot final")
	_check(not run.configure(canonical, "new"), "instancia completada no reutilizable")
	var second := Run.new()
	_check(second.configure(canonical, "expedition-02") and not second.can_exit(), "expedición independiente")


func _test_balance_if_requested() -> void:
	if "--require-balance" not in OS.get_cmdline_user_args():
		return
	var encounter: Script = load("res://balance/encounter.gd") if ResourceLoader.exists("res://balance/encounter.gd") else null
	_check(encounter != null, "API Balance requerida")
	if encounter == null:
		return
	for activity in Catalog.list_activities():
		for difficulty in range(4):
			for level in [activity.minLevel, 70]:
				var layout := Generator.generate(activity.id, 0x12345678, level, difficulty)
				for spawn in layout.spawns:
					var profile: Dictionary = encounter.enemy(spawn.level, difficulty, spawn.archetype)
					_check(not profile.is_empty() and profile.get("archetype") == spawn.archetype
						and profile.get("level") == spawn.level and profile.get("difficultyIndex") == difficulty,
						"compatibilidad real de Balance")
