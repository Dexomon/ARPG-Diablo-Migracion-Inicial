extends SceneTree
const K=preload("res://scripts/presentation_v2/v2_goblin_realm_art/realm_art.gd")
func _initialize()->void:
	for i in range(5):
		var r={"id":"goblin-realm/"+str(i),"confirmed":true,"visible":true,"discoveryConfirmed":true}
		var n=K.build(r,[{"cell":Vector2i.ZERO,"position":Vector3.ZERO,"kind":"chest_shell","decorativeApproved":true}],func(_r):return {"ok":true,"walkable":false})
		assert(n!=null and n.get_child_count()==1)
		n.free()
		r.discoveryConfirmed=false
		assert(K.build(r,[],func(_r):return {"ok":true})==null)
	quit()
