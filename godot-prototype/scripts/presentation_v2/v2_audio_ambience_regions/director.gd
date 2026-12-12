extends "res://scripts/presentation_v2/ambient_sound_expansion/director.gd"
## Replacement adapter, never an additional director. Existing 4 players only.
static func hub_id(act:int)->String:return "hub/act-"+str(act)
static func project(s:Dictionary)->Dictionary:
	var a=s.get("actIndex")
	if s.get("confirmed")!=true or not a is int or a<0 or a>=5 or not s.get("zoneId") is String or not s.get("nowMs") is int or s.nowMs<0 or not s.get("paused") is bool or s.get("mode") not in MODES:return {}
	var env=s.get("ambientEnvironment")
	var biome=s.get("biome")
	if s.zoneId==hub_id(a):
		if biome!="refuge" or env!="settlement":return {}
	elif biome!=BIOMES[a] or env not in ENVIRONMENTS:return {}
	var result:=s.duplicate(true)
	result["environmentConfirmed"]=true
	return result
func _ambience_for(zone_id:String,biome:String)->String:
	for a in range(5):
		if zone_id==hub_id(a):return "refuge" if biome=="refuge" else ""
	return super._ambience_for(zone_id,biome)
func set_context(s:Dictionary)->bool:
	var p:=project(s)
	if p.is_empty():return false
	# Warmup is explicit; missing expanded hub loop must not silently start new players.
	if p.zoneId==hub_id(p.actIndex) and not _expanded.has(BIOMES[p.actIndex]+"_settlement"):return false
	return super.set_context(p)
func stop_region()->void:
	release_expansion()
