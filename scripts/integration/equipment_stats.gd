extends RefCounted

const Bridge = preload("res://scripts/integration/loot_bridge.gd")
const AtlasEffects=preload("res://scripts/integration/atlas_effects.gd")
const BalanceBridge = preload("res://scripts/progression/balance_bridge.gd")
const Stats = preload("res://scripts/progression/stats.gd")
const POWER_PATH := "res://balance/power.gd"
const ARMOR := ["casco", "pecho", "guantes", "botas"]
var _loot
var _balance = BalanceBridge.new()
var _power: Script
var _stats

func enable(loot_bridge) -> bool:
	if not loot_bridge.ready() or not ResourceLoader.exists(POWER_PATH) or not _balance.enable():
		return false
	var candidate = load(POWER_PATH)
	if not candidate is Script or not candidate.has_method("base_stats"):
		return false
	_loot = loot_bridge
	_power = candidate
	_stats = Stats.new(_balance.evaluate)
	return true

func required(phase: String, index: int) -> float:
	return _balance.required(phase, index)

func ready() -> bool:
	return _power != null and _stats != null

# Only validated originals; trusted workshop patches replace, never add to, original affixes.
# Keep exactly one source for each base value and each affix.
func evaluate(cls: String, state: Dictionary, equipment: Dictionary, gem_sources: Array = [], patches: Dictionary = {}, paragon: Dictionary = {}, resonance_sources: Array = [], atlas_sources: Array = []) -> Dictionary:
	if not ready() or not state.get("level") is int:
		return {}
	var level: int = state.level
	var ids := {}
	var mods: Array = []
	var aps: float = 1.0
	if equipment.has("arma"):
		var weapon: Variant = equipment.arma
		if not _loot.valid(weapon) or weapon.slot != "arma":
			return {}
		aps = float(weapon.baseAPS)
	for slot in equipment:
		var piece: Variant = equipment[slot]
		if slot not in Bridge.SLOTS or not _loot.valid(piece) or piece.slot != slot or ids.has(piece.id) or not _loot.can_equip(piece, cls, level):
			return {}
		ids[piece.id] = true
		var base: Dictionary = _power.base_stats(slot, piece.ilvl, aps)
		if base.is_empty():
			return {}
		if slot == "arma":
			mods.append({"id":"arma/%s/weapon" % piece.id,"category":"arma","source":piece.id,"stat":"weapon","value":base.weapon})
		elif slot in ARMOR:
			for stat in ["health","armor","resistance"]:
				mods.append({"id":"base-pieza/%s/%s" % [piece.id,stat],"category":"base-pieza","source":piece.id,"stat":stat,"value":base[stat]})
		var affixes: Array = piece.affixes
		if patches.has(piece.id):
			var patch: Variant = patches[piece.id]
			if not patch is Dictionary or patch.get("originalId") != piece.id or not patch.get("affixes") is Array or not patch.get("starContributions") is Array:
				return {}
			var expected: Array = piece.affixes.map(func(a): return a.id)
			if patch.get("replaceAffixIds") != expected or patch.affixes.size() != expected.size():
				return {}
			affixes = patch.affixes
			for star in patch.starContributions:
				if not star is Dictionary or star.get("id") != "estrella/" + piece.id or star.get("source") != piece.id or star.get("category") != "estrella":
					return {}
				mods.append(star.duplicate(true))
		for affix in affixes:
			if not affix is Dictionary or affix.get("category") != "afijo" or affix.get("source") != piece.id or not affix.get("stat") is String or affix.get("id") != piece.id + "/" + affix.stat or not affix.has("value"):
				return {}
			mods.append({"id":affix.id,"category":affix.category,"source":affix.source,"stat":affix.stat,"value":affix.value})
	for item_id in patches:
		if not ids.has(item_id):
			return {}
	# Only the trusted GemBridge may supply verified gem sources. Recheck their
	# boundary shape and ownership; the evaluator rejects duplicate source IDs.
	for source in gem_sources:
		if not source is Dictionary or not source.get("id") is String or not source.id.begins_with("gema/") or source.get("category") != "gema" or not ids.has(source.get("source")):
			return {}
		if source.get("stat") == "healPerProc":
			return {}
		mods.append(source.duplicate(true))
	# ResonanceBridge returns the final joint resolver output only.
	for source in resonance_sources:
		if not source is Dictionary or not source.get("id") is String or not source.get("category") in ["poder","set","cubo"] or not source.id.begins_with(source.category+"/"):
			return {}
		if source.category == "poder" and not ids.has(source.id.trim_prefix("poder/")):
			return {}
		mods.append(source.duplicate(true))
	# Validate canonical amount and one modifier per node.
	var atlas_seen: Dictionary={}
	for source in atlas_sources:
		if not AtlasEffects.valid_source(source) or atlas_seen.has(source.source): return {}
		atlas_seen[source.source]=true
		var modifier: Dictionary=source.duplicate(true)
		modifier.erase("choice")
		mods.append(modifier)
	var result: Dictionary = _stats.evaluate(cls, state, mods, paragon, aps)
	if result.is_empty():
		return {}
	result["mode"] = "balance_equipped"
	result["equipmentCount"] = equipment.size()
	result["atlasContributions"] = atlas_sources.duplicate(true)
	result["contributions"] = mods.duplicate(true)
	return result
