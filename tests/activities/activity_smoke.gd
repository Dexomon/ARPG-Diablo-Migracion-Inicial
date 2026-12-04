extends SceneTree

const Rules := preload("res://scripts/activities/activity_rules.gd")
const Activity := preload("res://scripts/activities/activity_catalog.gd")
const Rift := preload("res://scripts/activities/rift_run.gd")
const Contracts := preload("res://scripts/activities/contract_catalog.gd")
const Board := preload("res://scripts/activities/contract_board.gd")
const Dungeons := preload("res://scripts/dungeons/dungeon_catalog.gd")
var passed := 0
var failed := 0
var offers_generated := 0
var core_checks := 0


func _initialize() -> void:
	_test_entries()
	_test_offers()
	_test_rifts()
	_test_board()
	_test_restore()
	_test_event_cap()
	_test_core()
	print("ACTIVITY_SMOKE: %d/%d, %d fallos; %d catálogos de cinco ofertas; %d comprobaciones core." %
		[passed, passed + failed, failed, offers_generated, core_checks])
	quit(0 if failed == 0 else 1)


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		if failed <= 30:
			printerr("FAIL: ", label)


func context(kind: String = "rift") -> Dictionary:
	var extreme := kind == "extreme_rift"
	return {"activityType": kind, "cls": "guerrero", "level": 70 if extreme else 1,
		"difficultyIndex": 3 if extreme else 0, "unlockedTorment": 0, "highestRift": 0,
		"tier": 1 if extreme else 0, "stones": 1 if extreme else 0, "seed": 0xffffffff, "runId": "player/run_01"}


func _test_entries() -> void:
	var types := Activity.list_types()
	check(types.size() == 3, "tres tipos")
	for meta in types:
		check(Activity.get_type(meta.id) == meta, "catálogo identidad")
		check(meta.timed == (meta.id == "extreme_rift") and meta.requiresStone == meta.timed, "meta")
		var c := context(meta.id)
		var q := Activity.entry_quote(c)
		check(q.version == "edran-activity-1" and q.context == c and q.receiptId == "activity-entry/player/run_01", "shape quote")
		check(q.stoneCost == int(meta.requiresStone) and q.timeLimitMs == (900000 if meta.timed else 0), "coste y reloj")
		q.context.level = -1
		check(Activity.entry_quote(c).context.level == c.level, "quote copia")
		meta.name = "alterado"
	check(Activity.list_types()[0].name == "Contrato" and Activity.get_type("unknown").is_empty(), "catálogo copia")
	for cls in Rules.CLASSES:
		for difficulty in range(24):
			for level in [1, 69, 70]:
				var c := context()
				c.cls = cls
				c.level = level
				c.difficultyIndex = difficulty
				c.unlockedTorment = 20 if level == 70 else 0
				check(not Activity.entry_quote(c).is_empty() == (level == 70 or difficulty < 4), "dominio clase/nivel/dif")
	for unlocked in range(21):
		for diff in range(24):
			var c := context()
			c.level = 70
			c.unlockedTorment = unlocked
			c.difficultyIndex = diff
			check(not Activity.entry_quote(c).is_empty() == (diff <= unlocked + 3), "tormento desbloqueado")
	for highest in range(101):
		for tier in [0, 1, highest, highest + 1, 100, 101]:
			var c := context("extreme_rift")
			c.highestRift = highest
			c.tier = tier
			check(not Activity.entry_quote(c).is_empty() == (tier >= 1 and tier <= mini(100, highest + 1)), "tier")
	var good := context()
	for key in good:
		var bad := good.duplicate()
		bad.erase(key)
		check(Activity.entry_quote(bad).is_empty(), "campo ausente " + key)
	for pair in [
		["activityType", "contracto"], ["cls", "paladin"], ["cls", &"guerrero"], ["level", 0],
		["level", 71], ["level", 1.0], ["level", NAN], ["level", INF], ["level", true],
		["difficultyIndex", -1], ["difficultyIndex", 24], ["difficultyIndex", 0.5],
		["unlockedTorment", -1], ["unlockedTorment", 21], ["unlockedTorment", 1],
		["highestRift", 1], ["highestRift", 101], ["tier", 1], ["stones", -1], ["stones", 1000001],
		["seed", -1], ["seed", 4294967296], ["seed", "1"], ["runId", ""],
		["runId", "a b"], ["runId", "á"], ["runId", "a".repeat(81)], ["runId", []]]:
		var bad := good.duplicate()
		bad[pair[0]] = pair[1]
		check(Activity.entry_quote(bad).is_empty(), "campo inválido " + pair[0])
	var extra := good.duplicate()
	extra.extra = true
	check(Activity.entry_quote(extra).is_empty(), "campo extra")
	for pair in [["stones", 0], ["level", 69], ["difficultyIndex", 2], ["tier", 0], ["tier", 2]]:
		var bad := context("extreme_rift")
		bad[pair[0]] = pair[1]
		check(Activity.entry_quote(bad).is_empty(), "extrema inválida " + pair[0])
	good.runId = "a".repeat(80)
	good.stones = 1000000
	check(not Activity.entry_quote(good).is_empty(), "bordes de ID y piedras")
	good.runId = "A-z_0/1:2"
	check(not Activity.entry_quote(good).is_empty(), "alfabeto ASCII seguro")


