extends SceneTree
const View=preload("res://scripts/presentation_v2/quest_event_feedback/quest_feedback.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	var row:={"id":"regional-quest-v2/f1/survey","visible":true,"title":"Muestra","state":"active","kind":"inspect","steps":[{"id":"regional-quest-v2/f1/survey/inspect-1","visible":true,"label":"Objetivo de muestra","current":0,"target":1},{"id":"regional-quest-v2/f1/survey/inspect-2","visible":false}]}
	var dto:={"confirmed":true,"visitId":"fixture","revision":1,"fixture":true,"entries":[row,{"id":"hidden","visible":false}]}
	if not v.configure(dto): failed+=1
	if v.inspection().entries.size()!=1 or v.inspection().entries[0].steps.size()!=1: failed+=1
	if not v.marker_descriptor("hidden").is_empty() or v.configure(dto): failed+=1
	for p in ["standard","high_contrast","large_text","reduced"]:
		if not v.preset(p): failed+=1
	v.clear()
	v.free()
	print("QUEST_FEEDBACK failed=",failed)
	quit(0 if failed==0 else 1)
