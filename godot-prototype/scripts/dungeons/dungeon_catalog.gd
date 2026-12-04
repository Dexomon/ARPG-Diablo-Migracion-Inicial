extends RefCounted
## Actividades de Edran v1. Cada consulta construye datos nuevos.


static func get_activity(activity_id: String) -> Dictionary:
	match activity_id:
		"crypt":
			var enemies: Array[String] = ["frágil", "normal"]
			return {"id": "crypt", "name": "Cripta del Velo Cenizo",
				"minLevel": 1, "roomCount": 5, "minRoomSize": 5, "maxRoomSize": 8,
				"enemyArchetypes": enemies, "bossArchetype": "jefe"}
		"ruins":
			var enemies: Array[String] = ["normal", "resistente", "élite"]
			return {"id": "ruins", "name": "Ruinas de la Aguja Partida",
				"minLevel": 10, "roomCount": 7, "minRoomSize": 6, "maxRoomSize": 9,
				"enemyArchetypes": enemies, "bossArchetype": "jefe"}
		"caverns":
			var enemies: Array[String] = ["frágil", "resistente", "élite"]
			return {"id": "caverns", "name": "Cavernas de la Raíz Umbría",
				"minLevel": 20, "roomCount": 9, "minRoomSize": 7, "maxRoomSize": 10,
				"enemyArchetypes": enemies, "bossArchetype": "jefe"}
		_:
			return {}


static func list_activities() -> Array:
	return [get_activity("crypt"), get_activity("ruins"), get_activity("caverns")]
