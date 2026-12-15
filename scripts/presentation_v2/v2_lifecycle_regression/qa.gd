extends RefCounted
## Inspects ownership, signal cardinality and UI after deferred frees have completed.
static func inspect(scene,expected:String)->Dictionary:
	var issues:Array[String]=[]
	var view=scene.get("_view")
	var population=scene.get("_population")
	var nested=scene.get("_dungeon")
	var map=scene.get("_dungeon_map")
	var region_map=scene.get("_map")
	var progress=scene.get("_rift_progress")
	if expected=="nested":
		if is_instance_valid(view) or is_instance_valid(population) or not is_instance_valid(nested) or not is_instance_valid(map):issues.append("nested_ownership")
		if is_instance_valid(region_map) and region_map.visible:issues.append("region_map_visible")
		if is_instance_valid(nested) and nested.get_signal_connection_list("defeat_recorded").size()!=1:issues.append("nested_signal_count")
	elif expected=="region":
		if not is_instance_valid(view) or not is_instance_valid(population) or is_instance_valid(nested) or is_instance_valid(map):issues.append("region_ownership")
		if is_instance_valid(region_map) and not region_map.visible:issues.append("region_map_hidden")
		if is_instance_valid(progress) and progress.visible:issues.append("stale_rift_progress")
		if is_instance_valid(population):
			if population.get_signal_connection_list("defeat_recorded").size()!=1:issues.append("contract_signal_count")
			if population.get_signal_connection_list("member_defeated").size()>1:issues.append("duplicate_event_signal")
			if population.inspection().get("balanced")!=true:issues.append("unbalanced_population")
	else:return {}
	return {"issues":issues,"scope":expected,"checkedAfterDeferredFree":true,"memoryLeakCertified":false}
static func released(refs:Array)->bool:
	for r in refs:
		if not r is WeakRef or r.get_ref()!=null:return false
	return true
