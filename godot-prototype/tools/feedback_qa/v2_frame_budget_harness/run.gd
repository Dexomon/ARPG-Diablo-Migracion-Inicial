extends SceneTree
const Harness=preload("res://scripts/presentation_v2/v2_frame_budget_harness/harness.gd")
const Collector=preload("res://scripts/presentation_v2/frame_pacing_diagnostics/collector.gd")
const SOURCE_PATHS=["res://scripts/world/region_v2_view.gd","res://scripts/world_v2/integration_fixtures/world_fixture.gd","res://scripts/integration/world_v2_population.gd","res://scripts/integration/combat_bridge.gd","res://scripts/player.gd","res://scripts/input_actions.gd"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if "--edran-v2-frame-budget" not in args:print("NOT RUN: opt-in required");quit(2);return
	var scripts:Array=[]
	for path in SOURCE_PATHS:
		if not ResourceLoader.exists(path,"Script"):print("BLOCKED: missing A integration ",path);quit(2);return
		var s=load(path)
		if s==null or not s.can_instantiate():print("BLOCKED: script ",path);quit(2);return
		scripts.append(s)
	scripts[5].configure()
	var synthetic:bool="--synthetic-exact" in args
	var limit:=120 if "--full" in args else 30
	for target in Harness.TARGETS:
		var stage:=Node3D.new();root.add_child(stage)
		var raw:Dictionary=scripts[1].layout("f0",42,1,0)
		var view=scripts[0].new()
		if not view.configure_v2(raw):view.free();stage.free();quit(1);return
		stage.add_child(view)
		var camera:=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=36
		stage.add_child(camera);camera.position=view.arrival_position()+Vector3(0,24,20);camera.look_at(view.arrival_position());camera.current=true
		var light:=DirectionalLight3D.new();light.rotation_degrees=Vector3(-55,-30,0);stage.add_child(light)
		var pop
		if synthetic:
			var mesh:=BoxMesh.new();var mat:=StandardMaterial3D.new()
			var made:=0
			for y in range(raw.height):
				for x in range(raw.width):
					if made>=target:break
					if raw.tiles[y][x]!=0:continue
					var n:=MeshInstance3D.new();n.mesh=mesh;n.material_override=mat;n.position=view.tile_center(Vector2i(x,y));stage.add_child(n);made+=1
				if made>=target:break
			if made!=target:stage.free();quit(1);return
		else:
			var battle=scripts[3].new()
			if not battle.enable():stage.free();quit(2);return
			var player=scripts[4].new();stage.add_child(player);player.set_physics_process(false)
			pop=scripts[2].new()
			if not pop.configure(view,player,battle):pop.free();stage.free();quit(1);return
			view.add_child(pop);pop.set_physics_process(false)
			# Visit canonical pack positions; provider still decides whole-pack activation and dormancy.
			for pack in raw.packs:
				var info:Dictionary=pop.inspection()
				if info.active+info.dormant>=target:break
				if not player.health.alive():break
				player.global_position=view.position_for(pack.members[0])
				pop.tick()
			# Do not force active counts or disable Enemy AI; report observed values.
			camera.position=player.global_position+Vector3(0,24,20);camera.look_at(player.global_position)
		var collector:=Collector.new()
		collector.begin(true,str(target),20,limit)
		var before:Dictionary={"meshCount":target} if synthetic else pop.inspection()
		while collector.active():
			await process_frame
			if not collector.observe():break
		var after:Dictionary={"meshCount":target} if synthetic else pop.inspection()
		var report:=Harness.summarize(target,after,collector.report(),"synthetic_meshes" if synthetic else "real_population")
		if report.is_empty():stage.free();quit(1);return
		report["populationBefore"]=before;report["physicalFixture"]="f0/seed42/level1/difficulty0";report["targetReached"]=synthetic or after.active+after.dormant>=target
		print(JSON.stringify(report))
		stage.free()
		await process_frame
	quit()
