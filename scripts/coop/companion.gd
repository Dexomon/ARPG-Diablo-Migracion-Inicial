extends CharacterBody3D
var health=preload("res://scripts/health.gd").new()
var visual=preload("res://scripts/visual.gd").new()
var remote:int
var party
var goal:Vector3
var placed:=false

func setup(session,id:int,hero:Dictionary)->void:
	party=session
	remote=id
	collision_layer=0
	collision_mask=0
	add_child(health)
	add_child(visual)
	visual.setup_custom(hero.appearance if not hero.appearance.is_empty() else session.Look.defaults(hero.classId))
	var tag:=Label3D.new()
	tag.text=hero.name+"  ·  "+str(hero.level)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate=Color("#a7f4d1")
	tag.position.y=2.35
	tag.pixel_size=.009
	add_child(tag)

func pose(p:Array)->void:
	goal=Vector3(p[1],p[2],p[3])
	if not placed or global_position.distance_squared_to(goal)>36:global_position=goal
	placed=true
	visual.rotation.y=p[4]
	health.current=int(p[5])
	health.maximum=int(p[6])
	visual.play(p[7])

func _process(delta:float)->void:
	if placed:global_position=global_position.lerp(goal,minf(1,delta*18))

func receive_hit(amount:int)->bool:
	return receive_elemental_hit(amount,0.0)

func receive_elemental_hit(amount:int,fraction:float)->bool:
	if not party.authority() or not health.alive():return false
	party.publish(["hurt",remote,amount,fraction])
	return true
