extends SceneTree
const K=preload("res://scripts/presentation_v2/v2_dungeon_interior_kits/interior.gd")
func _initialize()->void:
	var rows=[{"cell":Vector2i(1,2),"position":Vector3(1,0,2),"role":"room","visible":true,"decorativeApproved":true},{"cell":Vector2i(2,2),"position":Vector3(2,0,2),"role":"chamber","visible":true,"decorativeApproved":true,"discoveryConfirmed":false}]
	var p=K.plan({"confirmed":true,"visible":true,"biome":"forest"},rows,func(_r):return {"ok":true,"walkable":false})
	assert(p.rows.size()==1)
	var n=K.build(p)
	assert(n!=null and n.get_child_count()==1)
	n.free()
	assert(K.plan({"confirmed":true,"visible":true,"biome":"forest"},rows,func(_r):return {"ok":true,"walkable":true}).rows.is_empty())
	quit()
