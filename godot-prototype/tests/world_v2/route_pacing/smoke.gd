extends SceneTree
const P = preload("res://scripts/world_v2/route_pacing/route_pacing.gd")
const W = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize() -> void:
	var errors:=0
	var cases:=0
	for region in W.list_regions():
		for seed in range(30):
			var r:=P.measure(region.id,seed,region.actIndex*14+1+seed%14,seed%4)
			cases+=1
			if not r.get("valid",false):
				errors+=1
				continue
			if r.floorCount<=0 or r.uncoveredFloorCells<0 or r.uncoveredFloorCells>r.floorCount or not r.internalQaOnly:
				errors+=1
			if r.memberCount<0 or r.routeStats.is_empty():
				errors+=1
		var cmp:=P.compare_same_seed(region.id,17,region.actIndex*14+1,0,3)
		if cmp.is_empty() or not cmp.sameGeometry:
			errors+=1
	print("070B cases=",cases," errors=",errors)
	quit(0 if errors==0 else 1)
