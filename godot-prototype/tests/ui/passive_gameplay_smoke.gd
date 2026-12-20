extends SceneTree
const Bridge = preload("res://scripts/integration/passive_authority.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
const Store = preload("res://scripts/character/profile_store.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Progress = preload("res://scripts/progression/progression.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if ok: print("PASS: "+caption)
	else:
		failures += 1
		push_error("FAIL: "+caption)

func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	# All real save paths used by the test are unique test directories.
	var folder := "user://tests/passive-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var arena = load("res://scenes/refuge_start.tscn").instantiate()
	arena.profile_store.directory = folder
	arena.requested_class = "guerrero"
	root.add_child(arena)
	current_scene = arena
	await physics_frame
	verify(arena.calibrated and arena._save_allowed and arena.passive_panel != null and arena.in_refuge,"actual calibrated refuge")
	if arena.passive_panel == null: quit(1); return
	var a = arena.passive_authority
	var p = arena.passive_panel
	var player = arena.player
	var neutral: Dictionary = arena._combat_snapshot()
	verify(a.balance() == {"spent":0,"remaining":1},"pilot first level gives exactly one point")
	verify(a.graph().nodes.size()==127 and a.graph().edges.size()==151 and a.graph().regions.size()==9,"canonical full pilot graph")
	for cls in Classes.IDS:
		var b = Bridge.new()
		verify(b.configure(cls,Progress.new()) and b.snapshot().cls==("paladin" if cls=="paladín" else cls) and b.balance().remaining==1,"class authority "+cls)
	var safe: Dictionary = a.snapshot()
	verify(not a.allocate_route("foreign",safe.revision) and not a.allocate_route("hierro-2",safe.revision) and a.snapshot()==safe,"foreign/unaffordable paths reject atomically")
	Input.action_press("passive_atlas")
	await process_frame
	await process_frame
	Input.action_release("passive_atlas")
	verify(paused and p.panel.visible and not player.can_process(),"L opens real paused atlas")
	verify(p._graph_view._buttons.size()==127,"all graph nodes have controls")
	var orbit = p._graph_view
	var visible_area := Rect2(Vector2.ZERO,orbit.size)
	for key in orbit._positions:
		var xy: Vector2 = orbit._screen(orbit._positions[key])
		verify(visible_area.has_point(xy) and orbit._hit(xy)==key,"overview "+key)
	var pivot: Vector2 = orbit._screen(orbit._positions["hierro-1"])
	orbit.zoom_by(1.45,pivot)
	verify(orbit._hit(pivot)=="hierro-1" and a.snapshot()==safe,"zoom fixes cursor without assignment")
	orbit.fit_all()
	p._graph_view._buttons["hierro-1"].pressed.emit()
	verify(p._target=="hierro-1" and not p._allocate.disabled and p._route.text.contains("1 puntos"),"node click yields exact route and cost")
	p._allocate.pressed.emit()
	verify(a.balance().remaining==0 and a.snapshot().allocated==["hierro-1"],"buy button consumes point")
	var bought: Dictionary = a.snapshot()
	verify(not a.allocate_route("hierro-2",safe.revision) and a.snapshot()==bought,"stale revision rejected")
	var applied: Dictionary=arena._combat_snapshot()
	verify(is_equal_approx(applied.raw.str-neutral.raw.str,3.0) and applied.atlasContributions.size()==1,"Empuñadura firme grants exactly three strength")
	verify(player.stat_preview==applied and applied.raw.armor>neutral.raw.armor,"live player uses the same evaluator")
	p._graph_view._buttons["hierro-8"].pressed.emit()
	p._plan.pressed.emit()
	verify(a.snapshot().plan==["hierro-8"] and a.balance().remaining==0,"planning spends no points")
	p._graph_view._buttons["hierro-1"].pressed.emit()
	p._refund.pressed.emit()
	verify(a.balance().remaining==1 and a.snapshot().allocated.is_empty(),"refund works")
	verify(arena._combat_snapshot()==neutral,"refund removes exactly the same contribution")
	p._allocate.pressed.emit()
	arena._close_panels()
	verify(not paused,"atlas closes and resumes")
	# Real validated level-up, enough for a multi-step route.
	var prog = player.progression
	var amount := 0.0
	for level in range(1,20): amount += prog._required(level,0)
	prog.grant("passive-test-levels",amount)
	verify(arena.inventory.level == 20 and a.balance().remaining==19 and a.snapshot().earned.size()==20,"level up syncs each receipt once")
	var previous: Dictionary = a.snapshot()
	verify(a.sync() and a.snapshot()==previous,"idempotent receipt sync")
	arena._toggle_menu(p)
	p._select("hierro-8")
	p._allocate.pressed.emit()
	verify("hierro-8" in a.snapshot().allocated and a.balance().spent>1,"multi-step route bought atomically")
	# Pick both notables and mastery; choose real option via UI.
	for id in ["hierro-7","hierro-11"]:
		p._select(id)
		if not p._allocate.disabled: p._allocate.pressed.emit()
	p._select("hierro-11")
	verify("hierro-11" in a.snapshot().allocated and not p._masteries.get_child(1).disabled,"mastery prerequisites satisfied")
	var choice: String = p._masteries.get_child(1).text
	p._masteries.get_child(1).pressed.emit()
	verify(a.snapshot().masteries==[["hierro-11",choice]],"mastery choice stored")
	verify(a.effect_for_node("hierro-11").sources.size()==1,"chosen mastery contributes once")
	var before_bad: Dictionary=a.snapshot()
	verify(not a.choose_mastery("hierro-11","fake-option",before_bad.revision) and a.snapshot()==before_bad,"invalid mastery choice rejected")
	p._select("hierro-1")
	var before_refund: Dictionary = a.snapshot()
	p._refund.pressed.emit()
	verify(a.snapshot()==before_refund,"disconnecting refund rejected")
	for size in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size=size
		await process_frame
		await process_frame
		verify(p.panel.get_global_rect().size.x <= root.get_visible_rect().size.x and p.panel.get_global_rect().size.y <= root.get_visible_rect().size.y,"atlas fits "+str(size))
	arena._toggle_menu(arena.inventory_panel)
	verify(paused and not p.panel.visible and arena.inventory_panel.panel.visible,"atlas and inventory exclusive")
	arena._close_panels()
	var state: Dictionary = a.snapshot()
	verify(arena.save_character(),"live checkpoint")
	var store = arena.profile_store
	var saved: Dictionary = store.candidates()[0].profile
	verify(saved.schema==Profile.SCHEMA and saved.has("passiveAtlas"),"new schema includes atlas")
	var restored: Dictionary = Profile.reconstruct(saved,arena.loot_bridge,arena.equipment_stats,"atlas-test","guerrero")
	verify(not restored.is_empty() and restored.passive.snapshot()==state,"reconstructed mastery, route, receipts, plan")
	# Construct an actual v1 fixture from the authorities that existed then.
	# Modern appearance/name/atlas/skills/campaign/favorites are NOT v1 fields.
	var legacy: Dictionary = {"schema":Profile.LEGACY_SCHEMA, "core":saved.core,
		"cls":saved.cls, "difficulty":saved.difficulty,
		"progression":saved.progression.duplicate(true), "paragon":saved.paragon.duplicate(true),
		"inventory": {"bag":saved.inventory.bag.duplicate(true), "equipment":saved.inventory.equipment.duplicate(true)},
		"workshop":saved.workshop.duplicate(true)}
	verify(saved.inventory.get("stash",[]).is_empty() and saved.get("favoriteIds",[]).is_empty(),"legacy fixture has no modern item holdings to discard")
	var bad_legacy := legacy.duplicate(true)
	bad_legacy.appearance = saved.get("appearance",{})
	verify(Profile.reconstruct(bad_legacy,arena.loot_bridge,arena.equipment_stats,"forged-v1","guerrero").is_empty(),"v1 rejects modern appearance field")
	var migrate: Dictionary = Profile.reconstruct(legacy,arena.loot_bridge,arena.equipment_stats,"migration","guerrero")
	verify(not migrate.is_empty() and migrate.passive.balance().remaining==20 and migrate.passive.snapshot().allocated.is_empty(),"legacy profile migrates without losing level")
	if migrate.is_empty(): quit(1); return
	verify(migrate.inventory.equipment()==restored.inventory.equipment() and migrate.workshop.snapshot()==restored.workshop.snapshot() and migrate.progression.snapshot()==restored.progression.snapshot(),"legacy migration preserves other authorities")
	var legacy_store = Store.new()
	legacy_store.directory=folder.path_join("legacy")
	verify(legacy_store.save(legacy),"real legacy envelope fixture")
	var old_slot: Dictionary=legacy_store.candidates()[0]
	var old_bytes:=FileAccess.get_file_as_bytes(legacy_store._path(old_slot.slot))
	var migrated: Dictionary=Profile.capture(migrate.progression,migrate.inventory,migrate.workshop,migrate.difficulty,migrate.paragon,migrate.passive)
	verify(legacy_store.save(migrated,old_slot.slot) and FileAccess.get_file_as_bytes(legacy_store._path(old_slot.slot))==old_bytes and legacy_store.candidates()[0].profile.schema==Profile.SCHEMA,"migration preserves previous v1 slot")
	var altered := saved.duplicate(true)
	var raw: Dictionary = JSON.parse_string(altered.passiveAtlas)
	raw.earned.append("campaña/1")
	altered.passiveAtlas=JSON.stringify(raw)
	verify(Profile.reconstruct(altered,arena.loot_bridge,arena.equipment_stats,"forged","guerrero").is_empty(),"unearned campaign receipt rejected")
	raw=JSON.parse_string(saved.passiveAtlas)
	raw.characterId="edran:class:cazador"
	altered.passiveAtlas=JSON.stringify(raw)
	verify(Profile.reconstruct(altered,arena.loot_bridge,arena.equipment_stats,"forged","guerrero").is_empty(),"foreign passive identity rejected")
	altered=saved.duplicate(true)
	altered.erase("passiveAtlas")
	verify(Profile.reconstruct(altered,arena.loot_bridge,arena.equipment_stats,"bad","guerrero").is_empty(),"missing atlas rejected instead of reset")
	root.remove_child(arena)
	arena.queue_free()
	arena=load("res://scenes/refuge_start.tscn").instantiate()
	arena.profile_store.directory=folder
	arena.requested_class="guerrero"
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	a=arena.passive_authority
	p=arena.passive_panel
	verify(a.snapshot()==state and arena.inventory.level==20,"real scene reload restores Atlas")
	verify(arena._combat_snapshot().atlasContributions==a.contributions() and not a.contributions().is_empty(),"restored allocation applies on scene load")
	arena._toggle_menu(p)
	p._reset.pressed.emit()
	verify(a.snapshot()==state,"reset requires confirmation")
	p._reset.pressed.emit()
	verify(a.balance().remaining==20 and a.snapshot().allocated.is_empty() and a.snapshot().masteries.is_empty() and a.snapshot().plan==state.plan,"confirmed reset refunds only assigned points")
	verify(arena.player.progression.snapshot().level==20 and arena.paragon.snapshot()==restored.paragon.snapshot(),"reset leaves level and Paragon untouched")
	verify(arena._combat_snapshot().atlasContributions.is_empty(),"reset clears effects")
	print("PASSIVE_GAMEPLAY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
