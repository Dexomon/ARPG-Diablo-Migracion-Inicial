extends SceneTree
const Catalog := preload("res://scripts/world_core/world_catalog.gd")
const Travel := preload("res://scripts/world_core/world_travel.gd")

var passed := 0
var failed := 0
var directed_gates := 0
var walks := 0
var walk_steps := 0


func _initialize() -> void:
	_test_catalog()
	_test_travel()
	_test_restore()
	_test_cap()
	_test_walks()
	print("WORLD_SMOKE: %d/%d, %d fallos; %d puertas dirigidas; %d recorridos / %d pasos." %
		[passed, passed + failed, failed, directed_gates, walks, walk_steps])
	quit(0 if failed == 0 else 1)


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		if failed <= 30:
			printerr("FAIL: ", label)


func _edge(graph: Dictionary, a: String, b: String) -> void:
	graph[a].append(b)
	graph[b].append(a)


# Oráculo independiente: enumera enlaces no dirigidos a partir de loadZone.
func _expected_graph() -> Dictionary:
	var g := {"town": []}
	for p in ["f", "c", "h", "l", "r", "m", "s"]:
		for n in range(5):
			g[p + str(n)] = []
	for n in range(4):
		g["i" + str(n)] = []
	for n in range(5):
		var i := str(n)
		_edge(g, "town", "f" + i)
		if n < 4:
			_edge(g, "f" + i, "f" + str(n + 1))
		for p in ["c", "h", "l", "r"]:
			_edge(g, "f" + i, p + i)
		_edge(g, "c" + i, "m" + i)
		_edge(g, "h" + i, "s" + i)
	for n in range(4):
		_edge(g, "town", "i" + str(n))
	for id in g:
		g[id].sort()
	return g


func _expected_meta(id: String) -> Dictionary:
	if id == "town":
		return {"name": "Refugio", "kind": "hub", "actIndex": -1, "safe": true, "services": []}
	var n := int(id.substr(1))
	var p := id.substr(0, 1)
	if p == "i":
		return {"name": ["Herrería", "Tienda del Mercader", "Gremio de Aventureros", "Templo de la Aurora"][n],
			"kind": "interior", "actIndex": -1, "safe": true,
			"services": [["blacksmith"], ["merchant"], ["guild"], ["temple"]][n]}
	var names := ["Bosque Maldito", "Desierto de Ceniza", "Cumbres Heladas", "Ciudadela Caída", "Abismo Infernal"]
	var prefixes := ["f", "c", "h", "l", "r", "m", "s"]
	var kinds := ["field", "cave", "house", "lair", "ruins", "mine", "basement"]
	var labels := ["Campos", "Cueva", "Casa abandonada", "Guarida", "Ruinas", "Mina", "Sótano"]
	var i := prefixes.find(p)
	return {"name": labels[i] + " · " + names[n], "kind": kinds[i], "actIndex": n, "safe": false, "services": []}


