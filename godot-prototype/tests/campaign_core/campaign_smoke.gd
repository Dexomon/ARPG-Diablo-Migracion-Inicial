extends SceneTree
const Cat = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Progress = preload("res://scripts/campaign_core/campaign_progress.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
var checks := 0
var failed := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)
func zone(obj: Dictionary) -> String:
	if obj.kind in ["talk", "interact"]: return Cat.npc(obj.targetId).zoneId
	if obj.id.ends_with("-boss"): return "l" + str(obj.act)
	if obj.targetId == "élite": return "f" + str(obj.act)
	return obj.targetId
func _initialize() -> void:
	check(Cat.list_acts().size() == 5 and Cat.act(-1).is_empty() and Cat.act(5).is_empty(), "acts")
	var rows := Cat.all_objectives()
	check(rows.size() == 41, "all objectives")
	var state := Progress.empty("hero")
	var authority := {"characterId": "hero", "activeCharacterId": "hero", "events": {}}
	check(Progress.validate(state, authority) and Progress.empty("../bad?").is_empty(), "empty")
	var out_of_order := {"id": "early", "kind": "talk", "targetId": "tablon", "count": 1}
	authority.events["early"] = {"event": out_of_order, "objectiveId": "camp-0-brief", "zoneId": "i2"}
	check(Progress.apply(state, out_of_order, authority).is_empty(), "prerequisite order")
	authority.events.erase("early")
	var ids := {}
	for obj in rows:
		check(not ids.has(obj.id), "unique id")
		for req in obj.prerequisites: check(ids.has(req), "DAG prerequisite")
		ids[obj.id] = true
		check(not World.get_zone(zone(obj)).is_empty(), "real zone")
		if obj.kind in ["talk", "interact"]: check(not Cat.npc(obj.targetId).is_empty(), "real npc")
		if obj.id.ends_with("-boss"): check(not Creatures.get_creature(obj.targetId).is_empty(), "real boss")
		check(Progress.available(state) == [obj.id], "ordered available")
		if obj.count > 1:
			var partial := {"id": "part-" + obj.id, "kind": obj.kind, "targetId": obj.targetId, "count": 1}
			authority.events[partial.id] = {"event": partial.duplicate(true), "objectiveId": obj.id, "zoneId": zone(obj)}
			state = Progress.apply(state, partial, authority)
			check(not state.is_empty() and state.progress[obj.id] == 1 and Progress.available(state) == [obj.id], "partial")
		var e := {"id": "ev-" + str(state.revision), "kind": obj.kind, "targetId": obj.targetId, "count": obj.count - state.progress.get(obj.id, 0)}
		check(Progress.apply(state, e, authority).is_empty(), "unverified event")
		authority.events[e.id] = {"event": e.duplicate(true), "objectiveId": obj.id, "zoneId": zone(obj)}
		var wrong := authority.duplicate(true)
		wrong.events[e.id].zoneId = "bad"
		check(Progress.apply(state, e, wrong).is_empty(), "invalid zone")
		wrong = authority.duplicate(true)
		wrong.activeCharacterId = "other"
		check(Progress.apply(state, e, wrong).is_empty(), "inactive actor")
		var bad := e.duplicate(true)
		bad.count = float(e.count)
		check(Progress.apply(state, bad, authority).is_empty(), "strict count")
		bad = e.duplicate(true)
		bad.targetId = "unknown"
		check(Progress.apply(state, bad, authority).is_empty(), "invalid target")
		var old := state.duplicate(true)
		var next := Progress.apply(state, e, authority)
		check(not next.is_empty(), "accepted " + obj.id)
		if next.is_empty(): quit(1); return
		check(state == old and Progress.validate(next, authority), "pure and restore")
		check(Progress.apply(next, e, authority) == next, "idempotence")
		var conflict := e.duplicate(true)
		conflict.count += 1
		check(Progress.apply(next, conflict, authority).is_empty(), "receipt conflict")
		var forged := next.duplicate(true)
		forged.progress[obj.id] += 1
		check(not Progress.validate(forged, authority), "forged progress")
		forged = next.duplicate(true)
		forged.receipts.append(e.duplicate(true))
		forged.revision += 1
		check(not Progress.validate(forged, authority), "replayed receipt")
		state = next
	check(Progress.available(state).is_empty(), "terminal")
	var copy := Cat.act(0)
	copy.objectives.clear()
	check(not Cat.act(0).objectives.is_empty(), "copy")
	check(Cat.npc("NPC-001").status == "candidate" and Cat.npc("NPC-009").is_empty(), "narrative distinction")
	for a in range(5):
		for step in ["brief", "report"]:
			var d := Cat.dialogue("camp-" + str(a) + "-" + step)
			check(not d.is_empty() and d.npcId == "tablon" and not d.lines[0].text.is_empty() and d.nextId == "", "dialogue")
	var oversized := state.duplicate(true)
	oversized.receipts.resize(513)
	check(not Progress.validate(oversized, authority), "cap")
	print("CAMPAIGN_CORE: ", checks, " checks; ", failed, " failures")
	quit(1 if failed else 0)
