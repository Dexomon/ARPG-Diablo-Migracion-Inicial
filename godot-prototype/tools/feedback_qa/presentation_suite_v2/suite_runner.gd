extends Node3D
## Standalone QA, no runtime actors, transactions, saves, workflows or actual input.
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Creatures=preload("res://scripts/encounter_core/creature_catalog.gd")
const RigView=preload("res://scripts/presentation_v2/rig_extension/rig_extension_view.gd")
const Outline=preload("res://scripts/presentation_v2/target_readability/outline_preview.gd")
const LODPlanner=preload("res://scripts/presentation_v2/creature_lod_bridge/lod_planner.gd")
const LODPreview=preload("res://scripts/presentation_v2/creature_lod_bridge/lod_preview.gd")
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const AccessibleLocal=preload("res://scripts/presentation_v2/accessibility_bridge/accessible_local_feedback.gd")
const Audio=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd")
const Metrics=preload("res://scripts/feedback_qa/metrics.gd")
const Stress=preload("res://scripts/presentation_v2/pickup_stress/stress_case.gd")
const MATRIX="res://tools/feedback_qa/presentation_suite_v2/matrix.json"
var failures:Array[String]=[]
var checks:=0
var _matrix:Dictionary={}
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures.append(label)
		push_error("PRESENTATION_QA "+label)
func _meshes(node:Node,result:Array[MeshInstance3D])->void:
	if node is MeshInstance3D and node.mesh!=null: result.append(node)
	for child in node.get_children(): _meshes(child,result)
func _outline_cycle(controller:Outline,target:Node3D,label:String)->void:
	var meshes:Array[MeshInstance3D]=[]
	_meshes(target,meshes)
	check(not meshes.is_empty(),label+" meshes")
	if meshes.is_empty(): return
	var previous:=StandardMaterial3D.new()
	meshes[0].material_overlay=previous
	check(controller.set_target(target),label+" set outline")
	check(controller.inspection().ownedMeshes>0,label+" overlay installed")
	# Verify replacement by another owner is never clobbered.
	var replacement:=StandardMaterial3D.new()
	meshes[0].material_overlay=replacement
	controller.refresh()
	controller.clear()
	check(meshes[0].material_overlay==replacement,label+" third party overlay")
	meshes[0].material_overlay=previous
	check(controller.set_target(target),label+" second outline")
	controller.clear()
	check(meshes[0].material_overlay==previous,label+" restore")
	meshes[0].material_overlay=null
	check(controller.inspection().ownedMeshes==0,label+" clean")
func _stage()->Node3D:
	var stage:=Node3D.new()
	add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,32,32)
	camera.look_at(Vector3.ZERO)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=48
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-55,-30,0)
	return stage
