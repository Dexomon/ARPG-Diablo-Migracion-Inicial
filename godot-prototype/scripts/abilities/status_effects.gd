extends RefCounted
# Session-local effects, independent of Godot physics and Balance.
var _effects: Dictionary = {}

func add_guard(duration: float = 2.0) -> bool:
	if not is_finite(duration) or duration <= 0.0:
		return false
	# Reapplication refreshes to the longest remaining duration, never stacks.
	_effects["guard"] = maxf(duration, remaining("guard"))
	return true

func remaining(id: String) -> float:
	return _effects.get(id, 0.0)

func tick(delta: float) -> void:
	if not is_finite(delta) or delta < 0.0:
		return
	for id in _effects.keys():
		var time := maxf(0.0, remaining(id) - delta)
		if time <= 0.000001:
			_effects.erase(id)
		else:
			_effects[id] = time

func mitigate_demo(amount: int) -> int:
	if amount <= 0:
		return 0
	return maxi(1, ceili(amount * 0.5)) if remaining("guard") > 0 else amount

func clear() -> void:
	_effects.clear()