func _test_offers() -> void:
	var seen_kinds: Dictionary = {}
	var seen_rewards: Dictionary = {}
	var seen_targets: Dictionary = {}
	var seen_offers: Dictionary = {}
	var seeds := range(256)
	seeds.append_array([0x80000000, 0xfffffffe, 0xffffffff])
	for level in [1, 9, 10, 19, 20, 70]:
		for s in seeds:
			var batch := Contracts.generate_offers(s, "board-A", level)
			offers_generated += 1
			check(batch.size() == 5 and Contracts.validate_offers(batch, s, "board-A", level), "ofertas válidas")
			check(batch == Contracts.generate_offers(s, "board-A", level), "ofertas deterministas")
			var distinct: Dictionary = {}
			for i in range(batch.size()):
				var o: Dictionary = batch[i]
				distinct[o.id] = true
				seen_kinds[o.kind] = true
				seen_rewards[o.rewardKind] = true
				seen_targets[o.target] = true
				check(o.id == "contract/board-A/%d" % i and o.level == level and o.rewardKind in ["gold", "materials", "item", "xp"], "shape oferta")
				if o.kind == "archetype":
					check(o.target in ["frágil", "normal", "resistente", "élite"] and o.goal >= 5 and o.goal <= 30 and o.goal % 5 == 0, "plantilla arquetipo")
				elif o.kind == "elite":
					check(o.target == "élite" and o.goal >= 2 and o.goal <= 12 and o.goal % 2 == 0, "plantilla élite")
				else:
					var a := Dungeons.get_activity(o.target)
					check(o.kind == "activity" and not a.is_empty() and level >= a.minLevel and o.goal >= 10 and o.goal <= 40 and o.goal % 5 == 0, "plantilla actividad")
			check(distinct.size() == 5, "IDs únicos")
			seen_offers[JSON.stringify(batch)] = true
	check(seen_kinds.size() == 3 and seen_rewards.size() == 4 and seen_targets.size() == 7, "cobertura catálogo")
	check(seen_offers.size() >= 250, "variación real")
	var expected := Contracts.generate_offers(713, "board-A", 70)
	var fingerprint := JSON.stringify(expected, "", true, true).sha256_text()
	check(fingerprint == "f78f594dd238b48abfb7ef7062c1fefbf01f88af443fb8f4b8cd171f0825ed93", "huella canónica v1")
	print("Huella ofertas 713/board-A/70: ", fingerprint)
	seed(817)
	var next := randi()
	seed(817)
	var other := Contracts.generate_offers(713, "board-A", 70)
	check(randi() == next and other == expected, "RNG global intacto")
	other[0].goal = 999
	check(expected == Contracts.generate_offers(713, "board-A", 70), "ofertas copia")
	check(not Contracts.validate_offers(other, 713, "board-A", 70), "oferta alterada")
	check(not Contracts.validate_offers(expected, 714, "board-A", 70), "otra semilla")
	var bad := expected.duplicate(true)
	bad[0].goal = float(bad[0].goal)
	check(not Contracts.validate_offers(bad, 713, "board-A", 70), "float en oferta no restaurada")
	bad = expected.duplicate(true)
	bad[0].id = bad[1].id
	check(not Contracts.validate_offers(bad, 713, "board-A", 70), "ID duplicado")
	bad = expected.duplicate(true)
	bad.reverse()
	check(not Contracts.validate_offers(bad, 713, "board-A", 70), "orden adulterado")
	for args in [[-1, "a", 1], [4294967296, "a", 1], [0, "", 1], [0, "ü", 1], [0, "a".repeat(49), 1], [0, "a", 0], [0, "a", 71]]:
		check(Contracts.generate_offers(args[0], args[1], args[2]).is_empty(), "generador inválido")
	check(Contracts.generate_offers(0, "a".repeat(48), 1).size() == 5, "borde boardId")


