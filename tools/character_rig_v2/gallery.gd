extends SceneTree
const View=preload("res://scripts/presentation_v2/rigs/rig_preview.gd")
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,4.6,8)
	camera.look_at(Vector3(0,1,0))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=10
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-45,-35,0)
	var classes:=["guerrero","cazador","arcanista"]
	var weapons:=["mandoble","arco","baculo"]
	for i in range(3):
		var v:=View.new()
		stage.add_child(v)
		v.position.x=(i-1)*3.0
		var p:={"profileId":"demo/"+classes[i],"revision":0,"classId":classes[i],"equipment":{"arma":{"baseId":weapons[i],"rarity":"épico"}}}
		for slot in View.SLOTS: p.equipment[slot]={"baseId":slot,"rarity":"legendario"}
		v.configure(p,0)
		print(v.inspection())
	if "--quit" in OS.get_cmdline_user_args():
		await process_frame
		stage.queue_free()
		await process_frame
		quit()
