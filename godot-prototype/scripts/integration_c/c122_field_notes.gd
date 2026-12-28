extends RefCounted
## Secondary effects have their own lifetimes, independent of the primary action.
const Runtime = preload("res://scripts/integration/skill_runtime.gd")

static func lines(plan: Dictionary) -> PackedStringArray:
	var notes := PackedStringArray()
	var info: Dictionary = plan.operations[0].params
	var effects: Array = plan.fx.duplicate()
	if not plan.behavior.is_empty(): effects.append(plan.behavior)
	if plan.kind == "buff" or "haste" in effects:
		notes.append("Daño ×%s · velocidad de ataque ×%s" % [String.num(Runtime.BUFF_DAMAGE, 2), String.num(Runtime.BUFF_SPEED, 2)])
	if plan.kind == "drain":
		notes.append("Hasta %d objetivos · recuperás %s %% de vida por objetivo." % [info.maxTargets, String.num(info.healFraction * 100, 2)])
	if plan.kind == "ult_plague":
		notes.append("Aplica veneno y recupera %s %% de vida." % String.num(info.healFraction * 100, 2))
		effects.append(info.effect)
	if plan.kind == "contagio":
		notes.append("Se propaga al morir el objetivo.")
	var allies := effects.count("summon")
	if allies > 0:
		var who := "Un aliado" if allies == 1 else "%d aliados" % allies
		notes.append("%s durante %d s · alcance %s m" % [who, Runtime.SUMMON_SECONDS,
			String.num(Runtime.SUMMON_RANGE_PX / Runtime.PIXELS_PER_METER, 2)])
	if "curse" in effects: notes.append("Marca a los enemigos durante %d s." % Runtime.CURSE_SECONDS)
	if "siphon" in effects: notes.append("El drenaje cura %s %% por impacto confirmado." % String.num(Runtime.SIPHON_HEAL * 100, 2))
	if "ward" in effects: notes.append("Otorga invulnerabilidad temporal.")
	if "knock" in effects: notes.append("Repele a los enemigos cercanos salvo los jefes.")
	if "pull" in effects: notes.append("Atrae a los enemigos cercanos salvo los jefes.")
	if "echo" in effects: notes.append("Repite el efecto con retraso.")
	return notes
