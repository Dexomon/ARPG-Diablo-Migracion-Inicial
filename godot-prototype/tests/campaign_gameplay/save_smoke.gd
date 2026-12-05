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
	verify(arena.save_character(),"checkpoint inicial v3")
	var slot: int = arena._profile_slot
	var old_bytes := FileAccess.get_file_as_bytes(arena.profile_store._path(slot))
	arena.player.global_position=arena.RefugeView.LOCATIONS.i0+Vector3(0,.1,0)
	await physics_frame
	verify(arena._interact() and arena.campaign._state.completed.has("camp-0-interior-0"),"entrada guardada sin modificar esquema")
	verify(FileAccess.get_file_as_bytes(arena.profile_store._path(slot))==old_bytes,"la escritura conserva checkpoint anterior")
	arena.player.global_position=arena.interior_view.exit_marker.global_position
	await physics_frame
	verify(arena._interact() and arena.in_refuge,"salida respaldada")
	var profile: Dictionary = arena.profile_store.candidates()[0].profile
	verify(profile.schema==Profile.SCHEMA and not profile.has("campaign"),"perfil v3 intacto; diario explícitamente transitorio")
	verify(arena._pause_context().warning.contains("sólo dura esta sesión"),"aviso antes de salir")
	root.remove_child(arena)
	arena.queue_free()
	await process_frame
	arena=packed.instantiate()
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	verify(arena.player.progression.snapshot().totalXp==xp and arena.in_refuge,"recarga conserva personaje y XP")
	verify(arena.campaign._state.completed==["camp-0-arrival"],"diario se reinicia de forma prevista; no inventa recibos")
	print("CAMPAIGN_SAVE: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