func _test_catalog() -> void:
	var oracle := _expected_graph()
	var zones := Catalog.list_zones()
	check(Catalog.VERSION == "edran-world-1" and Catalog.validate_catalog(), "catálogo válido")
	check(zones.size() == 40 and oracle.size() == 40, "40 zonas")
	var ids: Array[String] = []
	var gate_ids: Dictionary = {}
	var kinds: Dictionary = {}
	var acts: Dictionary = {}
	for zone in zones:
		var id: String = zone.id
		ids.append(id)
		var expected := _expected_meta(id)
		check(zone.size() == 7 and Catalog.get_zone(id) == zone, "consulta y shape " + id)
		for key in expected:
			check(zone[key] == expected[key], "meta legado " + id + "/" + key)
		kinds[zone.kind] = int(kinds.get(zone.kind, 0)) + 1
		acts[zone.actIndex] = int(acts.get(zone.actIndex, 0)) + 1
		check(Catalog.list_neighbors(id) == oracle[id], "vecinos exactos " + id)
		check(zone.gateIds.size() == oracle[id].size(), "lista puertas " + id)
		for i in range(oracle[id].size()):
			var target: String = oracle[id][i]
			var gate := Catalog.get_gate(id, target)
			var back := Catalog.get_gate(target, id)
			var expected_id := "gate/" + id + "/" + target
			check(gate == {"id": expected_id, "from": id, "to": target, "returnGateId": "gate/" + target + "/" + id}, "gate " + expected_id)
			check(gate.returnGateId == back.id and back.returnGateId == gate.id and zone.gateIds[i] == gate.id, "reciprocidad")
			check(not gate_ids.has(gate.id), "ID puerta único")
			gate_ids[gate.id] = true
			directed_gates += 1
	check(ids == oracle.keys(), "orden estable de catálogo")
	check(kinds == {"hub": 1, "field": 5, "cave": 5, "house": 5, "lair": 5, "ruins": 5,
		"mine": 5, "basement": 5, "interior": 4}, "tipos")
	check(acts == {-1: 5, 0: 7, 1: 7, 2: 7, 3: 7, 4: 7}, "cinco actos")
	check(directed_gates == 86 and gate_ids.size() == directed_gates, "86 dirigidas/43 pares")
	for a in ids:
		# BFS independiente desde cada zona, no sólo town.
		var queue: Array = [a]
		var seen := {a: true}
		var head := 0
		while head < queue.size():
			for b in Catalog.list_neighbors(queue[head]):
				if not seen.has(b):
					seen[b] = true
					queue.append(b)
			head += 1
		check(seen.size() == 40 and seen.has("town"), "BFS/retorno " + a)
		for b in ids:
			check(not Catalog.get_gate(a, b).is_empty() == oracle[a].has(b), "par de zonas " + a + " " + b)
	for id in ["", "d0", "d9", "w0", "w1", "f5", "i4", "f-1", "f00", "TOWN", "f０", "town ", "x".repeat(1000)]:
		check(Catalog.get_zone(id).is_empty() and Catalog.list_neighbors(id).is_empty(), "zona inválida")
		check(Catalog.get_gate("town", id).is_empty() and Catalog.get_gate(id, "town").is_empty(), "puerta inválida")
	var original := Catalog.list_zones()
	zones[0].gateIds.clear()
	zones[-1].services.append("fake")
	zones[1].name = "alterado"
	zones.clear()
	var neighbor_copy := Catalog.list_neighbors("town")
	neighbor_copy.clear()
	var gate_copy := Catalog.get_gate("town", "f0")
	gate_copy.id = "alterado"
	check(Catalog.list_zones() == original and Catalog.list_neighbors("town").size() == 9
		and Catalog.get_gate("town", "f0").id == "gate/town/f0", "copias catálogo")
	var hash := JSON.stringify(original, "", true, true).sha256_text()
	check(hash == "c463ee7109408e111212f4b828dcbdbfc667bd3640b172d252b444fd34b033be", "huella estable edran-world-1")
	print("Huella catálogo edran-world-1: ", hash)


func _new(character_id: String = "hero/01") -> RefCounted:
	var t := Travel.new()
	check(t.configure(character_id), "configurar")
	return t


func _move(t: RefCounted, to: String, mode: String, id: String) -> void:
	var quote: Dictionary = t.quote_travel(to, mode, id)
	check(not quote.is_empty(), "cotización " + to)
	check(t.commit_travel(quote), "confirmar " + to)


