extends SceneTree
const P=preload("res://scripts/presentation_v2/world_v2_scenic_adapter/adapter.gd")
func _initialize()->void:
	for zone in P.ZONES:
		var biome:String=P.ZONES[zone]
		for key in P.ART:
			var a:Dictionary=P.ART[key]
			if a.biome!=biome:continue
			for lod in [0,1]:
				var c:={"confirmed":true,"includesMembers":true,"zoneId":zone,"biome":biome,"origin":Vector3.ZERO,"tileSize":2.0}
				var row:={"confirmed":true,"id":"fixture","siteVisible":true,"siteId":"site-fixture","assetId":key,"cell":Vector2i(10,10),"siteCell":Vector2i(8,8),"lod":lod,"quarterTurn":0}
				var accepted:=P.plan(c,[row],func(_r):return {"ok":true})
				assert(accepted.rows.size()==1)
				var blocked:=P.plan(c,[row],func(_r):return {"ok":false})
				assert(blocked.rows.is_empty() and blocked.skipped.size()==1)
				row.siteVisible=false
				var hidden:=P.plan(c,[row],func(_r):return {"ok":true})
				assert(hidden.rows.is_empty() and hidden.skipped.is_empty())
	quit()
