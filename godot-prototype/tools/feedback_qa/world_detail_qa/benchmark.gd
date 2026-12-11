extends SceneTree
## Candidate benchmark. Equal logical workload; no live combat/AI and no claimed pixel occlusion equality.
const Metrics=preload("res://scripts/feedback_qa/metrics.gd")
const Report=preload("res://scripts/feedback_qa/report.gd")
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Dress=preload("res://scripts/presentation_v2/environment_dressing/dressing.gd")
const Light=preload("res://scripts/presentation_v2/biome_lighting/lighting.gd")
const Dungeon=preload("res://scripts/presentation_v2/dungeon_art_variants/dungeon_art.gd")
const Warm=preload("res://scripts/presentation_v2/asset_warmup/warmup.gd")
const ROOT="res://assets/edran_world_detail_qa_v2/"
func _initialize()->void:
	call_deferred("_run")
func _counts(node:Node)->Dictionary:
	var d:={"meshNodes":int(node is MeshInstance3D),"batches":int(node is MultiMeshInstance3D),"instances":0,"animations":int(node is AnimationPlayer)}
	if node is MultiMeshInstance3D and node.multimesh!=null: d.instances=node.multimesh.instance_count
	for child in node.get_children():
		var sub:=_counts(child)
		for k in d: d[k]+=sub[k]
	return d
func _cell_positions(layout:Dictionary,occupied:Array,count:int)->Array[Vector3]:
	var out:Array[Vector3]=[]
	var w:=int(layout.width)
	var h:=int(layout.height)
	var t:=float(layout.tileSize)
	for y in range(1,h-1):
		for x in range(1,w-1):
			if int(layout.tiles[y][x])!=0 or y*w+x in occupied: continue
			out.append(Vector3(float(layout.origin.x)+(x+.5)*t,0,float(layout.origin.z)+(y+.5)*t))
			if out.size()>=count: return out
	return out
func _run()->void:
	var m:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	var layout:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(m.fixture))
	var samples:=int(m.samples) if "--full" in OS.get_cmdline_user_args() else int(m.smokeSamples)
	var meta:=Report.metadata()
	var results:Array=[]
	var valid:=true
	for count in m.counts:
		var paired:Dictionary={}
		for lod in [0,1]:
			var report:Dictionary=await _case(m,layout,int(count),lod,samples,meta.headless)
			results.append(report)
			if not report.get("valid",false): valid=false
			if lod==0: paired=report
			else:
				var equivalent:bool=paired.get("signature")!=null and paired.signature==report.get("signature") and paired.get("visibleCenters")==report.get("visibleCenters") and paired.get("animated")==report.get("animated")
				report["pairedEquivalent"]=equivalent
				valid=valid and equivalent
			print("WORLD_DETAIL ",count," LOD",lod," valid=",report.get("valid",false))
	meta["scope"]="isolated candidate presentation; paired logical counts, positions, same camera/light/quality; frustum centers only; no live AI, collision or actual GPU timing"
	var exported:=false
	if results.all(func(r): return not r.get("samples",[]).is_empty()):
		exported=Report.export_reports("edran-world-detail-v2",meta,results)
	# Report CSV format is generic: per-scenario LOD and process monitor are in JSON.
	print("WORLD_DETAIL_QA valid=",valid," exported=",exported)
	quit(0 if valid and exported else 1)
