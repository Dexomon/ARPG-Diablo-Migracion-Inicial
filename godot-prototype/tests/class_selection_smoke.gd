extends SceneTree
const Classes = preload("res://scripts/character/class_catalog.gd")
const Catalog = preload("res://scripts/abilities/catalog.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
const Store = preload("res://scripts/character/profile_store.gd")
const Targeting = preload("res://scripts/abilities/targeting.gd")
const Battle = preload("res://scripts/integration/combat_bridge.gd")
var checks := 0
var failures := 0
var selected := ""
func verify(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func finish() -> void:
	print("CLASS_SELECTION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var directory := "user://tests/classes-" + Crypto.new().generate_random_bytes(8).hex_encode()
	var paths := {}
	var ids := {}
	verify(Classes.list_classes().size() == 7 and Classes.definition("fake").is_empty(),"seven canonical classes")
	verify(Classes.profile_directory(directory,"guerrero") == directory,"legacy warrior directory preserved")
	verify(Classes.profile_directory(directory,"paladín").ends_with("/class-paladin") and Classes.profile_directory(directory,"paladin").is_empty(),"exact accented identity, portable path")
	for cls in Classes.IDS:
		var spec := Classes.definition(cls)
		spec.name = "edited"
		verify(Classes.definition(cls).name != "edited","defensive class copy " + cls)
		var path := Classes.profile_directory(directory,cls)
		verify(not paths.has(path),"unique directory " + cls)
		paths[path] = cls
		var kit := Catalog.for_class(cls)
		verify(kit.size() == 2,"two slots " + cls)
		for skill in kit:
			verify(not ids.has(skill.id) and skill.cls == cls and (Catalog.attack_coefficient(skill.id) > 0 if skill.damage > 0 else Catalog.attack_coefficient(skill.id) == 0),"skill ID and coefficient " + skill.id)
			ids[skill.id] = true
	var available: bool = Battle.new().enable()
	if "--require-classes" in OS.get_cmdline_user_args(): verify(available,"calibrated core")
	if not available:
		finish()
		return
	var packed = load("res://scenes/arena.tscn")
	for i in range(Classes.IDS.size()):
		var cls: String = Classes.IDS[i]
		var scene = packed.instantiate()
		scene.calibrated_requested = true
		scene.requested_class = cls
		scene.profile_store.directory = directory
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		var p = scene.player
		p.set_physics_process(false)
		var mobs := get_nodes_in_group("enemies")
		for mob in mobs: mob.set_physics_process(false)
		verify(scene.calibrated and scene.selected_class == cls and p.character_class == cls and p.abilities.character_class == cls and scene.inventory.character_class == cls,"live identity " + cls)
		if not scene.calibrated or mobs.size() < 3 or not scene.inventory.equipment().has("arma"):
			verify(false,"class setup failed " + cls)
			finish()
			return
		verify(scene.loot_bridge.can_equip(scene.inventory.equipment().arma,cls,1),"eligible starter " + cls)
		verify(p.health.maximum == roundi(p.stat_preview.effective.health),"canonical health " + cls)
		var kit := Catalog.for_class(cls)
		verify(p.skill_ids == [kit[0].id,kit[1].id],"live skill slots " + cls)
		var other := Catalog.for_class(Classes.IDS[(i+1)%7])
		verify(not p.try_skill(other[0].id),"reject foreign class skill " + cls)
		p.global_position = Vector3(0,0.1,5)
		p.heading = Vector3(0,0,-1)
		mobs[0].global_position = Vector3(0,0.1,4)
		mobs[1].global_position = Vector3(0.4,0.1,3.7)
		mobs[2].global_position = Vector3(0,0.1,9)
		for mob in mobs: mob.health.setup(1000000)
		await physics_frame
		for skill in kit:
			p.skill_timer = 0
			var old: float = p.abilities.resource
			var a: int = mobs[0].health.current
			var b: int = mobs[1].health.current
			var c: int = mobs[2].health.current
			verify(p.try_skill(skill.id) and p.abilities.resource < old and p.abilities.remaining(skill.id) > 0,"cast consumes resource/cooldown " + skill.id)
			match skill.shape:
				"self": verify(p.effects.remaining("guard") > 0 and mobs[0].health.current == a,"self guard " + skill.id)
				"single": verify(mobs[0].health.current < a and mobs[1].health.current == b and mobs[2].health.current == c,"nearest single target " + skill.id)
				_: verify(mobs[0].health.current < a and mobs[1].health.current < b and mobs[2].health.current == c,"area/arc targets " + skill.id)
		p.progression.grant("class-test-" + cls,55.0 + i)
		verify(scene.save_character(),"save new profile " + cls)
		var saved: Dictionary = scene.profile_store.candidates()[0].profile
		verify(saved.cls == cls and not Profile.reconstruct(saved,scene.loot_bridge,scene.equipment_stats,"test",cls).is_empty(),"reconstruct selected class " + cls)
		verify(Profile.reconstruct(saved,scene.loot_bridge,scene.equipment_stats,"test",Classes.IDS[(i+1)%7]).is_empty(),"cannot load foreign profile " + cls)
		await process_frame
		verify((scene.hud.skill_bar.text.contains(kit[0].name) if scene.player.skill_runtime==null else scene.hud._skills[1].text.contains(preload("res://scripts/skill_core/skill_catalog.gd").get_skill(scene.player.skill_authority.snapshot().slots[0]).name)) and scene.hud.label.text.contains(Classes.definition(cls).name),"HUD shows class and skills " + cls)
		if i == 0:
			var panel = scene.class_panel
			panel.select_character = func(id): selected = id; return true
			verify(panel.toggle() and panel.options.item_count == 7,"selector seven choices")
			panel.options.select(1)
			panel._selection(1)
			panel._confirm()
			verify(selected.is_empty(),"first click only requests confirmation")
			panel._confirm()
			verify(selected == "cazador","second click selects exact class")
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	for i in range(Classes.IDS.size()):
		var cls: String = Classes.IDS[i]
		var scene = packed.instantiate()
		scene.calibrated_requested = true
		scene.requested_class = cls
		scene.profile_store.directory = directory
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		scene.player.set_physics_process(false)
		for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
		verify(scene.selected_class == cls and scene.player.progression.snapshot().totalXp == 55.0+i and scene.inventory.equipment().has("arma") and scene.inventory.bag().is_empty(),"reload isolated progress, no duplicate starter " + cls)
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	finish()
