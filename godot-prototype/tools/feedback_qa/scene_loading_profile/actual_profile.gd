extends SceneTree
const Profile=preload("res://scripts/presentation_v2/scene_loading_profile/scene_profiler.gd")
var failures:=0
func _initialize()->void:call_deferred("_run")
func _run()->void:
	if "--no-save" not in OS.get_cmdline_user_args():
		push_error("Requires --no-save")
		quit(2)
		return
	if not ResourceLoader.exists("res://tools/world_v2/combat_preview.tscn"):
		push_error("Full game project required")
		quit(3)
		return
	var repeats:=2
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--repeats=") and arg.trim_prefix("--repeats=").is_valid_int():
			repeats=clampi(int(arg.trim_prefix("--repeats=")),1,4)
	var profile:=Profile.new()
	for act in range(5):
		for repeat in repeats:
			var zone:="f%d"%act
			profile.start({"zone":zone,"seed":42,"repeat":repeat,"mode":"actual-combat-preview","difficulty":0},OS.get_cmdline_user_args())
			var scene:Variant=profile.measure("resource_load",func():return ResourceLoader.load("res://tools/world_v2/combat_preview.tscn","PackedScene",ResourceLoader.CACHE_MODE_REUSE))
			if not scene is PackedScene:
				failures+=1
				profile.finish({},{"error":"not packed scene"})
				continue
			var game=profile.measure("instantiate",func():return scene.instantiate())
			game.checkpoint_directory="user://edran-v2-checkpoint-test-"+Crypto.new().generate_random_bytes(8).hex_encode()
			profile.measure("attach_ready",func():root.add_child(game))
			await process_frame
			var selected:=-1
			for i in game._regions.size():
				if game._regions[i].id==zone:selected=i;break
			var loaded:=false
			if selected>=0:
				game._choice.select(selected)
				game._seed.value=42
				game._class_choice.select(0)
				game._reward_mode.button_pressed=false
				game._skill_mode.button_pressed=false
				loaded=profile.measure("region_load",func():
					game._load_region()
					return is_instance_valid(game._view) and is_instance_valid(game._population) and is_instance_valid(game._journey) and game._journey.current()==zone)
			var extra:={"loaded":loaded,"firstActionAccepted":false,"actionAttempted":false}
			var counts:={}
			if loaded:
				var member:Dictionary={}
				var members:Array=game._view.projection_snapshot().members
				if not members.is_empty():member=members[0]
				if not member.is_empty():
					game._actor.global_position=game._view.position_for(member)
					var activated:Variant=profile.measure("activate",func():
						for i in 3:game._population.tick()
						return is_instance_valid(game._population._live.get(member.id)))
					extra.activated=activated
					if activated==true:
						extra.actionAttempted=true
						# Existing legacy attack. Rejected actions stay explicit.
						extra.firstActionAccepted=profile.measure("first_action",func():return game._actor.try_skill(game._actor.skill_ids[0]))
				extra.population=game._population.inspection()
				extra.view=game._view.inspection()
				extra.scenery=game._view.scenery_inspection()
				counts=Profile.census(game)
			else:failures+=1
			profile.measure("teardown",func():game.queue_free())
			await process_frame
			await process_frame
			profile.finish(counts,extra)
			print("D172_ZONE ",zone," repeat=",repeat," loaded=",loaded," action=",extra.firstActionAccepted)
	print("D172_ACTUAL ",JSON.stringify(profile.report()))
	quit(1 if failures else 0)
