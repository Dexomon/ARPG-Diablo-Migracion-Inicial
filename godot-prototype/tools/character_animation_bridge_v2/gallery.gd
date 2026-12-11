extends SceneTree
const Bridge=preload("res://scripts/presentation_v2/character_animation_bridge/animation_bridge.gd")
var views:Array[Bridge]=[]
var elapsed:=0.0
var sequence:=0
var tick:=0
func _initialize()->void: call_deferred("run")
func run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,4,13)
	camera.look_at(Vector3(0,1,0))
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-45,-25,0)
	var classes=["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]
	for i in range(classes.size()):
		var b:=Bridge.new()
		stage.add_child(b)
		b.position.x=(i-3)*2.0
		b.configure({"profileId":"qa/"+classes[i],"classId":classes[i],"revision":0,"equipment":{}},0)
		views.append(b)
func _process(delta:float)->bool:
	elapsed+=delta
	if elapsed>=2.0:
		elapsed=0
		for b in views:
			b.consume({"profileId":b.inspection().profileId,"revision":0,"sequence":sequence,"semantic":Bridge.ALL[tick],"confirmed":true})
		sequence+=1
		tick=(tick+1)%Bridge.ALL.size()
	return false
