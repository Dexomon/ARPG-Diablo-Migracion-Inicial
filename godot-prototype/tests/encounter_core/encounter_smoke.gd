extends SceneTree
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Patterns = preload("res://scripts/encounter_core/attack_patterns.gd")
const Content = preload("res://scripts/encounter_core/encounter_content.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const MODEL_PATHS := {"skeleton": "res://assets/models/esqueleto.gltf",
	"skeleton_king": "res://assets/models/rey_esqueleto.gltf"}
const SHAPES := ["single", "arc", "line", "circle", "support"]
const ROLES := ["melee", "ranged", "support"]
const ARCHETYPES := ["frágil", "normal", "resistente", "élite", "jefe"]
var passed := 0
var failed := 0
var layouts := 0
var resolved := 0
var seeds := {}
var seen := {}
var oracle: Dictionary


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		if failed <= 30:
			printerr("FAIL: ", label)


func _initialize() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://tests/encounter_core/legacy_rosters.json"))
	if not parsed is Dictionary:
		printerr("FAIL: fixture legacy")
		quit(1)
		return
	oracle = parsed
	_catalog()
	_patterns()
	_compose()
	_invalid()
	_balance()
	_assets()
	print("ENCOUNTER_CONTENT: %d/%d, %d fallos; %d criaturas, %d patrones, %d layouts, %d semillas, %d spawns, %d variantes observadas." %
		[passed, passed + failed, failed, Creatures.list_creatures().size(), Patterns.list_patterns().size(),
		layouts, seeds.size(), resolved, seen.size()])
	quit(0 if failed == 0 else 1)


func _ascii_id(id: String) -> bool:
	if id.is_empty() or id.length() > 40:
		return false
	for i in range(id.length()):
		var c := id.unicode_at(i)
		if not ((c >= 97 and c <= 122) or (c >= 65 and c <= 90) or (c >= 48 and c <= 57) or c == 45):
			return false
	return true


func _tint(value: String) -> bool:
	if value.length() != 7 or value[0] != "#":
		return false
	for c in value.substr(1):
		if c not in "0123456789ABCDEF":
			return false
	return true


func _role_shape(role: String, shape: String) -> bool:
	match role:
		"melee": return shape in ["single", "arc"]
		"ranged": return shape in ["line", "circle", "arc"]
		"support": return shape == "support"
	return false


func _expected_roster(region: Dictionary) -> Array:
	match region.kind:
		"cave", "mine": return oracle.cave
		"house", "basement": return oracle.house
	return oracle.fields[region.actIndex]