func run_suite(full:bool=false)->Dictionary:
	failures.clear()
	checks=0
	var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(MATRIX))
	if not parsed is Dictionary or parsed.get("schema")!="edran-presentation-qa-suite-1": return {"valid":false,"failures":["matrix missing"],"checks":0}
	_matrix=parsed
	check(_matrix.classes.size()==7 and _matrix.families.size()==22 and _matrix.bosses.size()==5,"matrix coverage")
	var registry:=Registry.new()
	var expected:Dictionary={}
	var all_rows:=Creatures.list_creatures()
	for row in all_rows:
		var meta:=registry.lookup(row.id,0)
		check(not meta.is_empty(),"registry "+row.id)
		if not meta.is_empty(): expected[row.id]=meta
	check(expected.size()==79,"79 entries")
	for family in _matrix.families:
		var meta:Dictionary=expected.get(_matrix.families[family],{})
		check(meta.get("family")==family and not meta.get("boss",true),"family "+family)
	for id in _matrix.bosses: check(expected.get(id,{}).get("boss",false),"guardian "+id)
	var stage:=_stage()
	var outline:=Outline.new()
	stage.add_child(outline)
	check(outline.configure(stage),"outline scope")
	var shader_text:=FileAccess.get_file_as_string("res://scripts/presentation_v2/target_readability/outline_world.gdshader")
	check(shader_text.contains("cull_front") and not shader_text.contains("depth_test_disabled"),"shader depth-test source")
	# This structural test is not a pixel/occlusion test; render review remains separate.
	var rig_reports:Array=[]
	for cls in _matrix.classes:
		for lod in [0,1]:
			var view:=RigView.new()
			stage.add_child(view)
			var dto:={"profileId":"qa/"+cls+"/"+str(lod),"revision":0,"classId":cls,"equipment":{"arma":{"baseId":_matrix.classes[cls],"rarity":"épico"}},"reducedMotion":false}
			for slot in RigView.SLOTS: dto.equipment[slot]={"baseId":slot,"rarity":"legendario"}
			var configured:=view.configure(dto,lod)
			check(configured,"rig configure "+cls)
			var report:=view.inspection()
			rig_reports.append(report)
			check(report.mode=="skin_candidate","rig imported "+cls+"/"+str(lod))
			if configured:
				for clip in RigView.CLIPS:
					check(view.play_clip(clip),"rig clip "+cls+"/"+clip)
					await get_tree().process_frame
				_outline_cycle(outline,view,"rig "+cls)
			view.clear()
			check(view.get_child_count()==0,"rig clear "+cls)
			view.free()
	var creature_reports:Array=[]
	var ids:Array=_matrix.families.values()+_matrix.bosses
	for id in ids:
		for lod in [0,1]:
			var preview:=registry.build_preview(id,lod)
			check(preview!=null,"creature preview "+id)
			if preview==null: continue
			stage.add_child(preview)
			var actual:Dictionary=preview.get_meta("presentation",{})
			var fallback:bool=preview.get_meta("fallback",true)
			creature_reports.append({"id":id,"lod":lod,"actual":actual.get("actualLod",-1),"model":actual.get("modelKey",""),"fallback":fallback})
			check(not fallback and actual.get("creatureId")==id,"creature imported "+id)
			var advertised:Dictionary=registry.lookup(id,lod)
			# Verify advertised clips; not all legacy resources promise all four clips.
			for clip in advertised.get("clips",[]):
				if clip in Registry.CLIPS: check(Registry.play_preview(preview,clip),"creature clip "+id+"/"+clip)
			_outline_cycle(outline,preview,"creature "+id)
			preview.free()
	var fallback_view:=registry.build_preview(ids[0],0,func(_path:String)->bool: return false)
	check(fallback_view!=null,"explicit fallback")
	if fallback_view!=null:
		stage.add_child(fallback_view)
		check(fallback_view.get_meta("fallback",false),"fallback flag")
		_outline_cycle(outline,fallback_view,"fallback")
		fallback_view.free()
	outline.clear()
	var access:=Access.new()
	var feedback:=AccessibleLocal.new()
	var audio:=Audio.new()
	audio.simulate_playback=true
	stage.add_child(feedback)
	stage.add_child(audio)
	feedback.set_process(false)
	for preset in Access.PRESETS:
		check(access.preset(preset),"preset "+preset)
		var patch:=access.patches()
		check(feedback.configure_accessibility(patch.local),"local settings")
		check(audio.configure(patch.audio),"audio settings")
		check(patch.skillEffects.maxWarnings==8,"warning cap")
		for i in range(32):
			feedback.damage_number(i+1,Color.WHITE,1.0)
			feedback.flash(Color.GOLD,1.0)
			audio.consume({"id":"qa/"+preset+"/"+str(i),"kind":"impact","nowMs":i*50,"position":Vector3.ZERO})
		var status:=feedback.inspection()
		check(status.active.size()<=8 and status.nodes==16,"local pool")
		check(audio.inspection().voices<=patch.audio.maxVoices,"voice cap")
		if patch.local.reducedMotion:
			for row in status.active: check(row.kind=="text","reduced motion rings")
		feedback.advance_delta(2.0)
		check(feedback.inspection().active.is_empty(),"local expiration")
		feedback.clear()
		audio.clear()
		check(audio.inspection().voices==0 and audio.get_child_count()==32,"audio cleanup")
	stage.free()
	await get_tree().process_frame
	check(not is_instance_valid(stage),"static stage cleanup")
	var perf:Array=[]
	var populations:Array=_matrix.populations
	var stress:=Stress.new()
	add_child(stress)
	for index in range(populations.size()):
		var count:=int(populations[index])
		var lod_result:Dictionary=await _lod_case(ids,count,120 if full else 12)
		perf.append(lod_result)
		var stress_result:Dictionary=await stress.run_case(int(_matrix.pickups[index]),count,true,120 if full else 12)
		perf.append(stress_result)
		check(stress_result.get("valid",false),"pickup stress "+str(count))
	stress.free()
	await get_tree().process_frame
	check(not is_instance_valid(stress),"stress runner cleanup")
	return {"valid":failures.is_empty(),"checks":checks,"failures":failures.duplicate(),"rigs":rig_reports,"creatures":creature_reports,"scenarios":perf,"headless":DisplayServer.get_name()=="headless","occlusion":"manual render validation required; source depth test + overlay lifecycle checked"}
