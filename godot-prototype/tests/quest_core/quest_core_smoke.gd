extends SceneTree
const Catalog := preload("res://scripts/quest_core/quest_catalog.gd")
const State := preload("res://scripts/quest_core/quest_state.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
const IDS := ["pilot-refugio", "pilot-campos", "pilot-cueva", "pilot-casa",
	"pilot-enlace", "pilot-ruinas", "pilot-guarida", "pilot-cierre"]
const PRE := [[], [0], [1], [1], [2, 3], [4], [4], [5, 6]]
const LEVELS := [1, 1, 3, 3, 5, 7, 7, 10]
const REWARD := ["none", "xp", "materials", "gold", "none", "item", "xp", "none"]
const ARCHETYPES := ["frágil", "normal", "resistente", "élite", "minijefe", "jefe", "jefe de acto"]
var passed := 0
var failed := 0
var runs := 0
var steps := 0


func _initialize() -> void:
	_test_catalog()
	_test_rules()
	_test_restore()
	_test_cap()
	_test_simulations()
	print("QUEST_CORE_SMOKE: %d/%d, %d fallos; %d pilotos; %d recorridos, %d eventos simulados." %
		[passed, passed + failed, failed, Catalog.list_quests().size(), runs, steps])
	quit(0 if failed == 0 else 1)


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		if failed <= 30:
			printerr("FAIL: ", label)


func _test_catalog() -> void:
	check(Catalog.validate_catalog() and World.validate_catalog() and Catalog.VERSION == "edran-quest-catalog-1", "catálogos válidos")
	var all := Catalog.list_quests()
	check(all.size() == IDS.size(), "8 pilotos")
	var done: Dictionary = {}
	var kinds: Dictionary = {}
	var rewards: Dictionary = {}
	# Validación independiente: Kahn resuelve el DAG sin usar DFS de producción.
	while done.size() < all.size():
		var before := done.size()
		for q in all:
			if done.has(q.id):
				continue
			var ready := true
			for pre in q.prerequisites:
				ready = ready and done.has(pre)
			if ready:
				done[q.id] = true
		if done.size() == before:
			break
	check(done.size() == 8, "DAG acíclico")
	for i in range(all.size()):
		var q: Dictionary = all[i]
		check(q.size() == 7 and q.id == IDS[i] and Catalog.get_quest(q.id) == q, "ID/shape " + str(i))
		check(q.name.length() > 0 and q.description.begins_with("Piloto:"), "piloto no canon")
		var expected_pre: Array[String] = []
		for pre in PRE[i]:
			expected_pre.append(IDS[pre])
		check(q.prerequisites == expected_pre and q.minLevel == LEVELS[i] and q.rewardKind == REWARD[i], "metadatos " + q.id)
		rewards[q.rewardKind] = true
		var objective_ids: Dictionary = {}
		for o in q.objectives:
			check(o.size() == 5 and typeof(o.id) == TYPE_STRING and not objective_ids.has(o.id), "objective shape/id")
			objective_ids[o.id] = true
			check(typeof(o.required) == TYPE_INT and o.required >= 1 and o.required <= 100, "required")
			check(o.zoneId == "" or not World.get_zone(o.zoneId).is_empty(), "zona válida")
			kinds[o.kind] = true
			match o.kind:
				"visit":
					check(o.target == o.zoneId and not World.get_zone(o.target).is_empty(), "visit target")
				"kill":
					check(o.target in ARCHETYPES, "Balance target")
				"interact":
					check(o.target in ["pilot-board", "pilot-route-marker"], "interact target")
				"collect":
					check(o.target in ["pilot-evidence", "pilot-supply"], "collect target")
				_:
					check(false, "unknown kind")
	check(kinds.size() == 4 and rewards.size() == 5, "todos tipos y recompensas")
	for id in ["", "arena_training", "pilot-unknown", "PILOT-refugio", "pilot-refugio ", "x".repeat(10000)]:
		check(Catalog.get_quest(id).is_empty(), "ID inválido")
	var original := Catalog.list_quests()
	all[1].prerequisites.clear()
	all[0].objectives[0].target = "bad"
	all[2].objectives.clear()
	all.clear()
	var copy := Catalog.get_quest("pilot-campos")
	copy.objectives[0].required = 100
	check(Catalog.list_quests() == original, "copia profunda")
	var hash := JSON.stringify(original, "", true, true).sha256_text()
	check(hash == "eba1f3c6243f961c7b97930fd8acc6f8562e1418a416882804956ad6350ce03f", "huella catálogo estable")
	print("Huella catálogo piloto: ", hash)
	if "--require-balance" in OS.get_cmdline_user_args():
		var encounter := load("res://balance/encounter.gd") as Script
		check(encounter != null and encounter.get_script_constant_map().get("TYPES", {}).keys() == ARCHETYPES, "dominio Balance 002E exacto")


func _new(id: String = "hero/01") -> RefCounted:
	var q := State.new()
	check(q.configure(id), "configure")
	return q


func _event(id: String, kind: String, target: String, zone: String, level: int = 10) -> Dictionary:
	return {"id": id, "kind": kind, "target": target, "zoneId": zone, "level": level}


func _progress(q: RefCounted, id: String) -> Dictionary:
	for row in q.snapshot().active:
		if row.id == id:
			return row.progress
	return {}


func _claim(q: RefCounted, id: String, character: String = "hero/01") -> void:
	var spec := Catalog.get_quest(id)
	var receipt := "quest-result/" + character + "/" + id
	var expected := {"receiptId": receipt, "questId": id,
		"source": "" if spec.rewardKind == "none" else "contrato", "rewardKind": spec.rewardKind}
	var before: Dictionary = q.snapshot()
	check(q.quote_claim(id) == expected and q.quote_claim(id) == expected and q.snapshot() == before, "quote puro")
	check(not q.mark_claimed(id, receipt + "/wrong") and q.snapshot() == before, "receipt no coincide")
	check(q.mark_claimed(id, receipt) and q.quote_claim(id).is_empty() and not q.mark_claimed(id, receipt)
		and not q.accept(id, 70), "mark único")


func _finish(q: RefCounted, id: String, serial: String, char_id: String = "hero/01") -> void:
	var spec := Catalog.get_quest(id)
	check(q.accept(id, 70), "accept " + id)
	var n := 0
	for o in spec.objectives:
		for i in range(o.required):
			check(q.record_event(_event("%s/%d" % [serial, n], o.kind, o.target,
				"town" if o.zoneId == "" else o.zoneId)), "finish step")
			n += 1
	_claim(q, id, char_id)


func _test_rules() -> void:
	var q := State.new()
	check(q.snapshot().is_empty() and q.get_available(1).is_empty() and not q.accept(IDS[0], 1)
		and not q.record_event({}) and q.quote_claim(IDS[0]).is_empty() and not q.mark_claimed(IDS[0], ""), "instancia vacía")
	for id in ["", "a b", "ñ", "x".repeat(81)]:
		check(not q.configure(id), "perfil inválido")
	check(q.configure("hero/01") and not q.configure("other"), "una configuración")
	var initial := {"version": "edran-quest-state-1", "characterId": "hero/01", "active": [], "claimed": [], "eventIds": []}
	check(q.snapshot() == initial, "inicio vacío")
	check(q.get_available(0).is_empty() and q.get_available(71).is_empty() and q.get_available(1) == [IDS[0]], "nivel y prerequisitos")
	check(not q.accept(IDS[0], 0) and not q.accept(IDS[1], 70) and not q.accept("bad", 70), "accept inválido")
	var e := _event("early", "visit", "town", "town")
	check(q.record_event(e), "evento válido sin activo")
	check(q.accept(IDS[0], 1) and not q.accept(IDS[0], 70), "accept una vez")
	check(not q.record_event(e) and _progress(q, IDS[0]) == {"arrival": 0, "board": 0}, "no retroactivo")
	var before: Dictionary = q.snapshot()
	var base := _event("valid", "visit", "town", "town", 1)
	for key in base:
		var invalid := base.duplicate()
		invalid.erase(key)
		check(not q.record_event(invalid) and q.snapshot() == before, "event missing " + key)
	for pair in [["id", ""], ["id", "x".repeat(129)], ["id", "bad id"], ["id", 0], ["id", "á"],
		["kind", "teleport"], ["kind", []], ["target", "f0"], ["target", {}], ["zoneId", ""],
		["zoneId", "d0"], ["zoneId", "f1"], ["zoneId", 1], ["level", -1], ["level", 71], ["level", 1.0],
		["level", true], ["level", NAN], ["level", "1"]]:
		var invalid := base.duplicate()
		invalid[pair[0]] = pair[1]
		check(not q.record_event(invalid) and q.snapshot() == before, "event invalid " + pair[0])
	var extra := base.duplicate()
	extra.extra = true
	check(not q.record_event(extra), "event extra")
	for wrong in [_event("k", "kill", "skeleton", "f0"), _event("i", "interact", "training_keeper", "i2"),
		_event("p", "collect", "rare_sword", "town"), _event("cross", "collect", "pilot-board", "i2")]:
		check(not q.record_event(wrong), "target tipo inválido")
	check(q.snapshot() == before and q.quote_claim(IDS[0]).is_empty() and not q.mark_claimed(IDS[0], "anything"), "sin efectos")
	check(q.record_event(_event("early-board", "interact", "pilot-board", "i2")) and _progress(q, IDS[0]).board == 0, "etapa posterior no cuenta")
	check(q.record_event(base) and not q.record_event(base), "visit único")
	check(q.record_event(_event("bad-area", "interact", "pilot-board", "town")) and _progress(q, IDS[0]).board == 0, "zona errónea no avanza")
	check(not q.record_event(_event("bad-area", "interact", "pilot-board", "i2")), "evento sin match también consumido")
	check(q.record_event(_event("board", "interact", "pilot-board", "i2")), "interact permitido")
	check(q.get_available(70).is_empty() and not q.accept(IDS[1], 70), "completed no desbloquea")
	check(q.record_event(_event("over", "interact", "pilot-board", "i2")) and _progress(q, IDS[0]).board == 1, "clamp")
	_claim(q, IDS[0])
	check(q.get_available(1) == [IDS[1]], "claimed desbloquea")
	_finish(q, IDS[1], "fields")
	check(q.get_available(2).is_empty() and q.get_available(3) == [IDS[2], IDS[3]], "branch y nivel")
	_finish(q, IDS[3], "house")
	check(q.get_available(70) == [IDS[2]] and not q.accept(IDS[4], 70), "join exige ambos")
	_finish(q, IDS[2], "cave")
	check(q.get_available(4).is_empty() and q.get_available(5) == [IDS[4]], "join por nivel")
	_finish(q, IDS[4], "route")
	_finish(q, IDS[6], "lair")
	_finish(q, IDS[5], "ruins")
	check(q.get_available(9).is_empty() and q.get_available(10) == [IDS[7]], "segundo join")
	_finish(q, IDS[7], "end")
	check(q.snapshot().claimed.size() == 8 and q.snapshot().active.is_empty() and q.get_available(70).is_empty(), "8 reclamados")
	var other := _new("hero/02")
	check(other.snapshot().claimed.is_empty() and other.get_available(1) == [IDS[0]], "perfiles separados")
	for a in ARCHETYPES:
		check(other.record_event(_event("archetype/" + str(ARCHETYPES.find(a)), "kill", a, "f1")), "dominio completo Balance")
	var bound := _new("c".repeat(80))
	check(bound.record_event(_event("x".repeat(128), "visit", "town", "town", 70)), "límites ID")


func _partial() -> RefCounted:
	var q := _new()
	_finish(q, IDS[0], "r")
	_finish(q, IDS[1], "f")
	check(q.accept(IDS[2], 3) and q.accept(IDS[3], 3), "dos activos")
	check(q.record_event(_event("cave-start", "visit", "c0", "c0", 3)), "cave")
	check(q.record_event(_event("cave-kill", "kill", "resistente", "c0", 3)), "kill")
	check(q.record_event(_event("house-start", "visit", "h0", "h0", 3)), "house")
	return q


func _test_restore() -> void:
	var q := _partial()
	var good: Dictionary = q.snapshot()
	var parsed: Variant = JSON.parse_string(JSON.stringify(good))
	var t := State.new()
	check(t.restore_state(parsed, "hero/01") and t.snapshot() == good, "roundtrip JSON")
	check(typeof(t.snapshot().active[0].progress.defeats) == TYPE_INT, "int normalizado")
	check(not t.restore_state(good, "hero/01") and not t.configure("hero/01"), "restore único")
	check(not t.record_event(_event("cave-kill", "kill", "resistente", "c0")), "replay tras restore")
	parsed.active[0].progress.defeats = 2
	parsed.claimed.clear()
	parsed.eventIds.clear()
	check(t.snapshot() == good, "restore defensivo")
	var copy: Dictionary = t.snapshot()
	copy.active[0].progress.defeats = 2
	copy.active.clear()
	copy.claimed.clear()
	copy.eventIds.clear()
	check(t.snapshot() == good, "snapshot defensivo")
	check(t.record_event(_event("cave-kill2", "kill", "resistente", "c0")) and _progress(t, IDS[2]).defeats == 2, "continuidad")
	check(t.record_event(_event("cave-evidence", "collect", "pilot-evidence", "c0"))
		and t.record_event(_event("cave-report", "interact", "pilot-board", "i2")), "continuar objetivos")
	_claim(t, IDS[2])
	for key in good:
		var bad: Dictionary = good.duplicate(true)
		bad.erase(key)
		_reject(bad, good, "sin " + key)
	for kv in [["version", "wrong"], ["characterId", "other"], ["active", {}], ["claimed", "x"], ["eventIds", {}]]:
		var bad: Dictionary = good.duplicate(true)
		bad[kv[0]] = kv[1]
		_reject(bad, good, "tipo " + kv[0])
	var bad: Dictionary = good.duplicate(true)
	bad.extra = 1
	_reject(bad, good, "clave extra")
	bad = good.duplicate(true)
	bad.active[0].extra = true
	_reject(bad, good, "active extra")
	bad = good.duplicate(true)
	bad.active[0].id = IDS[1]
	_reject(bad, good, "active y claimed")
	bad = good.duplicate(true)
	bad.active.append(bad.active[0])
	_reject(bad, good, "activo duplicado")
	bad = good.duplicate(true)
	bad.active[0].id = "pilot-unknown"
	_reject(bad, good, "quest inexistente")
	bad = good.duplicate(true)
	bad.claimed.reverse()
	_reject(bad, good, "claimed sin prerrequisito previo")
	bad = good.duplicate(true)
	bad.claimed = ["pilot-refugio"]
	_reject(bad, good, "activo sin requisito claimed")
	bad = good.duplicate(true)
	bad.claimed.append(IDS[1])
	_reject(bad, good, "claimed duplicado")
	bad = good.duplicate(true)
	bad.active[0].progress.erase("arrival")
	bad.active[0].progress["fake"] = 1
	_reject(bad, good, "objetivo inexistente")
	bad = good.duplicate(true)
	bad.active[0].progress.erase("arrival")
	_reject(bad, good, "objetivo ausente")
	for value in [-1, 3, 1.5, INF, NAN, true, "1", []]:
		bad = good.duplicate(true)
		bad.active[0].progress.defeats = value
		_reject(bad, good, "progreso inválido")
	bad = good.duplicate(true)
	bad.active[0].progress.arrival = 0
	_reject(bad, good, "progreso fuera de orden")
	bad = good.duplicate(true)
	bad.eventIds[0] = bad.eventIds[1]
	_reject(bad, good, "evento duplicado")
	bad = good.duplicate(true)
	bad.eventIds.clear()
	_reject(bad, good, "sin recibos")
	bad = good.duplicate(true)
	bad.eventIds.resize(4097)
	_reject(bad, good, "cap")
	bad = good.duplicate(true)
	bad.eventIds[0] = "bad id"
	_reject(bad, good, "id inválido")
	bad = good.duplicate(true)
	bad.active.resize(11)
	_reject(bad, good, "activos cap")
	var cycle: Array = []
	cycle.append(cycle)
	bad = good.duplicate(true)
	bad.active[0].progress.defeats = cycle
	_reject(bad, good, "ciclo estructural")
	cycle.clear()
	var wrong := State.new()
	check(not wrong.restore_state(good, "hero/02") and wrong.snapshot().is_empty(), "perfil ajeno")
	var empty := _new("empty")
	var restored := State.new()
	check(restored.restore_state(empty.snapshot(), "empty") and restored.snapshot() == empty.snapshot(), "restore vacío configurado")


func _reject(bad: Dictionary, good: Dictionary, label: String) -> void:
	var q := State.new()
	check(not q.restore_state(bad, "hero/01") and q.snapshot().is_empty(), "rechazo " + label)
	check(q.restore_state(good, "hero/01") and q.snapshot() == good, "restore posterior " + label)


func _test_cap() -> void:
	var q := _new("cap")
	check(q.accept(IDS[0], 1), "accept cap")
	for n in range(4096):
		check(q.record_event(_event("event/%d" % n, "kill", "normal", "f0")), "event cap")
	var before: Dictionary = q.snapshot()
	check(before.eventIds.size() == 4096 and not q.record_event(_event("over", "visit", "town", "town"))
		and q.snapshot() == before and not q.record_event(_event("event/0", "kill", "normal", "f0")), "cap falla cerrada")
	var restored := State.new()
	check(restored.restore_state(before, "cap") and restored.snapshot() == before
		and not restored.record_event(_event("over", "visit", "town", "town")), "cap restore")


func _test_simulations() -> void:
	# 200 recorridos completos, orden de ramas aleatorio y restauraciones intercaladas.
	seed(698)
	var rng_expected := randi()
	seed(698)
	var rng := RandomNumberGenerator.new()
	for n in range(200):
		rng.seed = 771 + n * 1013
		var who := "runner/%d" % n
		var q := _new(who)
		var claimed: Array[String] = []
		var active: Dictionary = {}
		var receipts: Array[String] = []
		var counter := 0
		while claimed.size() < IDS.size() and counter < 160:
			var available: Array[String] = []
			for i in range(IDS.size()):
				if active.has(IDS[i]) or claimed.has(IDS[i]):
					continue
				var ready := true
				for p in PRE[i]:
					ready = ready and claimed.has(IDS[p])
				if ready:
					available.append(IDS[i])
			check(q.get_available(70) == available, "oracle available")
			for id in available:
				check(q.accept(id, 70), "sim accept")
				var progress: Dictionary = {}
				for o in Catalog.get_quest(id).objectives:
					progress[o.id] = 0
				active[id] = progress
			check(not active.is_empty(), "no bloqueo")
			if active.is_empty():
				break
			var id: String = active.keys()[rng.randi_range(0, active.size() - 1)]
			var spec := Catalog.get_quest(id)
			var next: Dictionary = {}
			for o in spec.objectives:
				if active[id][o.id] < o.required:
					next = o
					break
			if next.is_empty():
				_claim(q, id, who)
				active.erase(id)
				claimed.append(id)
			else:
				var event := _event("s/%d" % counter, next.kind, next.target, "town" if next.zoneId == "" else next.zoneId)
				if rng.randi_range(0, 4) == 0:
					event = _event(event.id, "kill", "frágil", "f4")
				check(q.record_event(event) and not q.record_event(event), "sim event/replay")
				receipts.append(event.id)
				steps += 1
				# Oráculo toma el primer índice incompleto de cada spec independientemente.
				for aid in active:
					var aq := Catalog.get_quest(aid)
					var first := -1
					for i in range(aq.objectives.size()):
						var o: Dictionary = aq.objectives[i]
						if active[aid][o.id] != o.required:
							first = i
							break
					if first >= 0:
						var o: Dictionary = aq.objectives[first]
						if [o.kind, o.target] == [event.kind, event.target] and (o.zoneId == "" or o.zoneId == event.zoneId):
							active[aid][o.id] += 1
			var rows: Array[Dictionary] = []
			for aid in active:
				rows.append({"id": aid, "progress": active[aid]})
			var expected := {"version": State.VERSION, "characterId": who, "active": rows,
				"claimed": claimed, "eventIds": receipts}
			check(q.snapshot() == expected, "oracle estado")
			if counter % 7 == 0:
				var fresh := State.new()
				check(fresh.restore_state(JSON.parse_string(JSON.stringify(expected)), who) and fresh.snapshot() == expected, "sim restore")
				q = fresh
			counter += 1
		check(claimed.size() == 8 and active.is_empty() and counter < 160, "recorrido completo")
		runs += 1
	check(randi() == rng_expected, "RNG global intacto")
