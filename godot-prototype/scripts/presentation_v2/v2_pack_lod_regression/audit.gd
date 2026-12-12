extends RefCounted
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const PackVisual=preload("res://scripts/presentation_v2/regional_pack_visual_identity/projection.gd")
## Presentation audit only, not spawn eligibility.
static func group_id(id:String,zone:String)->String:
	if id=="guardian-v2/"+zone:return id
	var parts:=id.split("/")
	if parts.size()!=4 or parts[0]!="pack-v2" or parts[1]!=zone or not parts[2].is_valid_int() or not parts[3].is_valid_int():return ""
	return "pack-v2/%s/%s"%[zone,parts[2]]
static func audit(projection:Dictionary,observed:Array,registry:Registry)->Dictionary:
	var layout=projection.get("layout")
	var members=projection.get("members")
	var creatures=projection.get("creatures")
	if projection.get("ok")!=true or not layout is Dictionary or not members is Array or not creatures is Dictionary:return {}
	var zone:=str(layout.get("zoneId",""))
	if zone.is_empty():return {}
	var roster:Dictionary={}
	var groups:Dictionary={}
	for m in members:
		if not m is Dictionary:return {}
		var id:=str(m.get("id",""))
		var key:=group_id(id,zone)
		if key.is_empty() or roster.has(id) or not creatures.has(id) or not creatures[id] is Dictionary:return {}
		roster[id]={"key":key,"creatureId":str(creatures[id].get("creatureId","")),"guardian":key.begins_with("guardian-v2/")}
		groups[key]=int(groups.get(key,0))+1
	var issues:Array[String]=[]
	for key in groups:
		var count:int=groups[key]
		if (key.begins_with("guardian-v2/") and count!=1) or (not key.begins_with("guardian-v2/") and (count<6 or count>15)):issues.append("candidate_group_size:"+key)
	var checked:Dictionary={}
	var active:Array[Dictionary]=[]
	var hidden:=0
	var known_paths:Dictionary={}
	for obs in observed:
		if not obs is Dictionary or obs.get("confirmed")!=true or not obs.get("id") is String:return {}
		var id:String=obs.id
		if not roster.has(id) or checked.has(id) or obs.get("state") not in ["active","dormant","pending","dead"]:return {}
		checked[id]=true
		if obs.state!="active":hidden+=1;continue
		var row:Dictionary=roster[id]
		var requested:=0 if row.guardian else 1
		var record:=registry.lookup(row.creatureId,requested)
		var model_path:=str(obs.get("observedResourcePath",""))
		if not model_path.is_empty():known_paths[model_path]=true
		active.append({"id":id,"group":row.key,"guardian":row.guardian,"candidateLod":requested,"registryAvailable":not record.is_empty(),"candidatePath":str(record.get("resourcePath","")),"observedPath":model_path,"actualConfirmed":not model_path.is_empty(),"role": "Líder" if obs.get("leader")==true else ""})
	return {"issues":issues,"active":active,"hiddenObservations":hidden,"unobserved":roster.size()-checked.size(),"groups":groups.size(),"uniqueObservedPaths":known_paths.size(),"runtimeEnabled":false}
static func contrast_outline(background:Color)->Color:
	var linear:=background.srgb_to_linear()
	var luminance:=linear.r*.2126+linear.g*.7152+linear.b*.0722
	return Color.WHITE if 1.05/(luminance+.05)>=(luminance+.05)/.05 else Color.BLACK
