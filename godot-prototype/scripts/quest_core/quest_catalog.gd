extends RefCounted
## Pilotos técnicos, no guion aprobado. Sin dependencia de nodos ni balance instalado.
const World := preload("../world_core/world_catalog.gd")
const VERSION := "edran-quest-catalog-1"
const ARCHETYPES := ["frágil", "normal", "resistente", "élite", "minijefe", "jefe", "jefe de acto"]
const INTERACT_TARGETS := ["pilot-board", "pilot-route-marker"]
const COLLECT_TARGETS := ["pilot-evidence", "pilot-supply"]
const REWARDS := ["xp", "gold", "materials", "item", "none"]
const QUEST_KEYS := ["id", "name", "description", "prerequisites", "minLevel", "objectives", "rewardKind"]
const OBJECTIVE_KEYS := ["id", "kind", "target", "zoneId", "required"]
# Cada fila: id, nombre, descripción, prerequisitos, nivel mínimo, objetivos, etiqueta premio.
# Cada objetivo: id local, kind, target, zoneId ("" cualquier zona), required.
const PILOTS := [
	["pilot-refugio", "Orientación en el Refugio", "Piloto: visitá el Refugio y consultá el tablón.", [], 1,
		[["arrival", "visit", "town", "town", 1], ["board", "interact", "pilot-board", "i2", 1]], "none"],
	["pilot-campos", "Recorrido de los campos", "Piloto: llegá a los campos, vencé enemigos normales y regresá.", ["pilot-refugio"], 1,
		[["arrival", "visit", "f0", "f0", 1], ["defeats", "kill", "normal", "f0", 3], ["return", "visit", "town", "town", 1]], "xp"],
	["pilot-cueva", "Inspección de cueva", "Piloto: explorá la cueva, superá el encuentro y recogé una evidencia de prueba.", ["pilot-campos"], 3,
		[["arrival", "visit", "c0", "c0", 1], ["defeats", "kill", "resistente", "c0", 2],
		 ["evidence", "collect", "pilot-evidence", "c0", 1], ["report", "interact", "pilot-board", "i2", 1]], "materials"],
	["pilot-casa", "Inspección de casa", "Piloto: entrá en la casa, recogé suministros de prueba y regresá.", ["pilot-campos"], 3,
		[["arrival", "visit", "h0", "h0", 1], ["supplies", "collect", "pilot-supply", "h0", 2],
		 ["return", "visit", "town", "town", 1]], "gold"],
	["pilot-enlace", "Verificación de ruta", "Piloto: visitá el siguiente campo y comprobá el marcador de ruta.", ["pilot-cueva", "pilot-casa"], 5,
		[["arrival", "visit", "f1", "f1", 1], ["marker", "interact", "pilot-route-marker", "f1", 1]], "none"],
	["pilot-ruinas", "Inspección de ruinas", "Piloto: explorá las ruinas, superá un encuentro élite y recogé evidencia de prueba.", ["pilot-enlace"], 7,
		[["arrival", "visit", "r1", "r1", 1], ["defeats", "kill", "élite", "r1", 1],
		 ["evidence", "collect", "pilot-evidence", "r1", 1]], "item"],
	["pilot-guarida", "Verificación de guarida", "Piloto: visitá la guarida, vencé al jefe de acto de prueba y regresá.", ["pilot-enlace"], 7,
		[["arrival", "visit", "l0", "l0", 1], ["boss", "kill", "jefe de acto", "l0", 1],
		 ["return", "visit", "town", "town", 1]], "xp"],
	["pilot-cierre", "Cierre del recorrido", "Piloto: recogé un suministro de prueba y confirmá el cierre en el tablón.", ["pilot-ruinas", "pilot-guarida"], 10,
		[["supplies", "collect", "pilot-supply", "", 1], ["report", "interact", "pilot-board", "i2", 1]], "none"],
]


static func get_quest(id: String) -> Dictionary:
	if id.length() > 64:
		return {}
	for row in PILOTS:
		if row[0] == id:
			return _make_quest(row)
	return {}


static func list_quests() -> Array[Dictionary]:
	var quests: Array[Dictionary] = []
	for row in PILOTS:
		quests.append(_make_quest(row))
	return quests


