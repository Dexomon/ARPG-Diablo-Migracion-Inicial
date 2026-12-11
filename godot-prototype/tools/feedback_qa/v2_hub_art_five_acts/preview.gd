extends Node3D
const Kit=preload("res://scripts/presentation_v2/v2_hub_art_five_acts/kit.gd")
func _ready()->void:
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#171d26")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#b9c9df")
	env.environment.ambient_light_energy=0.75
	add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-45,-30,0)
	sun.light_energy=1.25
	add_child(sun)
	for i in range(5):
		var art:=Kit.build("hub/act-"+str(i),{"decorativeApproved":true,"position":Vector3(i*6-12,0,0),"footprint":Vector2(6,6)})
		if art!=null:add_child(art)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=33
	camera.position=Vector3(0,13,23)
	add_child(camera)
	camera.look_at(Vector3(0,1,0))
	camera.current=true
