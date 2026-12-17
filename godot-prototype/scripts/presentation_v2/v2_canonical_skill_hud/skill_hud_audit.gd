extends RefCounted
## Canonical HUD diagnostic, not a second bar or a casting authority.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Legacy = preload("res://scripts/abilities/catalog.gd")
const REASONS := ["ok", "locked", "pending", "cooldown", "resource", "channel", "return", "invalid"]

static func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(v) and v >= 0

static func _blank(mode: String) -> Dictionary:
	return {"mode": mode, "slots": [], "issues": [], "ready": false}

## This observer includes host input gating but never calls cast/assign/select_rune.
static func inspect(player: Object) -> Dictionary:
	if not is_instance_valid(player):
		return _blank("absent")
	var runtime: Variant = player.get("skill_runtime")
	var authority: Variant = player.get("skill_authority")
	var busy: bool = player.get("active") != true or player.get("inventory_open") == true
	for key in ["attack_timer", "dodge_timer", "skill_timer"]:
		var timer: Variant = player.get(key)
		busy = busy or (_number(timer) and timer > 0)
	if runtime == null:
		return legacy(player.get("skill_ids"), player.get("abilities"), busy)
	if not is_instance_valid(authority) or not authority.has_method("snapshot") or not runtime.has_method("inspection"):
		var invalid := _blank("canonical")
		invalid.issues.append("Autoridad o runtime no disponible")
		return invalid
	var state: Variant = authority.call("snapshot")
	if not state is Dictionary or not state.get("slots") is Array or state.slots.size() != 6:
		var invalid := _blank("canonical")
		invalid.issues.append("La autoridad no expone seis ranuras")
		return invalid
	var quotes: Array = []
	for i in range(6):
		quotes.append(runtime.call("inspection", i))
	return canonical(state, quotes, busy)

static func canonical(state: Dictionary, quotes: Array, busy: bool) -> Dictionary:
	var result := _blank("canonical")
	var ids: Variant = state.get("slots")
	if not ids is Array or ids.size() != 6 or quotes.size() != 6:
		result.issues.append("Se requieren seis ranuras y seis inspecciones")
		return result
	for i in range(6):
		var id: Variant = ids[i]
		var q: Variant = quotes[i]
		if not id is String or not q is Dictionary or q.get("skillId") != id:
			result.issues.append("Ranura %d: identidad no coincide" % (i+1))
			continue
		var skill := Catalog.get_skill(id)
		var reason: Variant = q.get("reason")
		if skill.is_empty() or reason not in REASONS or not q.get("allowed") is bool:
			result.issues.append("Ranura %d: habilidad/estado no válido" % (i+1))
			continue
		if not _number(q.get("remaining")) or not _number(q.get("cost")) or not _number(q.get("cooldownSeconds")):
			result.issues.append("Ranura %d: tiempos o coste ausentes" % (i+1))
			continue
		var rune_index: Variant = q.get("runeIndex")
		var runes: Variant = state.get("runes")
		if not rune_index is int or rune_index < -1 or rune_index > 4 or not runes is Dictionary or rune_index != runes.get(id, -1):
			result.issues.append("Ranura %d: runa no coincide" % (i+1))
			continue
		var rune := Catalog.get_rune(id, rune_index)
		if rune_index >= 0 and rune.is_empty():
			result.issues.append("Ranura %d: runa desconocida" % (i+1))
			continue
		var allowed: bool = q.allowed and reason in ["ok", "return"]
		var row := {"slot": i, "id": id, "name": skill.name, "unlockLevel": skill.unlockLevel, "runeIndex": rune_index, "rune": rune.get("name", ""), "reason": reason, "remaining": q.remaining, "cost": q.cost, "duration": q.cooldownSeconds, "allowed": allowed, "inputReady": allowed and not busy}
		for key in ["charges", "rechargeRemaining", "beaconRemaining"]:
			if _number(q.get(key)):
				row[key] = q[key]
		result.slots.append(row)
	result.ready = result.issues.is_empty() and result.slots.size() == 6
	return result

static func legacy(ids: Variant, abilities: Object, busy: bool) -> Dictionary:
	var result := _blank("legacy")
	if not ids is Array or ids.size() < 2 or not is_instance_valid(abilities) or not abilities.has_method("inspection"):
		result.issues.append("Fallback de dos habilidades ausente")
		return result
	for i in range(2):
		if not ids[i] is String:
			result.issues.append("ID legacy no válido")
			continue
		var skill := Legacy.get_skill(ids[i])
		var q: Variant = abilities.call("inspection", ids[i])
		if skill.is_empty() or not q is Dictionary or q.get("id") != ids[i] or not q.get("ready") is bool or not _number(q.get("remaining")) or not _number(q.get("cost")) or not _number(q.get("cooldown")):
			result.issues.append("Inspección legacy no disponible")
			continue
		result.slots.append({"slot": i, "id": ids[i], "name": skill.name, "remaining": q.remaining, "cost": q.cost, "duration": q.cooldown, "allowed": q.ready, "inputReady": q.ready and not busy})
	result.ready = result.issues.is_empty() and result.slots.size() == 2
	return result

## For existing HUD containers, reports unintended keyboard capture only.
## Buttons in the actual grimoire are intentionally outside this inspection.
static func focus_capture(root: Control) -> Array[String]:
	var result: Array[String] = []
	if not is_instance_valid(root) or not root.visible:
		return result
	if root.visible and root.focus_mode != Control.FOCUS_NONE:
		result.append(str(root.name))
	for child in root.get_children():
		if child is Control and child.visible:
			for path in focus_capture(child):
				result.append(str(root.name) + "/" + path)
	return result
