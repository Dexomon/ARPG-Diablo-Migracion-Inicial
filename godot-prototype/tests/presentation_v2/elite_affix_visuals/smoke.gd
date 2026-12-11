extends SceneTree
const View=preload("res://scripts/presentation_v2/elite_affix_visuals/affix_view.gd")
func _initialize()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	for row in v.catalog():
		var dto:={"confirmed":true,"visitId":"fixture","revision":1,"entries":[{"confirmed":true,"id":"event","affixId":row.id,"position":Vector3.ZERO,"state":"warning","remainingMs":500}]}
		if row.shape=="circle": dto.entries[0]["radius"]=2.0
		if not v.consume(dto) or v.consume(dto): failed+=1
		if v.inspection().active!=1: failed+=1
		if v.icon(row.id)==null: failed+=1
		dto.revision=2
		dto.entries[0].state="ended"
		dto.entries[0].erase("radius")
		if not v.consume(dto) or v.inspection().active!=0: failed+=1
		v.clear()
	v.release()
	if v.get_child_count()!=0: failed+=1
	v.free()
	print("AFFIX_VIEW failed=",failed)
	quit(0 if failed==0 else 1)
