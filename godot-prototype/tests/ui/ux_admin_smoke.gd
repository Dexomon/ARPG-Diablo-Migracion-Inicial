extends SceneTree
## Must run with a fresh isolated XDG home; exercises real save and admin isolation.
const Store=preload("res://scripts/character/profile_store.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
var checks:=0
var failures:=0
func check(ok:bool,caption:String)->void:
	checks+=1
	if ok: print("PASS: "+caption)
	else:
		failures+=1
		push_error("FAIL: "+caption)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var store=Store.new()
	if OS.get_name()!="Linux" or not OS.get_environment("XDG_DATA_HOME").get_file().begins_with("edran-ux-test-") or not "--isolated-ux-test" in OS.get_cmdline_user_args() or DirAccess.dir_exists_absolute(store.directory):
		push_error("Fresh isolated XDG_DATA_HOME edran-ux-test-* and --isolated-ux-test required.")
		quit(2)
		return
	var title=load("res://scenes/start_menu.tscn").instantiate()
	root.add_child(title)
	current_scene=title
	await process_frame
	title._select("arcanista")
	check(title.launch(),"normal title launch")
	for i in 3: await process_frame
	var arena=current_scene
	check(arena.in_refuge and arena._save_allowed and not arena.admin_training,"normal adventure can save")
	arena.player.progression.grant("ux-real-profile",1000)
	var xp:int=arena.player.progression.snapshot().totalXp
	check(xp>0 and arena.save_character(),"normal checkpoint created")
	store.directory=Classes.profile_directory(store.directory,"arcanista")
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	for dimensions in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size=dimensions
		arena.hud.menu_button.pressed.emit()
		await process_frame
		await process_frame
		var hub=arena.pause_menu
		check(hub._nav.inventory.is_visible_in_tree() and not hub._nav.inventory.disabled,"inventory navigation "+str(dimensions))
		hub._nav.inventory.pressed.emit()
		for i in 3: await process_frame
		var inv=arena.inventory_panel
		var viewport:=Rect2(Vector2.ZERO,root.get_visible_rect().size)
		check(viewport.size==Vector2(dimensions),"actual viewport "+str(viewport.size))
		check(paused and not hub.panel.visible and inv.panel.visible and not arena.hud._root.visible,"navigation keeps pause and hides HUD")
		check(viewport.encloses(inv.panel.get_global_rect()),"inventory fits "+str(dimensions)+" "+str(inv.panel.get_global_rect()))
		check(inv._bag_grid.columns==12 and inv._bag_grid.get_child_count()==arena.inventory.capacity and arena.inventory.capacity==60,"12 × 5 active inventory slots")
		check(inv._bag_grid.get_children().all(func(n):return n.text.is_empty()),"bag tiles have no repetitive text")
		check(inv.panel.get_global_rect().encloses(inv._gear_grid.get_global_rect()),"gear stays inside panel")
		check(inv.panel.get_global_rect().encloses(inv._equip_button.get_global_rect()),"equip CTA stays inside panel")
		arena._close_panels()
		arena._toggle_menu(hub)
		hub._nav.skills.pressed.emit()
		for i in 3: await process_frame
		var skill=arena.skill_panel
		check(viewport.encloses(skill.panel.get_global_rect()),"skills fit "+str(dimensions))
		check(skill.panel.get_global_rect().encloses(skill.list.get_global_rect()) and skill.list.size.y>80,"skill list visible inside panel")
		check(skill.panel.get_global_rect().encloses(skill._name.get_global_rect()) and skill._name.global_position.y<skill.panel.global_position.y+180,"skill info starts near top")
		check(skill.rune_buttons.all(func(n):return skill.panel.get_global_rect().encloses(n.get_global_rect()) and not n.text.contains("\n")),"all rune choices visible, no multiline descriptions")
		check(skill.panel.get_global_rect().encloses(skill.assign_button.get_global_rect()) and not skill.assign_button.disabled,"equip skill CTA visible")
		check(skill.list.get_item_icon(0)!=null and skill.slots[0].icon!=null,"original category icons displayed")
		arena._close_panels()
		check(not paused and arena.hud._root.visible,"resume shows HUD")
		check(arena.hud._icons.all(func(n):return n.texture!=null),"combat bar shows icons")
		var action=arena.hud._slot_row.get_parent().get_parent()
		check(viewport.encloses(action.get_global_rect()),"combat bar fits "+str(dimensions)+" "+str(action.get_global_rect()))
		check(not action.get_global_rect().intersects(arena.refuge_map.get_global_rect()),"minimap does not cover combat bar")
	arena._toggle_menu(arena.pause_menu)
	arena.pause_menu._return.pressed.emit()
	arena.pause_menu._return.pressed.emit()
	for i in 3: await process_frame
	title=current_scene
	check(title.summaries["arcanista"].status=="saved","normal profile retained")
	var snapshot=store.candidates()
	check(title.launch_training(),"admin menu launches training")
	for i in 3: await process_frame
	arena=current_scene
	check(arena.admin_training and not arena.in_refuge and arena.calibrated and not arena._save_allowed,"isolated calibrated laboratory")
	check(arena.selected_class=="arcanista" and arena.player.progression.snapshot().totalXp==0,"admin starts fresh rather than loading saved XP")
	check(arena.remaining==3 and not arena._go_refuge() and not arena.start_dungeon("crypt"),"admin cannot travel into campaign")
	arena.player.progression.grant("ux-admin-xp",2000)
	check(not arena.save_character() and store.candidates()==snapshot,"manual admin save rejected, profile untouched")
	arena._toggle_menu(arena.pause_menu)
	check(arena.pause_menu._save.disabled and arena.pause_menu._nav.activities.disabled and arena.pause_menu._nav.world.disabled,"admin menu hides campaign travel and saving")
	arena.pause_menu._nav.skills.pressed.emit()
	check(not arena.skill_panel.assign_button.disabled,"admin can test skill assignments")
	arena._close_panels()
	arena._toggle_menu(arena.pause_menu)
	arena.pause_menu._return.pressed.emit()
	arena.pause_menu._return.pressed.emit()
	for i in 3: await process_frame
	title=current_scene
	check(title.scene_file_path.ends_with("start_menu.tscn") and store.candidates()==snapshot and not paused,"exit admin discards changes")
	title._launch.pressed.emit()
	for i in 3: await process_frame
	arena=current_scene
	check(arena.in_refuge and arena.player.progression.snapshot().totalXp==xp,"normal adventure resumes exact prior XP")
	print("UX_ADMIN: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
