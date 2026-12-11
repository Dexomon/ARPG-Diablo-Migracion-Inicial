extends SceneTree
const Planner=preload("res://scripts/presentation_v2/creature_lod_bridge/lod_planner.gd")
const Preview=preload("res://scripts/presentation_v2/creature_lod_bridge/lod_preview.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var planner:=Planner.new()
	for n in [32,64,128,256]:
		planner.clear()
		var rows:Array=[]
		for i in range(n):
			rows.append({"id":"qa/%d"%i,"creatureId":"forest-wolf","distance":float(i%32),"semantic":"walk"})
		for frame in range(25):
			var plan:=planner.plan(rows)
			check(plan.entries.size()==n,"count")
			check(plan.swaps<=8,"swap cap")
			check(plan.fullSelectable<=32,"full cap")
			check(plan.animationCount<=64,"animation cap")
		var views:Array[Preview]=[]
		var plan:=planner.plan(rows)
		for row in plan.entries:
			var v:=Preview.new()
			root.add_child(v)
			check(v.apply(row),"preview")
			check(v.inspection().creatureId==row.creatureId,"identity")
			views.append(v)
		await process_frame
		for v in views: v.free()
		await process_frame
		check(planner.plan([rows[0],rows[0]]).is_empty(),"duplicate")
	quit(1 if failures else 0)