func new_rift(kind: String = "rift", start: int = 100) -> RefCounted:
	var r := Rift.new()
	var c := context(kind)
	check(r.configure(c, "activity-entry/" + c.runId, start), "configure rift")
	c.level = 0
	check(r.snapshot().context.level > 0, "contexto congelado")
	return r


func fill_to_guardian(r: RefCounted, at: int) -> void:
	# 12 élites (960), dos normales (50) = 1010, saturado a 1000.
	for i in range(12):
		var id := "elite/%d" % i
		check(r.register_spawn(id, "élite", false), "registro élite")
		check(r.record_defeat(id, at), "baja élite")
		check(r.snapshot().progressUnits == (i + 1) * 80, "progreso 8%")
	check(r.register_spawn("normal/0", "normal", false), "normal 0")
	check(r.record_defeat("normal/0", at) and r.snapshot().progressUnits == 985, "progreso 2.5%")
	check(r.register_spawn("normal/1", "resistente", false), "normal 1")
	check(r.record_defeat("normal/1", at) and r.snapshot().progressUnits == 1000, "saturación")
	check(r.snapshot().guardianReady and r.snapshot().guardianId == "", "listo no registrado")


func _test_rifts() -> void:
	var r := Rift.new()
	check(r.snapshot().is_empty() and r.result().is_empty(), "vacío")
	check(not r.advance(0) and not r.register_spawn("x", "normal", false) and not r.abandon(0, "abandon"), "sin configurar")
	var c := context()
	var receipt: String = Activity.entry_quote(c).receiptId
	check(not r.configure(c, "wrong", 0) and not r.configure(c, receipt, -1)
		and not r.configure(c, receipt, Rules.MAX_SAFE - 899999), "entrada inválida")
	check(not r.configure(context("contract"), receipt, 0), "no contrato")
	check(r.snapshot().is_empty() and r.configure(c, receipt, 100), "configure atómica")
	check(not r.configure(c, receipt, 100), "configure repetida")
	check(not r.register_spawn("guardian", "jefe", true) and not r.register_spawn("x", "jefe", false), "jefe temprano")
	check(not r.register_spawn("x", "fake", false) and not r.register_spawn("bad id", "normal", false), "spawn inválido")
	check(not r.register_spawn("a".repeat(65), "normal", false), "ID largo")
	check(r.register_spawn("survivor", "normal", false), "mob superviviente")
	check(not r.register_spawn("survivor", "élite", false), "duplicado activo")
	var untouched: Dictionary = r.snapshot()
	check(not r.advance(99) and not r.advance(Rules.MAX_SAFE + 1), "reloj inválido")
	check(not r.record_defeat("missing", 999) and not r.record_defeat("survivor", 99), "baja inválida")
	check(r.snapshot() == untouched, "rechazo no avanza reloj")
	check(r.advance(1000000) and r.snapshot().remainingMs == 0 and r.snapshot().state == "active", "normal sin tiempo límite")
	fill_to_guardian(r, 1000001)
	check(not r.register_spawn("new", "normal", false), "no mobs tras progreso")
	check(not r.register_spawn("guardian", "élite", true), "guardían no jefe")
	check(r.register_spawn("guardian", "jefe", true), "guardían real")
	check(not r.register_spawn("guardian2", "jefe", true), "único guardián")
	check(not r.record_defeat("elite/0", 1000002), "duplicado derrotado")
	check(r.record_defeat("guardian", 1000002) and r.snapshot().state == "won", "victoria con mobs vivos")
	var terminal: Dictionary = r.snapshot()
	var result: Dictionary = r.result()
	check(result.won and not result.inTime and result.source == "fisura" and result.tier == 0 and result.reason == "guardian", "resultado normal")
	check(result.receiptId == "activity-result/player/run_01" and r.result() == result, "recibo repetible")
	result.context.cls = "changed"
	terminal.registered[0].defeated = true
	terminal.context.level = -1
	check(r.result().context.cls == "guerrero" and not r.snapshot().registered[0].defeated and r.snapshot().context.level == 1, "copia terminal")
	check(not r.advance(1000003) and not r.record_defeat("survivor", 1000003) and not r.abandon(1000003, "abandon"), "terminal inmutable")
	for elapsed in [899999, 900000, 900001]:
		var ex := new_rift("extreme_rift", 200)
		fill_to_guardian(ex, 200)
		check(ex.register_spawn("guardian", "jefe", true), "guardián extremo")
		check(ex.advance(200 + 899998) and ex.snapshot().remainingMs == 2, "deadline previo")
		check(ex.record_defeat("guardian", 200 + elapsed) == (elapsed < 900000), "frontera exacta")
		var out: Dictionary = ex.result()
		check(out.won == (elapsed < 900000) and out.inTime == out.won and out.reason == ("guardian" if out.won else "timeout"), "resultado extremo")
		check(ex.snapshot().registered[-1].defeated == out.won and out.elapsedMs == elapsed, "sin baja en timeout")
		check(ex.result() == out and not ex.advance(200 + elapsed + 1), "terminal estable")
	var timer := new_rift("extreme_rift")
	check(timer.register_spawn("mob", "normal", false), "mob")
	check(timer.advance(900100) and timer.result().reason == "timeout" and timer.snapshot().progressUnits == 0, "timeout por advance")
	var defeat := new_rift("extreme_rift")
	check(defeat.register_spawn("mob", "normal", false), "mob para deadline")
	check(not defeat.record_defeat("mob", 900100) and defeat.result().reason == "timeout"
		and not defeat.snapshot().registered[0].defeated and defeat.snapshot().progressUnits == 0, "deadline no cuenta baja común")
	for reason in ["abandon", "player_defeated"]:
		var ex := new_rift("extreme_rift")
		check(not ex.abandon(101, "invalid") and not ex.abandon(99, reason), "abandono inválido")
		check(ex.abandon(101, reason) and not ex.result().won and ex.result().reason == reason and not ex.result().inTime, "abandono")
		ex = new_rift("extreme_rift")
		check(ex.abandon(900100, reason) and ex.result().reason == "timeout", "timeout prevalece")
	var cap := new_rift()
	for i in range(64):
		check(cap.register_spawn("m%d" % i, "normal", false), "cap vivo")
	check(not cap.register_spawn("over", "normal", false), "65 vivos rechazado")
	check(cap.record_defeat("m0", 100) and cap.register_spawn("new", "normal", false), "espacio liberado")
	check(not cap.register_spawn("m0", "normal", false), "ID muerto no reutilizable")
	for i in range(1, 40):
		check(cap.record_defeat("m%d" % i, 100), "bajas por oleada")
	check(cap.snapshot().guardianReady and not cap.register_spawn("over", "normal", false), "cap progreso")
	check(cap.record_defeat("m40", 100) and cap.snapshot().progressUnits == 1000, "mob vivo post objetivo")
	check(cap.register_spawn("guardian", "jefe", true), "guardián después de oleadas")
	var boundary := new_rift("extreme_rift", Rules.MAX_SAFE - 900000)
	check(boundary.advance(Rules.MAX_SAFE) and boundary.result().elapsedMs == 900000, "reloj extremo safe int")


