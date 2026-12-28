extends RefCounted
## Additional lines for confirmed execution paths. No damage rolls or casts.
const Runtime = preload("res://scripts/integration/skill_runtime.gd")
const SCALED := ["orbit","mark","boomer","charge","turret","beam","totem",
	"spiral","absorb","storm","pulse","blades","leap","rain","drain","frostnova"]
const BONUSES := {"shieldFraction":"Escudo sobre vida máxima", "damageBonus":"Daño",
	"attackSpeedBonus":"Velocidad de ataque", "critDamageBonus":"Daño crítico",
	"reductionBonus":"Reducción de daño", "moveSpeedBonus":"Movimiento"}

static func _m(px: float) -> String:
	return String.num(px / Runtime.PIXELS_PER_METER, 2) + " m"

static func lines(plan: Dictionary, level: int) -> PackedStringArray:
	var info: Dictionary = plan.operations[0].params
	var out := PackedStringArray()
	var kind: String = plan.kind
	match kind:
		"e_summon":
			out.append("Aliado móvil durante %d s · alcance %s" % [Runtime.SUMMON_SECONDS, _m(Runtime.SUMMON_RANGE_PX)])
		"e_meteor":
			out.append("Impacto retardado de radio " + _m(Runtime.METEOR_RADIUS_PX))
		"e_blink":
			out.append("Te acerca al objetivo. Radio de llegada " + _m(Runtime.BLINK_RADIUS_PX))
		"beam":
			out.append("Franja de ancho " + String.num(Runtime.BEAM_HALF_WIDTH * 2, 2) + " m")
		"storm":
			out.append("Hasta %d descargas · radio por impacto %s" % [info.count, _m(info.impactRadiusPx)])
		"ult_cata":
			out.append("%d meteoros y una nova de hielo" % info.count)
		"mark":
			out.append("Afecta al enemigo cercano y estalla también si muere.")
		"charge":
			out.append("Empuja a los enemigos que no sean jefes.")
		"ult_holy":
			out.append("Recuperás el %s %% de tu vida máxima." % String.num(info.healFraction * 100, 2))
		"totem":
			if plan.legacyParams.get("heal", 0):
				out.append("Curación por pulso %s %%" % String.num(info.healFraction * 100, 2))
	for key in BONUSES:
		if info.has(key):
			out.append("%s +%s %%" % [BONUSES[key], String.num(info[key] * 100, 2)])
	if kind in SCALED and level > 0 and info.has("coefficient"):
		var coefficient: float = info.coefficient * Runtime.level_power(level) * plan.powerScale
		out.append("Coeficiente por impacto a nivel %d · ×%s" % [level, String.num(coefficient, 4)])
	if info.get("intervalMs", 0) > 0:
		out.append("Intervalo " + String.num(info.intervalMs / 1000.0, 3) + " s")
	if level > 0 and level < plan.skill.unlockLevel:
		out.append("Faltan %d niveles para desbloquearla." % (int(plan.skill.unlockLevel) - level))
	return out
