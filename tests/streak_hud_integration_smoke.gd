extends SceneTree
const HUD=preload("res://scripts/hud.gd")
const Streak=preload("res://scripts/integration/kill_streak.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var h:=HUD.new()
	root.add_child(h)
	var clock:=Streak.new()
	h.set_streak(clock.snapshot())
	check(not h._streak_panel.visible,"hidden before first defeat")
	for i in 25:clock.record_defeat()
	h.set_streak(clock.snapshot())
	var info:=h._streak_panel.inspection()
	check(info.count==25 and info.tier==25 and is_equal_approx(info.multiplier,clock.multiplier()),"actual streak snapshot and milestone")
	check(h._streak_panel._badge.texture!=null and h._streak_panel._badge.visible,"D milestone art loaded")
	var seq:int=info.sequence
	h.set_streak(clock.snapshot())
	check(h._streak_panel.inspection().sequence==seq,"unchanged snapshot skipped")
	check(h._streak_panel.mouse_filter==Control.MOUSE_FILTER_IGNORE and h._streak_panel._badge.mouse_filter==Control.MOUSE_FILTER_IGNORE,"does not intercept combat input")
	clock.advance(2.0)
	h.set_streak(clock.snapshot())
	check(is_equal_approx(h._streak_panel.inspection().remaining,3.0) and clock.snapshot().count==25,"timer from authority only")
	paused=true
	h.set_streak(clock.snapshot())
	check(h._streak_panel.inspection().paused,"pause propagated")
	paused=false
	h.set_streak(clock.snapshot())
	clock.advance(3.0)
	h.set_streak(clock.snapshot())
	check(not h._streak_panel.visible and h._streak_panel.inspection().count==0,"expires on confirmed reset")
	clock.record_defeat()
	h.set_streak(clock.snapshot())
	h.clear_streak()
	check(not h._streak_panel.visible and h._streak_panel.inspection().sequence==-1,"world teardown clears presentation")
	clock.reset()
	h.set_streak(clock.snapshot())
	check(not h._streak_panel.visible,"new visit remains empty")
	h.free()
	print("STREAK_HUD_INTEGRATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
