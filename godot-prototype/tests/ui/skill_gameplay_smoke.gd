extends SceneTree
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Runtime=preload("res://scripts/integration/skill_runtime.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
var checks:=0
var failures:=0
func verify(ok:bool,caption:String)->void:
	checks+=1
	if ok: print("PASS: "+caption)
	else:
		failures+=1
		push_error("FAIL: "+caption)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var supported:=0
	var rune_count:=0
	for cls in Classes.IDS:
		var scene=load("res://scenes/refuge_start.tscn").instantiate()
		scene.requested_class=cls
		scene.checkpoints_enabled=false
		root.add_child(scene)
		current_scene=scene
		await physics_frame
		verify(scene.calibrated and scene.skill_panel!=null and scene.player.skill_runtime!=null,"calibrated "+cls)
		if scene.skill_panel==null: quit(1); return
		var player=scene.player
		var a=player.skill_authority
		var r=player.skill_runtime
		var panel=scene.skill_panel
		for s in Catalog.list_for_class(cls):
			if Runtime.supported(s): supported+=1
			for i in 5:
				if Runtime.supported(s,Catalog.get_rune(s.id,i)): rune_count+=1
		Input.action_press("skills_menu")
		await process_frame
		await process_frame
		Input.action_release("skills_menu")
		verify(paused and player.inventory_open and panel.panel.visible and not player.can_process(),"K pauses "+cls)
		verify(panel.list.item_count==20 and panel.slots.size()==6 and panel.rune_buttons.size()==5,"20 skills, 6 slots, 5 rune choices "+cls)
		verify(panel.rune_buttons[0].disabled,"level 1 rune locked "+cls)
		for dimensions in [Vector2i(1280,720),Vector2i(960,540)]:
			root.size=dimensions
			await process_frame
			await process_frame
			verify(Rect2(Vector2.ZERO,root.get_visible_rect().size).encloses(panel.panel.get_global_rect()),"grimorio fits "+str(dimensions)+" "+cls)
		scene._close_panels()
		verify(not paused,"resume "+cls)
		player.abilities.resource=100
		var before:float=player.abilities.resource
		verify(not r.cast(5) and player.abilities.resource==before,"locked cast atomic "+cls)
		var quote:Dictionary=r.inspection(0)
		verify(quote.allowed and r.cast(0) and player.abilities.resource==before-quote.cost and r.inspection(0).reason=="cooldown","first legacy skill commits once "+cls)
		verify(not r.cast(0),"duplicate cast rejected "+cls)
		var xp:=0.0
		for level in range(1,35): xp+=player.progression._required(level,0)
		player.progression.grant("skill-test-level",xp)
		verify(player.progression.snapshot().level==35,"unlock through actual XP "+cls)
		if cls=="guerrero":
			var s:Dictionary=a.snapshot()
			var skill_id:String=s.slots[0]
			var rune_index:=-1
			for i in 5:
				if Catalog.get_rune(skill_id,i).name=="Expansivo": rune_index=i
			scene._toggle_menu(panel)
			panel._pick_slot(0)
			verify(rune_index>=0 and not panel.rune_buttons[rune_index].disabled,"Expansivo available")
			panel.rune_buttons[rune_index].pressed.emit()
			verify(a.snapshot().runes.get(skill_id,-1)==rune_index,"real rune selection")
			verify(r.inspection(0).cost>quote.cost,"rune changes cost")
			panel._pick_slot(1)
			panel._pick_skill(0)
			panel.assign_button.pressed.emit()
			verify(a.snapshot().slots[1]==skill_id and a.snapshot().slots[0]==s.slots[1] and r.inspection(1).remaining>0,"swap no cooldown reset")
			verify(not a.assign(0,"cazador/0",a.snapshot().revision) and not a.assign(0,skill_id,s.revision),"foreign and stale rejected")
			scene._close_panels()
			var saved:Dictionary=Profile.capture(player.progression,scene.inventory,scene.workshop,scene.difficulty,scene.paragon,scene.passive_authority,a)
			var round_trip:Dictionary=JSON.parse_string(JSON.stringify(saved,"",false,true))
			var restored:Dictionary=Profile.reconstruct(round_trip,scene.loot_bridge,scene.equipment_stats,"skill-test",cls)
			verify(not restored.is_empty() and restored.skills.snapshot()==a.snapshot(),"v4 JSON round trip")
			var legacy:Dictionary=saved.duplicate(true)
			legacy.schema=Profile.ATLAS_SCHEMA
			legacy.erase("skillLoadout")
			legacy.erase("campaign")
			var migrated:Dictionary=Profile.reconstruct(legacy,scene.loot_bridge,scene.equipment_stats,"skill-migrate",cls)
			verify(not migrated.is_empty() and migrated.skills.snapshot().slots==Catalog.default_bar(cls) and migrated.progression.snapshot()==player.progression.snapshot(),"v2 upgrade preserves progress")
			var bad:Dictionary=round_trip.duplicate(true)
			bad.skillLoadout.slots[0]="cazador/0"
			verify(Profile.reconstruct(bad,scene.loot_bridge,scene.equipment_stats,"skill-bad",cls).is_empty(),"foreign slot rejected during load")
			scene.in_refuge=false
			scene._toggle_menu(panel)
			verify(panel.assign_button.disabled and panel.remove_button.disabled,"read-only combat menu")
			scene._close_panels()
		if cls=="arcanista":
			# Isolate a real enemy and ray in an unused part of the world.
			player.set_physics_process(false)
			player.global_position=Vector3(100,0,100)
			player.heading=Vector3(0,0,1)
			var mob=preload("res://scripts/enemy.gd").new()
			mob.target=player
			mob.position=Vector3(100,0,104)
			scene.add_child(mob)
			mob.set_physics_process(false)
			mob.health.setup(100000)
			await physics_frame
			await physics_frame
			r.reset()
			player.skill_timer=0
			player.abilities.resource=100
			verify(r.cast(1) and r._flights.size()==1,"fireball creates physical projectile")
			for step in 45: r.tick(1.0/60)
			verify(mob.health.current<100000 and r._flights.is_empty(),"projectile damages real actor once")
			var wall:=StaticBody3D.new()
			wall.collision_layer=1
			var coll:=CollisionShape3D.new()
			var shape:=BoxShape3D.new()
			shape.size=Vector3(4,2,.3)
			coll.shape=shape
			wall.add_child(coll)
			wall.position=Vector3(100,1,102)
			scene.add_child(wall)
			await physics_frame
			await physics_frame
			var hp:int=mob.health.current
			r.reset()
			player.skill_timer=0
			player.abilities.resource=100
			verify(r.cast(1),"fireball fired at obstacle")
			for step in 45: r.tick(1.0/60)
			verify(mob.health.current==hp and r._flights.is_empty(),"wall blocks projectile")
			player.skill_timer=0
			player.abilities.resource=100
			verify(r.cast(2) and r.shield>0 and r.shield_time>0,"arcane shield created")
			var shield:int=r.shield
			player.health.invulnerable=true
			player.receive_hit(10)
			verify(r.shield==shield,"invulnerability does not consume shield")
			player.health.invulnerable=false
			verify(r.absorb(1)==0 and r.shield==shield-1,"shield absorbs before life")
			r.tick(10.0)
			verify(r.shield==0,"shield expires")
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	print("SKILL_GAMEPLAY: ",checks-failures,"/",checks,"; supported base=",supported,"; supported runes=",rune_count)
	quit(1 if failures else 0)