func _test_travel() -> void:
	var t := Travel.new()
	check(t.snapshot().is_empty() and not t.can_travel("f0", "gate")
		and t.quote_travel("f0", "gate", "x").is_empty() and not t.commit_travel({}), "instancia vacía")
	for invalid in ["", "a b", "á", "a".repeat(81)]:
		check(not t.configure(invalid) and t.snapshot().is_empty(), "ID inválido")
	check(t.configure("hero/01") and not t.configure("other"), "configuración única")
	var initial: Dictionary = t.snapshot()
	check(initial == {"version": "edran-world-travel-1", "characterId": "hero/01", "currentZone": "town",
		"discovered": ["town"], "revision": 0, "travelReceipts": []}, "estado inicial")
	check(not t.can_travel("f0", "waypoint") and not t.can_travel("c0", "gate"), "sin teleport nuevo")
	check(not t.can_travel("town", "gate") and not t.can_travel("town", "waypoint"), "mismo destino")
	check(not t.can_travel("f0", "teleport") and not t.can_travel("w0", "gate"), "modo/destino inválido")
	for event in ["", "a b", "ñ", "x".repeat(81)]:
		check(t.quote_travel("f0", "gate", event).is_empty(), "evento inválido")
	var quote: Dictionary = t.quote_travel("f0", "gate", "run:1")
	check(quote == {"receiptId": "travel/hero/01/run:1", "characterId": "hero/01",
		"fromZone": "town", "toZone": "f0", "mode": "gate", "gateId": "gate/town/f0", "revision": 0, "eventId": "run:1"}, "quote shape")
	check(t.snapshot() == initial and quote == t.quote_travel("f0", "gate", "run:1"), "quote es pura")
	for key in quote:
		var bad: Dictionary = quote.duplicate()
		bad.erase(key)
		check(not t.commit_travel(bad) and t.snapshot() == initial, "quote incompleta " + key)
	for pair in [["receiptId", "travel/hero/01/other"], ["characterId", "other"], ["fromZone", "f0"],
		["toZone", "c0"], ["mode", "waypoint"], ["gateId", "gate/town/f4"], ["revision", 1],
		["revision", 0.0], ["revision", NAN], ["revision", true], ["eventId", "new"], ["toZone", []], ["toZone", "a".repeat(1000)]]:
		var bad: Dictionary = quote.duplicate()
		bad[pair[0]] = pair[1]
		check(not t.commit_travel(bad) and t.snapshot() == initial, "quote alterada " + pair[0])
	var bad := quote.duplicate()
	bad["extra"] = 1
	check(not t.commit_travel(bad), "quote extra")
	var stale: Dictionary = t.quote_travel("f4", "gate", "stale")
	check(t.commit_travel(quote), "primera puerta")
	check(not t.commit_travel(quote) and not t.commit_travel(stale), "replay y stale")
	check(t.quote_travel("town", "gate", "run:1").is_empty(), "evento no reutilizable")
	_move(t, "c0", "gate", "e2")
	_move(t, "m0", "gate", "e3")
	check(not t.can_travel("town", "waypoint") and not t.can_travel("f0", "waypoint"), "no escapar de mina")
	_move(t, "c0", "gate", "e4")
	check(not t.can_travel("town", "waypoint"), "no escapar de cueva")
	_move(t, "f0", "gate", "e5")
	check(not t.can_travel("c0", "waypoint") and not t.can_travel("f4", "waypoint"), "sólo field descubierto")
	check(t.can_travel("town", "waypoint"), "regreso hub")
	var waypoint: Dictionary = t.quote_travel("town", "waypoint", "e6")
	check(waypoint.gateId == "" and t.commit_travel(waypoint), "waypoint no gate")
	_move(t, "i0", "gate", "e7")
	check(t.can_travel("f0", "waypoint") and not t.can_travel("i0", "waypoint"), "origen seguro")
	_move(t, "f0", "waypoint", "e8")
	_move(t, "f1", "gate", "e9")
	_move(t, "f0", "waypoint", "e10")
	var current: Dictionary = t.snapshot()
	check(current.discovered == ["town", "f0", "c0", "m0", "i0", "f1"] and current.revision == 10, "orden descubrimiento/revision")
	current.discovered.clear()
	current.travelReceipts.clear()
	current.currentZone = "m4"
	check(t.snapshot().discovered.size() == 6 and t.snapshot().revision == 10 and t.snapshot().travelReceipts.size() == 10 and t.snapshot().currentZone == "f0", "snapshot copia")
	var other := _new("hero/02")
	check(other.snapshot().discovered == ["town"] and not other.can_travel("f1", "waypoint"), "perfiles aislados")
	check(not other.commit_travel(t.quote_travel("town", "gate", "e11")), "quote perfil ajeno")
	var boundary := _new("c".repeat(80))
	var long: Dictionary = boundary.quote_travel("f0", "gate", "e".repeat(80))
	check(long.receiptId.length() == 168 and boundary.commit_travel(long), "IDs máximo y receipt")
	# Orígenes permitidos y prohibidos: cada tipo real.
	for kind in ["h", "r", "l", "s"]:
		var branch := _new("branch-" + kind)
		_move(branch, "f0", "gate", "f")
		if kind == "s":
			_move(branch, "h0", "gate", "h")
		_move(branch, kind + "0", "gate", "dest")
		check(not branch.can_travel("town", "waypoint"), "no escapar " + kind)


