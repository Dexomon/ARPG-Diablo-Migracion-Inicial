extends RefCounted

# Base IDs, names, slots and class restrictions from Loot 2.0 (007D).
# No affixes, power or rarity rolls are simulated here.
const CLASSES = ["guerrero", "cazador", "arcanista", "paladín", "asesino", "nigromante", "monje"]
const WEAPONS = [
	["mandoble", "Mandoble Furia", ["guerrero"]],
	["martillo", "Martillo Colosal", ["guerrero"]],
	["hacha", "Hacha de Guerra", ["guerrero", "paladín"]],
	["maza", "Maza Sagrada", ["paladín"]],
	["daga", "Daga", ["cazador", "asesino"]],
	["garras", "Garras del Asesino", ["asesino"]],
	["nudillos", "Guantes de Monje", ["monje"]],
	["arco", "Arco Rúnico", ["cazador"]],
	["baculo", "Báculo", ["arcanista", "nigromante"]],
	["guadana", "Guadaña", ["arcanista", "nigromante"]],
	["varita", "Varita Arcana", ["arcanista", "nigromante"]]
]
const ARMOR = {"casco":"Casco", "pecho":"Coraza", "guantes":"Guantes", "botas":"Botas", "anillo":"Anillo", "amuleto":"Amuleto"}

static func base(id: String) -> Dictionary:
	for row in WEAPONS:
		if row[0] == id:
			return {"id": id, "name": row[1], "slot": "arma", "classes": row[2].duplicate()}
	if ARMOR.has(id):
		return {"id": id, "name": ARMOR[id], "slot": id, "classes": CLASSES.duplicate()}
	return {}

static func compatible(id: String, character_class: String) -> bool:
	var entry := base(id)
	return not entry.is_empty() and character_class in entry.classes

static func ids() -> Array[String]:
	var result: Array[String] = []
	for row in WEAPONS:
		result.append(row[0])
	for id in ARMOR:
		result.append(id)
	return result
