extends RefCounted

const Reference = preload("res://scripts/progression/reference.gd")
const Data = preload("res://scripts/progression/reference_data.gd")
const BRANCHES = ["ofensiva", "defensiva", "utilidad", "dominio"]
const MAX_SAFE := 9007199254740991

var _evaluator: Callable

# Optional adapter to Balance 002A. No preload of a sibling branch.
func _init(evaluator: Callable = Callable()) -> void:
	_evaluator = evaluator

# External contributions must already be validated at their own boundary.
# Reference mode refuses them rather than silently ignoring gear/passives.
func evaluate(character_class: String, state: Dictionary, modifiers: Array = [],
		paragon: Dictionary = {}, base_aps: float = 1.0) -> Dictionary:
	if not Data.GROUP_BY_CLASS.has(character_class):
		return {}
	var level: Variant = state.get("level")
	var rank: Variant = state.get("paragonRank")
	if not level is int or level < 1 or level > 70 or not rank is int or rank < 0 or rank > MAX_SAFE:
		return {}
	if level < 70 and rank != 0:
		return {}
	var assigned: int = 0
	for branch in paragon:
		var points: Variant = paragon[branch]
		if branch not in BRANCHES or not points is int or points < 0 or points > rank - assigned:
			return {}
		assigned += points
	if not is_finite(base_aps) or base_aps < 0.5 or base_aps > 3.0:
		return {}
	if _evaluator.is_valid():
		var result: Variant = _evaluator.call(character_class, level, modifiers.duplicate(true), paragon.duplicate(true), base_aps)
		if not result is Dictionary or not result.get("raw") is Dictionary or not result.get("effective") is Dictionary:
			return {}
		for stat in Data.COLUMNS:
			var value: Variant = result.effective.get(stat)
			if not (value is float or value is int) or not is_finite(value) or value < 0:
				return {}
		return {"mode": "balance", "raw": result.raw.duplicate(true), "effective": result.effective.duplicate(true)}
	if not modifiers.is_empty() or assigned != 0 or base_aps != 1.0:
		return {}
	return {"mode": "reference_ungeared", "effective": Reference.baseline(character_class, level)}
