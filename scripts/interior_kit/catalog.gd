extends RefCounted
const World:=preload("res://scripts/world_core/world_catalog.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
const TYPES:={"hub":["refuge","inn"],"field":["camp"],"house":["dwelling","inn"],"basement":["crypt","workshop"],"cave":["cave"],"mine":["mine","workshop"],"ruins":["crypt","fortress"],"lair":["fortress","crypt"]}
const SAFE:={"i0":["workshop"],"i1":["workshop"],"i2":["inn","refuge"],"i3":["temple"]}
static func list_for_zone(zone_id:String)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for kind in _types(zone_id):
		out.append(make_room(zone_id,kind,6,6))
	return out
static func _types(zone_id:String)->Array:
	var zone:=World.get_zone(zone_id)
	if zone.is_empty(): return []
	return SAFE.get(zone_id,TYPES.get(zone.kind,[]))
static func make_room(zone_id:String,kind:String,width:int,height:int)->Dictionary:
	if width<4 or width>12 or height<4 or height>12 or kind not in _types(zone_id): return {}
	var region:=Regions.get_region(zone_id)
	return {"id":"room/%s/%s"%[zone_id,kind],"zoneId":zone_id,"kind":kind,"biome":region.get("biome","forest"),"width":width,"height":height}
static func validate(room:Dictionary)->bool:
	if room.size()!=6: return false
	for key in ["id","zoneId","kind","biome"]:
		if typeof(room.get(key))!=TYPE_STRING or room[key].length()>64: return false
	for key in ["width","height"]:
		if typeof(room.get(key))!=TYPE_INT: return false
	return room==make_room(room.zoneId,room.kind,room.width,room.height)
