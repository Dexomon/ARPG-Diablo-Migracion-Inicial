extends Node

signal changed(current: int, maximum: int)
signal defeated

var maximum: int = 100
var current: int = 100
var invulnerable: bool = false

func setup(value: int) -> void:
	maximum = maxi(1, value)
	current = maximum
	invulnerable = false
	changed.emit(current, maximum)

func damage(amount: int) -> bool:
	if amount <= 0 or current <= 0 or invulnerable:
		return false
	current = maxi(0, current - amount)
	changed.emit(current, maximum)
	if current == 0:
		defeated.emit()
	return true

func heal(amount: int) -> bool:
	if amount <= 0 or current <= 0 or current == maximum:
		return false
	current = mini(maximum, current + amount)
	changed.emit(current, maximum)
	return true

func alive() -> bool:
	return current > 0
