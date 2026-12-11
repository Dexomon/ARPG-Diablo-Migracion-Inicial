extends SceneTree
const Service=preload("res://scripts/presentation_v2/loot_services/service_view.gd")
const Pool=preload("res://scripts/presentation_v2/loot_services/ground_marker_pool.gd")
const Catalog=preload("res://scripts/presentation_v2/loot_services/presentation_catalog.gd")
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var world:=Node3D.new()
	root.add_child(world)
	var camera:=Camera3D.new()
	world.add_child(camera)
	camera.position=Vector3(0,15,23)
	camera.look_at(Vector3(0,0,2))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=34
	camera.current=true
	var light:=DirectionalLight3D.new()
	world.add_child(light)
	light.rotation_degrees=Vector3(-45,-35,0)
	var keys:=["smith","merchant","jeweler","stash","board"]
	for i in range(5):
		var service:=Service.new()
		world.add_child(service)
		service.position=Vector3((i-2)*6,0,0)
		service.configure({"targetId":"qa/"+keys[i],"revision":0,"visualKey":keys[i],"biome":"forest","state":Catalog.STATES[i]})
	var pool:=Pool.new()
	world.add_child(pool)
	var entries:Array=[]
	for i in range(6):
		entries.append({"id":"qa/item/"+str(i),"baseId":"casco","slot":"casco","rarity":Catalog.STYLE_ORDER[mini(i,4)],"quality":"primordial" if i==5 else "ordinaria",
			"displayName":"Casco","state":"focused" if i==3 else "available","position":Vector3((i-2.5)*3,0,7)})
	pool.set_snapshot({"visitId":"demo","revision":0,"entries":entries,"viewOrigin":Vector3.ZERO})
	print(pool.inspection())
	if "--quit" in OS.get_cmdline_user_args():
		await process_frame
		world.queue_free()
		await process_frame
		quit()
