extends SceneTree
const Recorder=preload("res://scripts/presentation_v2/dense_horde_frame_profile/frame_profile.gd")
const Feedback=preload("res://scripts/abilities/feedback.gd")
class Actor:
	extends Node3D
	var feedback:=Feedback.new()
	func _ready()->void:add_child(feedback)
func _initialize()->void:call_deferred("_run")
func _scenario(count:int,source:String)->Dictionary:
	var recorder:=Recorder.new()
	if not recorder.begin_case({"mapId":"fixture-room","seed":42,"routeId":"camera-fixed-120-pulses","mode":"expedition","classId":"fixture","difficulty":0,"source":source},OS.get_cmdline_user_args()):return {}
	var stage:=Node3D.new()
	root.add_child(stage)
	var actors:Array=[]
	recorder.measure("activation",func():
		for i in count:
			var actor:=Actor.new()
			stage.add_child(actor)
			actors.append(actor)
		return actors.size())
	recorder.measure("first_action",func():
		actors[0].feedback.flash(Color.WHITE,1.0)
		actors[0].feedback.damage_number(1,Color.WHITE,1.0))
	await process_frame
	for i in 121:
		recorder.measure("fx",func():
			for actor in actors:
				actor.feedback.damage_number(1,Color.WHITE,1.0)
				actor.feedback.advance_delta(.016))
		recorder.mark_frame(Recorder.counters({"active":count,"dormant":0,"pending":0,"lastBatch":count},actors))
		await process_frame
	var report:=recorder.report()
	for actor in actors:actor.feedback.clear()
	stage.free()
	await process_frame
	return report
func _run()->void:
	if not Recorder.no_save_requested(OS.get_cmdline_user_args()):
		push_error("Requires --no-save")
		quit(2)
		return
	var base:=await _scenario(12,"fixture-12")
	var dense:=await _scenario(32,"fixture-32")
	var result:=Recorder.compare(base,dense)
	print("D180_FIXTURE ",JSON.stringify(result))
	quit(0 if result.get("comparable",false) else 1)