func event(id: String, archetype: String = "normal", activity_id: String = "crypt") -> Dictionary:
	return {"id": id, "archetype": archetype, "activityId": activity_id, "level": 70, "elite": archetype == "élite"}


func matching_event(o: Dictionary, id: String) -> Dictionary:
	return event(id, o.target if o.kind != "activity" else "normal", o.target if o.kind == "activity" else "arena")


func _test_board() -> void:
	var b := Board.new()
	check(b.snapshot().is_empty() and not b.accept("x") and not b.record_defeat(event("x")), "board vacío")
	check(not b.configure(-1, "board", 70) and b.configure(713, "board", 70), "configure inválida y válida")
	check(not b.configure(713, "board2", 70), "configure una vez")
	var offers: Array = b.snapshot().offers
	var first: Dictionary = offers[0]
	check(b.record_defeat(matching_event(first, "before")), "evento antes de aceptar")
	check(b.accept(first.id) and not b.accept(first.id) and not b.accept("unknown"), "aceptar una vez")
	check(b.snapshot().active[0].progress == 0 and not b.record_defeat(matching_event(first, "before")), "no retroactivo")
	var bad := event("wrong")
	bad.elite = true
	var snap: Dictionary = b.snapshot()
	check(not b.record_defeat(bad) and b.snapshot() == snap, "elite incoherente sin mutación")
	for pair in [["id", ""], ["id", "a".repeat(129)], ["archetype", "other"], ["activityId", "unknown"], ["level", 71], ["level", 0.0], ["level", NAN], ["elite", 1]]:
		bad = event("wrong")
		bad[pair[0]] = pair[1]
		check(not b.record_defeat(bad) and b.snapshot() == snap, "evento inválido " + pair[0])
	bad = event("wrong")
	bad["extra"] = 1
	check(not b.record_defeat(bad), "evento campos extra")
	check(b.quote_claim(first.id).is_empty() and not b.mark_claimed(first.id, "fake"), "no cobrar incompleto")
	# Aceptar todos los templates disponibles; oráculo de matching independiente.
	for i in range(1, 5):
		check(b.accept(offers[i].id), "aceptar oferta")
	var progress: Array[int] = [0, 0, 0, 0, 0]
	for i in range(5):
		for j in range(int(offers[i].goal) + 2):
			var e := matching_event(offers[i], "run/%d/%d" % [i, j])
			check(b.record_defeat(e) and not b.record_defeat(e), "evento único")
			for k in range(5):
				var o: Dictionary = offers[k]
				var matches: bool = (o.kind == "archetype" and o.target == e.archetype) or (o.kind == "elite" and e.elite) or (o.kind == "activity" and o.target == e.activityId)
				if matches:
					progress[k] = mini(o.goal, progress[k] + 1)
				check(b.snapshot().active[k].progress == progress[k], "matching/cap")
	for o in offers:
		var quote: Dictionary = b.quote_claim(o.id)
		check(quote.receiptId == "contract-result/" + o.id and quote.source == "contrato" and quote.rewardKind == o.rewardKind and quote.level == o.level, "quote reclamo")
		check(b.quote_claim(o.id) == quote and not b.mark_claimed(o.id, "wrong"), "reintento antes de aplicar premio")
		check(b.mark_claimed(o.id, quote.receiptId), "confirmar recibo")
		check(not b.mark_claimed(o.id, quote.receiptId) and b.quote_claim(o.id).is_empty() and not b.accept(o.id), "sin replay")
	check(b.snapshot().active.is_empty() and b.snapshot().claimed.size() == 5, "tablero terminado")
	var copied: Dictionary = b.snapshot()
	copied.offers[0].goal = 999
	copied.claimed.clear()
	copied.eventIds.clear()
	check(b.snapshot().claimed.size() == 5 and b.snapshot().offers == offers and b.snapshot().eventIds.size() > 0, "snapshot defensivo")


