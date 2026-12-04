extends RefCounted
## Metadatos candidatos; no cronómetro, colisión, daño ni lógica de IA.
const ROWS := [
	["close-strike", "single", 500, 650, 1.8, 0.0, "Aviso frontal para un ataque individual cercano."],
	["wide-sweep", "arc", 650, 850, 2.4, 1.2, "Abanico frontal de corto alcance."],
	["aimed-line", "line", 750, 900, 8.0, 0.5, "Línea de intención a distancia, sin crear proyectil."],
	["ground-ring", "circle", 900, 1100, 6.0, 2.2, "Área circular señalada antes de resolverla."],
	["support-signal", "support", 850, 1300, 5.0, 2.5, "Señal de apoyo candidata; no aplica mejoras ni invoca."],
	["guardian-wave", "arc", 1000, 1400, 8.0, 2.0, "Abanico amplio candidato para guardián."],
	["guardian-ring", "circle", 1200, 1500, 8.0, 3.2, "Área circular amplia candidata para guardián."]
]


static func _record(row: Array) -> Dictionary:
	return {"id": row[0], "shape": row[1], "telegraphMs": row[2], "recoveryMs": row[3],
		"range": row[4], "radius": row[5], "description": row[6]}


static func get_pattern(id: String) -> Dictionary:
	if id.length() > 24:
		return {}
	for row in ROWS:
		if row[0] == id:
			return _record(row)
	return {}


static func list_patterns() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in ROWS:
		result.append(_record(row))
	return result
