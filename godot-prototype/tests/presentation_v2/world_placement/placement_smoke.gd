extends SceneTree
const Bridge=preload("res://scripts/presentation_v2/world_placement/world_placement.gd")
const BASE:="res://tests/presentation_v2/world_placement/fixtures/"
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var bridge:=Bridge.new()
	var reference:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/presentation_v2/world_placement/reference_results.json"))
	for id in ["f0","c0","h0","r0","m0","s0","l0"]:
		var layout:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+id+".json"))
		var copy:=layout.duplicate(true)
		for quality in ["low","standard","high"]:
			var p:=bridge.plan(layout,quality)
			check(not p.is_empty(),"plan "+id)
			if p.is_empty(): continue
			check(p==bridge.plan(layout,quality),"determinism")
			check(layout==copy,"immutable")
			check(p.summary.instances<=512 and p.summary.triangleEstimateLod0<=60000,"caps")
			for key in reference.expectedSummaries[id][quality]:
				check(int(p.summary[key])==int(reference.expectedSummaries[id][quality][key]),"oracle parity "+id+"/"+quality+"/"+key)
			var cells:Dictionary={}
			for sector in p.sectors:
				check(sector.placements.size()<=p.summary.sectorCap,"sector cap")
				for item in sector.placements:
					for key in item.cells:
						check(not cells.has(key),"no overlap")
						cells[key]=true
			check(cells.size()==p.summary.occupiedCells,"occupied")
		var stage:=bridge.build(layout,1,"standard",[layout.sectors[0].id])
		check(stage!=null,"build")
		if stage!=null:
			root.add_child(stage)
			check(stage.get_child_count()==1,"sector selection")
			var report:Dictionary=stage.get_meta("report")
			check(report.fallbacks==0,"imported assets")
			for child in stage.get_children():
				for batch in child.get_children(): check(batch is MultiMeshInstance3D,"visual only")
			stage.queue_free()
			await process_frame
			check(not is_instance_valid(stage),"cleanup")
		var invalid:=layout.duplicate(true)
		invalid.entrance.x=-1
		check(bridge.plan(invalid).is_empty(),"reject invalid")
		check(bridge.build(layout,2)==null,"reject lod")
	bridge.clear()
	print("PLACEMENT_SMOKE ",checks-failures,"/",checks)
	quit(1 if failures else 0)