func _catalog() -> void:
	var all := Creatures.list_creatures()
	var ids := {}
	var all_roles := {}
	var bosses := {}
	var union := {}
	var family_names := {}
	for creature in all:
		check(creature.size() == 9 and _ascii_id(creature.id) and not ids.has(creature.id), "shape/id")
		ids[creature.id] = true
		check(Creatures.get_creature(creature.id) == creature, "lookup exacto " + creature.id)
		check(typeof(creature.name) == TYPE_STRING and not creature.name.is_empty() and typeof(creature.actIndex) == TYPE_INT and creature.actIndex >= 0 and creature.actIndex <= 4, "metadatos")
		var region := Regions.get_region("f" + str(creature.actIndex))
		check(creature.biome == region.biome and creature.id.begins_with(region.biome + "-"), "acto/bioma")
		check(creature.role in ROLES and _tint(creature.tint), "rol/tint")
		all_roles[creature.role] = true
		check(typeof(creature.archetypes) == TYPE_ARRAY and creature.archetypes.get_typed_builtin() == TYPE_STRING and not creature.archetypes.is_empty(), "arquetipos tipados")
		var distinct := {}
		for profile in creature.archetypes:
			check(profile in ARCHETYPES and not distinct.has(profile), "arquetipo exacto")
			distinct[profile] = true
		var pattern := Patterns.get_pattern(creature.patternId)
		check(not pattern.is_empty() and _role_shape(creature.role, pattern.shape), "patrón/rol")
		check(creature.modelKey in ["skeleton", "skeleton_king", "placeholder"], "alias permitido")
		if "jefe" in creature.archetypes:
			check(creature.archetypes == ["jefe"] and not bosses.has(creature.actIndex) and creature.name == oracle.bosses[creature.actIndex], "jefe por acto/legacy")
			check(creature.modelKey == ("skeleton_king" if creature.actIndex == 0 else "placeholder"), "modelo jefe")
			bosses[creature.actIndex] = creature
		else:
			var family: String = creature.id.substr(creature.biome.length() + 1)
			family_names[family] = true
			check(creature.modelKey == ("skeleton" if family == "skeleton" else "placeholder"), "modelo familia verificado")
			for profile in creature.archetypes:
				check(profile in region.enemyArchetypes, "perfil dentro del acto")
			union[creature.id] = true
	check(bosses.size() == 5 and all_roles.size() == 3 and family_names.size() == 22, "5 jefes/3 roles/22 familias")
	check("skeleton-crypt" in oracle.sourceModelIds and "rey-esqueleto" in oracle.sourceModelIds, "modelos fuente oracle")
	var expected_union := {}
	var combinations := 0
	for region in Regions.list_regions():
		var actual := {}
		for archetype in ARCHETYPES:
			var entries := Creatures.list_for_zone(region.zoneId, archetype)
			if not archetype in region.enemyArchetypes:
				check(entries.is_empty(), "perfil no elegible")
				continue
			combinations += 1
			check(entries.size() == 1 if archetype == "jefe" else entries.size() >= 2, "cobertura " + region.zoneId + "/" + archetype)
			var unique := {}
			var actual_order: Array[String] = []
			for entry in entries:
				actual_order.append(entry.id)
				check(entry == Creatures.get_creature(entry.id) and archetype in entry.archetypes and not unique.has(entry.id), "lookup/eligibilidad")
				unique[entry.id] = true
				if archetype == "jefe":
					check(region.kind == "lair" and entry == bosses[region.actIndex], "jefe sólo correspondiente")
				else:
					actual[entry.id] = true
			if archetype != "jefe":
				var expected_order: Array[String] = []
				for family in _expected_roster(region):
					var id: String = region.biome + "-" + family
					if archetype in Creatures.get_creature(id).archetypes:
						expected_order.append(id)
				check(actual_order == expected_order, "orden legacy filtrado " + region.zoneId)
		var expected := {}
		for family in _expected_roster(region):
			var key: String = region.biome + "-" + family
			expected[key] = true
			expected_union[key] = true
		check(actual == expected, "paridad exacta roster legacy " + region.zoneId)
	check(union == expected_union and ids.size() == expected_union.size() + 5, "sin familias extra/ausentes")
	print("Combinaciones zona/arquetipo elegibles: ", combinations)
	var copy := Creatures.list_creatures()
	copy[0].archetypes.clear()
	copy[0].name = "alterado"
	copy.clear()
	check(all == Creatures.list_creatures(), "copia defensiva catálogo")
	var list := Creatures.list_for_zone("f0", "normal")
	var pristine := list.duplicate(true)
	list[0].archetypes.clear()
	list[0].tint = "#000000"
	check(Creatures.list_for_zone("f0", "normal") == pristine, "copia defensiva por zona")


func _patterns() -> void:
	var list := Patterns.list_patterns()
	var kinds := {}
	var ids := {}
	for p in list:
		check(p.size() == 7 and _ascii_id(p.id) and not ids.has(p.id) and Patterns.get_pattern(p.id) == p, "patrón shape/id")
		ids[p.id] = true
		kinds[p.shape] = true
		check(p.shape in SHAPES and typeof(p.telegraphMs) == TYPE_INT and p.telegraphMs >= 400 and p.telegraphMs <= 3000 and typeof(p.recoveryMs) == TYPE_INT and p.recoveryMs > 0 and p.recoveryMs <= 4000, "tiempos razonables")
		check(typeof(p.range) == TYPE_FLOAT and typeof(p.radius) == TYPE_FLOAT and is_finite(p.range) and is_finite(p.radius) and p.range >= 0.0 and p.range <= 16.0 and p.radius >= 0.0 and p.radius <= 16.0, "distancias")
		check(typeof(p.description) == TYPE_STRING and not p.description.is_empty(), "descripción")
	check(kinds.size() == SHAPES.size(), "cinco shapes")
	var copy := Patterns.list_patterns()
	copy[0].range = 999.0
	copy.clear()
	check(Patterns.list_patterns() == list, "patrones defensivos")