func _case(m:Dictionary,layout:Dictionary,count:int,lod:int,samples:int,headless:bool)->Dictionary:
	var registry:=Registry.new()
	var dress:=Dress.new()
	var lighting:=Light.new()
	var dungeon:=Dungeon.new()
	var warm:=Warm.new()
	var p:=dress.plan(layout,[],"standard")
	if p.is_empty(): return {"valid":false,"reason":"dress_plan","actorCount":count,"lod":lod,"samples":[]}
	var positions:=_cell_positions(layout,p.occupiedCells,count)
	if positions.size()!=count: return {"valid":false,"reason":"floor_count","actorCount":count,"lod":lod,"samples":[]}
	var roster:Array=[]
	for id in m.ids:
		roster.append({"creatureId":id,"lod":0})
		roster.append({"creatureId":id,"lod":1})
	var request:={"confirmed":true,"visitId":"qa","biome":"forest","profile":"high","environment":"open","actors":roster}
	if not warm.begin(request,true): return {"valid":false,"reason":"warmup_plan","actorCount":count,"lod":lod,"samples":[]}
	while warm.inspection().pending>0: warm.step("qa",true)
	var warm_report:=warm.inspection()
	var before:=Metrics.capture(0,0,{}, {},headless)
	var start:=Time.get_ticks_usec()
	var stage:=Node3D.new()
	root.add_child(stage)
	var env:=WorldEnvironment.new()
	env.environment=lighting.environment("forest","clear","standard")
	stage.add_child(env)
	var lights:=lighting.build_lights("forest","clear","standard")
	if lights==null:
		stage.free()
		return {"valid":false,"reason":"lighting","actorCount":count,"lod":lod,"samples":[]}
	stage.add_child(lights)
	var center:=Vector3(float(layout.origin.x)+float(layout.width)*float(layout.tileSize)*.5,0,float(layout.origin.z)+float(layout.height)*float(layout.tileSize)*.5)
	var extent:=maxf(float(layout.width),float(layout.height))*float(layout.tileSize)
	var cam:=Camera3D.new()
	stage.add_child(cam)
	cam.position=center+Vector3(0,extent,extent*.65)
	cam.look_at(center)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=extent*1.8
	cam.far=extent*4
	cam.current=true
	var ground:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(float(layout.width),float(layout.height))*float(layout.tileSize)
	ground.mesh=plane
	ground.position=center
	ground.material_override=lighting.terrain("forest","ground","standard").get("material")
	stage.add_child(ground)
	var deco:=dress.build(layout,[],"standard",lod)
	var mounts:Array=[]
	for i in range(6):
		var x:=center.x+(i-2.5)*5
		var z:=center.z-extent*.45
		mounts.append({"id":"fixture/"+str(i),"kind":Dungeon.KINDS[i],"position":Vector3(x,0,z),"quarterTurns":0,"mount":Rect2(x-2,z-2,4,4),"confirmed":true})
	var cladding:=dungeon.build(m.dungeonKit,mounts,[],"standard",lod)
	if deco==null or cladding==null:
		if deco!=null: deco.free()
		if cladding!=null: cladding.free()
		stage.free()
		return {"valid":false,"reason":"decor_build","actorCount":count,"lod":lod,"samples":[]}
	stage.add_child(deco)
	stage.add_child(cladding)
	var actors:Array[Node3D]=[]
	var fallback:=0
	var animated:=0
	var signature:Array=[]
	for i in range(count):
		var id:String=m.ids[i%m.ids.size()]
		var n:=registry.build_preview(id,lod)
		if n==null: continue
		stage.add_child(n)
		n.position=positions[i]
		actors.append(n)
		signature.append([id,n.position.x,n.position.z])
		if n.get_meta("fallback",true): fallback+=1
		if Registry.play_preview(n,"idle"): animated+=1
	await process_frame
	var centers:=0
	for n in actors:
		if cam.is_position_in_frustum(n.global_position): centers+=1
	var appearance:=float(Time.get_ticks_usec()-start)/1000
	var collect:=Metrics.new()
	var process_ms:Array=[]
	var prev:=Time.get_ticks_usec()
	for frame in range(int(m.warmFrames)+samples):
		await process_frame
		var now:=Time.get_ticks_usec()
		var work_start:=now
		for i in range(actors.size()):
			actors[i].rotation.y=sin(frame*.025+i*.1)*.12
		var work_ms:=float(Time.get_ticks_usec()-work_start)/1000
		if frame>=int(m.warmFrames):
			collect.record(Metrics.capture(float(now-prev)/1000,work_ms,{}, {},headless))
			process_ms.append(float(Performance.get_monitor(Performance.TIME_PROCESS))*1000)
		prev=now
	var decor_report:Dictionary=deco.get_meta("report")
	var dungeon_report:Dictionary=cladding.get_meta("report")
	var counts:=_counts(stage)
	var actual:=actors.size()
	var signature_id:=JSON.stringify([signature,p.placements.map(func(r):return [r.id,r.kitId,r.cell]),mounts.map(func(r):return r.id)])
	actors.clear()
	stage.free()
	await process_frame
	dress.clear()
	dungeon.clear()
	lighting.clear()
	warm.clear()
	await process_frame
	return {"actorCount":count,"lod":lod,"signature":signature_id,"visibleCenters":centers,"animated":animated,"fallbacks":fallback,"actualCount":actual,"sceneCounts":counts,"dressingCount":decor_report.placements,"dungeonMountCount":dungeon_report.accepted.size(),"appearanceMs":appearance,"warmup":warm_report,"before":before,"after":Metrics.capture(0,0,{}, {},headless),"processMs":{"median":Metrics.percentile(process_ms,.5),"p95":Metrics.percentile(process_ms,.95),"p99":Metrics.percentile(process_ms,.99)},"gpuTimeMs":null,"summary":collect.summary(),"samples":collect.rows(),"valid":actual==count and centers==count and collect.rows().size()==samples and decor_report.placements==p.placements.size() and dungeon_report.accepted.size()==6}
