extends RefCounted
signal changed
signal completed(quest_id: String)
const Catalog = preload("res://scripts/quests/catalog.gd")
var _progress: Dictionary = {}
var _seen: Dictionary = {}

func start(id: String) -> bool:
	if _progress.has(id):
		return false
	var spec := Catalog.get_quest(id)
	if spec.is_empty():
		return false
	_progress[id] = {"index":0,"count":0,"completed":false}
	changed.emit()
	return true

func snapshot(id: String) -> Dictionary:
	var progress: Dictionary = _progress.get(id,{})
	return progress.duplicate(true)

func record(event_id: String, kind: String, target: String) -> int:
	if event_id.is_empty() or _seen.has(event_id):
		return 0
	_seen[event_id] = true
	var updated := 0
	for id in _progress.keys():
		var p: Dictionary = _progress[id]
		if p.completed:
			continue
		var spec := Catalog.get_quest(id)
		var objective: Dictionary = spec.objectives[p.index]
		if objective.event != kind or objective.target != target:
			continue
		p.count += 1
		if p.count >= objective.count:
			p.index += 1
			p.count = 0
			if p.index >= spec.objectives.size():
				p.completed = true
				completed.emit(id)
		updated += 1
	if updated > 0:
		changed.emit()
	return updated

func description(id: String) -> String:
	var p := snapshot(id)
	var spec := Catalog.get_quest(id)
	if p.is_empty() or spec.is_empty():
		return ""
	if p.completed:
		return spec.title + " — Completada"
	var objective: Dictionary = spec.objectives[p.index]
	return "%s\n%s (%d/%d)" % [spec.title, objective.label, p.count, objective.count]