func _test_restore() -> void:
	var t := _new()
	var initial: Dictionary = t.snapshot()
	var empty := Travel.new()
	check(empty.restore_state(initial, "hero/01") and empty.snapshot() == initial, "restore inicial")
	_move(t, "f0", "gate", "a")
	_move(t, "h0", "gate", "b")
	_move(t, "s0", "gate", "c")
	_move(t, "h0", "gate", "d")
	var good: Dictionary = t.snapshot()
	var parsed: Variant = JSON.parse_string(JSON.stringify(good, "", false, true))
	var fresh := Travel.new()
	check(fresh.restore_state(parsed, "hero/01"), "restore JSON")
	check(fresh.snapshot() == good and typeof(fresh.snapshot().revision) == TYPE_INT, "JSON normalizado")
	check(not fresh.restore_state(good, "hero/01") and not fresh.configure("hero/01"), "restore una vez")
	check(fresh.quote_travel("f0", "gate", "a").is_empty(), "recibo conservado")
	parsed.discovered.clear()
	parsed.travelReceipts.clear()
	check(fresh.snapshot() == good, "restore defensivo")
	_move(fresh, "f0", "gate", "new")
	check(fresh.snapshot().revision == 5 and fresh.snapshot().discovered.size() == 4, "continuar tras restore")
	for key in good:
		var bad: Dictionary = good.duplicate(true)
		bad.erase(key)
		_reject_restore(bad, good, "sin " + key)
	for pair in [["version", "other"], ["characterId", "other"], ["currentZone", "m3"],
		["currentZone", 1], ["revision", -1], ["revision", 4097], ["revision", 4.5], ["revision", NAN],
		["revision", INF], ["revision", true], ["revision", "4"], ["discovered", []],
		["discovered", "town"], ["travelReceipts", {}], ["travelReceipts", []]]:
		var bad: Dictionary = good.duplicate(true)
		bad[pair[0]] = pair[1]
		_reject_restore(bad, good, "adulterado " + pair[0])
	var bad: Dictionary = good.duplicate(true)
	bad["extra"] = 0
	_reject_restore(bad, good, "extra")
	bad = good.duplicate(true)
	bad.discovered[0] = "f0"
	_reject_restore(bad, good, "town no primero")
	bad = good.duplicate(true)
	bad.discovered[1] = "d0"
	_reject_restore(bad, good, "zona inexistente")
	bad = good.duplicate(true)
	bad.discovered[1] = "m4"
	_reject_restore(bad, good, "descubrimiento sin puerta previa")
	bad = good.duplicate(true)
	bad.discovered.append("h0")
	_reject_restore(bad, good, "descubrimiento duplicado")
	bad = good.duplicate(true)
	bad.discovered.resize(41)
	_reject_restore(bad, good, "40 máximo")
	bad = good.duplicate(true)
	bad.travelReceipts[1] = bad.travelReceipts[0]
	_reject_restore(bad, good, "recibo duplicado")
	for receipt in ["travel/hero/02/a", "travel/hero/01/", "travel/hero/01/bad id", "travel/hero/01/" + "a".repeat(81)]:
		bad = good.duplicate(true)
		bad.travelReceipts[0] = receipt
		_reject_restore(bad, good, "recibo inválido")
	bad = good.duplicate(true)
	bad.travelReceipts.resize(4097)
	_reject_restore(bad, good, "recibos excesivos")
	bad = good.duplicate(true)
	bad.revision = 0
	bad.travelReceipts.clear()
	_reject_restore(bad, good, "rev cero contradictorio")
	bad = good.duplicate(true)
	bad.revision = 1
	bad.travelReceipts.resize(1)
	_reject_restore(bad, good, "más descubiertos que viajes")
	bad = initial.duplicate(true)
	bad.revision = 1
	bad.discovered.append("f0")
	bad.travelReceipts.append("travel/hero/01/a")
	_reject_restore(bad, good, "rev uno vuelve a town")
	bad = good.duplicate(true)
	var cycle: Array = []
	cycle.append(cycle)
	bad.discovered = ["town", cycle, "h0", "s0"]
	_reject_restore(bad, good, "ciclo")
	cycle.clear()
	var wrong := Travel.new()
	check(not wrong.restore_state(good, "hero/02") and wrong.snapshot().is_empty(), "perfil distinto")
	check(not wrong.restore_state(good, "invalid id"), "identidad esperada inválida")


