extends SceneTree
const View=preload("res://scripts/presentation_v2/boss_phase_view/phase_view.gd")
func _initialize()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	for row in v.catalog():
		var actor:="fixture/"+row.id
		if not v.configure(row.id,actor,true): failed+=1
		var warning:={"id":actor+"/boss/1/warning","kind":"warning","mechanicId":row.skill,"shape":row.shape,"atMs":0,"dueMs":int(row.warningMs),"phase":0,"count":int(row.count)}
		if v.consume(warning,false) or not v.consume(warning,true) or v.consume(warning,true): failed+=1
		if not v.advance(int(row.warningMs)): failed+=1
		var action:=warning.merged({"id":actor+"/boss/1/action","kind":"action","atMs":int(row.warningMs)},true)
		if not v.consume(action,true): failed+=1
		var phase:={"id":actor+"/boss/2/phase","kind":"phase","mechanicId":"phase-3","shape":"none","atMs":int(row.warningMs),"dueMs":int(row.warningMs),"phase":3,"count":0}
		if not v.consume(phase,true) or v.inspection().phase!=3: failed+=1
		if v.close(actor,false) or not v.close(actor,true) or v.inspection().visible: failed+=1
		v.clear()
	v.release()
	v.free()
	print("BOSS_PHASE_VIEW failed=",failed)
	quit(0 if failed==0 else 1)
