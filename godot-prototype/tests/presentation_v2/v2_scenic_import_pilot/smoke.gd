extends SceneTree
const S=preload("res://scripts/presentation_v2/v2_scenic_import_pilot/pilot.gd")
func _initialize()->void:
	var tiles:Array=[]
	for y in range(20):
		var row:Array=[];row.resize(20);row.fill(0);tiles.append(row)
	var p={"ok":true,"runtimeEnabled":false,"layout":{"zoneId":"f0","width":20,"height":20,"tiles":tiles},"origin":{"x":0,"y":0,"z":0},"tileSize":6.0,"sitePlacements":[{"siteId":"site","x":5,"y":5}]}
	var surfaces=[{"confirmed":true,"visible":true,"cell":Vector2i(10,10)}]
	var q:=S.plan(p,[],{Vector2i(10,10):true},[],surfaces,func(_r):return {"ok":true})
	assert(not q.is_empty() and q.surfaces.size()==1)
	q=S.plan(p,[],{},[],surfaces,func(_r):return {"ok":true})
	assert(not q.is_empty() and q.surfaces.is_empty())
	p.runtimeEnabled=true
	assert(S.plan(p,[],{},[],surfaces,func(_r):return {"ok":true}).is_empty())
	quit()