func _reject_restore(bad: Dictionary, good: Dictionary, label: String) -> void:
	var t := Travel.new()
	check(not t.restore_state(bad, "hero/01") and t.snapshot().is_empty(), "rechazo " + label)
	check(t.restore_state(good, "hero/01") and t.snapshot() == good, "reintento " + label)


func _test_cap() -> void:
	var t := _new("cap")
	var expect_zone := "town"
	for i in range(4096):
		expect_zone = "f0" if expect_zone == "town" else "town"
		var quote: Dictionary = t.quote_travel(expect_zone, "gate", "e%d" % i)
		check(t.commit_travel(quote), "viaje cap")
	var before: Dictionary = t.snapshot()
	check(before.revision == 4096 and before.travelReceipts.size() == 4096 and before.currentZone == "town", "límite exacto")
	check(not t.can_travel("f0", "gate") and not t.can_travel("f0", "waypoint")
		and t.quote_travel("f0", "gate", "over").is_empty(), "cap falla cerrada")
	check(t.snapshot() == before and not t.commit_travel({}), "cap sin mutación")
	var restored := Travel.new()
	check(restored.restore_state(before, "cap") and restored.snapshot() == before and not restored.can_travel("f0", "gate"), "cap al restaurar")


func _candidates(graph: Dictionary, current: String, discoveries: Array[String]) -> Array:
	var candidates: Array = []
	for destination in graph[current]:
		candidates.append([destination, "gate"])
	if current == "town" or current.begins_with("f") or current.begins_with("i"):
		for destination in discoveries:
			if destination != current and (destination == "town" or destination.begins_with("f")):
				candidates.append([destination, "waypoint"])
	return candidates


func _test_walks() -> void:
	var graph := _expected_graph()
	seed(998)
	var expected_global := randi()
	seed(998)
	var world_rng := RandomNumberGenerator.new()
	for n in range(100):
		world_rng.seed = n * 913 + 17
		var who := "walker/%d" % n
		var t := _new(who)
		var current := "town"
		var discoveries: Array[String] = ["town"]
		var receipts: Array[String] = []
		for j in range(80):
			var choices := _candidates(graph, current, discoveries)
			var selected: Array = choices[world_rng.randi_range(0, choices.size() - 1)]
			var id := "step/%d" % j
			check(t.can_travel(selected[0], selected[1]), "oráculo viaje")
			var quote: Dictionary = t.quote_travel(selected[0], selected[1], id)
			check(t.commit_travel(quote), "viaje simulado")
			current = selected[0]
			if not discoveries.has(current):
				discoveries.append(current)
			receipts.append("travel/" + who + "/" + id)
			var snapshot: Dictionary = t.snapshot()
			check(snapshot == {"version": "edran-world-travel-1", "characterId": who,
				"currentZone": current, "discovered": discoveries, "revision": j + 1, "travelReceipts": receipts}, "invariante recorrido")
			check(not t.commit_travel(quote), "replay simulado")
			walk_steps += 1
			if j % 20 == 19:
				var restored := Travel.new()
				check(restored.restore_state(JSON.parse_string(JSON.stringify(snapshot)), who) and restored.snapshot() == snapshot, "roundtrip simulado")
				t = restored
		walks += 1
	check(randi() == expected_global, "RNG global intacto")