func _compose() -> void:
	var zones := Regions.list_regions()
	for i in range(zones.size()):
		var region: Dictionary = zones[i]
		for j in range(12):
			var s: int = 100 + i * 8 + j if j < 8 else [0,1,0x80000000,0xffffffff][j-8]
			var n: int = region.minLevel + j if j < 11 else region.maxLevel
			var layout := Generator.generate(region.zoneId, s, n, j % 4)
			check(not layout.is_empty(), "layout fuente")
			if layout.is_empty():
				continue
			var original := layout.duplicate(true)
			var contents := Content.compose(layout)
			check(contents.size() == layout.spawns.size(), "exactamente uno por spawn")
			if contents.size() != layout.spawns.size():
				continue
			layouts += 1
			seeds[s] = true
			var ids := {}
			var boss_count := 0
			for k in range(contents.size()):
				var spawn: Dictionary = layout.spawns[k]
				var entry: Dictionary = contents[k]
				var creature := Creatures.get_creature(entry.creatureId)
				check(entry.size() == 8 and entry.spawnId == spawn.id and not ids.has(entry.spawnId), "orden/id único")
				ids[entry.spawnId] = true
				check(entry.archetype == spawn.archetype and entry.level == spawn.level, "Balance sin modificación")
				check(not creature.is_empty() and creature in Creatures.list_for_zone(layout.zoneId, spawn.archetype), "variación elegible")
				check(entry.role == creature.role and entry.modelKey == creature.modelKey and entry.patternId == creature.patternId and entry.tint == creature.tint, "metadata exacta")
				check(entry == Content.resolve(layout.zoneId, spawn, s), "resolve y compose coinciden")
				check(entry == Content.resolve(layout.zoneId, spawn, s), "resolve determinista")
				if entry.archetype == "jefe":
					boss_count += 1
				seen[entry.creatureId] = true
				resolved += 1
			check(boss_count == int(region.kind == "lair"), "jefe no duplicado")
			check(layout == original, "layout inmutable")
			if j == 0:
				check(contents == Content.compose(layout), "compose determinista")
	check(layouts == 420 and seeds.size() == 284, "cobertura")
	check(seen.size() == Creatures.list_creatures().size(), "todas variantes seleccionadas en muestra")
	var a := Generator.generate("f0", 713, 7, 2)
	seed(9927)
	var expected := randi()
	seed(9927)
	var out := Content.compose(a)
	check(randi() == expected, "RNG global intacto")
	randomize()
	check(out == Content.compose(a), "independencia RNG")
	var copy := Content.compose(a)
	copy[0].creatureId = "bad"
	copy.clear()
	check(out == Content.compose(a), "composición defensiva")
	var options := {}
	var spawn: Dictionary = a.spawns[0]
	for s in range(100):
		var entry := Content.resolve("f0", spawn, s)
		options[entry.creatureId] = true
	check(options.size() >= 2, "variedad con semilla")
	var hash := JSON.stringify(out, "", true, true).sha256_text()
	print("Huella composición f0/713/7/2: ", hash)
	check(hash == "31d0a32f857b485869a470e516ecdb62924f5f4f102ae2d6f7712d5aed29b1c7", "huella versionada")


func _bad_spawn(region: String, source: Dictionary, key: String, value: Variant) -> void:
	var copy := source.duplicate(true)
	copy[key] = value
	check(Content.resolve(region, copy, 713).is_empty(), "spawn malformado " + key)


