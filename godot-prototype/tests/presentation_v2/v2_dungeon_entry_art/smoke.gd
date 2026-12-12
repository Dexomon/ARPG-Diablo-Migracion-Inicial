extends SceneTree
const Kit=preload("res://scripts/presentation_v2/v2_dungeon_entry_art/entry.gd")
func _initialize()->void:
	var rows=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_v2_dungeon_entry_art/variants.json"))
	var failures:=0
	for row in rows:
		for turn in range(4):
			var r:={"confirmed":true,"visible":true,"available":true,"id":row.id,"kind":row.kind,"returnConfirmed":true}
			var p:={"decorativeApproved":true,"position":Vector3.ZERO,"footprint":Vector2(6,6),"quarterTurn":turn}
			var n:=Kit.build(r,p)
			if n==null:failures+=1;continue
			if not n.find_children("*","CollisionObject3D",true,false).is_empty():failures+=1
			n.free()
			r.visible=false
			if Kit.build(r,p)!=null:failures+=1
	quit(1 if failures else 0)
