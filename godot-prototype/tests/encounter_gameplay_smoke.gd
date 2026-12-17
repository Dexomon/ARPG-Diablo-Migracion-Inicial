extends SceneTree
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const Attack = preload("res://scripts/integration/encounter_attack.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Health = preload("res://scripts/health.gd")
const Content = preload("res://scripts/encounter_core/encounter_content.gd")
var checks := 0
var failures := 0
class Target extends CharacterBody3D:
	var health = Health.new()
	func _ready() -> void:
		add_child(health)
		health.setup(100)
	func receive_hit(amount: int) -> bool: return health.damage(amount)
func verify(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS: "+label)
	else:
		failures += 1
		push_error("FAIL: "+label)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var start := Vector3.ZERO
	var aim := Vector3(0,0,4)
	for pair in [["close-strike","disk"],["wide-sweep","arc"],["aimed-line","line"],["ground-ring","circle"],["guardian-wave","arc"],["guardian-ring","circle"],["support-signal","disk"]]:
		var sp := Attack.spec(pair[0],false)
		verify(sp.shape == pair[1] and sp.windup >= .4 and sp.recovery > 0,"pattern "+pair[0])
	var line := Attack.plan(Attack.spec("aimed-line",false),start,aim)
	verify(Attack.contains(line,Vector3(0,0,8)) and not Attack.contains(line,Vector3(0,0,8.01)) and not Attack.contains(line,Vector3(-.51,0,4)) and not Attack.contains(line,Vector3(0,0,-.01)),"line boundaries match rectangle")
	var area := Attack.plan(Attack.spec("ground-ring",false),start,aim)
	verify(Attack.contains(area,aim) and Attack.contains(area,Vector3(2.19,0,4)) and not Attack.contains(area,Vector3(2.21,0,4)),"circle boundaries match frozen ring")
	var arc := Attack.plan(Attack.spec("guardian-wave",true),start,aim)
	verify(Attack.contains(arc,aim) and not Attack.contains(arc,Vector3(0,0,-4)) and not Attack.contains(arc,Vector3(8,0,8)),"arc excludes back and excess range")
	var chamber := Node3D.new()
	root.add_child(chamber)
	var target := Target.new()
	chamber.add_child(target)
	target.position = aim
	var actor := Enemy.new()
	actor.creature_content = {"creatureId":"forest-archer","modelKey":"placeholder","patternId":"aimed-line","tint":"#B9A385","archetype":"normal","level":1}
	actor.target = target
	chamber.add_child(actor)
	actor.set_physics_process(false)
	await physics_frame
	verify(actor.display_name == "Arquero hostil" and actor.visual.model!=null and not actor.visual.fallback.visible and actor.attack_spec.shape=="line","real regional actor name, imported archer model and pattern")
	actor._begin_attack()
	var stored := actor.attack_plan.duplicate(true)
	verify(actor.telegraph.visible and actor.telegraph.mesh is BoxMesh and actor.inspection().windup,"line warning before impact")
	target.global_position += Vector3(1,0,0)
	verify(actor.attack_plan==stored and not actor._resolve_attack() and target.health.current==100 and not actor.telegraph.visible,"sidestep avoids frozen line")
	target.global_position=aim
	actor._begin_attack()
	verify(actor._resolve_attack() and target.health.current==88,"real hit resolves once at unchanged damage")
	verify(not actor._resolve_attack() and target.health.current==88,"no duplicate impact")
	# Hard terrain line of sight still gates impact.
	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2,2,.5)
	collision.shape = box
	wall.add_child(collision)
	chamber.add_child(wall)
	wall.position = Vector3(0,1,2)
	await physics_frame
	await physics_frame
	actor._begin_attack()
	verify(not actor._resolve_attack() and target.health.current==88,"wall prevents directed impact")
	wall.queue_free()
	await process_frame
	await physics_frame
	actor.attack_spec = Attack.spec("ground-ring",false)
	actor._begin_attack()
	verify(actor.telegraph.mesh is CylinderMesh and actor.telegraph.global_position.distance_to(Vector3(0,.035,4))<.001,"circle warning uses fixed world center")
	target.global_position=Vector3(3,0,4)
	verify(not actor._resolve_attack() and target.health.current==88,"leave frozen circle avoids damage")
	chamber.queue_free()
	await process_frame
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled=false
	root.add_child(scene)
	current_scene=scene
	await physics_frame
	verify(scene.calibrated and scene.in_refuge and scene.character_sheet != null,"real calibrated character sheet")
	var stats: Dictionary = scene.player.stat_preview.effective
	var original: Dictionary = scene.player.stat_preview.duplicate(true)
	Input.action_press("hud_details")
	await process_frame
	await process_frame
	Input.action_release("hud_details")
	verify(paused and scene.player.inventory_open and scene.character_sheet.panel.visible,"F1 character sheet pauses")
	verify(scene.character_sheet.values.size()==21 and scene.character_sheet.cards.dps.text == "%.2f" % scene.player.estimated_dps,"21 values and actual DPS")
	verify(scene.character_sheet.values.critChance.text == "%.1f%%" % (stats.critChance*100.0) and scene.character_sheet.values.armor.text == "%.2f" % stats.armor,"actual ratios and values")
	verify(scene.player.stat_preview==original,"sheet is read only")
	for dimensions in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size = dimensions
		await process_frame
		await process_frame
		var rect: Rect2=scene.character_sheet.panel.get_global_rect()
		verify(Rect2(Vector2.ZERO,root.get_visible_rect().size).encloses(rect),"sheet fits %s"%str(dimensions))
	scene.character_sheet.close_button.pressed.emit()
	await process_frame
	verify(not paused and not scene.player.inventory_open,"close button resumes")
	var quote: Dictionary=scene.player.skill_runtime.inspection(0)
	verify(quote.allowed and quote.cost>0 and scene.hud._slot_tiles[1].tooltip_text.contains("Coste %d"%quote.cost),"HUD quotes actual legacy skill")
	scene.player.abilities.resource=0
	scene._refresh_hud()
	verify(not scene.player.skill_runtime.inspection(0).allowed and scene.hud._skill_status[1].text.contains("Sin recurso"),"HUD signals insufficient resource")
	scene.player.abilities.resource=100
	verify(scene.player.skill_runtime.cast(0),"real legacy controller commits cost and recarga")
	scene._refresh_hud()
	verify(scene.hud._skill_status[1].text.ends_with("s") and scene.hud._skill_cooldown[1].value < 1,"cooldown indicator reflects controller")
	var bridge=Bridge.new()
	verify(bridge.configure("content-forged",713,0),"new region bridge")
	var prepared: Dictionary=bridge.prepare("f0",1,scene.battle)
	var forged:=prepared.duplicate(true)
	forged.creatures[forged.layout.spawns[0].id].creatureId="not-real"
	verify(not bridge.commit(forged,1,scene.battle) and bridge.zone()=="town","modified creature metadata rejected")
	scene.player.global_position=scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	await physics_frame
	verify(scene._start_region("f0",713),"real regional entry")
	await physics_frame
	var all_ok:=true
	var regional_prepared: Dictionary=scene.region_journey._prepared[scene.region_layout.zoneId]
	var members: Array=regional_prepared.members
	var seen: Dictionary={}
	var canonical: Dictionary={}
	for row in Content.compose(scene.region_layout): canonical[row.spawnId]=row
	for mob in get_nodes_in_group("enemies"):
		mob.set_physics_process(false)
		var id: String = mob.get_meta("region_spawn_id","")
		var member := members.filter(func(x): return x.id == id)
		if member.size()!=1 or seen.has(id) or not regional_prepared.creatures.has(id):
			all_ok=false
			continue
		seen[id]=true
		var expected: Dictionary=regional_prepared.creatures[id]
		var canonical_content: Dictionary=canonical.get(id,{})
		if not canonical_content.is_empty() and not member[0].has("campaignEliteId") and expected!=canonical_content: all_ok=false
		var species:=Bridge.Creatures.get_creature(expected.creatureId)
		if species.is_empty() or expected.archetype!=member[0].archetype or expected.level!=member[0].level: all_ok=false
		if mob.creature_content!=expected or mob.encounter_profile!=scene.battle.encounter(expected.level,scene.region_layout.difficultyIndex,expected.archetype): all_ok=false
	for row in scene._region_spawn_pending:
		var id: String=row.spawn.id
		if seen.has(id) or not regional_prepared.creatures.has(id) or row.creature!=regional_prepared.creatures[id] or row.profile!=regional_prepared.profiles[id]: all_ok=false
		seen[id]=true
	verify(all_ok and seen.size()==members.size() and members.size()==scene.remaining,"live plus pending actors use frozen content, unique IDs and unchanged mathematics")
	var near = get_nodes_in_group("enemies")[0]
	near.global_position=scene.player.global_position+Vector3(0,0,-1)
	scene._refresh_hud()
	verify(scene.hud._target_panel.visible and scene.hud._target_name.text.contains(near.display_name),"nearest visible enemy HUD with name and health")
	scene._toggle_menu(scene.character_sheet)
	scene._refresh_hud()
	verify(paused and not scene.hud._target_panel.visible and scene.player.inventory_open,"HUD hidden during modal")
	scene._close_panels()
	print("ENCOUNTER_GAMEPLAY: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