func _test_restore() -> void:
	var b := Board.new()
	check(b.configure(4294967295, "restored", 70), "board restore")
	var offers: Array = b.snapshot().offers
	var first: Dictionary = offers[0]
	var second: Dictionary = offers[1]
	check(b.accept(first.id) and b.accept(second.id), "aceptar")
	for i in range(first.goal):
		check(b.record_defeat(matching_event(first, "restore/%d" % i)), "progreso restore")
	var quote: Dictionary = b.quote_claim(first.id)
	check(b.mark_claimed(first.id, quote.receiptId), "claim antes de restore")
	check(b.record_defeat(matching_event(second, "restore/second")), "progreso activo parcial antes de restore")
	var good: Dictionary = b.snapshot()
	var parsed: Variant = JSON.parse_string(JSON.stringify(good, "", false, true))
	var fresh := Board.new()
	check(fresh.restore_state(parsed), "restore JSON integral")
	check(fresh.snapshot() == good and typeof(fresh.snapshot().seed) == TYPE_INT and typeof(fresh.snapshot().active[0].progress) == TYPE_INT, "normalización exacta")
	check(not fresh.restore_state(good) and not fresh.configure(0, "new", 1), "restore una vez")
	check(not fresh.accept(first.id) and not fresh.record_defeat(matching_event(first, "restore/0")), "anti replay tras restore")
	parsed.active[0].progress = -1
	parsed.eventIds.clear()
	check(fresh.snapshot() == good, "restore defensivo")
	for key in good:
		var bad: Dictionary = good.duplicate(true)
		bad.erase(key)
		_reject_restore(bad, good, "campo ausente " + key)
	for pair in [["seed", 4294967296], ["seed", NAN], ["level", INF], ["level", 1.5], ["level", true],
		["boardId", "other"], ["boardId", "x".repeat(49)], ["version", "other"], ["offers", []],
		["active", null], ["claimed", {}], ["eventIds", "bad"]]:
		var bad: Dictionary = good.duplicate(true)
		bad[pair[0]] = pair[1]
		_reject_restore(bad, good, "adulterado " + pair[0])
	var bad: Dictionary = good.duplicate(true)
	bad.active[0].progress = 1000
	_reject_restore(bad, good, "progreso excesivo")
	bad = good.duplicate(true)
	bad.active[0].progress = 0.5
	_reject_restore(bad, good, "progreso fraccionario")
	bad = good.duplicate(true)
	bad.active.append(bad.active[0].duplicate())
	_reject_restore(bad, good, "activo duplicado")
	bad = good.duplicate(true)
	bad.claimed.append(second.id)
	_reject_restore(bad, good, "disjunción")
	bad = good.duplicate(true)
	bad.claimed.append(first.id)
	_reject_restore(bad, good, "claimed duplicado")
	bad = good.duplicate(true)
	bad.claimed[0] = "unknown"
	_reject_restore(bad, good, "claimed desconocido")
	bad = good.duplicate(true)
	bad.eventIds.append(bad.eventIds[0])
	_reject_restore(bad, good, "evento duplicado")
	bad = good.duplicate(true)
	bad.eventIds.clear()
	_reject_restore(bad, good, "sin prueba cardinalidad")
	bad = good.duplicate(true)
	bad.eventIds.resize(4097)
	_reject_restore(bad, good, "límite eventos")
	bad = good.duplicate(true)
	bad.offers[0].goal += 1
	_reject_restore(bad, good, "oferta no canónica")
	bad = good.duplicate(true)
	bad["extra"] = true
	_reject_restore(bad, good, "extra")
	bad = good.duplicate(true)
	var cycle: Array = []
	cycle.append(cycle)
	bad.active[0].progress = cycle
	_reject_restore(bad, good, "entrada cíclica")
	cycle.clear()


