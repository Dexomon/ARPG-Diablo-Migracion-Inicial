extends SceneTree
const Player=preload("res://scripts/player.gd")
const Session=preload("res://scripts/integration/audiovisual_session.gd")
const Pooled=preload("res://scripts/presentation_v2/action_feedback_pool/local_feedback.gd")
const Audio=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd")
var failures:=0
func check(ok:bool,what:String)->void:
	if not ok:failures+=1;push_error(what)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var player=Player.new()
	check(player.configure_feedback_pool(true) and player.feedback is Pooled,"replace unparented feedback")
	# Exercise the same reused feedback node without initializing full actor physics.
	var feedback=player.feedback
	root.add_child(feedback)
	for i in range(100):feedback.damage_number(i+1,Color.WHITE,2.0)
	check(feedback.inspection().nodes==16 and feedback.inspection().active.size()<=5,"bounded player feedback")
	feedback.clear()
	check(feedback.inspection().active.is_empty(),"clear at transition")
	root.remove_child(feedback)
	feedback.free()
	# Player fixture deliberately never enters the tree; these two nodes
	# would normally be parented by Player._ready(). Free them explicitly.
	player.health.free()
	player.visual.free()
	player.free()
	var session=Session.new()
	check(session.configure_feedback_pool(true) and session.sfx is Audio,"single audio manager")
	root.add_child(session)
	var count:int=session.sfx.get_child_count()
	check(count==32 and session.sfx.inspection().cachedCues>0,"warm voices")
	session.emit_event("impact",Vector3.ZERO)
	session.clear_world()
	check(session.sfx.inspection().voices==0 and session.sfx.get_child_count()==count,"reuse voices across transition")
	session.queue_free()
	await process_frame
	quit(1 if failures else 0)
