extends RefCounted
const Catalog = preload("res://scripts/abilities/catalog.gd")
var character_class: String = "guerrero"
var resource: float = 100.0
var maximum: float = 100.0
var _cooldowns: Dictionary = {}
var _serial: int = 0
var _casting: bool = false

func remaining(id: String) -> float:
	return _cooldowns.get(id, 0.0)

func tick(delta: float) -> void:
	if not is_finite(delta) or delta < 0.0:
		return
	resource = clampf(resource + 12.0 * delta, 0.0, maximum)
	for key in _cooldowns.keys():
		var duration := maxf(0.0, remaining(key) - delta)
		if duration <= 0.000001:
			_cooldowns.erase(key)
		else:
			_cooldowns[key] = duration

func cast(id: String, execute: Callable) -> bool:
	var skill := Catalog.get_skill(id)
	if _casting or skill.is_empty() or skill.cls != character_class or not execute.is_valid():
		return false
	if resource < skill.cost or remaining(id) > 0.0:
		return false
	_casting = true
	# Executor must be synchronous and return false without side effects on rejection.
	var next_id := _serial + 1
	var accepted: Variant = execute.call(skill, next_id)
	if accepted == true:
		resource -= skill.cost
		_cooldowns[id] = skill.cooldown
		_serial = next_id
	_casting = false
	return accepted == true
