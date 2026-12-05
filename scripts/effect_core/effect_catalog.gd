extends RefCounted

# [legacy field, duration ms, tick interval ms]. Instant rows are notifications.
const ROWS := {
	"fire":["poi",4000,500], "poison":["poi",6000,500],
	"ice":["slow",3000,0], "shock":["shock",900,0], "void":["mk",5000,0],
	"curse":["mk",6000,0], "shield":["sh",5000,0], "blood":["",0,0],
	"heal":["",0,0], "chain":["",0,0], "ward":["inv",0,0], "haste":["buff",0,0]
}

static func get_effect(id: String) -> Dictionary:
	if not ROWS.has(id):
		return {}
	var r: Array = ROWS[id]
	return {"id":id,"group":r[0],"durationMs":r[1],"tickMs":r[2],"source":"main.js:902-915"}

static func list_effects() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in ROWS:
		result.append(get_effect(id))
	return result
