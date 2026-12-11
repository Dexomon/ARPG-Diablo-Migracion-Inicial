extends SceneTree
const Motion=preload("res://scripts/presentation_v2/creature_motion/motion_preview.gd")
const Boss=preload("res://scripts/boss_core/boss_catalog.gd")
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,18,23)
	camera.look_at(Vector3.ZERO)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=36
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-48,-35,0)
	var ids:=["forest-wolf","forest-bat","forest-spider","forest-slime","forest-archer"]
	for b in Boss.list_bosses(): ids.append(b.id)
	for i in range(ids.size()):
		var preview:=Motion.new()
		stage.add_child(preview)
		preview.position=Vector3((i%5-2)*6,0,(floori(float(i)/5.0)-0.5)*8)
		if preview.configure(ids[i],0,false):
			preview.play_clip("anticipate" if i>=5 else "walk")
			print(ids[i]," ",preview.inspection())
	if "--quit" in OS.get_cmdline_user_args():
		await process_frame
		stage.queue_free()
		await process_frame
		quit()
