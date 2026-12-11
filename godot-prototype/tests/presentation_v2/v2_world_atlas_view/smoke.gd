extends SceneTree
const Atlas=preload("res://scripts/presentation_v2/v2_world_atlas_view/atlas.gd")
func _initialize()->void:
	var frame:=Atlas.project(["f0","h0","hub/act-0"],["f0","h0","hub/act-0"],[["f0","h0"],["f0","hub/act-0"],["f0","l0"]],["hub/act-0","f0","h0"])
	var good:=not frame.is_empty() and frame.nodes.size()==40 and frame.edges.size()==2 and frame.route_confirmed and not frame.travel_enabled
	var denied:=Atlas.project(["f0","h0"],["f0"],[["f0","h0"]],["f0","h0"])
	if denied.is_empty() or denied.route_confirmed or not denied.route.is_empty():good=false
	for n in frame.nodes:
		if not n.known and n.title!="No descubierto":good=false
	quit(0 if good else 1)
