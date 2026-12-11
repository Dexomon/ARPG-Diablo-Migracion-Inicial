extends SceneTree
const M=preload("res://scripts/presentation_v2/v2_gate_waypoint_readability/markers.gd")
func _initialize()->void:
	var p:={"layout":{"gates":[{"gateId":"g1","toZone":"f0","x":2,"y":3},{"gateId":"g2","toZone":"town","x":5,"y":6}]},"waypoint":{"id":"waypoint/hub/act-0","x":4,"y":5}}
	var rows:=M.markers(p,{"f0":"Bosque"},["f0","town"],{"gateId":"g1","toZone":"f0"},true)
	var good:=rows.size()==3
	if good:
		good=rows[0].status=="access_confirmed" and rows[0].near and rows[1].status=="frontier" and rows[2].status=="landmark_only" and rows[2].near
	var denied:=M.markers(p,{"f0":"Bosque"},[],{"gateId":"g1","toZone":"town"})
	if denied.size()!=3 or denied[0].status!="unavailable" or denied[0].near:good=false
	quit(0 if good else 1)
