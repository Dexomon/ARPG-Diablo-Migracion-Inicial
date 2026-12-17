extends SceneTree
const Hud = preload("res://scripts/hud.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var hud:=Hud.new()
	root.add_child(hud)
	var dto:={"visibleCount":6,"groups":[{"rarity":"Raro","count":4},{"rarity":"Épico","count":2}],"selected":{},"overflow":0,"bagFull":false}
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
		root.size=dims
		await process_frame
		hud.set_interaction({"text":"Recoger · Objeto de prueba","available":true})
		hud.set_ground_loot(dto)
		await process_frame
		var loot_rect:=hud._ground_loot.get_global_rect()
		var bounds:=root.get_visible_rect()
		check(hud._ground_loot.is_visible_in_tree() and hud._ground_loot.text.contains("Botín cercano: 6") and bounds.encloses(loot_rect),"summary visible and in viewport "+str(dims))
		check(not loot_rect.intersects(hud._interaction_panel.get_global_rect()) and not loot_rect.intersects(hud.notice.get_global_rect()),"summary does not cover existing prompt/notice "+str(dims))
		check(hud._ground_loot.mouse_filter==Control.MOUSE_FILTER_IGNORE and hud._ground_loot.focus_mode==Control.FOCUS_NONE,"passive presentation "+str(dims))
		hud.set_paused(true)
		check(not hud._ground_loot.is_visible_in_tree() and hud._ground_loot.text.is_empty(),"pause clears previous selection "+str(dims))
		hud.set_paused(false)
		hud.set_ground_loot(dto)
		hud.clear_ground_loot()
		check(not hud._ground_loot.visible and hud._ground_loot.text.is_empty(),"world teardown clears summary "+str(dims))
	print("GROUND_LOOT_HUD: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
