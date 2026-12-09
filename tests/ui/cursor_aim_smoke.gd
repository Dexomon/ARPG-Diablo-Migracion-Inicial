extends SceneTree
const Player = preload("res://scripts/player.gd")
const Combat = preload("res://scripts/combat.gd")
var failures:=0
var checks:=0
func check(ok:bool,detail:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(detail)
func _initialize()->void:
	var origin:=Vector3(3,0,4)
	check(Player.aim_plane(Vector3(3,10,4),Vector3.DOWN,0)==origin,"projection")
	check(Player.aim_plane(Vector3.UP,Vector3.RIGHT,0)==null,"parallel")
	check(Player.aim_plane(Vector3.UP,Vector3.UP,0)==null,"away")
	var a:=Player.aim_geometry(origin,origin+Vector3.RIGHT*20,Vector3.LEFT,10)
	check(a.aim.is_equal_approx(Vector3.RIGHT),"cursor not movement")
	check(a.target.is_equal_approx(origin+Vector3.RIGHT*10),"bounded center")
	check(Player.aim_geometry(origin,origin,Vector3.BACK,10).aim.is_equal_approx(Vector3.BACK),"zero offset")
	check(Combat.in_arc(origin,a.aim,origin+Vector3.RIGHT*2,3,65),"forward")
	check(not Combat.in_arc(origin,a.aim,origin+Vector3.LEFT*2,3,65),"behind")
	check(not Combat.in_arc(origin,a.aim,origin+Vector3.RIGHT*4,3,65),"range")
	print("CURSOR_AIM: ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
