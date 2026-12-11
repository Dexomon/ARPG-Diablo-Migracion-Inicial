extends SceneTree
const Kit=preload("res://scripts/presentation_v2/environment_dressing/dressing.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for act in range(5):
		var folder:="world_placement" if act==0 else "landmark_act"+str(act+1)
		var path:="res://tests/presentation_v2/"+folder+"/fixtures/f"+str(act)+".json"
		var dto:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		for quality in ["low","standard","high"]:
			var p:=kit.plan(dto,[],quality)
			if p.is_empty() or p.placements.size()>128 or p!=kit.plan(dto,[],quality): failed+=1
			if p.is_empty(): continue
			var next:=kit.plan(dto,p.occupiedCells,quality)
			for row in next.get("placements",[]):
				if row.cell in p.occupiedCells: failed+=1
			var stage:=kit.build(dto,[],quality,1)
			if stage==null: failed+=1
			else:
				if stage.get_child_count()>12: failed+=1
				stage.free()
		if not kit.plan(dto,[-1]).is_empty(): failed+=1
	kit.clear()
	print("DRESSING failed=",failed)
	quit(0 if failed==0 else 1)
