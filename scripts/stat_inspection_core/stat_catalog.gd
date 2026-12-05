extends RefCounted

const ROWS := [
	{"id": "str", "label": "Fuerza", "category": "Atributos", "unit": "puntos", "source": "effective.str", "meaning": "Fuerza (puntos)", "status": "effective"},
	{"id": "dex", "label": "Destreza", "category": "Atributos", "unit": "puntos", "source": "effective.dex", "meaning": "Destreza (puntos)", "status": "effective"},
	{"id": "int", "label": "Inteligencia", "category": "Atributos", "unit": "puntos", "source": "effective.int", "meaning": "Inteligencia (puntos)", "status": "effective"},
	{"id": "vit", "label": "Vitalidad", "category": "Atributos", "unit": "puntos", "source": "effective.vit", "meaning": "Vitalidad (puntos)", "status": "effective"},
	{"id": "health", "label": "Vida máxima", "category": "Defensa", "unit": "puntos", "source": "effective.health", "meaning": "Vida máxima (puntos)", "status": "effective"},
	{"id": "armor", "label": "Armadura", "category": "Defensa", "unit": "puntos", "source": "effective.armor", "meaning": "Armadura (puntos)", "status": "effective"},
	{"id": "resistance", "label": "Resistencia", "category": "Defensa", "unit": "puntos", "source": "effective.resistance", "meaning": "Resistencia (puntos)", "status": "effective"},
	{"id": "dodgeRating", "label": "Índice de esquiva", "category": "Defensa", "unit": "puntos", "source": "effective.dodgeRating", "meaning": "Índice de esquiva (puntos)", "status": "effective"},
	{"id": "physicalMitigation", "label": "Mitigación física", "category": "Defensa", "unit": "fracción", "source": "effective.physicalMitigation", "meaning": "Mitigación física (fracción)", "status": "effective"},
	{"id": "elementalMitigation", "label": "Mitigación elemental", "category": "Defensa", "unit": "fracción", "source": "effective.elementalMitigation", "meaning": "Mitigación elemental (fracción)", "status": "effective"},
	{"id": "block", "label": "Probabilidad de bloqueo", "category": "Defensa", "unit": "fracción", "source": "effective.block", "meaning": "Probabilidad de bloqueo (fracción)", "status": "effective"},
	{"id": "reduction", "label": "Reducción general", "category": "Defensa", "unit": "fracción", "source": "effective.reduction", "meaning": "Reducción general (fracción)", "status": "effective"},
	{"id": "dodge", "label": "Esquiva pasiva", "category": "Defensa", "unit": "fracción", "source": "effective.dodge", "meaning": "Esquiva pasiva (fracción)", "status": "effective"},
	{"id": "weapon", "label": "Daño de arma", "category": "Ataque", "unit": "puntos", "source": "effective.weapon", "meaning": "Daño de arma (puntos)", "status": "effective"},
	{"id": "flat", "label": "Daño plano", "category": "Ataque", "unit": "puntos", "source": "effective.flat", "meaning": "Daño plano (puntos)", "status": "effective"},
	{"id": "additive", "label": "Daño aditivo", "category": "Ataque", "unit": "fracción", "source": "effective.additive", "meaning": "Daño aditivo (fracción)", "status": "effective"},
	{"id": "critChance", "label": "Probabilidad crítica", "category": "Ataque", "unit": "fracción", "source": "effective.critChance", "meaning": "Probabilidad crítica (fracción)", "status": "effective"},
	{"id": "critExtra", "label": "Daño crítico adicional", "category": "Ataque", "unit": "fracción", "source": "effective.critExtra", "meaning": "Daño crítico adicional (fracción)", "status": "effective"},
	{"id": "cooldown", "label": "Reducción de enfriamiento", "category": "Ataque", "unit": "fracción", "source": "effective.cooldown", "meaning": "Reducción de enfriamiento (fracción)", "status": "effective"},
	{"id": "resourceCost", "label": "Reducción de coste", "category": "Ataque", "unit": "fracción", "source": "effective.resourceCost", "meaning": "Reducción de coste (fracción)", "status": "effective"},
	{"id": "attacksPerSecond", "label": "Velocidad de ataque", "category": "Ataque", "unit": "ataques/s", "source": "effective.attacksPerSecond", "meaning": "Velocidad de ataque (ataques/s)", "status": "effective"},
	{"id": "healPerProc", "label": "Curación potencial", "category": "Previsión", "unit": "vida/proc", "source": "preview.healPerProc", "meaning": "Curación potencial (vida/proc)", "status": "preview_only"},
	{"id": "level", "label": "Nivel", "category": "Progresión", "unit": "nivel", "source": "progression.level", "meaning": "Nivel (nivel)", "status": "effective"},
	{"id": "paragonRank", "label": "Rango Paragon", "category": "Progresión", "unit": "nivel", "source": "progression.paragonRank", "meaning": "Rango Paragon (nivel)", "status": "effective"},
	{"id": "xp", "label": "Experiencia acumulada en el rango", "category": "Progresión", "unit": "XP", "source": "progression.xp", "meaning": "Experiencia acumulada en el rango (XP)", "status": "effective"},
	{"id": "required", "label": "Umbral de ascenso", "category": "Progresión", "unit": "XP", "source": "progression.required", "meaning": "Umbral de ascenso (XP)", "status": "effective"},
	{"id": "totalXp", "label": "Experiencia total", "category": "Progresión", "unit": "XP", "source": "progression.totalXp", "meaning": "Experiencia total (XP)", "status": "effective"},
	{"id": "areadmg", "label": "Daño de área", "category": "Legado", "unit": "%", "source": "legacy.P.areadmg", "meaning": "Daño de área (%)", "status": "legacy_only"},
	{"id": "exp", "label": "Bono de experiencia", "category": "Legado", "unit": "%", "source": "legacy.P.exp", "meaning": "Bono de experiencia (%)", "status": "legacy_only"},
	{"id": "gf", "label": "Hallazgo de oro", "category": "Legado", "unit": "%", "source": "legacy.P.gf", "meaning": "Hallazgo de oro (%)", "status": "legacy_only"},
	{"id": "ms", "label": "Movimiento", "category": "Legado", "unit": "%", "source": "legacy.P.ms", "meaning": "Movimiento (%)", "status": "legacy_only"},
	{"id": "elite", "label": "Daño a élites", "category": "Legado", "unit": "%", "source": "legacy.P.elite", "meaning": "Daño a élites (%)", "status": "legacy_only"},
	{"id": "regen", "label": "Regeneración de vida", "category": "Legado", "unit": "vida/s", "source": "legacy.P.regen", "meaning": "Regeneración de vida (vida/s)", "status": "legacy_only"},
	{"id": "lph", "label": "Vida por golpe", "category": "Legado", "unit": "vida/golpe", "source": "legacy.P.lph", "meaning": "Vida por golpe (vida/golpe)", "status": "legacy_only"},
	{"id": "resource", "label": "Recurso actual", "category": "Sin equivalencia", "unit": "puntos", "source": "unmapped.resource", "meaning": "Recurso actual (puntos)", "status": "unmapped"},
	{"id": "status", "label": "Estado del actor", "category": "Sin equivalencia", "unit": "puntos", "source": "unmapped.status", "meaning": "Estado del actor (puntos)", "status": "unmapped"},
	{"id": "elementDamage", "label": "Daño por elemento", "category": "Sin equivalencia", "unit": "puntos", "source": "unmapped.elementDamage", "meaning": "Daño por elemento (puntos)", "status": "unmapped"},
]

static func list_stats() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	result.assign(ROWS.duplicate(true))
	return result

static func get_stat(id: String) -> Dictionary:
	for row in ROWS:
		if id == row.id:
			return row.duplicate(true)
	return {}
