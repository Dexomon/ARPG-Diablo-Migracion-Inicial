extends RefCounted
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const BIOMES:=["forest","ash","frost","citadel","abyss"]
# Proposal counts and simulation time limits, not economic balance values.
const FAMILIES:=[
	["defend","enclave","protection",[["signal","interact",1,25],["guard","defeat",5,75],["report","interact",1,25]]],
	["clear","camp","combat",[["scout","inspect",1,30],["clear","defeat",8,90]]],
	["rescue","shelter","rescue",[["locate","inspect",1,40],["escort","rescue",3,80],["return","interact",1,35]]],
	["relic","shrine","research",[["read","inspect",2,50],["study","inspect",3,60],["seal","interact",1,30]]],
	["roaming","watchtower","encounter",[["trail","inspect",2,45],["meet","defeat",4,65],["signal","interact",1,30]]],
	["survey","ruin","research",[["survey","inspect",2,45],["register","interact",1,35]]],
	["cipher","secret","research",[["clues","inspect",2,50],["decode","interact",1,35]]],
	["route","entrance","exploration",[["survey","inspect",2,45],["signpost","interact",1,35]]]]
static func _make(act:int,row:Array)->Dictionary:
	var zones:Array[String]=[]
	for region in Regions.list_regions():
		if region.actIndex!=act:
			continue
		for site in Sites.list_for_zone(region.zoneId):
			if site.kind==row[1]:
				zones.append(region.zoneId)
				break
	var phases:Array[Dictionary]=[]
	for p in row[3]:
		phases.append({"id":p[0],"kind":p[1],"targetCount":p[2],"timeoutSeconds":p[3]})
	return {"id":"event/"+BIOMES[act]+"/"+row[0],"siteKind":row[1],"zoneIds":zones,"minLevel":act*14+1,
		"phases":phases,"rewardKind":row[2],"source":"proposal"}
static func get_event(id:String)->Dictionary:
	if id.length()>64 or id.get_slice_count("/")!=3 or id.get_slice("/",0)!="event":
		return {}
	var act:=BIOMES.find(id.get_slice("/",1))
	if act<0:
		return {}
	for row in FAMILIES:
		if row[0]==id.get_slice("/",2):
			return _make(act,row)
	return {}
static func list_for_zone(zone_id:String)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var region:=Regions.get_region(zone_id)
	if region.is_empty():
		return out
	for row in FAMILIES:
		var event:=_make(region.actIndex,row)
		if zone_id in event.zoneIds:
			out.append(event)
	return out
