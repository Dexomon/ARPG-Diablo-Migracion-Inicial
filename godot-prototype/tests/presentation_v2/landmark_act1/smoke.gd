extends SceneTree
const Kit=preload("res://scripts/presentation_v2/landmark_act1/landmark_kit.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for zone in Kit.ZONES:
		var dto:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/presentation_v2/world_placement/fixtures/"+zone+".json"))
		var p:=kit.plan(dto)
		if p.is_empty() or p.placements.size()!=3 or p!=kit.plan(dto): failed+=1
		for r in kit.catalog(zone):
			var full:=kit.build_landmark(r.id,0)
			var low:=kit.build_landmark(r.id,1)
			if full==null or low==null: failed+=1
			elif full.get_child_count()<=low.get_child_count(): failed+=1
			if full!=null: full.free()
			if low!=null: low.free()
		var stage:=kit.build(dto,0)
		if stage==null: failed+=1
		else:
			if stage.get_child_count()!=3: failed+=1
			stage.free()
		if not kit.plan(dto,[-1]).is_empty(): failed+=1
	kit.clear()
	print("LANDMARK_ACT1 failed=",failed)
	quit(0 if failed==0 else 1)
