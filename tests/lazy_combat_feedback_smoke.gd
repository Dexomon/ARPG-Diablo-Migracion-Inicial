extends SceneTree
const Feedback=preload("res://scripts/abilities/feedback.gd")
var checks:=0
var failures:=0
func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(what)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var idle:Array[Node3D]=[]
	for i in range(128):
		var actor:=Feedback.new()
		root.add_child(actor)
		idle.append(actor)
	check(idle.all(func(node):return node.get_child_count()==0 and not node.is_processing()),"128 idle actors allocate no visuals or process")
	var feedback:=Feedback.new()
	root.add_child(feedback)
	for i in range(100):feedback.damage_number(i+1,Color.WHITE,2.0)
	check(feedback.inspection().activeTexts==5 and feedback.get_child_count()==5,"text cap")
	var original:=feedback.get_child(0)
	check(original is Label3D and original.text=="1","actual numeric label")
	feedback.advance_delta(.36)
	check(is_equal_approx(original.position.y,2.375),"preserved text rise")
	paused=true
	feedback.advance_delta(5.0)
	check(feedback.inspection().activeTexts==5,"pause preserves lifetimes")
	paused=false
	feedback.advance_delta(.49)
	check(feedback.inspection().activeTexts==0 and not feedback.is_processing(),"expiry returns idle")
	feedback.damage_number(99,Color.GOLD,2.0)
	check(feedback.get_child(0)==original and original.text=="99" and original.visible,"same label reused")
	for i in range(10):feedback.flash(Color.WHITE,1.0)
	check(feedback.inspection().activeRings==3 and feedback.get_child_count()==8,"bounded ring burst")
	feedback.advance_delta(.23)
	check(feedback.inspection().activeRings==0 and feedback.inspection().activeTexts==1,"independent lifetime")
	feedback.flash(Color.RED,2.0)
	check(feedback.inspection().ringNodes==3 and feedback.inspection().activeRings==1,"ring reuse at new radius")
	feedback.clear()
	check(feedback.inspection().activeTexts==0 and feedback.inspection().activeRings==0 and not feedback.is_processing(),"clear all")
	feedback.free()
	for actor in idle:actor.free()
	print("LAZY_COMBAT_FEEDBACK: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
