extends RefCounted
## Pure display DTO; not a Loot validator, inventory operation or grant.
const Items=preload("res://scripts/items/catalog.gd")
const Filter=preload("res://scripts/stash_core/filter_rules.gd")
const Service=preload("res://scripts/interior_core/service_catalog.gd")
const MaterialKit=preload("res://scripts/world_texture_presentation/world_materials.gd")
const ROOT:="res://assets/edran_loot_services_v2/"
const STYLE_ORDER:=["común","poco común","épico","legendario","mítico","primordial"]
const STATES:=["available","focused","blocked","busy","unknown"]
const LIMITS:={"low":16,"standard":32,"high":64}
var _data:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-loot-services-1": _data=raw
static func valid_id(value:Variant)->bool:
	return value is String and not value.strip_edges().is_empty() and value.length()<=128 and not value.contains("\n")
func service(key:String,biome:String)->Dictionary:
	var row:Dictionary=_data.get("services",{}).get(key,{})
	if row.is_empty() or biome not in MaterialKit.BIOMES: return {}
	if key!="stash" and Service.get_service(row.serviceId).is_empty(): return {}
	var result:=row.duplicate(true)
	result.merge({"visualKey":key,"biome":biome,"presentationOnly":key=="stash","footprint":Vector2(4.6,3.6),"clearance":0.75},true)
	return result
func state(key:String)->Dictionary:
	if key not in STATES: return {}
	var row:Dictionary=_data.get("states",{}).get(key,{})
	if row.is_empty(): return {}
	return row.merged({"iconPath":ROOT+key+".svg"})
func ground(raw:Dictionary)->Dictionary:
	if not valid_id(raw.get("id")) or not raw.get("baseId") is String or not raw.get("slot") is String: return {}
	var base:=Items.base(raw.baseId)
	if base.is_empty() or base.slot!=raw.slot: return {}
	if raw.get("rarity") not in Filter.RARITIES or raw.get("quality") not in Filter.QUALITIES: return {}
	if raw.get("state") not in STATES+["collected"]: return {}
	if not raw.get("displayName") is String or raw.displayName.strip_edges().is_empty() or raw.displayName.length()>120 or raw.displayName.contains("\n"): return {}
	if not raw.get("position") is Vector3 or not raw.position.is_finite() or raw.position.length()>100000: return {}
	var style_key:String="primordial" if raw.quality=="primordial" else raw.rarity
	var style:Dictionary=_data.get("styles",{}).get(style_key,{})
	if style.is_empty(): return {}
	var index:=STYLE_ORDER.find(style_key)
	return {"id":raw.id,"baseId":raw.baseId,"slot":raw.slot,"rarity":raw.rarity,"quality":raw.quality,"state":raw.state,
		"displayName":raw.displayName,"position":raw.position,"styleKey":style_key,"rank":index,"sides":int(style.sides),"color":style.color,
		"rarityIconPath":ROOT+"rarity_"+str(index)+".svg"}
func plan(rows:Array,view_origin:Vector3,quality:String)->Dictionary:
	if rows.size()>512 or not view_origin.is_finite() or view_origin.length()>100000 or not LIMITS.has(quality): return {}
	var ids:Dictionary={}
	var eligible:Array[Dictionary]=[]
	var collected:=0
	for raw in rows:
		if not raw is Dictionary: return {}
		var row:=ground(raw)
		if row.is_empty() or ids.has(row.id): return {}
		ids[row.id]=true
		if row.state=="collected":
			collected+=1
			continue
		row["distanceSq"]=row.position.distance_squared_to(view_origin)
		eligible.append(row)
	eligible.sort_custom(func(a,b):
		if (a.state=="focused")!=(b.state=="focused"): return a.state=="focused"
		if a.rank!=b.rank: return a.rank>b.rank
		if a.distanceSq!=b.distanceSq: return a.distanceSq<b.distanceSq
		return String(a.id)<String(b.id))
	var cap:int=LIMITS[quality]
	var omitted:=maxi(0,eligible.size()-cap)
	if eligible.size()>cap: eligible.resize(cap)
	return {"rows":eligible,"omitted":omitted,"collected":collected,"cap":cap}
