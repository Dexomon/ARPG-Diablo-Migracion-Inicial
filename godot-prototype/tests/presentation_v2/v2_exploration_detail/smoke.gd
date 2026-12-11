extends SceneTree
const Detail=preload("res://scripts/presentation_v2/v2_exploration_detail/detail.gd")
func _initialize()->void:
	var failures:=0
	var biomes:=["forest","ash","frost","citadel","abyss"]
	for i in range(5):
		var context:={"confirmed":true,"includesMembers":true,"zoneId":"f"+str(i),"biome":biomes[i],"origin":Vector3.ZERO,"tileSize":6.0}
		var props:=[{"confirmed":true,"id":"visible","siteId":"site","siteVisible":true,"siteCell":Vector2i(5,5),"cell":Vector2i(6,5),"assetId":"art-v2/"+biomes[i]+"/ruin","lod":1,"quarterTurn":0}]
		var surfaces:=[{"confirmed":true,"visible":true,"cell":Vector2i(6,5)},{"confirmed":true,"visible":true,"cell":Vector2i(7,5)},{"confirmed":true,"visible":false,"cell":Vector2i(8,5)},{"confirmed":true,"visible":true,"cell":Vector2i(9,5)}]
		var p:=Detail.plan(context,props,surfaces,func(rect:Rect2i):return {"ok":not rect.has_point(Vector2i(9,5))})
		if p.is_empty() or p.props.size()!=1 or p.surfaces.size()!=1:failures+=1;continue
		var root_node:=Detail.build(p)
		if root_node==null:failures+=1;continue
		if not root_node.find_children("*","CollisionObject3D",true,false).is_empty():failures+=1
		if root_node.find_children("*","MultiMeshInstance3D",true,false).is_empty():failures+=1
		root_node.free()
	quit(1 if failures else 0)
