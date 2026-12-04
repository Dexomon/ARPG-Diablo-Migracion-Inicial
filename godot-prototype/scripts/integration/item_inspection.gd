extends RefCounted

# Presentation only: the original piece must have been verified by the caller.
const FRACTIONS := ["additive","critChance","critExtra","reduction","block","cooldown","resourceCost"]
const NAMES := {"str":"Fuerza","dex":"Destreza","int":"Inteligencia","vit":"Vitalidad",
	"health":"Vida","armor":"Armadura","resistance":"Resistencia","additive":"Daño aditivo",
	"critChance":"Prob. crítica","critExtra":"Daño crítico adicional","attacksPerSecond":"Ataques/s",
	"reduction":"Reducción","block":"Bloqueo","cooldown":"Reducción de recarga","resourceCost":"Reducción de coste"}

static func describe(piece: Dictionary, eligible: bool) -> String:
	var lines: PackedStringArray = [piece.name, "%s · %s · %s" % [piece.slot, piece.displayRarity, piece.quality],
		"Nivel requerido %d · iLvl %d" % [piece.requiredLevel, piece.ilvl],
		"Equipable" if eligible else "Requisito de clase o nivel no cumplido"]
	if piece.slot == "arma":
		lines.append("DPS base calibrado %.2f · APS base %.2f" % [piece.baseWeaponDps, piece.baseAPS])
	for affix in piece.affixes:
		var key: String = affix.stat
		var value: float = affix.value
		var amount := "+%.3f%%" % (value*100) if key in FRACTIONS else "+%.2f" % value
		lines.append("%s: %s" % [NAMES.get(key, key), amount])
	lines.append("Engarces naturales %d / máximo %d" % [piece.naturalSockets, piece.maxSockets])
	lines.append("Afijos originales · las mejoras se consultan en el taller")
	return "\n".join(lines)
