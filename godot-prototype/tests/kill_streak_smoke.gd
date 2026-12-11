extends SceneTree
const Streak=preload("res://scripts/integration/kill_streak.gd")
var failures:=0
var checks:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:
	var s:=Streak.new()
	s.record_hit()
	check(s.snapshot().count==0,"hit alone never starts streak")
	check(s.record_defeat()==1.0 and s.snapshot().count==1,"first confirmed defeat has base XP")
	check(is_equal_approx(s.record_defeat(),1.02),"pre-kill multiplier")
	s.advance(4.9)
	check(s.snapshot().count==2,"still active")
	s.record_hit()
	s.advance(4.9)
	check(s.snapshot().count==2,"confirmed hit renewed timer")
	s.advance(.11)
	check(s.snapshot().count==0 and s.multiplier()==1.0,"expired streak")
	for i in range(200):s.record_defeat()
	check(s.snapshot().count==200 and s.multiplier()==4.0,"XP cap, kill count continues")
	check(s.record_defeat()==4.0,"cap preserved")
	s.reset()
	check(s.snapshot()=={"count":0,"remaining":0.0,"multiplier":1.0},"zone/death reset")
	print("KILL_STREAK: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
