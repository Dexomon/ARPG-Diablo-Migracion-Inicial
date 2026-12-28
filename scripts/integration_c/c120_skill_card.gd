extends RefCounted
## Numeric descriptions from the same execution plan and cast terms as gameplay.
const Notes = preload("res://scripts/integration_c/c122_field_notes.gd")
const Context = preload("res://scripts/integration_c/c121_context.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Rules = preload("res://scripts/skill_core/skill_rules.gd")
const Runtime = preload("res://scripts/integration/skill_runtime.gd")

static func _metres(px: float) -> String:
	return String.num(px / Runtime.PIXELS_PER_METER, 2) + " m"

static func _range_lines(plan: Dictionary) -> PackedStringArray:
	var info: Dictionary = plan.operations[0].params
	var lines := PackedStringArray()
	var kind: String = plan.kind
	var distance: float = info.get("legacyDistance", 0)
	if kind in ["proj", "fan", "spiral", "e_barrage", "e_ring"]:
		lines.append("Vuelo máximo " + _metres(Runtime.FLIGHT_SPEED_PX * Runtime.FLIGHT_SECONDS))
		if info.get("pierce", false): lines.append("Perfora enemigos hasta encontrar un obstáculo.")
		elif distance > 0: lines.append("Explosión de radio " + _metres(distance))
	elif kind == "overload":
		lines.append("Radio " + _metres(distance) + " · consume también el recurso restante.")
	elif kind == "dash":
		var travel: float = info.travelPx
		lines.append(("Retroceso " if travel < 0 else "Avance ") + _metres(absf(travel)))
		if distance > 0: lines.append("Radio al llegar " + _metres(distance))
	elif kind == "charge":
		lines.append("Avance máximo " + _metres(info.count * info.stepPx))
	elif kind == "leap":
		lines.append("Salto hasta %s · impacto de radio %s" % [_metres(distance), _metres(info.impactRadiusPx)])
	elif kind == "boomer":
		lines.append("Ida hasta " + _metres(info.speedPx * info.returnMs / 1000.0) + " y vuelta.")
	elif kind == "pulse":
		lines.append("Radio creciente %s → %s" % [_metres(distance), _metres(distance + (info.count - 1) * info.radiusStepPx)])
	elif kind == "e_chain":
		lines.append("Búsqueda por salto " + _metres(Runtime.CHAIN_RADIUS_PX))
	elif kind == "e_blackhole":
		lines.append("Atracción %s · explosión %s" % [_metres(Runtime.WELL_PULL_PX), _metres(Runtime.WELL_DAMAGE_PX)])
	elif kind == "rain":
		lines.append("Radio por impacto %s · dispersión por eje %s" % [_metres(distance), _metres(info.scatterPx)])
	elif kind == "beam" or kind == "turret":
		lines.append("Alcance " + _metres(distance))
	elif kind == "recall":
		lines.append("Volvé a pulsar para regresar si el paso está libre. Radio " + _metres(distance))
	elif kind == "orbit":
		lines.append("Radio orbital " + _metres(distance))
	elif distance > 0:
		var anchor := "Radio"
		if kind in ["aoe", "zone"]:
			anchor = "Radio en el objetivo" if info.target == "nearest" else "Radio a tu alrededor"
		if kind == "mark": anchor = "Radio al expirar la marca"
		if kind == "contagio": anchor = "Radio inicial"
		lines.append(anchor + " " + _metres(distance))
	elif kind in ["heal", "buff", "shield"] or kind.begins_with("ult_"):
		lines.append("Sobre tu personaje")
	if info.get("durationMs", 0) > 0:
		var timer := "Mejora personal " if kind == "buff" else "Duración "
		lines.append(timer + String.num(info.durationMs / 1000.0, 3) + " s")
	if info.get("channel", false): lines.append("Mantené pulsado para canalizar.")
	if info.get("follow", false): lines.append("El área se desplaza con vos.")
	if plan.legacyParams.get("slow", 0): lines.append("Ralentiza a los objetivos.")
	if plan.legacyParams.get("inv", 0) > 0:
		lines.append("Invulnerabilidad " + String.num(plan.legacyParams.inv, 3) + " s")
	if kind == "heal": lines.append("Curación total " + String.num(info.healFraction * 100, 2) + " %")
	if info.has("ticks"): lines.append("%d pulsos" % info.ticks)
	if kind in ["proj", "fan", "spiral"]: lines.append("%d proyectiles" % info.count)
	if not plan.legacyParams.has("mx") and info.get("coefficient", 0) > 0:
		lines.append("Coeficiente de arma ×" + String.num(info.coefficient, 4))
	return lines

static func describe(plan: Dictionary, stats: Dictionary, kind_label: String, level: int = 0) -> Dictionary:
	if plan.is_empty(): return {}
	var s: Dictionary = plan.skill
	var terms := Rules.cast_terms(s, plan.rune, stats.get("resourceCost", 0.0), stats.get("cooldown", 0.0))
	if terms.is_empty(): return {}
	var resource: String = Catalog.resource(s.cls).name
	var label := "%s · Nv. %d · Coste %d %s · Recarga %s s" % [kind_label, s.unlockLevel, terms.cost, resource, String.num(terms.cooldownSeconds, 4)]
	var lines := _range_lines(plan)
	lines.append_array(Context.lines(plan, level))
	lines.append_array(Notes.lines(plan))
	if s.cost != terms.cost or not is_equal_approx(s.cooldownSeconds, terms.cooldownSeconds):
		lines.append("Base sin runa ni equipo · %d %s · %s s" % [s.cost, resource, String.num(s.cooldownSeconds, 4)])
	return {"label":label, "body":"\n".join(lines), "terms":terms}
