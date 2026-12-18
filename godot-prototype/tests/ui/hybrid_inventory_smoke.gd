extends SceneTree
const Scene=preload("res://scenes/refuge_start.tscn")
var checks:=0
var fails:=0
func check(ok:bool,caption:String)->void:
	checks+=1
	if ok:print("PASS "+caption)
	else:fails+=1;push_error("FAIL "+caption)
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in 5:await process_frame
func click(node:Control)->void:
	var point:=node.get_global_rect().get_center()
	var motion:=InputEventMouseMotion.new()
	motion.position=point;motion.global_position=point
	root.push_input(motion,true)
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=point;e.global_position=point;e.pressed=down
		root.push_input(e,true)
		await process_frame
	await settle()
func run()->void:
	var arena=Scene.instantiate()
	arena.checkpoints_enabled=false
	root.add_child(arena);current_scene=arena
	await settle()
	var inv=arena.inventory_panel
	var bag: Array=arena.inventory.bag()
	var eq:Dictionary=arena.inventory.equipment()
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
		root.size=dims
		arena._toggle_menu(inv)
		await settle()
		var bounds:=root.get_visible_rect()
		check(bounds.encloses(inv.panel.get_global_rect()),"hybrid panel fits "+str(dims))
		check(inv.panel.get_global_rect().encloses(inv._bag_scroll.get_global_rect()),"bag scroll stays in frame")
		check(inv.panel.get_global_rect().encloses(inv._gear_scroll.get_global_rect()),"gear scroll stays in frame")
		check(inv._bag_grid.get_child_count()==arena.inventory.capacity and arena.inventory.capacity>0 and inv._gear_grid.get_child_count()==7,"fixed physical grid")
		check(inv._bag_grid.columns==12 and inv._bag_grid.get_child_count()==60,"twelve columns by five rows")
		var rack: Rect2 = inv._gear_grid.get_global_rect()
		var pack: Rect2 = inv._bag_scroll.get_global_rect()
		check(rack.end.y<pack.position.y,"equipment above backpack")
		var slots: Array[Rect2] = []
		for button in inv._gear_grid.get_children():
			var rect: Rect2 = button.get_global_rect()
			check(rack.grow(.5).encloses(rect) and not slots.any(func(other):return rect.intersects(other)),"slot inside rack without overlaps")
			slots.append(rect)
		check(slots[0].size.y>slots[0].size.x and slots[1].end.y<slots[2].position.y and slots[3].end.x<slots[4].position.x,"weapon, helmet, chest, gloves and boots")
		for button in inv._bag_grid.get_children():
			check(pack.grow(.5).encloses(button.get_global_rect()),"no clipped bag tile")
		for button in inv._bag_grid.get_children()+inv._gear_grid.get_children():
			if button.disabled: continue
			await click(button)
			check(inv._layout.inspector.is_visible_in_tree() and bounds.encloses(inv._layout.inspector.get_global_rect()),"inspect without leaving the inventory | viewport="+str(bounds)+" visible="+str(inv._layout.inspector.is_visible_in_tree())+" rect="+str(inv._layout.inspector.get_global_rect())+" key="+str(inv._selected_key)+" panel="+str(inv.panel.get_global_rect())+" page="+str(inv._layout.page.get_global_rect()))
			check(not inv._layout.inspector.get_global_rect().intersects(inv._layout.page.get_global_rect()),"side comparison clear of all slots")
			check(inv._layout.inspector.get_global_rect().grow(.5).encloses(inv._layout.actions.get_global_rect()) and inv._layout.inspector.get_global_rect().grow(.5).encloses(inv._layout.body_scroll.get_global_rect()),"fixed actions and scroll body inside inspector")
			await click(inv._layout.dismiss)
			check(not inv._layout.inspector.visible and inv.panel.visible,"back returns to the grid")
			break
		check(inv._gem_count.text.contains("4") and inv._gem_grid.get_child_count()==4,"four real gem icons")
		var gem=inv._gem_grid.get_child(0)
		check(bounds.encloses(gem.get_global_rect()) and gem.icon!=null,"gem visible and art")
		await click(gem)
		check(arena.workshop_panel.panel.visible and not inv.panel.visible and paused,"real click shows gem-first socket UI")
		arena._close_panels()
		check(arena.inventory.bag()==bag and arena.inventory.equipment()==eq,"menu preserves ownership")
		arena._toggle_menu(inv)
		await settle()
		await click(inv._alternate_button)
		check(arena.legacy_inventory_panel.panel.visible and not inv.panel.visible,"compact view stays optional")
		arena._close_panels()
	print("HYBRID_INVENTORY: ",checks-fails,"/",checks)
	quit(int(fails>0))
