extends RefCounted

const GemsPath := "res://loot/gems_api.gd"
const Bridge = preload("res://scripts/integration/loot_bridge.gd")
var _api: Script
var _equipment_stats

func enable(equipment_stats) -> bool:
	if not equipment_stats.ready() or not ResourceLoader.exists(GemsPath):
		return false
	var candidate = load(GemsPath)
	if not candidate is Script:
		return false
	for method in ["socketed_item", "verify_socketed", "contributions", "workshop", "transact", "gem_healing"]:
		if not _has_method(candidate, method):
			return false
	_api = candidate
	_equipment_stats = equipment_stats
	return true

# Godot Script.has_method sees direct methods; #37 inherits its public API.
static func _has_method(candidate: Script, method: String) -> bool:
	var current := candidate
	while current != null:
		if current.has_method(method):
			return true
		current = current.get_base_script()
	return false

func ready() -> bool:
	return _api != null

# The inventory remains canonical originals; a future workshop owns the wrappers.
# This preview does not commit a wallet, insert a gem, or modify gameplay.
func wrap_equipment(equipment: Dictionary) -> Dictionary:
	if not ready():
		return {}
	var wrapped := {}
	for slot in equipment:
		if slot not in Bridge.SLOTS or not equipment[slot] is Dictionary:
			return {}
		var item: Dictionary = _api.socketed_item(equipment[slot])
		if item.is_empty() or item.original.slot != slot:
			return {}
		wrapped[slot] = item
	return wrapped

func evaluate(cls: String, state: Dictionary, wrapped: Dictionary, conditions: Dictionary = {}, patches: Dictionary = {}, paragon: Dictionary = {}, resonance_sources: Array = [], atlas_sources: Array = []) -> Dictionary:
	if not ready() or not state.get("level") is int:
		return {}
	var originals := {}
	var ordered: Array = []
	for slot in wrapped:
		if slot not in Bridge.SLOTS:
			return {}
		var item: Dictionary = _api.verify_socketed(wrapped[slot])
		if item.is_empty() or item.original.slot != slot:
			return {}
		originals[slot] = item.original
		ordered.append(item)
	var gems: Dictionary = _api.contributions(ordered, cls, state.level, conditions)
	if gems.is_empty():
		return {}
	var result: Dictionary = _equipment_stats.evaluate(cls, state, originals, gems.contributions, patches, paragon,resonance_sources,atlas_sources)
	if result.is_empty():
		return {}
	result["mode"] = "balance_gems_preview"
	result["gemEffects"] = gems.effects.duplicate(true)
	result["gemContributions"] = gems.contributions.duplicate(true)
	result["healPerProc"] = gems.healPerProc
	result["legendaryCount"] = gems.legendaryCount
	return result
