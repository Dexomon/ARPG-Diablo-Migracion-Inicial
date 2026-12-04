extends RefCounted
const World = preload("res://scripts/world_core/world_catalog.gd")
const Services = preload("res://scripts/interior_core/service_catalog.gd")
const SERVICE_IDS := [
	["herrero-equipment", "armero-sharpen"],
	["mercader-shop", "joyero-gems"],
	["tablon-quests", "cocinero-stew", "posadero-quests"],
	["mapa-routes", "sacerdote-minor"]]
const PROPS := [
	["forge", "anvil", "rack", "rack", "barrel", "table", "crate", "table", "barrel", "crate"],
	["shelf", "shelf", "shelf", "counter", "crate", "barrel", "rug", "lamp", "lamp", "crate"],
	["table", "bench", "bench", "fire", "board", "shelf", "rug", "bench", "barrel", "banner", "lamp"],
	["altar", "candle", "candle", "bench", "bench", "pillar", "pillar", "rug", "lamp", "lamp", "banner", "banner"]]

static func get_interior(id: String) -> Dictionary:
	var zone := World.get_zone(id)
	if zone.get("kind") != "interior": return {}
	var index := int(id.substr(1))
	var markers: Array[Dictionary] = []
	for service_id in SERVICE_IDS[index]:
		var service := Services.get_service(service_id)
		markers.append({"id": service.npcId, "kind": "npc", "serviceId": service.id})
	var props: Array[String] = []
	props.assign(PROPS[index])
	return {"id": id, "name": zone.name, "returnZone": "town", "worldService": zone.services[0],
		"services": markers, "props": props}

static func list_interiors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(4): out.append(get_interior("i" + str(i)))
	return out
