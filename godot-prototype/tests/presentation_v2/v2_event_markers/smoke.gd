extends SceneTree
const M=preload("res://scripts/presentation_v2/v2_event_markers/markers.gd")
func _initialize()->void:
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_v2_event_markers/fixtures.json"))
	var failures:=0
	for f in fixtures:
		var dto:={"confirmed":true,"siteVisible":true,"cell":Vector2i(2,3),"snapshot":{"eventId":f.eventId,"siteId":"fixture/site","phaseIndex":0,"progress":0,"status":"failure"}}
		var r:=M.project(dto)
		if r.is_empty() or r.caption=="Expirado" or r.actionEnabled:failures+=1
		dto.reason="timeout";dto.reasonConfirmed=true
		var expired:=M.project(dto)
		if expired.is_empty() or expired.caption!="Expirado":failures+=1
		dto.siteVisible=false
		if not M.project(dto).is_empty():failures+=1
	quit(1 if failures else 0)