static func _make_quest(row: Array) -> Dictionary:
	var prerequisites: Array[String] = []
	prerequisites.assign(row[3])
	var objectives: Array[Dictionary] = []
	for obj in row[5]:
		objectives.append({"id": obj[0], "kind": obj[1], "target": obj[2], "zoneId": obj[3], "required": obj[4]})
	return {"id": row[0], "name": row[1], "description": row[2], "prerequisites": prerequisites,
		"minLevel": row[4], "objectives": objectives, "rewardKind": row[6]}


static func validate_catalog() -> bool:
	var all := list_quests()
	if all.size() < 6 or all.size() > 10:
		return false
	var known: Dictionary = {}
	for q in all:
		if not _shape(q, QUEST_KEYS) or not _ascii_id(q.id, 64) or not q.id.begins_with("pilot-") or known.has(q.id):
			return false
		if typeof(q.name) != TYPE_STRING or q.name.is_empty() or typeof(q.description) != TYPE_STRING or not q.description.begins_with("Piloto:"):
			return false
		if not _integer(q.minLevel, 1, 70) or not _member(q.rewardKind, REWARDS):
			return false
		if typeof(q.prerequisites) != TYPE_ARRAY or q.prerequisites.size() >= all.size():
			return false
		if typeof(q.objectives) != TYPE_ARRAY or q.objectives.is_empty() or q.objectives.size() > 10:
			return false
		var objective_ids: Dictionary = {}
		for o in q.objectives:
			if not _shape(o, OBJECTIVE_KEYS) or not _ascii_id(o.id, 64) or objective_ids.has(o.id):
				return false
			if typeof(o.zoneId) != TYPE_STRING or (o.zoneId != "" and not _zone_id(o.zoneId)):
				return false
			if not _valid_target(o.kind, o.target) or not _integer(o.required, 1, 100):
				return false
			if o.kind == "visit" and o.target != o.zoneId:
				return false
			objective_ids[o.id] = true
		known[q.id] = q
	for q in all:
		var seen: Dictionary = {}
		for pre in q.prerequisites:
			if typeof(pre) != TYPE_STRING or not known.has(pre) or pre == q.id or seen.has(pre):
				return false
			seen[pre] = true
	# DFS tricolor: pila y grafo acotados por las diez definiciones.
	var colors: Dictionary = {}
	for id in known:
		if not _dag(id, known, colors):
			return false
	return true


static func _dag(id: String, known: Dictionary, colors: Dictionary) -> bool:
	var color: int = colors.get(id, 0)
	if color == 1:
		return false
	if color == 2:
		return true
	colors[id] = 1
	for pre in known[id].prerequisites:
		if not _dag(pre, known, colors):
			return false
	colors[id] = 2
	return true


static func _valid_target(kind: Variant, target: Variant) -> bool:
	if typeof(kind) != TYPE_STRING or kind.length() > 8 or typeof(target) != TYPE_STRING or target.length() > 64:
		return false
	match kind:
		"visit":
			return _zone_id(target)
		"kill":
			return _member(target, ARCHETYPES)
		"interact":
			return _member(target, INTERACT_TARGETS)
		"collect":
			return _member(target, COLLECT_TARGETS)
	return false


static func _zone_id(value: Variant) -> bool:
	return typeof(value) == TYPE_STRING and value.length() <= 4 and not World.get_zone(value).is_empty()


static func _member(value: Variant, choices: Array) -> bool:
	return typeof(value) == TYPE_STRING and value.length() <= 64 and choices.has(value)


static func _shape(value: Variant, keys: Array) -> bool:
	if typeof(value) != TYPE_DICTIONARY or value.size() != keys.size():
		return false
	for key in value:
		if typeof(key) != TYPE_STRING or key.length() > 64 or not keys.has(key):
			return false
	return true


static func _ascii_id(value: Variant, limit: int) -> bool:
	if typeof(value) != TYPE_STRING or value.length() < 1 or value.length() > limit:
		return false
	for i in range(value.length()):
		var c: int = value.unicode_at(i)
		if not ((c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c in [58, 47, 95, 45]):
			return false
	return true


static func _integer(value: Variant, low: int, high: int, json: bool = false) -> bool:
	if typeof(value) == TYPE_INT:
		return value >= low and value <= high
	if json and typeof(value) == TYPE_FLOAT:
		return is_finite(value) and value >= float(low) and value <= float(high) and floor(value) == value
	return false
