extends RefCounted

# Non-canonical arena exercise, not the story of Edran.
const TRAINING = {
	"id": "arena_training",
	"title": "La prueba del refugio",
	"objectives": [
		{"event":"enemy_defeated", "target":"skeleton", "count":3, "label":"Derrotar esqueletos"},
		{"event":"enemy_defeated", "target":"skeleton_king", "count":1, "label":"Derrotar al jefe"},
		{"event":"npc_talk", "target":"training_keeper", "count":1, "label":"Regresar con el instructor"}
	]
}

static func get_quest(id: String) -> Dictionary:
	return TRAINING.duplicate(true) if id == TRAINING.id else {}
