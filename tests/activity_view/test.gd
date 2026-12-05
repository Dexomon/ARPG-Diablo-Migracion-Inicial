extends SceneTree
const V = preload("../../scripts/activity_view/activity_view.gd")
var v := V.new()
var model := {}
var errors := 0
func ck(ok: bool) -> void:
	if not ok: errors+=1;push_error(str(get_stack()))
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(v)
	var c := {"activityType":"extreme_rift","cls":"monje","level":70,"difficultyIndex":3,"unlockedTorment":0,"highestRift":0,"tier":1,"stones":1,"seed":1,"runId":"r"}
	var o := {"context":c,"progress":0,"status":"offered"}
	model={"characterId":"demo","revision":2,"offers":[o],"receipts":[],"activeId":"","nowMs":0,"paused":false}
	v.configure(func():return model,func(_cmd):return false)
	v.toggle()
	for size in [Vector2i(960,540),Vector2i(1280,720)]:
		root.size=size; await process_frame;await process_frame
		ck(v.panel.size.x<=size.x and v.cancel.has_focus())
	ck(not v.intent(o,"start").is_empty())
	c.stones=0;v.refresh();ck(v.intent(o,"start").is_empty())
	c.stones=1;model.receipts=["activity-entry/r"];v.refresh();ck(v.intent(o,"start").is_empty())
	o.status="active";o.deadlineMs=900000;model.activeId="r";v.refresh();ck(not v.intent(o,"abandon").is_empty())
	model.nowMs=900000;v.refresh();ck(v.intent(o,"abandon").is_empty())
	o.status="won";o.claimReceipt="activity-result/r";v.refresh();ck(not v.intent(o,"claim").is_empty())
	model.receipts.append(o.claimReceipt);v.refresh();ck(v.intent(o,"claim").is_empty())
	model.receipts=[];model.activeId="";o.status="offered";c.tier=0;c.activityType="contract";o.boardId="board";o.offer=V.Contracts.generate_offers(1,"board",70)[0]
	v.refresh();ck(not v.intent(o,"quote").is_empty())
	model.paused=true;v.refresh();ck(v.intent(o,"start").is_empty())
	print("activity errors=",errors);quit(int(errors!=0))
