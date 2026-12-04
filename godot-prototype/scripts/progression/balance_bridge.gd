extends RefCounted

const Reference = preload("res://scripts/progression/reference.gd")
const CurvesPath := "res://balance/curves.gd"
const CharacterPath := "res://balance/character.gd"
var _curves: Script
var _character: Script

# Explicit opt-in: separate PRs can run without each other.
func enable() -> bool:
	if not ResourceLoader.exists(CurvesPath) or not ResourceLoader.exists(CharacterPath):
		return false
	var curves = load(CurvesPath)
	var character = load(CharacterPath)
	if not curves is Script or not character is Script or not curves.has_method("level_xp") or not curves.has_method("paragon_xp") or not character.has_method("evaluate"):
		return false
	_curves = curves
	_character = character
	return true

func required(phase: String, index: int) -> float:
	if _curves == null:
		return Reference.required(phase, index)
	match phase:
		"level": return _curves.level_xp(index)
		"paragon": return _curves.paragon_xp(index)
	return NAN

func evaluate(character_class: String, level: int, modifiers: Array, paragon: Dictionary, base_aps: float) -> Dictionary:
	if _character == null:
		return {}
	return _character.evaluate(character_class, level, modifiers, paragon, base_aps)
