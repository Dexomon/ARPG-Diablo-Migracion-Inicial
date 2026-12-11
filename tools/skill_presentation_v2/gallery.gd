extends SceneTree
const View=preload("res://scripts/presentation_v2/skills/skill_fx_view.gd")
const Table=preload("res://scripts/presentation_v2/skills/skill_presentation.gd")
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var cam:=Camera3D.new()
	stage.add_child(cam)
	cam.position=Vector3(0,14,15)
	cam.look_at(Vector3.ZERO)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=24
	cam.current=true
	var view:=View.new()
	stage.add_child(view)
	for i in range(7):
		var id:String=Table.CLASSES[i]+"/0"
		var p:=Vector3((i-3)*3,0,0)
		view.consume({"id":"effect/"+str(i),"skillId":id,"operationIndex":0,"nowMs":0,"position":p,
			"phase":"effect","radius":1.25,"durationMs":10000})
		view.consume({"id":"warning/"+str(i),"skillId":id,"operationIndex":0,"nowMs":0,"position":p+Vector3(0,0,4),
			"phase":"warning","warningShape":"circle","radius":1.25,"durationMs":10000})
		var label:=Label3D.new()
		label.text=Table.CLASSES[i]
		label.position=p+Vector3.UP*1.4
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		stage.add_child(label)
	print(view.inspection())
	if "--quit" in OS.get_cmdline_user_args():
		await process_frame
		view.clear()
		stage.queue_free()
		await process_frame
		quit()
