extends RefCounted
## FOOD: consulta pura; efectos guardados como datos legacy, nunca aplicados.
const Catalog := preload("exploration_catalog.gd")
const AUTH_KEYS := ["characterId","activeCharacterId","zoneId","npcId","actorAlive","level","stock"]
const MAX_STOCK := 1000000
# id, nombre, pez (clave exacta de fst), cantidad, duración, af legacy.
const RECIPES := [
	["sopa","Sopa de sardinas","Sardina",3,120,[{"id":"hp","v":10,"t":"p"},{"id":"regen","v":30,"t":"f"}]],
	["trucha","Trucha asada","Trucha",2,120,[{"id":"dmg","v":20,"t":"p"}]],
	["carpa","Carpa al horno","Carpa dorada",1,180,[{"id":"exp","v":30,"t":"p"},{"id":"gf","v":30,"t":"p"}]],
	["luna","Guiso lunar","Pez Luna",1,180,[{"id":"cdr","v":25,"t":"p"},{"id":"ms","v":15,"t":"p"}]],
	["sangre","Banquete de sangre","Pez de Sangre",1,120,[{"id":"dmg","v":50,"t":"p"},{"id":"aspd","v":20,"t":"p"}]]
]

static func list_recipes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in RECIPES:
		out.append(_record(row))
	return out

static func quote(recipe_id: String, authority: Dictionary) -> Dictionary:
	var recipe := {}
	if recipe_id.length() <= 32:
		for row in RECIPES:
			if row[0] == recipe_id:
				recipe = _record(row)
				break
	if recipe.is_empty():
		return _result(false,"unknown_recipe",{})
	if not _valid_authority(authority):
		return _result(false,"invalid_authority",recipe)
	if authority.characterId != authority.activeCharacterId:
		return _result(false,"inactive_character",recipe)
	if not authority.actorAlive:
		return _result(false,"actor_unavailable",recipe)
	if authority.zoneId != recipe.zoneId or authority.npcId != recipe.npcId:
		return _result(false,"npc_contact_required",recipe)
	for ingredient in recipe.ingredients:
		if authority.stock.get(ingredient.id,0) < ingredient.count:
			return _result(false,"insufficient_ingredients",recipe)
	return _result(true,"ok",recipe)

static func _record(row: Array) -> Dictionary:
	return {"id":row[0],"name":row[1],"npcId":"cocinero","zoneId":"i2",
		"ingredients":[{"id":row[2],"count":row[3]}],
		"output":{"id":row[0],"name":row[1],"kind":"fish-meal","durationSeconds":row[4],
			"legacyEffects":row[5].duplicate(true),"descriptive_only":true}}

static func _valid_authority(a: Dictionary) -> bool:
	if a.size() != AUTH_KEYS.size():
		return false
	for key in a:
		if typeof(key) != TYPE_STRING or not AUTH_KEYS.has(key):
			return false
	if not _id(a.characterId) or not _id(a.activeCharacterId) or not _id(a.zoneId) or not _id(a.npcId):
		return false
	if typeof(a.actorAlive) != TYPE_BOOL or typeof(a.level) != TYPE_INT or a.level < 1 or a.level > 70:
		return false
	if typeof(a.stock) != TYPE_DICTIONARY or a.stock.size() > Catalog.FISH.size():
		return false
	var known := {}
	for fish in Catalog.FISH:
		known[fish.id] = true
	for key in a.stock:
		if typeof(key) != TYPE_STRING or key.length() > 32 or not known.has(key):
			return false
		var count: Variant = a.stock[key]
		if typeof(count) != TYPE_INT or count < 0 or count > MAX_STOCK:
			return false
	return true

static func _id(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING or value.length() < 1 or value.length() > 80:
		return false
	for i in range(value.length()):
		var c: int = value.unicode_at(i)
		if not ((c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c in [58,47,95,45]):
			return false
	return true

static func _result(allowed: bool, reason: String, recipe: Dictionary) -> Dictionary:
	return {"allowed":allowed,"reason":reason,"ingredients":recipe.get("ingredients",[]).duplicate(true),
		"output":recipe.get("output",{}).duplicate(true)}