func _lod_case(ids:Array,count:int,frames:int)->Dictionary:
	var stage:=_stage()
	var planner:=LODPlanner.new()
	var views:Dictionary={}
	var rows:Array=[]
	var collector:=Metrics.new()
	var headless:=DisplayServer.get_name()=="headless"
	var before:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	for i in range(count):
		var id:="qa/creature/"+str(i)
		var view:=LODPreview.new()
		stage.add_child(view)
		view.position=Vector3(float(i%16)*2-15,0,float(floori(float(i)/16))*2-15)
		views[id]=view
		rows.append({"id":id,"creatureId":ids[i%ids.size()],"distance":view.position.length(),"semantic":"idle","focused":i==0})
	var previous:=Time.get_ticks_usec()
	var report:Dictionary={}
	var last:Dictionary={}
	var changes:=0
	var action_lod:Dictionary={}
	for frame in range(frames+15):
		await get_tree().process_frame
		var start:=Time.get_ticks_usec()
		var frame_ms:=float(start-previous)/1000.0
		previous=start
		if frame%6==0:
			for i in range(rows.size()):
				var row:Dictionary=rows[i]
				var view:LODPreview=views[row.id]
				row.distance=view.position.distance_to(Vector3(sin(frame*.05)*12,0,0))
				row.semantic="attack" if frame>=6 and frame<18 and i%7==0 else "idle"
			report=planner.plan(rows,"standard")
			check(not report.is_empty(),"LOD report "+str(count))
			if not report.is_empty():
				check(report.entries.size()==count and report.swaps<=8,"LOD caps")
				changes+=report.swaps
				var seen:Dictionary={}
				for entry in report.entries:
					check(not seen.has(entry.id),"unique view id")
					seen[entry.id]=true
					check(not entry.requiredAnimation or entry.animateLocomotion,"required animation")
					if entry.semantic=="attack" and last.has(entry.id): check(entry.lod==last[entry.id],"action LOD retained")
					last[entry.id]=entry.lod
					var view:LODPreview=views[entry.id]
					check(view.apply(entry),"LOD apply")
					var r:=view.inspection()
					check(r.creatureId==entry.creatureId and r.presentation.get("creatureId")==entry.creatureId,"LOD identity")
		var work_ms:=float(Time.get_ticks_usec()-start)/1000.0
		if frame>=15: check(collector.record(Metrics.capture(frame_ms,work_ms,{}, {},headless)),"sample")
	var after_load:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	views.clear()
	stage.free()
	planner.clear()
	await get_tree().process_frame
	var after_cleanup:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	check(not is_instance_valid(stage),"LOD stage cleanup "+str(count))
	return {"actorCount":count,"kind":"dynamic_lod","samples":collector.rows(),"summary":collector.summary(),"swaps":changes,"nodesBefore":before,"nodesLoaded":after_load,"nodesAfter":after_cleanup,"cleared":not is_instance_valid(stage),"lastPlan":report}
