extends SceneTree
const World = preload("res://scripts/world_core/world_catalog.gd")
const Waypoints = preload("res://scripts/waypoint_core/catalog.gd")
func _initialize() -> void:
	var names:Dictionary={}
	var failures:=0
	var checks:=0
	for zone in World.list_zones():
		var label:=World.display_name(zone.id)
		checks+=1
		if label.is_empty() or names.has(label):failures+=1
		names[label]=true
		checks+=1
		if zone.actIndex>=0 and (label==zone.name or World.display_name(zone.id,true).is_empty()):failures+=1
	checks+=1
	if World.DISPLAY_NAMES.size()!=35:failures+=1
	checks+=1
	if not World.validate_catalog():failures+=1
	checks+=1
	if Waypoints.list_waypoints().filter(func(w):return w.destinationSupported).size()!=6:failures+=1
	print("REGION_NAMES: ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
