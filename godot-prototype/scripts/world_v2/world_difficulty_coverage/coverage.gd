extends RefCounted
const Difficulty = preload("res://scripts/world_v2/regional_difficulty_projection/difficulty_projection.gd")
const Activities = preload("res://scripts/activities/activity_catalog.gd")
const Fixture = Difficulty.Adapter.Fixture

# Geometry is fixed by A, never silently clamped from combat difficulty.
static func describe(m: Dictionary, quote: Dictionary) -> Dictionary:
	var c: Variant=quote.get("context")
	if not c is Dictionary or Activities.entry_quote(c)!=quote or c.seed!=m.get("seed"): return {}
	var request := Difficulty.request(m,c.level,c.difficultyIndex)
	if request.is_empty(): return {}
	return {"request":request,"requiresAuthority":true,"runtimeEnabled":false}
