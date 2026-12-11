extends SceneTree
const Player=preload("res://scripts/player.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
var checks:=0
var failures:=0
var reports:Array[int]=[]
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	for cls in ["cazador","arcanista","nigromante"]:
		var p:=Player.new()
		p.character_class=cls
		root.add_child(p)
		p.set_physics_process(false)
		p.global_position=Vector3.ZERO
		p._attack_heading=Vector3.FORWARD
		p.strike.connect(func(n):reports.append(n))
		var e:=Enemy.new()
		root.add_child(e)
		e.set_physics_process(false)
		e.global_position=Vector3(0,0,-3)
		e.health.setup(100)
		await physics_frame
		await physics_frame
		reports.clear()
		check(p.basic_flights.inspection().range==Classes.definition(cls).reach,"actual class reach "+cls)
		p.basic_flights.show_range(true)
		check(p.basic_flights.inspection().rangeVisible,"range indicator "+cls)
		check(p._release_basic_ranged() and e.health.current==100 and reports.is_empty(),"visible flight before damage "+cls)
		paused=true
		p.basic_flights.tick(1.0)
		check(e.health.current==100 and p.basic_flights.inspection().active==1,"pause freezes flight "+cls)
		paused=false
		p.basic_flights.tick(.5)
		check(e.health.current==72 and reports==[1],"one confirmed damage on contact "+cls)
		p.basic_flights.tick(1.0)
		check(e.health.current==72 and reports==[1],"no replay "+cls)
		e.global_position=Vector3(0,0,-24)
		await physics_frame
		await physics_frame
		check(p._release_basic_ranged(),"long shot launches "+cls)
		p.basic_flights.tick(.8)
		check(reports==[1,1] and e.health.current==44,"hit at 24m "+cls)
		e.global_position=Vector3(0,0,-80)
		await physics_frame
		await physics_frame
		check(p._release_basic_ranged(),"empty shot still launches "+cls)
		p.basic_flights.tick(2.0)
		check(reports==[1,1,0] and e.health.current==44 and p.basic_flights.inspection().allocated==1,"range miss and reused slot "+cls)
		p._release_basic_ranged()
		p.clear_basic_flights()
		p.basic_flights.tick(1.0)
		check(reports==[1,1,0] and p.basic_flights.inspection().active==0 and not p.basic_flights.inspection().rangeVisible,"world clear cancels without fake hit "+cls)
		e.free()
		p.free()
	var melee:=Player.new()
	root.add_child(melee)
	melee.set_physics_process(false)
	check(melee.basic_flights==null,"melee path unchanged")
	melee.free()
	print("BASIC_RANGED_FLIGHTS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
