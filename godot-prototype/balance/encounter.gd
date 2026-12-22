extends RefCounted

const C := preload("curves.gd")
const TYPES := {"frágil": [0.8, 0.03, 0.6], "normal": [2.2, 0.06, 1], "resistente": [5, 0.10, 2],
	"élite": [12, 0.12, 4], "minijefe": [30, 0.15, 10], "jefe": [60, 0.18, 20], "jefe de acto": [100, 0.20, 40]}

static func enemy(level: Variant, index: Variant, archetype: String) -> Dictionary:
	var ref := C.reference_power(level)
	var rules := C.difficulty(index)
	if ref.is_empty() or rules.is_empty() or not TYPES.has(archetype): return {}
	var factors: Array = TYPES[archetype]
	return {"level":level, "difficultyIndex":index, "archetype":archetype,
		"health":ref.dps * factors[0] * rules.health, "damage":ref.health * factors[1] * rules.damage,
		"xpBase":C.xp_unit(level) * factors[2] * rules.xp}

static func reward(mob: Dictionary, player: Variant, factor: Variant = 1) -> float:
	if not C.integer(player, 1) or not C.integer(mob.get("level"), 1, 70): return NAN
	if not C.amount(factor) or not C.amount(mob.get("xpBase")): return NAN
	var gap := maxf(0, minf(70, player) - mob.level - 3)
	var xp: float = float(mob.xpBase) * maxf(0, 1 - gap / 12) * factor
	return xp if is_finite(xp) else NAN

static func ttk(health: float, dps: float) -> float:
	if not C.amount(health) or not C.amount(dps) or dps == 0: return NAN
	var seconds := health / dps
	return seconds if is_finite(seconds) else NAN
