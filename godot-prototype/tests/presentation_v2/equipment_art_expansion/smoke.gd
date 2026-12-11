extends SceneTree
const Kit=preload("res://scripts/presentation_v2/equipment_art_expansion/equipment_art.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for r in kit.catalog():
		for base_id in r.bases:
			for quality in Kit.QUALITIES:
				for lod in [0,1]:
					var item:={"confirmed":true,"baseId":base_id,"slot":r.slot,"quality":quality}
					var n:=kit.build_reference(item,r.classId,lod)
					if n==null: failed+=1
					else:
						if n.get_meta("report").baseId!=base_id: failed+=1
						n.free()
		if not kit.describe({"confirmed":false,"baseId":r.bases[0],"slot":r.slot,"quality":"ordinaria"},r.classId).is_empty(): failed+=1
	kit.clear()
	print("EQUIPMENT_ART failed=",failed)
	quit(0 if failed==0 else 1)
