extends RefCounted

const MAX_SAFE := 9007199254740991
const CAPS := {"ofensiva": 0.30, "defensiva": 0.25, "utilidad": 0.20, "dominio": 0.15}
const BASIC_HP := [1.0, 1.35, 1.70, 2.20]
const BASIC_REWARD := [1.0, 1.15, 1.30, 1.50]

static func amount(value: Variant, maximum: float = INF) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= 0 and value <= maximum

static func integer(value: Variant, minimum: int, maximum: int = MAX_SAFE) -> bool:
	return amount(value, maximum) and value >= minimum and floor(value) == value

static func reference_power(level: Variant) -> Dictionary:
	if not integer(level, 1, 70): return {}
	return {"dps": 20 * pow(1.065, level - 1), "health": 130 * pow(1.05, level - 1)}

static func difficulty(index: Variant) -> Dictionary:
	if not integer(index, 0, 23): return {}
	if index < 4:
		var reward: float = BASIC_REWARD[int(index)]
		return {"health": BASIC_HP[int(index)], "damage": reward, "xp": reward, "gold": reward, "maxItemLevel": 70}
	var tier: int = int(index) - 3
	return {"health": 2.2 * pow(1.25, tier), "damage": 1.5 * pow(1.18, tier),
		"xp": 1.5 + 0.2 * tier, "gold": 1.5 + 0.15 * tier, "maxItemLevel": 70 + 3 * tier}

static func budget(ilvl: Variant) -> Dictionary:
	if not integer(ilvl, 1, 130): return {}
	return {"offense": pow(1.075 if ilvl > 70 else 1.065, ilvl - 70),
		"health": pow(1.055 if ilvl > 70 else 1.05, ilvl - 70)}

static func bonus(branch: String, points: Variant) -> float:
	if not CAPS.has(branch) or not integer(points, 0): return NAN
	var n := float(points)
	return CAPS[branch] * (n / (n + 100) if n <= 100 else 1 - 100 / (n + 100))

static func xp_unit(level: Variant) -> float:
	return 10 * pow(1.04, level - 1) if integer(level, 1, 70) else NAN

static func minutes(level: Variant) -> float:
	if not integer(level, 1, 69): return NAN
	if level < 10: return 7
	if level < 20: return 9.9
	if level < 35: return 11.4
	if level < 50: return 13.8
	if level < 60: return 16.2
	return 19.8

static func level_xp(level: Variant) -> float:
	return roundf(24 * xp_unit(level) * minutes(level))

static func paragon_xp(rank: Variant) -> float:
	return roundf(240 * xp_unit(70) * pow(1 + float(rank) / 100, 0.65)) if integer(rank, 0) else NAN
