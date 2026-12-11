extends SceneTree
const Attacks=preload("res://scripts/integration/encounter_attack.gd")
const Enemy=preload("res://scripts/enemy.gd")
var failures:=0
var checks:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var first:=MeshInstance3D.new()
	var second:=MeshInstance3D.new()
	root.add_child(first)
	root.add_child(second)
	var kinds:=["close-strike","wide-sweep","aimed-line","ground-ring","guardian-wave","guardian-ring","support-signal"]
	for kind in kinds:
		var spec:=Attacks.spec(kind,false)
		var a:=Attacks.plan(spec,Vector3.ZERO,Vector3(0,0,1))
		var b:=Attacks.plan(spec,Vector3(12,0,3),Vector3(13,0,3))
		Attacks.visualize(first,a)
		Attacks.visualize(second,b)
		check(first.mesh!=null and first.mesh==second.mesh,"shared geometry "+kind)
		check(first.global_position!=second.global_position and first.visible and second.visible,"independent transform "+kind)
		check(Attacks.contains(a,Vector3(0,0,1)) and Attacks.contains(b,Vector3(13,0,3)),"same hit shape "+kind)
	var line:=Attacks.spec("aimed-line",false)
	var plan:=Attacks.plan(line,Vector3.ZERO,Vector3(4,0,0))
	Attacks.visualize(first,plan)
	check(first.mesh is BoxMesh and first.mesh.size==Vector3(1,.025,8),"line dimensions preserved")
	check(first.global_position.is_equal_approx(Vector3(4,.035,0)),"line center preserved")
	check(not Attacks.contains(plan,Vector3(0,0,4)),"off-line point rejected")
	var before:=Attacks.cached_geometry_count()
	for i in range(100):
		Attacks.visualize(second,Attacks.plan(line,Vector3(i,0,0),Vector3(i+4,0,0)))
	check(Attacks.cached_geometry_count()==before,"100 events add no geometry")
	var e1:=Enemy.new()
	var e2:=Enemy.new()
	root.add_child(e1)
	root.add_child(e2)
	check(e1.telegraph.material_override==e2.telegraph.material_override,"shared enemy telegraph material")
	check(e1.telegraph!=e2.telegraph and not e1.telegraph.visible and not e2.telegraph.visible,"separate initially hidden nodes")
	e1.free()
	e2.free()
	first.free()
	second.free()
	print("TELEGRAPH_CACHE: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
