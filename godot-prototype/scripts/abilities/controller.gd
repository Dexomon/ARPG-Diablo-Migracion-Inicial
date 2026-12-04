extends RefCounted
const Catalog = preload("res://scripts/abilities/catalog.gd")
var character_class: String = "guerrero"
var resource: float = 100.0
var maximum: float = 100.0
var _cooldowns: Dictionary = {}
var _serial: int = 0
var _casting: bool = false
var _generation := 1.0
var _cost_factor := 1.0
var _cooldown_factor := 1.0

func configure_stats(stats: Dictionary) -> void:
	_generation = 1.0 + clampf(float(stats.get("resourceGeneration",0.0)),0.0,100.0)
	_cost_factor = 1.0 - clampf(float(stats.get("resourceCost",0.0)),0.0,0.35)
	_cooldown_factor = 1.0 - clampf(float(stats.get("cooldown",0.0)),0.0,0.40)


func remaining(id: String) -> float:
	return _cooldowns.get(id, 0.0)

func tick(delta: float) -> void:
	if not is_finite(delta) or delta < 0.0:
		return
	resource = clampf(resource + 12.0 * _generation * delta, 0.0, maximum)
	for key in _cooldowns.keys():
		var duration := maxf(0.0, remaining(key) - delta)
		if duration <= 0.000001:
			_cooldowns.erase(key)
		else:
			_cooldowns[key] = duration

# Read-only quote for the HUD, shares the exact cost/cooldown used by cast.
func inspection(id: String) -> Dictionary:
	var skill := Catalog.get_skill(id)
	if skill.is_empty() or skill.cls != character_class: return {}
	var cost: float = skill.cost * _cost_factor
	var duration: float = skill.cooldown * _cooldown_factor
	var left := remaining(id)
	return {"id":id,"cost":cost,"cooldown":duration,"remaining":left,"ready":not _casting and left <= 0.0 and resource >= cost}

func cast(id: String, execute: Callable) -> bool:
	var skill := Catalog.get_skill(id)
	if _casting or skill.is_empty() or skill.cls != character_class or not execute.is_valid():
		return false
	var quote := inspection(id)
	if quote.is_empty() or not quote.ready: return false
	var cost: float = quote.cost
	var duration: float = quote.cooldown
	_casting = true
	# Executor must be synchronous and return false without side effects on rejection.
	var next_id := _serial + 1
	var accepted: Variant = execute.call(skill, next_id)
	if accepted == true:
		resource -= cost
		_cooldowns[id] = duration
		_serial = next_id
	_casting = false
	return accepted == true
