extends SceneTree
const HUD=preload("res://scripts/hud.gd")
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size=Vector2i.ZERO
	root.size=Vector2i(1112,632)
	var h:=HUD.new()
	root.add_child(h)
	var e:=Enemy.new()
	e.encounter_profile={"archetype":"élite","health":100,"damage":20}
	e.elite_affixes={"base":"armored","vampiric":true}
	e.regional_leader=true
	root.add_child(e)
	e.set_physics_process(false)
	var plain:=Enemy.new()
	root.add_child(plain)
	plain.set_physics_process(false)
	h.show_target(e.inspection())
	h.set_streak({"count":25,"remaining":4.0,"multiplier":1.5})
	await process_frame
	await process_frame
	var info:=h._target_affixes.inspection()
	check(info.ids==["blindado","vamp","lider"] and info.loaded==3,"confirmed affix icons loaded")
	check(info.caption=="Blindado · Vampírico · Líder","readable text alongside icons")
	check(e.inspection().archetype=="élite" and h._target_name.text.contains(str(e.encounter_profile.archetype).capitalize()) and h._target_name.text.contains(e.display_name),"confirmed profile identity preserved without creature metadata")
	check(h._target_affixes.mouse_filter==Control.MOUSE_FILTER_IGNORE,"affix row ignores mouse input")
	check(h._target_panel.get_global_rect().end.y<=h._streak_panel.get_global_rect().position.y,"target and streak do not overlap")
	var n:int=info.cached
	for i in range(30):h.show_target(e.inspection())
	check(h._target_affixes.inspection().cached==n and h._target_affixes._icons.size()==3,"stable cached textures and slots")
	h.show_target(plain.inspection())
	check(not h._target_affixes.visible and h._target_affixes.inspection().ids.is_empty(),"plain actor clears icons")
	h.show_target(e.inspection())
	check(h._target_affixes.inspection().loaded==3,"reselect reuses art")
	h.show_target({})
	check(not h._target_panel.visible and not h._target_affixes.visible,"clear target clears badges")
	h.show_target(plain.inspection().merged({"affixIds":["unknown","cong","vamp","vamp"]},true))
	check(h._target_affixes.inspection().ids==["vamp"],"unknown and repeated art IDs filtered")
	e.receive_hit(e.health.maximum)
	check(e.confirmed_affix_ids().is_empty(),"defeated actor exposes no affix IDs")
	h.free()
	e.free()
	plain.free()
	print("TARGET_AFFIX_BADGES: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
