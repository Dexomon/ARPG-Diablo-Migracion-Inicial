extends RefCounted
const Secret = preload("res://scripts/world_v2/dungeon_secret_routes/dungeon_secret_routes.gd")
const Treasure = preload("res://scripts/world_v2/regional_treasure_sites/treasure_sites.gd")
const CLUES := [
	["Una raíz atraviesa la lápida sin romperla.","El reflejo del sauce señala un mosaico seco.","El eco se corta al tercer goteo."],
	["La ceniza del umbral conserva una huella limpia.","En el dintel queda una sola brasa fría.","El basalto suena hueco entre dos vetas."],
	["La escarcha dibuja un cerrojo sin puerta.","Hay dos sombras bajo la columna de hielo.","Una gota de deshielo sube por la pared."],
	["Alguien gastó una baldosa junto al osario.","La veleta de cobre apunta al interior.","El agua canta detrás de la compuerta sellada."],
	["Una losa devuelve la luz de la antorcha.","Falta una estrella en la bóveda de obsidiana.","La sal violeta marca la última grieta."]
]

static func clue(candidate: Dictionary, evidence: Dictionary) -> Dictionary:
	var hint := Secret.hint(candidate,evidence)
	if hint.is_empty(): return {}
	var row := Secret.Variants.get_variant(candidate.variantId)
	var i := ["crypt","ruins","caverns"].find(row.activityId)
	if i<0: return {}
	hint.clue=CLUES[row.act][i]
	return hint

# Reference an eligible regional chest on return. Never duplicate it in the dungeon.
static func project(candidate: Dictionary, evidence: Dictionary, sources: Array, protected: Array=[]) -> Dictionary:
	var hint := clue(candidate,evidence)
	if hint.is_empty(): return {}
	var result := Secret.project(candidate,evidence,protected)
	if result.is_empty(): return {}
	var refs := []
	for source in sources:
		if not source is Dictionary or source.get("zone")!=result.returnZone or source.get("kind")!="buried": return {}
		var id: Variant=source.get("id")
		if not id is String or not id.begins_with("treasure/") or id in refs: return {}
		var site := Treasure.Sites.get_site(id.trim_prefix("treasure/"))
		if site.get("zoneId")!=result.returnZone or site.get("kind")!=Treasure.SITE_KINDS.buried: return {}
		refs.append(id)
	if refs.is_empty(): return {}
	refs.sort()
	result["clue"]=hint.clue
	result["sourceRef"]=refs[0]
	return result
