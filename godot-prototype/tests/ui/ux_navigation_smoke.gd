extends SceneTree
## Real view interactions against calibrated session; no profile writes.
const Inspect=preload("res://scripts/integration/item_inspection.gd")
var checks:=0
var failures:=0
func check(ok:bool,caption:String)->void:
	checks+=1
	if ok: print("PASS: "+caption)
	else:
		failures+=1
		push_error("FAIL: "+caption)
func _initialize()->void: call_deferred("_run")
func _settle()->void:
	for i in 3: await process_frame
func _click(control:Control,button:int=MOUSE_BUTTON_LEFT)->void:
	var point=control.get_global_rect().get_center()
	var motion:=InputEventMouseMotion.new()
	motion.position=point
	motion.global_position=point
	root.push_input(motion,true)
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=button
		event.position=point
		event.global_position=point
		event.pressed=down
		root.push_input(event,true)
		await process_frame
	await _settle()
func _run()->void:
	var arena=load("res://scenes/refuge_start.tscn").instantiate()
	arena.checkpoints_enabled=false
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	var inv=arena.inventory
	var equipment:Dictionary=inv.equipment()
	var weapon:Dictionary={}
	for seed in range(1000):
		var item:Dictionary=arena.loot_bridge.generate(arena._context("ux2-gear","alijo",1),seed,0)
		if not item.is_empty() and item.slot=="arma" and not inv.owns(item.id) and inv._eligible(item):
			if inv.add(item):
				weapon=item
				break
	check(not weapon.is_empty(),"real eligible weapon fixture")
	if weapon.is_empty(): quit(1); return
	var panel=arena.inventory_panel
	arena._toggle_menu(panel)
	await _settle()
	var prior:Dictionary=inv.equipment()
	var bag: Array=inv.bag()
	panel._search.text="not-a-real-item"
	panel._search.text_changed.emit(panel._search.text)
	check(panel.bag_list.item_count==0 and inv.bag()==bag,"search hides only visible items")
	panel._search.grab_focus()
	Input.action_press("skills_menu")
	await process_frame
	await process_frame
	Input.action_release("skills_menu")
	check(panel.panel.visible and not arena.skill_panel.panel.visible,"typing K into input cannot switch menu")
	panel._search.text=""
	panel._search.text_changed.emit("")
	panel._sort.select(2)
	panel._sort.item_selected.emit(2)
	check(inv.bag()==bag and inv.equipment()==prior,"sorting presentation is read-only")
	var row:=0
	for i in panel.bag_list.item_count:
		if panel.bag_list.get_item_metadata(i)==weapon.id: row=i; break
	await _settle()
	await _click(panel._bag_grid.get_child(row),MOUSE_BUTTON_RIGHT)
	check(inv.equipment().arma.id==weapon.id and paused,"real right click equips exact ID through authority")
	await _click(panel._gear_grid.get_child(0),MOUSE_BUTTON_RIGHT)
	check(not inv.equipment().has("arma") and inv.bag().any(func(item):return item.id==weapon.id),"right click unequips exact slot")
	arena._close_panels()
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	for size_ in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size=size_
		arena._toggle_menu(arena.character_sheet)
		await _settle()
		var sheet=arena.character_sheet
		check(root.get_visible_rect().size==Vector2(size_),"true viewport "+str(size_))
		check(root.get_visible_rect().encloses(sheet.panel.get_global_rect()) and sheet._tabs.get_tab_count()==5 and sheet._tabs.current_tab==0,"compact character summary "+str(size_))
		check(sheet.cards.armor.text==sheet.values.armor.text and sheet.cards.resistance.text==sheet.values.resistance.text,"displayed summary uses effective values")
		check(not sheet.values.weapon.is_visible_in_tree(),"advanced stats initially hidden")
		sheet._tabs.current_tab=1
		await _settle()
		check(sheet.values.weapon.is_visible_in_tree() and not sheet.values.str.is_visible_in_tree(),"offense tab isolates relevant stats")
		arena._close_panels()
		arena._toggle_menu(arena.passive_panel)
		await _settle()
		var atlas=arena.passive_panel
		var initial:Dictionary=arena.passive_authority.snapshot()
		check(root.get_visible_rect().encloses(atlas.panel.get_global_rect()),"atlas fits "+str(size_))
		atlas._search.text="hierro-8"
		atlas._search.text_changed.emit("hierro-8")
		check(not atlas._matches.disabled and atlas._matches.item_count==1,"exact node search")
		atlas._focus_match(0)
		await _settle()
		check(atlas._target=="hierro-8" and arena.passive_authority.snapshot()==initial,"search selects and centers without spending")
		atlas._home.pressed.emit()
		check(atlas._target==arena.passive_authority.graph().roots[initial.cls],"own-root navigation")
		arena._close_panels()
		var w=arena.legacy_workshop_panel if is_instance_valid(arena.legacy_workshop_panel) else arena.workshop_panel
		arena._toggle_menu(w)
		await _settle()
		w.pieces.select(0)
		w._inspect()
		var id:String=w.pieces.get_item_metadata(0)
		var wrapper:Dictionary={}
		for item in arena.workshop.snapshot().shop.items:
			if item.original.id==id: wrapper=item; break
		check(w.socket_index.item_count==wrapper.sockets.size(),"no fictional socket positions")
		check(w.affix_index.item_count==arena.workshop.inspect(id).piece.affixes.size(),"actual affix choices")
		for i in w.affix_index.item_count:
			check(w.affix_index.get_item_id(i)==i and not w.affix_index.get_item_text(i).is_empty(),"canonical named affix")
		check(w.panel.get_global_rect().encloses(w.confirm.get_global_rect()),"workshop confirmation fixed "+str(size_))
		check(w.panel.get_global_rect().encloses(w.wallet.get_global_rect()),"materials visible "+str(size_))
		arena._close_panels()
		arena._toggle_menu(arena.cube_panel)
		await _settle()
		check(arena.cube_panel.panel.get_global_rect().encloses(arena.cube_panel._confirm.get_global_rect()) and arena.cube_panel._confirm.disabled,"cube confirm fixed and disabled before quote")
		arena._close_panels()
		arena._toggle_menu(arena.campaign_panel)
		await _settle()
		var journal=arena.campaign_panel
		check(journal.panel.get_global_rect().encloses(journal._history.get_global_rect()),"journal filter visible")
		var locked=0
		for quest in journal._sheet.get_children():
			if quest is PanelContainer and not quest.visible: locked+=1
		check(locked>0,"inactive objectives hidden by default")
		journal._history.button_pressed=true
		await _settle()
		check(journal._sheet.get_children().all(func(n):return not n is PanelContainer or n.visible),"history reveals all objectives")
		journal._history.button_pressed=false
		arena._close_panels()
	print("UX_NAVIGATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
