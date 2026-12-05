extends RefCounted
## Only calls the published Balance core; no approximation of its formulas.
const COMBAT_PATH := "res://balance/combat.gd"
const ENCOUNTER_PATH := "res://balance/encounter.gd"
const POWER_PATH := "res://balance/power.gd"
const SkillCatalog = preload("res://scripts/abilities/catalog.gd")
var _combat: Script
var _encounter: Script
var _power: Script

func enable() -> bool:
	for path in [COMBAT_PATH,ENCOUNTER_PATH,POWER_PATH]:
		if not ResourceLoader.exists(path): return false
	var c = load(COMBAT_PATH)
	var e = load(ENCOUNTER_PATH)
	var p = load(POWER_PATH)
	if not c is Script or not e is Script or not p is Script: return false
	if not c.has_method("attack") or not c.has_method("defense") or not e.has_method("enemy") or not e.has_method("reward") or not p.has_method("base_stats"): return false
	_combat = c
	_encounter = e
	_power = p
	return true

func ready() -> bool:
	return _combat != null

static func _number(v: Variant, low: float = 0.0, high: float = INF) -> bool:
	return (v is int or v is float) and is_finite(v) and v >= low and v <= high

func attack_profile(stats: Dictionary, skill: String = "") -> Dictionary:
	var coefficient := 1.0 if skill.is_empty() else SkillCatalog.attack_coefficient(skill)
	return _attack_coefficient(stats,coefficient,not skill.is_empty())

func _attack_coefficient(stats: Dictionary, coefficient: float, skill: bool) -> Dictionary:
	if not ready() or not _number(coefficient,.001,100): return {}
	if not _number(stats.get("attacksPerSecond"),.5,3): return {}
	for stat in ["weapon","flat","additive","critChance","critExtra","skillDamage"]:
		if not _number(stats.get(stat)): return {}
	# Bare hands are only a level-1 reference weapon, not a free scaling weapon.
	var weapon: float = stats.weapon
	if weapon == 0:
		weapon = _power.base_stats("arma",1,1.0).weapon
	# Character.evaluate has already added mainStat to additive.
	return _combat.attack({"weapon":weapon,"flat":stats.flat,"coefficient":coefficient,
		"mainStat":0.0,"additive":stats.additive,"special":1.0+stats.skillDamage if skill else 1.0,
		"critChance":stats.critChance,"critExtra":stats.critExtra,"attacksPerSecond":stats.attacksPerSecond,"hitsPerAttack":1})

func outgoing(stats: Dictionary, skill: String, sample: float) -> Dictionary:
	if not _number(sample,0.0,1.0) or sample == 1.0: return {}
	var profile := attack_profile(stats,skill)
	if profile.is_empty(): return {}
	var critical: bool = sample < stats.critChance
	var value: float = profile.critical if critical else profile.raw
	return {"damage":maxi(1,roundi(value)) if value > 0 else 0,"critical":critical}

func outgoing_coefficient(stats: Dictionary, coefficient: float, sample: float) -> Dictionary:
	if not _number(sample,0.0,1.0) or sample==1.0: return {}
	var profile:=_attack_coefficient(stats,coefficient,true)
	if profile.is_empty(): return {}
	var critical: bool=sample<stats.critChance
	var value: float=profile.critical if critical else profile.raw
	return {"damage":maxi(1,roundi(value)) if value>0 else 0,"critical":critical}

func incoming(stats: Dictionary, level: int, physical: float, elemental: float, dodge_sample: float, block_sample: float) -> Dictionary:
	if not ready() or not _number(dodge_sample,0,1) or dodge_sample == 1 or not _number(block_sample,0,1) or block_sample == 1: return {}
	for stat in ["armor","resistance","reduction","block","dodge","health"]:
		if not _number(stats.get(stat)): return {}
	var result: Dictionary = _combat.defense({"level":level,"physical":physical,"elemental":elemental,
		"armor":stats.armor,"resistance":stats.resistance,"reduction":stats.reduction,"block":stats.block,
		"dodge":stats.dodge,"health":stats.health,"shield":0.0})
	if result.is_empty(): return {}
	var dodged: bool = dodge_sample < stats.dodge
	var blocked: bool = not dodged and block_sample < stats.block
	var value: float = 0.0 if dodged else (result.blockedLoss if blocked else result.normalLoss)
	return {"damage":maxi(1,roundi(value)) if value > 0 else 0,"dodged":dodged,"blocked":blocked}

func encounter(level: int, difficulty: int, archetype: String) -> Dictionary:
	return _encounter.enemy(level,difficulty,archetype) if ready() else {}

func xp(profile: Dictionary, player_level: int) -> float:
	return _encounter.reward(profile,player_level) if ready() else NAN
