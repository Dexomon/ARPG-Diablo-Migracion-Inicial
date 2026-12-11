extends SceneTree
const Kit=preload("res://scripts/presentation_v2/landmark_act5/kit.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for zone in kit.zone_ids():
		var dto:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/presentation_v2/landmark_act5/fixtures/"+zone+".json"))
		var p:=kit.plan(dto)
		if p.is_empty() or p.placements.size()!=3 or p!=kit.plan(dto): failed+=1
		for r in kit.catalog(zone):
			var full:=kit.build_landmark(r.id,0)
			var low:=kit.build_landmark(r.id,1)
			if full==null or low==null: failed+=1
			elif full.get_child_count()<=low.get_child_count(): failed+=1
			if full!=null: full.free()
			if low!=null: low.free()
		if not kit.plan(dto,[-1]).is_empty(): failed+=1
		if not p.is_empty():
			var reserved:Array=p.occupiedCells
			var next:=kit.plan(dto,reserved)
			for row in next.get("placements",[]):
				for cell in row.cells:
					if cell in reserved: failed+=1
	kit.clear()
	print("GODOT-051D failed=",failed)
	quit(0 if failed==0 else 1)
