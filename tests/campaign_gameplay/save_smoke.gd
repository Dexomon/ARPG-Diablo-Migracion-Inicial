extends SceneTree
## Real checkpoints; never use an actual player directory.
const Store = preload("res://scripts/character/profile_store.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
var checks := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	checks+=1
	if ok: print("PASS: ",label)
	else:
		failures+=1
		push_error("FAIL: "+label)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var isolation := OS.get_environment("XDG_DATA_HOME")
	if OS.get_name() != "Linux" or not isolation.get_file().begins_with("edran-campaign-save-") or not "--isolated-campaign-save" in OS.get_cmdline_user_args() or DirAccess.dir_exists_absolute(Store.new().directory):
		push_error("Use XDG_DATA_HOME=edran-campaign-save-<unique> y --isolated-campaign-save.")
		quit(2); return
	var packed := load("res://scenes/refuge_start.tscn") as PackedScene
	var arena = packed.instantiate()
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	verify(arena._save_allowed and arena.in_refuge and arena.campaign != null,"perfil nuevo en modo guardado real")
	arena.player.progression.grant("campaign-save-fixture",1200)
	var xp: float = arena.player.progression.snapshot().totalXp
	verify(arena.save_character(),"checkpoint inicial v4")
	var slot: int = arena._profile_slot
	var old_bytes := FileAccess.get_file_as_bytes(arena.profile_store._path(slot))
	arena.player.global_position=arena.RefugeView.LOCATIONS.i0+Vector3(0,.1,0)
	await physics_frame
	verify(arena._interact() and arena.campaign._state.completed.has("camp-0-interior-0"),"entrada real acredita interior")
	verify(FileAccess.get_file_as_bytes(arena.profile_store._path(slot))==old_bytes,"la escritura conserva checkpoint anterior")
	arena.player.global_position=arena.interior_view.exit_marker.global_position
	await physics_frame
	verify(arena._interact() and arena.in_refuge,"salida respaldada")
	var profile: Dictionary = arena.profile_store.candidates()[0].profile
	verify(profile.schema==Profile.SCHEMA and profile.has("campaign"),"perfil v4 registra campaña")
	verify(arena._pause_context().warning.contains("diario se guardará"),"aviso de guardado")
	var obj: Dictionary = arena.campaign.current()
	verify(arena.campaign.track(obj.id,arena.campaign._state.revision),"seguimiento antes del checkpoint")
	verify(arena.save_character(),"checkpoint de seguimiento")
	var expected: Dictionary = arena.campaign.export_checkpoint()
	var old_id: String = expected.state.receipts[0].id
	var valid: Dictionary = arena.profile_store.candidates()[0].profile
	# v1–v3 have no campaign information: do not invent historical receipts.
	for schema in [Profile.LEGACY_SCHEMA,Profile.ATLAS_SCHEMA,Profile.SKILLS_SCHEMA]:
		var legacy: Dictionary = valid.duplicate(true)
		legacy.schema = schema
		legacy.erase("campaign")
		if schema == Profile.LEGACY_SCHEMA: legacy.erase("passiveAtlas")
		if schema != Profile.SKILLS_SCHEMA: legacy.erase("skillLoadout")
		var migrated: Dictionary = Profile.reconstruct(legacy,arena.loot_bridge,arena.equipment_stats,"migration",arena.selected_class)
		verify(not migrated.is_empty(),"lectura "+schema)
		if not migrated.is_empty():
			verify(migrated.campaign._state.receipts.is_empty() and migrated.progression.snapshot().totalXp==xp and migrated.inventory.equipment()==arena.inventory.equipment() and migrated.workshop.snapshot()==arena.workshop.snapshot(),"migración sin inventar campaña ni perder economía "+schema)
	var corrupt := valid.duplicate(true)
	corrupt.campaign.ledger[old_id].zoneId = "f0"
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"recibo con zona alterada rechazado")
	corrupt = valid.duplicate(true)
	corrupt.campaign.state.characterId = "class-99"
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"perfil ajeno rechazado")
	corrupt = valid.duplicate(true)
	corrupt.campaign.state.revision += 1
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"revisión alterada rechazada")
	corrupt = valid.duplicate(true)
	corrupt.campaign.state.receipts[0].count = 1.5
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"conteo fraccionario rechazado")
	corrupt = valid.duplicate(true)
	corrupt.erase("campaign")
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"v4 incompleto rechazado")
	corrupt = valid.duplicate(true)
	corrupt.campaign.tracked = "camp-0-report"
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"seguimiento bloqueado rechazado")
	corrupt = valid.duplicate(true)
	corrupt.campaign.ledger["extra"] = corrupt.campaign.ledger[old_id].duplicate(true)
	verify(Profile.reconstruct(corrupt,arena.loot_bridge,arena.equipment_stats,"bad",arena.selected_class).is_empty(),"evidencia sobrante rechazada")
	var good_slot: int = arena._profile_slot
	var good_bytes := FileAccess.get_file_as_bytes(arena.profile_store._path(good_slot))
	verify(arena.profile_store.save(corrupt,good_slot),"fixture semánticamente inválido con checksum válido")
	verify(FileAccess.get_file_as_bytes(arena.profile_store._path(good_slot))==good_bytes,"fixture conserva slot válido")
	root.remove_child(arena)
	arena.queue_free()
	await process_frame
	arena=packed.instantiate()
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	verify(arena.player.progression.snapshot().totalXp==xp and arena.in_refuge,"recarga conserva personaje y XP")
	verify(arena.campaign.export_checkpoint()==expected,"diario, ledger y seguimiento recargados exactamente")
	verify(arena._profile_slot==good_slot,"fallback semántico al último checkpoint válido")
	verify(not arena.campaign.record("discover","i1","i1",old_id),"recibo anterior no reutilizable")
	verify(arena.save_character() and FileAccess.get_file_as_bytes(arena.profile_store._path(good_slot))==good_bytes,"reparación del slot corrupto conserva respaldo")
	arena.player.global_position=arena.RefugeView.LOCATIONS.i1+Vector3(0,.1,0)
	await physics_frame
	verify(arena._interact() and arena.campaign._state.completed.has("camp-0-interior-1"),"continúa objetivo real después de recargar")
	print("CAMPAIGN_SAVE: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
