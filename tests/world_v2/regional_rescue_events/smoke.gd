extends SceneTree
const B = preload("res://scripts/world_v2/regional_rescue_events/rescue.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_rescue_events")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var count := 0
	for act in 5:
		var zone := "m"+str(act)
		var m := B.Objectives.Routes.Fixture.layout(zone,42,act*14+1,0)
		var sites := ["site/"+zone+"/shelter","site/"+zone+"/camp"]
		var result := B.project(m,sites,"visit")
		if result.is_empty() or result.escort.front()!=result["return"].back() or not B.project(m,sites,"visit",[result.anchor]).is_empty(): return false
		if not B.project(m,[sites[0]],"visit").is_empty(): return false
		var state := B.State.empty(result.eventId,"visit",sites[0])
		var e := {"id":"stop","kind":"abandon","phaseId":"locate","targetId":sites[0],"count":0,"nowMs":0}
		var proof := {"event":e,"eventId":result.eventId,"visitId":"visit","siteId":sites[0],"occurrenceId":"end"}
		var auth := {"eventId":result.eventId,"visitId":"visit","siteId":sites[0],"level":m.level,"nowMs":0,"occurrences":{"stop":proof}}
		var status := B.observe(result,B.State.apply(state,e,auth),auth)
		if status.get("status")!="failure": return false
		count+=1
	print("142B rescues=",count)
	return count==5
