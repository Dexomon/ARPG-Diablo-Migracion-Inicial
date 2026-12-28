extends SceneTree
## Run after importing the GLB assets. No gameplay or profile required.
const Cover = preload("res://scripts/landscapes_c/understory.gd")
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
const Profiles = preload("res://scripts/landscapes_c/profiles.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var layout := {"zoneId":"f0","width":18,"height":18,"tiles":[],"seed":20261226}
	var spare: Array[Vector2i] = []
	for y in 18:
		var row := PackedInt32Array()
		for x in 18:
			row.append(1 if x==1 else 0)
			if x>=2 and x<17 and y>0 and y<17 and x!=8 and y!=9:
				spare.append(Vector2i(x,y))
		layout.tiles.append(row)
	var before := layout.duplicate(true)
	for zone in Profiles.DISTRICTS:
		if zone.begins_with("hub/"): continue
		layout.zoneId = zone
		var verge: String = Profiles.DISTRICTS[zone][3]
		var size := 9.0 if zone.begins_with("f") else 6.0
		var full := Cover.plan(layout,size,verge,spare,false)
		var mobile := Cover.plan(layout,size,verge,spare,true)
		check(full==Cover.plan(layout,size,verge,spare,false),zone+" repeatability")
		check(full.size()>0 and full.size()<=9,zone+" sector count")
		var counts := {}
		for sector in mobile:
			for species in mobile[sector]:
				var rows: Array = mobile[sector][species]
				for item in rows:
					check(item in full[sector][species],zone+" stable mobile subset")
					var pose: Transform3D = item[0]
					var point := Vector2(pose.origin.x,pose.origin.z)/size+Vector2(9,9)
					var cell := Vector2i(point.floor())
					check(cell in spare and pose.is_finite(),zone+" exclusions")
					var delta := (point-Vector2(cell)-Vector2.ONE*.5).abs()*size
					check(maxf(delta.x,delta.y)<=size*.5-.679,zone+" clearance")
					counts[cell] = int(counts.get(cell,0))+1
					check(counts[cell]<=4,zone+" mobile budget")
		var layer := Landscape.new()
		layer._veils.append_array(Cover.install(layer,mobile,true))
		check(layer.get_child_count()>0 and layer.get_child_count()<=18,zone+" batches")
		for amount in [0,25,100]:
			layer.set_ambient_density(amount)
			for batch in layer._veils:
				check(batch.mesh!=null and batch.visible_instance_count==roundi(batch.instance_count*amount*.01),zone+" density")
		layer.free()
	layout.zoneId = "f0"
	check(before==layout,"unchanged input")
	print("Regional cover failures: ",failures)
	quit(1 if failures else 0)
