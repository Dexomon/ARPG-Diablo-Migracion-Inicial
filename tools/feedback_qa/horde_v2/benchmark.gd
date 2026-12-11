extends SceneTree
## QA-only: real presentation previews, NOT actors/AI/physics/combat; synthetic logical counters.
const Creatures = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Metrics = preload("res://scripts/feedback_qa/metrics.gd")
const Report = preload("res://scripts/feedback_qa/report.gd")
const Probe = preload("res://scripts/presentation_v2/services/population_probe.gd")
const Kit = preload("res://scripts/presentation_v2/world/act_art_kit.gd")
const Stations = preload("res://scripts/presentation_v2/services/service_station.gd")
const FIXTURE := "res://tests/presentation_v2/services/horde_fixture.json"
func _initialize()->void:
	call_deferred("_run")

func _counts(node: Node) -> Dictionary:
	var out := {"nodes":1,"meshes":int(node is MeshInstance3D),"animations":int(node is AnimationPlayer),"playing":0}
	if node is AnimationPlayer and node.is_playing(): out.playing=1
	for child in node.get_children():
		var sub := _counts(child)
		for key in out: out[key]+=sub[key]
	return out

func _run()->void:
	var file := FileAccess.open(FIXTURE,FileAccess.READ)
	if file==null:
		push_error("Missing fixture")
		quit(1)
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not data is Dictionary or data.get("schema")!="edran-horde-qa-1":
		quit(1)
		return
	var meta := Report.metadata()
	var headless: bool = meta.headless
	var results: Array = []
	var detail_rows: Array = []
	var valid := true
	for row in data.cases:
		var count := int(row.count)
		for lod in [0,1]:
			var registry := Creatures.new()
			var kit := Kit.new()
			var stations := Stations.new()
			var before := Metrics.capture(0,0,{}, {},headless)
			var stage := Node3D.new()
			root.add_child(stage)
			var cam := Camera3D.new()
			stage.add_child(cam)
			cam.position=Vector3(0,34,32)
			cam.look_at(Vector3.ZERO)
			cam.projection=Camera3D.PROJECTION_ORTHOGONAL
			cam.size=44
			cam.current=true
			var sun := DirectionalLight3D.new()
			stage.add_child(sun)
			sun.rotation_degrees=Vector3(-50,-35,0)
			var env := WorldEnvironment.new()
			env.environment=kit.make_environment(0)
			stage.add_child(env)
			var ground := MeshInstance3D.new()
			var plane := PlaneMesh.new()
			plane.size=Vector2(48,48)
			ground.mesh=plane
			stage.add_child(ground)
			for j in range(2):
				var id := "mercader-shop" if j==0 else "herrero-equipment"
				var station := stations.build(id,"forest",lod==1)
				if station!=null:
					station.position=Vector3(-20+j*7,0,-20)
					stage.add_child(station)
			var placements: Array = []
			for j in range(8):
				placements.append({"id":"qa/art/%d"%j,"kitId":"art-v2/forest/vegetation" if j%2==0 else "art-v2/forest/rock",
					"position":Vector3(20,0,-19+j*5)})
			var decor := kit.build_sector(placements,[],lod)
			if decor!=null: stage.add_child(decor)
			else: valid=false
			var actors: Array[Node3D] = []
			var spawn_ms: Array = []
			var fallback := 0
			var animated := 0
			var start := Time.get_ticks_usec()
			for i in range(count):
				var t0 := Time.get_ticks_usec()
				var id: String = data.ids[i % data.ids.size()]
				var node := registry.build_preview(id,lod)
				if node==null:
					valid=false
					continue
				stage.add_child(node)
				node.position=Vector3((i%16-7.5)*2.0,0,(floori(float(i)/16)-7.5)*2.0)
				actors.append(node)
				if node.get_meta("fallback",true): fallback+=1
				if Creatures.play_preview(node,"idle"): animated+=1
				spawn_ms.append(float(Time.get_ticks_usec()-t0)/1000.0)
			await process_frame
			var appearance_ms := float(Time.get_ticks_usec()-start)/1000.0
			var counts := _counts(stage)
			var actual_preview_count := actors.size()
			var collect := Metrics.new()
			var previous := Time.get_ticks_usec()
			for frame in range(int(data.warmup)+int(data.samples)):
				await process_frame
				var now := Time.get_ticks_usec()
				var frame_ms := float(now-previous)/1000.0
				previous=now
				var work := Time.get_ticks_usec()
				for i in range(actors.size()):
					actors[i].rotation.y=sin(float(frame)*0.025+float(i))*0.12
				var work_ms := float(Time.get_ticks_usec()-work)/1000.0
				if frame>=int(data.warmup):
					if not collect.record(Metrics.capture(frame_ms,work_ms,{}, {},headless)): valid=false
			var cleanup := Time.get_ticks_usec()
			actors.clear()
			stage.queue_free()
			await process_frame
			await process_frame
			kit.clear()
			stations.clear()
			var cleared := not is_instance_valid(stage)
			var after := Metrics.capture(0,0,{}, {},headless)
			var pop := []
			for logical in data.logicalCounts:
				pop.append({"synthetic":true,"snapshot":Probe.fixture(int(logical),count,0)})
			var result := {"actorCount":count,"synthetic":true,"lod":lod,"logicalFixtures":pop,"previewCount":actual_preview_count,
				"fallbacks":fallback,"animated":animated,"sceneCounts":counts,"appearanceMs":appearance_ms,
				"spawnMs":{"median":Metrics.percentile(spawn_ms,0.5),"p95":Metrics.percentile(spawn_ms,0.95),"p99":Metrics.percentile(spawn_ms,0.99)},
				"cleanupMs":float(Time.get_ticks_usec()-cleanup)/1000.0,"cleared":cleared,"before":before,"after":after,
				"structuralEstimate":row.lod0 if lod==0 else row.lod1,"summary":collect.summary(),"samples":collect.rows()}
			results.append(result)
			print("HORDE ",count," LOD ",lod," frame ms ",result.summary.frameMs," spawn ",result.spawnMs," counts ",counts)
			valid=valid and cleared and actual_preview_count==count and fallback==0 and animated==count and spawn_ms.size()==count and collect.rows().size()==int(data.samples)
			for i in range(result.samples.size()):
				var sample: Dictionary=result.samples[i]
				detail_rows.append([str(count),str(lod),str(i),str(sample.frameMs),str(sample.workMs),str(sample.memoryBytes),"" if sample.drawCalls==null else str(sample.drawCalls)])
	# Reuse original QA writer for JSON plus a disambiguated CSV (old CSV lacks lod).
	meta["scope"]="isolated presentation previews; no live AI, collision, damage or save"
	var exported := Report.export_reports("edran-horde-v2",meta,results)
	var csv := FileAccess.open("user://feedback_qa/edran-horde-v2-lod.csv",FileAccess.WRITE)
	if csv!=null:
		csv.store_csv_line(PackedStringArray(["previewCount","lod","sample","frameMs","workMs","memoryBytes","drawCalls"]))
		for line in detail_rows: csv.store_csv_line(PackedStringArray(line))
		csv.close()
	print("HORDE_VALID ",valid," export ",exported)
	quit(0 if valid and exported and csv!=null else 1)
