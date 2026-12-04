extends RefCounted
## Autoridad local de objetivos de una expedición. No emite recompensas.

const Validator := preload("dungeon_validator.gd")
var _layout: Dictionary = {}
var _run_id := ""
var _pending: Dictionary = {}
var _defeated: Array[String] = []
var _completed := false


func configure(layout: Dictionary, run_id: String) -> bool:
	# Instancia de un solo uso, incluso tras completar. Las configuraciones
	# fallidas son atómicas y admiten reintento antes de la primera válida.
	if not _layout.is_empty() or run_id.is_empty() or run_id.length() > 128:
		return false
	if run_id.strip_edges().is_empty() or run_id.to_utf16_buffer().size() > 256:
		return false
	if not Validator.validate(layout):
		return false
	_layout = layout.duplicate(true)
	_run_id = run_id
	for spawn in _layout.spawns:
		_pending[spawn.id] = true
	return true


func snapshot() -> Dictionary:
	if _layout.is_empty():
		return {}
	var pending: Array[String] = []
	# Orden estable idéntico al de spawns; derrotados en orden de recepción.
	for spawn in _layout.spawns:
		if _pending.has(spawn.id):
			pending.append(spawn.id)
	return {"runId": _run_id, "layout": _layout.duplicate(true),
		"pendingSpawnIds": pending, "defeatedSpawnIds": _defeated.duplicate(),
		"exitUnlocked": can_exit(), "completed": _completed}


func record_defeat(spawn_id: String) -> bool:
	if _layout.is_empty() or _completed or spawn_id.length() > 64 or not _pending.has(spawn_id):
		return false
	_pending.erase(spawn_id)
	_defeated.append(spawn_id)
	return true


func can_exit() -> bool:
	return not _layout.is_empty() and _pending.is_empty() and not _completed


func complete() -> bool:
	if not can_exit():
		return false
	_completed = true
	return true
