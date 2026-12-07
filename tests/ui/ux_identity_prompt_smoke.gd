extends SceneTree
## Test actual Godot image rendering and physical contact-driven UX (no checkpoint writes).
const Symbols=preload("res://scripts/ui/skill_symbols.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Pickup=preload("res://scripts/items/pickup.gd")
var checks:=0
var failures:=0
func check(ok:bool, caption:String)->void:
	checks+=1
	if ok: print("PASS: "+caption)
	else:
		failures+=1
		push_error("FAIL: "+caption)
func _initialize()->void: call_deferred("_run")
func _settle()->void:
	for i in 3: await process_frame
func _hash(texture:Texture2D)->String:
	if texture==null: return ""
	return texture.get_image().get_data().hex_encode().sha256_text()
func _run()->void:
	if "--no-save" not in OS.get_cmdline_user_args():
		push_error("Requires --no-save.")
		quit(2)
		return
	var symbols=Symbols.new()
	var seen:Dictionary={}
	var emblems:Dictionary={}
	for cls in Classes.IDS:
		var portrait:Texture2D=symbols.class_icon(cls)
		var signature:=_hash(portrait)
		check(portrait.get_size()==Vector2(64,64) and not emblems.has(signature),"unique class sigil "+cls)
		emblems[signature]=true
		for skill in Catalog.list_for_class(cls):
			var texture:Texture2D=symbols.skill_icon(skill.id)
			var sig:=_hash(texture)
			check(texture.get_size()==Vector2(64,64) and not seen.has(sig),"distinct Godot raster "+skill.id+" "+skill.name)
			seen[sig]=true
			check(is_same(texture,symbols.skill_icon(skill.id,"zone")),"cache and stable identity independent of execution variant "+skill.id)
	check(seen.size()==140 and emblems.size()==7,"140 actual unique skill images and seven class emblems")
	check(is_same(symbols.skill_icon("bad","heal"),symbols.icon("heal")) and is_same(symbols.skill_icon("guerrero/00","heal"),symbols.icon("heal")),"invalid IDs fall back without poisoning cache")
	var title=load("res://scenes/start_menu.tscn").instantiate()
	root.add_child(title)
	current_scene=title
	await _settle()
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	for size_ in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size=size_
		await _settle()
		for cls in Classes.IDS:
			title._cards[cls].pressed.emit()
			await _settle()
			check(title.selected==cls and _hash(title._hero_icon.texture)==_hash(title._cards[cls].icon),"selector identity "+cls)
			check(title._sample_names[0].text=="%s · Nv. %d"%[Catalog.list_for_class(cls)[0].name,Catalog.list_for_class(cls)[0].unlockLevel] and title._sample_names[1].text.ends_with("Nv. 3") and _hash(title._sample_icons[0].texture)==_hash(symbols.skill_icon(Catalog.list_for_class(cls)[0].id)),"correct starter preview "+cls)
			check(title._tabs.get_child(0).get_global_rect().encloses(title._cards[cls].get_global_rect()) and title._tabs.get_child(0).get_global_rect().encloses(title._launch.get_global_rect()),"card and continue CTA on screen "+cls+" "+str(size_)+" card "+str(title._cards[cls].get_global_rect())+" CTA "+str(title._launch.get_global_rect())+" viewport "+str(root.get_visible_rect()))
	title._select("arcanista")
	check(title.launch(),"launch selected class")
	await _settle()
	var arena=current_scene
	arena.checkpoints_enabled=false
	check(arena.selected_class=="arcanista" and arena.in_refuge,"selected class arrives at refuge")
	arena.player.global_position=Vector3(0,.1,9)
	await physics_frame
	arena._refresh_hud()
	check(arena._interaction_prompt().is_empty() and not arena.hud._interaction_panel.visible,"no prompt far from contact")
	for id in ["smith","cube","world","i0","ruins","caverns"]:
		arena.player.global_position=arena.RefugeView.LOCATIONS[id]+Vector3(0,.1,0)
		await physics_frame
		arena._refresh_hud()
		var prompt:Dictionary=arena._interaction_prompt()
		check(not prompt.is_empty() and arena.hud._interaction_panel.visible and arena.hud._interaction_text.text==prompt.text,"refuge contact "+id)
		check(prompt.available==(id not in ["ruins","caverns"]),"level lock respected "+id)
		check(arena.hud._interaction_key.text==("E" if prompt.available else "—") and not arena.hud.notice.visible,"single prompt instead of redundant notice "+id)
		check(root.get_visible_rect().encloses(arena.hud._interaction_panel.get_global_rect()),"prompt fits viewport "+id)
		check(not arena.hud._interaction_panel.get_global_rect().intersects(arena.hud._slot_row.get_parent().get_parent().get_global_rect()),"prompt avoids action bar "+id)
	arena.player.global_position=arena.RefugeView.LOCATIONS.smith+Vector3(0,.1,0)
	await physics_frame
	Input.action_press("interact")
	await process_frame
	await process_frame
	Input.action_release("interact")
	check(paused and arena.workshop_panel.panel.visible,"the E action matches workshop prompt")
	check(arena._interaction_prompt().is_empty() and not arena.hud._root.visible,"paused menus suppress prompt")
	arena._close_panels()
	arena.player.global_position=arena.RefugeView.LOCATIONS.i0+Vector3(0,.1,0)
	await physics_frame
	check(arena._interact() and arena.interior_view!=null,"physical entrance remains authoritative")
	if arena.interior_view==null: quit(1); return
	var interior=arena.interior_view
	for npc in interior.markers:
		arena.player.global_position=interior.markers[npc].global_position
		await physics_frame
		check(arena._interaction_prompt().text.contains(interior.Campaign.npc(npc).name),"NPC identity from campaign "+npc)
		check(arena._interact() and arena.campaign_panel.panel.visible,"NPC prompt matches real talk "+npc)
		arena._close_panels()
	arena.player.global_position=interior.exit_marker.global_position
	await physics_frame
	check(arena._interaction_prompt().text=="Regresar al Refugio" and arena._interact() and arena.in_refuge,"interior exit matches E")
	arena._toggle_menu(arena.skill_panel)
	await _settle()
	var panel=arena.skill_panel
	var ability: String=panel.list.get_item_metadata(1)
	panel.list.select(1)
	panel._pick_skill(1)
	check(_hash(panel._detail_icon.texture)==_hash(symbols.skill_icon(ability)),"detail icon uses selected ID")
	check(panel.panel.get_global_rect().encloses(panel._detail_icon.get_global_rect()),"detail icon fits small viewport")
	arena._close_panels()
	arena._refresh_hud()
	for i in 6:
		var id: String=arena.player.skill_authority.snapshot().slots[i]
		check(_hash(arena.hud._icons[i+1].texture)==_hash(symbols.skill_icon(id)),"HUD and grimorio same identity "+id)
	arena.player.global_position=arena.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	await physics_frame
	check(arena._start_region("f0",713),"physical region start")
	if arena.region_journey==null: quit(1); return
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var gate:Dictionary=arena.region_layout.gates.filter(func(g):return g.toZone=="c0")[0]
	arena.player.global_position=arena.region_view.position_for(gate)
	await physics_frame
	check(arena._interaction_prompt().text.contains("Viajar"),"real gate actionable")
	var loot:Dictionary=arena.loot_bridge.generate(arena._context("ux3-test","alijo",1),42,0)
	var pickup=Pickup.new()
	pickup.payload=loot
	pickup.display_name="Prueba de botín"
	# Pickup out of reach but uncollected; travel must require confirmation.
	arena._zone.add_child(pickup)
	pickup.global_position=arena.player.global_position+Vector3(4,0,0)
	await physics_frame
	check(arena._interaction_prompt().text.contains("botín sin recoger"),"travel warning before action")
	check(not arena._interact() and arena._pending_region_gate=="c0","first travel preserves loot/region")
	check(arena._interaction_prompt().text.begins_with("Confirmar"),"second press explicitly labelled")
	# Nearest pickup takes priority over gate; no fake travel confirmation.
	pickup.global_position=arena.player.global_position
	await physics_frame
	check(arena._nearest_interactable()==pickup and arena._interaction_prompt().text.begins_with("Recoger"),"near pickup beats gate")
	check(arena._interact() and pickup.collected,"pickup prompt agrees with authoritative collection")
	await _settle()
	check(arena.inventory.owns(loot.id) and arena.region_layout.zoneId=="f0","collected real item, no travel")
	arena.player.health.current=0
	arena._refresh_hud()
	check(arena._interaction_prompt().is_empty() and not arena.hud._interaction_panel.visible,"defeated hero cannot see interaction prompt")
	print("UX_IDENTITY_PROMPT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
