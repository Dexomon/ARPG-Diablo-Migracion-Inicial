extends RefCounted

const Artisan = preload("res://scripts/ui/artisan_panel.gd")
const Meals = preload("res://scripts/exploration_core/recipes.gd")

## Optional unlock data comes from A. An absent unlock remains unknown.
static func forge(workshop, inventory, learned: Dictionary = {}) -> Array:
	var state: Dictionary = workshop.snapshot()
	var rows := []
	for category in Artisan.RECIPES:
		var slot: String = category[0]
		var quote: Dictionary = workshop.quote("fabricate",{"slot":slot})
		var materials := []
		for key in quote.get("cost",{}):
			var owned: Variant = state.get("economy",{}).get("stock",{}).get(key,state.get("shop",{}).get("wallet",{}).get(key))
			materials.append({"id":key,"name":Artisan.CURRENCIES.get(key,key),"owned":owned,"required":quote.cost[key]})
		rows.append({"id":"forge/"+slot,"artisan":"Herrería","slot":slot,"name":category[1],
			"learned":learned.get("forge/"+slot),"materials":materials,"outcome":"random",
			"description":"Pieza de la categoría elegida. Los afijos y la rareza se determinan al fabricar.",
			"requirements":"Espacio en la mochila","eligible":not quote.is_empty() and not materials.is_empty() and inventory.bag().size()<inventory.capacity,
			"action":"fabricate","fields":{"slot":slot}})
	return rows

static func cooking() -> Array:
	var rows := []
	for meal in Meals.list_recipes():
		var materials := []
		for ingredient in meal.ingredients:
			materials.append({"id":ingredient.id,"name":ingredient.id,"owned":null,"required":ingredient.count})
		rows.append({"id":"cook/"+meal.id,"artisan":"Cocina","slot":"","name":meal.name,"learned":null,
			"materials":materials,"outcome":"fixed","description":meal.output.name,
			"requirements":"Efectos de cocina pendientes de aprobación.","eligible":false,"action":"","fields":{}})
	return rows

static func valid(row: Variant) -> bool:
	if not row is Dictionary: return false
	for field in ["id","artisan","name","description","requirements","action","slot"]:
		if not row.get(field) is String: return false
	if row.id.is_empty() or row.name.is_empty() or row.get("outcome") not in ["fixed","random"]: return false
	if row.get("learned") != null and not row.learned is bool: return false
	if not row.has("learned"): return false
	if not row.get("eligible") is bool or not row.get("materials") is Array or not row.get("fields") is Dictionary: return false
	var ids := {}
	for m in row.materials:
		if not m is Dictionary or not m.get("id") is String or not m.get("name") is String or ids.has(m.id): return false
		if not m.get("required") is int or m.required < 0: return false
		if m.get("owned") != null and (not m.owned is int or m.owned<0): return false
		ids[m.id] = true
	return true

static func available(row: Dictionary) -> bool:
	if not valid(row) or not row.eligible or row.learned != true or row.action != "fabricate" or row.artisan != "Herrería": return false
	if row.materials.is_empty() or row.fields != {"slot":row.slot} or row.id != "forge/"+row.slot: return false
	for m in row.materials:
		if m.get("owned")==null or m.owned < m.required: return false
	return true
