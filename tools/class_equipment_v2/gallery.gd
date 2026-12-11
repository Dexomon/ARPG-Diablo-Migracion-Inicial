extends SceneTree
const View=preload("res://scripts/presentation_v2/equipment/class_equipment_view.gd")
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(View.MANIFEST))
	var stage:=Node3D.new()
	root.add_child(stage)
	var cam:=Camera3D.new()
	stage.add_child(cam)
	cam.position=Vector3(0,8,19)
	cam.look_at(Vector3(0,1,0))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=23
	cam.current=true
	var sun:=DirectionalLight3D.new()
	stage.add_child(sun)
	sun.rotation_degrees=Vector3(-40,-35,0)
	for i in range(7):
		var v:=View.new()
		stage.add_child(v)
		v.position=Vector3((i-3)*3.0,0,0)
		var p:Dictionary=data.profiles[i].duplicate(true)
		p.revision=int(p.revision)
		v.configure(p)
		var label:=Label3D.new()
		label.text=p.classId+"\n7 ranuras"
		label.font_size=42
		label.pixel_size=0.008
		label.position=Vector3(0,2.95,0)
		v.add_child(label)
		print(p.classId," ",v.inspection())
	if "--quit" in OS.get_cmdline_user_args():
		await process_frame
		stage.queue_free()
		await process_frame
		quit()
