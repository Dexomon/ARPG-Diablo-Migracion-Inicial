extends RefCounted
## Detached Balance/Loot comparison. No scene, profile, player RNG or mutable inventory.
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Battle = preload("res://scripts/integration/combat_bridge.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Loadout = preload("res://scripts/skill_core/skill_loadout.gd")
const Rules = preload("res://scripts/skill_core/skill_rules.gd")
const Spec = preload("res://scripts/skill_execution_core/execution_spec.gd")
const ResourcePool = preload("res://scripts/abilities/controller.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const BalanceBridge = preload("res://scripts/progression/balance_bridge.gd")
const LEVELS := [10, 35, 70]
const SEED := 125
const LIMIT := 256

var _loot := Loot.new()
var _equipment := Equipment.new()
var _battle := Battle.new()
var _ready := false
var _encounters: Script
var _combat: Script
var _main_stats: Dictionary

func enable() -> bool:
	_ready = _loot.enable() and _equipment.enable(_loot) and _battle.enable()
	if not _ready: return false
	_encounters = load(Battle.ENCOUNTER_PATH)
	_combat = load(Battle.COMBAT_PATH)
	var character: Script = load(BalanceBridge.CharacterPath)
	_main_stats = character.get_script_constant_map().get("MAIN", {})
	_ready = _encounters.has_method("ttk") and not _main_stats.is_empty()
	return _ready

# First compatible drop per slot, plus the next legal weapon, regardless of power.
func _draw(cls: String, level: int) -> Dictionary:
	var context := {"cls":cls, "encounterId":"c125/%s/%d" % [cls, level],
		"rewardId":"equipo", "source":"normal", "difficultyIndex":0,
		"playerLevel":level, "encounterLevel":level}
	var gear := {}
	var spare := {}
	for ordinal in LIMIT:
		var item := _loot.generate(context, SEED, ordinal)
		if item.is_empty(): return {}
		if not _loot.can_equip(item, cls, level): continue
		if not gear.has(item.slot):
			gear[item.slot] = item
		elif item.slot == "arma" and spare.is_empty():
			spare = item
		if gear.size() == Loot.SLOTS.size() and not spare.is_empty():
			return {"gear":gear, "spare":spare}
	return {}

func _build(cls: String, level: int) -> Dictionary:
	var actor := {"characterId":"c125/"+cls, "cls":cls, "level":level}
	var bar := Loadout.empty(actor.characterId, cls)
	var slot := 2 if cls in ["asesino", "monje"] else 0
	var id: String = bar.slots[slot]
	var skill := Catalog.get_skill(id)
	if skill.is_empty(): return {}
	var variants := [0, 3, 4] if skill.type == "aoe" else [0, 1, 2]
	var index: int = variants[LEVELS.find(level)]
	bar = Loadout.select_rune(bar, id, index, actor)
	var plan := Spec.compose(id, index)
	if bar.is_empty() or plan.is_empty() or not Spec.supports(skill, plan.rune): return {}
	if plan.kind not in ["aoe", "proj", "fan"] or not plan.legacyParams.has("m"): return {}
	return {"actor":actor, "bar":bar, "slot":slot, "plan":plan}

func _measure(build: Dictionary, gear: Dictionary, target: Dictionary) -> Dictionary:
	var level: int = build.actor.level
	var sheet := _equipment.evaluate(build.actor.cls, {"level":level, "paragonRank":0}, gear)
	if sheet.is_empty() or sheet.equipmentCount != Loot.SLOTS.size(): return {}
	var s: Dictionary = sheet.effective
	var pool := ResourcePool.new()
	pool.character_class = build.actor.cls
	pool.configure_stats(s)
	var quote := Rules.quote_cast(build.bar, build.slot, build.actor, {
		"resource":pool.resource, "cooldownRemaining":0.0,
		"costReduction":s.resourceCost, "cooldownReduction":s.cooldown})
	if not quote.allowed or quote.runeIndex != build.plan.rune.index: return {}
	var basic := _battle.attack_profile(s)
	var coefficient: float = build.plan.legacyParams.m
	# A single non-critical contact and a critical contact, without consuming player RNG.
	var normal := _battle.outgoing_coefficient(s, coefficient, 0.999999)
	var critical := _battle.outgoing_coefficient(s, coefficient, 0.0)
	if basic.is_empty() or normal.is_empty() or critical.is_empty(): return {}
	if normal.critical or not critical.critical: return {}
	var metrics := s.duplicate()
	metrics.dps = basic.dps
	metrics.ttk = _encounters.ttk(target.health, basic.dps)
	for kind in ["physical", "elemental"]:
		var args := {"level":level, "health":s.health, "armor":s.armor, "resistance":s.resistance,
			"block":s.block, "dodge":s.dodge, "reduction":s.reduction}
		args[kind] = target.damage
		var loss: Dictionary = _combat.defense(args)
		if loss.is_empty(): return {}
		metrics[kind+"Ehp"] = loss.effectiveHealth
		metrics[kind+"Loss"] = loss.expectedLoss
	metrics.coefficient = coefficient
	metrics.normalHit = normal.damage
	metrics.criticalHit = critical.damage
	metrics.cost = quote.cost
	metrics.cooldownSeconds = quote.cooldownSeconds
	pool.resource -= quote.cost
	metrics.resourceLeft = pool.resource
	pool.tick(1.0)
	metrics.recovery1s = pool.resource
	for value in metrics.values():
		if not (value is int or value is float) or not is_finite(value) or value < 0: return {}
	return metrics

static func differences(baseline: Dictionary, candidate: Dictionary) -> Dictionary:
	if baseline.size() != candidate.size(): return {}
	var delta := {}
	for key in baseline:
		for n in [baseline[key], candidate.get(key)]:
			if not (n is int or n is float) or not is_finite(n) or n < 0: return {}
		delta[key] = candidate[key] - baseline[key]
		if not is_finite(delta[key]): return {}
	return delta

func sample(cls: String, level: Variant) -> Dictionary:
	if not _ready or cls not in Classes.IDS or not _main_stats.has(cls) or not level is int or level not in LEVELS: return {}
	var build := _build(cls, level)
	var draw := _draw(cls, level)
	var target := _battle.encounter(level, 0, "élite")
	if build.is_empty() or draw.is_empty() or target.is_empty(): return {}
	var ordinals := {}
	var equipped := {}
	for slot in Loot.SLOTS:
		equipped[slot] = draw.gear[slot]
		ordinals[slot] = equipped[slot].origin.ordinal
	var before := _measure(build, equipped, target)
	var alternate := equipped.duplicate()
	alternate.arma = draw.spare
	var after := _measure(build, alternate, target)
	var delta := differences(before, after)
	if delta.is_empty(): return {}
	var plan: Dictionary = build.plan
	return {"cls":cls, "level":level, "main":_main_stats[cls],
		"resource":Catalog.resource(cls).name, "skillId":plan.skill.id, "skill":plan.skill.name,
		"runeIndex":plan.rune.index, "rune":plan.rune.name, "ordinals":ordinals,
		"spareOrdinal":draw.spare.origin.ordinal, "weapon":equipped.arma.baseId,
		"spare":draw.spare.baseId, "before":before, "after":after, "delta":delta}

func matrix() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for level in LEVELS:
		for cls in Classes.IDS:
			var row := sample(cls, level)
			if row.is_empty(): return []
			result.append(row)
	return result