func _reject_restore(bad: Dictionary, good: Dictionary, label: String) -> void:
	var b := Board.new()
	check(not b.restore_state(bad) and b.snapshot().is_empty(), "reject restore " + label)
	check(b.restore_state(good) and b.snapshot() == good, "retry restore " + label)


func _test_event_cap() -> void:
	var b := Board.new()
	check(b.configure(0, "cap", 1), "board límite")
	for i in range(4096):
		check(b.record_defeat(event("cap/%d" % i)), "guardar recibo aunque no hay activos")
	var before: Dictionary = b.snapshot()
	check(before.eventIds.size() == 4096 and not b.record_defeat(event("over")) and not b.record_defeat(event("cap/0")), "cap falla cerrada")
	check(b.snapshot() == before, "cap sin mutación")
	var restored := Board.new()
	check(restored.restore_state(before) and not restored.record_defeat(event("over")), "cap tras restore")


func _test_core() -> void:
	if "--require-core" not in OS.get_cmdline_user_args():
		return
	var encounter: Script = load("res://balance/encounter.gd") if ResourceLoader.exists("res://balance/encounter.gd") else null
	var loot: Script = load("res://loot/api.gd") if ResourceLoader.exists("res://loot/api.gd") else null
	core_check(encounter != null and loot != null, "core disponible")
	if encounter == null or loot == null:
		return
	for level in [1, 70]:
		for difficulty in range(24):
			for archetype in Rules.ARCHETYPES:
				var profile: Dictionary = encounter.enemy(level, difficulty, archetype)
				core_check(not profile.is_empty() and profile.archetype == archetype and profile.level == level and profile.difficultyIndex == difficulty, "perfil real")
	for cls in Rules.CLASSES:
		for type in ["contract", "rift", "extreme_rift"]:
			for level in [1, 70]:
				for difficulty in range(24):
					var c := context(type)
					c.cls = cls
					c.level = level
					c.difficultyIndex = difficulty
					c.unlockedTorment = 20 if level == 70 else 0
					var q := Activity.entry_quote(c)
					if q.is_empty():
						continue
					var meta := Activity.get_type(type)
					var lc := {"encounterId": c.runId, "rewardId": "activity-result/" + c.runId,
						"source": meta.source, "encounterLevel": level, "difficultyIndex": difficulty, "cls": cls,
						"playerLevel": level, "unlockedTorment": c.unlockedTorment, "highestRift": c.highestRift}
					# Solo comprobar dominio; no generar loot ni premio.
					core_check(not loot.rarity_probabilities(lc).is_empty(), "contexto Loot real")


func core_check(ok: bool, label: String) -> void:
	core_checks += 1
	check(ok, label)