func _invalid() -> void:
	for name in ["", "unknown", "f0", "forest-GOBLIN", "forest-goblin ", "x".repeat(8192)]:
		check(Creatures.get_creature(name).is_empty(), "id criatura inválido")
		check(Patterns.get_pattern(name).is_empty(), "id patrón inválido")
	for zone in ["town", "i0", "i1", "i2", "i3", "f5", "d0", "", "f0 ", "x".repeat(8192)]:
		check(Creatures.list_for_zone(zone, "normal").is_empty(), "zona excluida")
	for p in ["", "elite", "Elite", "fragil", "minijefe", "jefe de acto", "spider", "jefe", "x".repeat(8192)]:
		check(Creatures.list_for_zone("f0", p).is_empty(), "arquetipo inválido")
	var l := Generator.generate("f0", 713, 7, 2)
	var spawn: Dictionary = l.spawns[0]
	for s in [-1, 4294967296, 9223372036854775807]:
		check(Content.resolve("f0", spawn, s).is_empty(), "semilla inválida")
	check(Content.resolve("town", spawn, 713).is_empty(), "zona segura")
	check(Content.resolve("f1", spawn, 713).is_empty(), "zona no coincide")
	check(Content.resolve("f0", {}, 713).is_empty(), "spawn vacío")
	for key in spawn:
		var copy := spawn.duplicate(true)
		copy.erase(key)
		check(Content.resolve("f0", copy, 713).is_empty(), "clave ausente")
	_bad_spawn("f0", spawn, "extra", 1)
	for key in ["x", "y"]:
		for v in [-1, 0, 63, 2147483648, 1.0, true, "", [], {}, NAN, INF]:
			_bad_spawn("f0", spawn, key, v)
	for v in [-1, 0, 15, 71, 7.0, true, "7", NAN, INF]:
		_bad_spawn("f0", spawn, "level", v)
	for v in ["", "jefe", "elite", "frágil ", "skeleton", 1, true, [], &"normal"]:
		_bad_spawn("f0", spawn, "archetype", v)
	for v in ["", "spawn/f1/00", "spawn/f0/0", "spawn/f0/000", "spawn/f0/48", "spawn/f0/99", "spawn/f0/-1", "spawn/f0/０１", "spawn/f0/ab", 1, &"spawn/f0/00", "x".repeat(8192)]:
		_bad_spawn("f0", spawn, "id", v)
	check(Content.compose({}).is_empty(), "layout vacío")
	var copy := l.duplicate(true)
	copy.spawns.append(copy.spawns[0])
	check(Content.compose(copy).is_empty(), "duplicado")
	copy = l.duplicate(true)
	copy.spawns[0].x = 0
	check(Content.compose(copy).is_empty(), "muro/borde")
	copy = l.duplicate(true)
	copy.seed = 714
	check(Content.compose(copy).is_empty(), "layout no canónico")
	copy = l.duplicate(true)
	copy.spawns[0].extra = 0
	check(Content.compose(copy).is_empty(), "spawn extra")
	copy = l.duplicate(true)
	copy.tiles[0][0] = copy
	check(Content.compose(copy).is_empty(), "ciclo")
	copy.tiles[0][0] = 1
	var huge: Array = []
	huge.resize(4097)
	copy = l.duplicate(true)
	copy.spawns = huge
	check(Content.compose(copy).is_empty(), "cap")
	var boss := Generator.generate("l4", 0, 70, 3)
	copy = boss.duplicate(true)
	copy.spawns[0].archetype = "jefe"
	check(Content.compose(copy).is_empty(), "jefe duplicado")
	copy = boss.duplicate(true)
	copy.spawns.pop_back()
	check(Content.compose(copy).is_empty(), "jefe ausente")


func _balance() -> void:
	if "--require-core" not in OS.get_cmdline_user_args():
		return
	var bridge_script := load("res://scripts/integration/combat_bridge.gd") as Script
	var bridge = bridge_script.new()
	var ready: bool = bridge.enable()
	check(ready, "Balance 002E disponible")
	if not ready:
		return
	var keys := {}
	for region in Regions.list_regions():
		for level in range(region.minLevel, region.maxLevel + 1):
			for diff in range(4):
				for profile in region.enemyArchetypes:
					var key := "%d/%d/%s" % [level,diff,profile]
					if keys.has(key):
						continue
					keys[key] = true
					var before: Dictionary = bridge.encounter(level, diff, profile)
					var spawn := {"id":"spawn/%s/00" % region.zoneId,"x":1,"y":1,"archetype":profile,"level":level}
					var content := Content.resolve(region.zoneId, spawn, 713)
					check(not before.is_empty() and not content.is_empty() and bridge.encounter(content.level, diff, content.archetype) == before, "perfil matemático preservado " + key)
	print("Perfiles Balance únicos cotejados: ", keys.size())


func _inspect_model(node: Node, counts: Dictionary) -> void:
	if node is MeshInstance3D and node.mesh != null:
		counts.meshes += 1
	if node is AnimationPlayer:
		counts.clips += node.get_animation_list().size()
	for child in node.get_children():
		_inspect_model(child, counts)


func _assets() -> void:
	var required := "--require-assets" in OS.get_cmdline_user_args()
	for key in MODEL_PATHS:
		var path: String = MODEL_PATHS[key]
		if not ResourceLoader.exists(path):
			check(not required, "asset no instalado " + key)
			continue
		var packed := load(path) as PackedScene
		check(packed != null, "PackedScene importado " + key)
		if packed == null:
			continue
		var model := packed.instantiate()
		var counts := {"meshes":0,"clips":0}
		_inspect_model(model, counts)
		check(model is Node3D and counts.meshes > 0 and counts.clips > 0, "mallas y animaciones reales " + key)
		print("Modelo ", key, ": ", counts)
		model.free()
	# Fallback real actual, sin activar mundo ni cambiar el script de A.
	var visual := preload("res://scripts/visual.gd").new()
	visual.setup("", Color("#77945B"), 0.4, 1.6, false)
	check(visual.model == null and visual.fallback is MeshInstance3D and visual.fallback.mesh is CapsuleMesh and visual.fallback.visible, "fallback cápsula real")
	visual.free()
