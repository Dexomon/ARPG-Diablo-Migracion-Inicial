extends SceneTree
const P=preload("res://scripts/presentation_v2/v2_confirmed_event_hud/projection.gd")
func _initialize()->void:
	var s={"version":"edran-regional-event-1","eventId":"event/forest/clear","visitId":"v","siteId":"fixture","siteName":"Campamento","status":"active","phaseIndex":1,"targetCount":8,"progress":2,"remainingMs":9000,"targetIds":["a","b","c"],"receipts":[]}
	var r:=P.project(s,"v",true,true,["b","z"])
	assert(r.visibleTargets==["b"] and r.clockMs==9000)
	assert(P.project(s,"other",true,true,["a"]).is_empty())
	assert(P.project(s,"v",false,true,["a"]).is_empty())
	s.status="failure";s.remainingMs=0;s.receipts=[{"kind":"abandon"}]
	r=P.project(s,"v",true,false,["a"])
	assert(r.terminal and r.visibleTargets.is_empty() and r.clockMs==null and r.caption.contains("abandonado"))
	s.receipts=[{"kind":"timeout"}]
	assert(P.project(s,"v",true,false,["a"]).caption.contains("tiempo agotado"))
	quit()
