extends RefCounted
## Static descriptors, not unlocks or travel authorizations.
const World := preload("res://scripts/world_core/world_catalog.gd")
const Regions := preload("res://scripts/region_core/region_catalog.gd")
const Landmarks := preload("res://scripts/landmark_core/catalog.gd")
const VERSION := "edran-waypoint-1"
const HUB_ID := "waypoint/town"

static func get_waypoint(id: String) -> Dictionary:
	if id.length()>24 or not id.begins_with("waypoint/"): return {}
	var zone_id:=id.trim_prefix("waypoint/")
	var zone:=World.get_zone(zone_id)
	if zone.is_empty() or zone.kind=="interior": return {}
	var region:=Regions.get_region(zone_id)
	var landmarks:=Landmarks.list_for_zone(zone_id)
	return {"id":id,"zoneId":zone_id,"name":"Piedra de tránsito · "+zone.name if zone_id!="town" else "Transportador del Refugio",
		"zoneName":zone.name,"kind":zone.kind,"actIndex":zone.actIndex,"minLevel":1 if region.is_empty() else region.minLevel,
		"referenceId":"" if landmarks.is_empty() else landmarks[0].id,
		"destinationSupported":zone_id=="town" or zone.kind=="field"}

static func for_zone(zone_id: String) -> Dictionary:
	if zone_id.length()>4: return {}
	return get_waypoint("waypoint/"+zone_id)

static func list_waypoints() -> Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for z in World.list_zones():
		var row:=for_zone(z.id)
		if not row.is_empty(): rows.append(row)
	return rows
