extends RefCounted
## Descripciones; nunca acciones económicas ni callbacks.
# [id, npcId, name, kind, description, source]
const ROWS := [
	["herrero-equipment", "herrero", "Equipo y taller", "workshop", "Consultar operaciones de equipo.", "INT:inv"],
	["armero-sharpen", "armero", "Afilar arma", "buff-description", "Mejora temporal de arma (descriptiva).", "NPCM.armero"],
	["armero-temper", "armero", "Templar armadura", "buff-description", "Mejora temporal defensiva (descriptiva).", "NPCM.armero"],
	["armero-stars", "armero", "Mejorar estrellas", "workshop", "Consultar mejora de piezas.", "NPCM.armero:1884"],
	["armero-mastery", "armero", "Maestría del Herrero", "workshop", "Consultar la maestría.", "NPCM.armero:2243"],
	["mercader-shop", "mercader", "Mercancías", "merchant", "Consultar mercancías.", "INT:shop"],
	["joyero-gems", "joyero", "Joyería", "workshop", "Consultar gemas.", "INT:joy"],
	["tablon-quests", "tablon", "Tablón de Misiones", "quest", "Consultar encargos.", "INT:avn,CAMP"],
	["cocinero-stew", "cocinero", "Estofado de la casa", "buff-description", "Comida de resistencia (descriptiva).", "NPCM.cocinero"],
	["cocinero-roast", "cocinero", "Asado de jabalí", "buff-description", "Comida de ataque (descriptiva).", "NPCM.cocinero"],
	["cocinero-tea", "cocinero", "Té de hierbas", "buff-description", "Infusión de movilidad (descriptiva).", "NPCM.cocinero"],
	["cocinero-fish", "cocinero", "Recetas de pescado", "cooking-description", "Consultar recetas de FOOD sin consumo.", "FOOD,NPCM.cocinero"],
	["posadero-quests", "posadero", "Misiones secundarias", "quest", "Consultar encargos secundarios.", "NPCM.posadero,SQ"],
	["mapa-routes", "mapa", "Guía de Caminos", "travel", "Consultar rutas.", "INT:map"],
	["sacerdote-minor", "sacerdote", "Bendición menor", "buff-description", "Bendición de protección (descriptiva).", "NPCM.sacerdote"],
	["sacerdote-major", "sacerdote", "Bendición mayor", "buff-description", "Bendición de prosperidad (descriptiva).", "NPCM.sacerdote"]]

static func _row(row: Array) -> Dictionary:
	return {"id": row[0], "npcId": row[1], "name": row[2], "kind": row[3],
		"description": row[4], "source": "js/main.js:" + row[5]}

static func get_service(id: String) -> Dictionary:
	for row in ROWS:
		if row[0] == id: return _row(row)
	return {}

static func list_for_npc(npc_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in ROWS:
		if row[1] == npc_id: out.append(_row(row))
	return out
