extends SceneTree
const Audio=preload("res://scripts/audio_feedback/combat_audio.gd")
const Ambient=preload("res://scripts/ambient_audio/ambient_director.gd")
const Vfx=preload("res://scripts/combat_feedback_view/feedback_view.gd")
const Metrics=preload("res://scripts/feedback_qa/metrics.gd")
const Report=preload("res://scripts/feedback_qa/report.gd")
const Scenario=preload("res://scripts/feedback_qa/scenarios.gd")
const COLORS={"forest":Color(.12,.22,.14),"ash":Color(.27,.19,.12),"frost":Color(.23,.31,.39),"citadel":Color(.21,.21,.24),"abyss":Color(.22,.10,.16)}
const VFX_MAP={"melee":"melee","projectile":"projectile","impact":"impact","fire":"element","ice":"element","critical":"critical","dodge":"dash","boss_warning":"boss_warning"}
func _initialize()->void: call_deferred("run")
func _fixture(count:int)->Dictionary:
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,15,13)
	camera.look_at(Vector3.ZERO)
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-55,-35,0)
	var plane:=PlaneMesh.new()
	plane.size=Vector2(24,20)
	var ground:=MeshInstance3D.new()
	ground.mesh=plane
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=COLORS.forest
	ground.material_override=mat
	stage.add_child(ground)
	var actors:Array[Node3D]=[]
	var mesh:=CapsuleMesh.new()
	mesh.radius=.28
	mesh.height=1.2
	for i in range(count):
		var mob:=MeshInstance3D.new()
		mob.name="SyntheticActor%d"%i
		mob.mesh=mesh
		mob.position=Vector3((i%10-4.5)*1.5,.6,(int(i/10.0)-4.5)*1.5)
		stage.add_child(mob)
		actors.append(mob)
	var audio:=Audio.new()
	var ambient:=Ambient.new()
	var vfx:=Vfx.new()
	stage.add_child(audio)
	stage.add_child(ambient)
	stage.add_child(vfx)
	return {"stage":stage,"camera":camera,"material":mat,"actors":actors,"audio":audio,"ambient":ambient,"vfx":vfx}
func run()->void:
	var meta:=Report.metadata()
	var headless:bool=meta.headless
	var results:Array=[]
	for count in Scenario.LEVELS:
		var collection:=Metrics.new()
		var before:=Metrics.capture(0,0,{}, {},headless)
		var start:=Time.get_ticks_usec()
		var f:=_fixture(count)
		await process_frame
		var load_ms:=float(Time.get_ticks_usec()-start)/1000.0
		var frames:=Scenario.make(count,Scenario.SEED,Scenario.WARMUP+Scenario.STEPS)
		var previous:=Time.get_ticks_usec()
		var previous_zone:=""
		var workload:=PackedStringArray()
		var caps_ok:=true
		for row in frames:
			await process_frame
			var now_real:=Time.get_ticks_usec()
			var frame_ms:=float(now_real-previous)/1000.0
			previous=now_real
			var now:int=row.step*Scenario.STEP_MS
			var work_start:=Time.get_ticks_usec()
			f.audio.advance(now)
			f.ambient.advance(now)
			f.vfx.advance(now)
			if row.zoneId!=previous_zone:
				f.material.albedo_color=COLORS[row.biome]
				f.ambient.set_context({"zoneId":row.zoneId,"biome":row.biome,"mode":"boss" if row.zoneId=="c4" else "combat","paused":false,"nowMs":now})
				previous_zone=row.zoneId
			for i in range(f.actors.size()):
				f.actors[i].position.y=.6+sin(now*.002+i)*.12
			f.camera.position.x=sin(now*.001)*3
			f.camera.look_at(Vector3.ZERO)
			var id:="qa/%d/%d"%[count,row.step]
			f.audio.consume({"id":id,"kind":row.kind,"nowMs":now,"position":row.position})
			f.vfx.consume({"id":id,"kind":VFX_MAP[row.kind],"nowMs":now,"position":row.position,"direction":Vector3.BACK,"durationMs":350,"element":row.kind if row.kind in ["fire","ice"] else "physical"})
			var audio:Dictionary=f.audio.inspection()
			var vfx:Dictionary=f.vfx.inspection()
			var ambient:Dictionary=f.ambient.inspection()
			caps_ok=caps_ok and audio.voices<=16 and vfx.active<=24 and vfx.pooledNodes==96 and ambient.players==4
			var work_ms:=float(Time.get_ticks_usec()-work_start)/1000.0
			if row.step>=Scenario.WARMUP:
				collection.record(Metrics.capture(frame_ms,work_ms,audio,vfx,headless,ambient))
				workload.append(row.zoneId+"/"+row.kind+"/"+str(row.actor))
		var cleanup_start:=Time.get_ticks_usec()
		f.audio.clear()
		f.ambient.clear()
		f.vfx.clear()
		var cleared:bool=f.audio.inspection().voices==0 and f.vfx.inspection().active==0 and f.ambient.inspection().target.music==""
		f.stage.queue_free()
		f.clear()
		await process_frame
		await create_timer(.15).timeout
		var cleanup_ms:=float(Time.get_ticks_usec()-cleanup_start)/1000.0
		var after:=Metrics.capture(0,0,{}, {},headless)
		var summary:=collection.summary()
		var result:={"actorCount":count,"synthetic":true,"seed":Scenario.SEED,"warmupSteps":Scenario.WARMUP,"simStepMs":Scenario.STEP_MS,"fixtureZones":Scenario.ZONES,"workloadHash":"\n".join(workload).sha256_text(),"loadMs":load_ms,"cleanupMs":cleanup_ms,"cleanupWaitMs":150,"capsOk":caps_ok,"cleared":cleared,"before":before,"after":after,"summary":summary,"samples":collection.rows()}
		results.append(result)
		print("QA ",count," synthetic actors | frames ",summary.samples," | frame ms ",summary.frameMs," | work ms ",summary.workMs," | caps ",caps_ok," | clear ",cleared)
		if not caps_ok or not cleared or summary.samples!=Scenario.STEPS:
			quit(1)
			return
	var success:=Report.export_reports("edran-feedback-benchmark",meta,results)
	print("QA export ",success," ",ProjectSettings.globalize_path("user://feedback_qa"))
	print("QA meta ",meta)
	quit(0 if success else 1)
