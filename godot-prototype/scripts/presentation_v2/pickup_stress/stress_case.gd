extends Node3D
## Isolated real view workloads; never instantiate actors, pickups or combat authorities.
const Markers=preload("res://scripts/presentation_v2/pickup_stress/stable_marker_pool.gd")
const Original=preload("res://scripts/presentation_v2/loot_services/ground_marker_pool.gd")
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Local=preload("res://scripts/presentation_v2/action_feedback_pool/local_feedback.gd")
const Audio=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd")
const Items=preload("res://scripts/items/catalog.gd")
const Filter=preload("res://scripts/stash_core/filter_rules.gd")
const Metrics=preload("res://scripts/feedback_qa/metrics.gd")
const COUNTS=[10,30,60,120]
const POPULATIONS=[32,64,128,256]
var _valid:=true
func _check(ok:bool)->void:
	if not ok: _valid=false
func run_case(count:int,population:int,stable:bool,frames:int=120)->Dictionary:
	if count not in COUNTS or population not in POPULATIONS or frames<1 or frames>600: return {}
	_valid=true
	var stage:=Node3D.new()
	add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,32,32)
	camera.look_at(Vector3.ZERO)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=48
	camera.current=true
	var sun:=DirectionalLight3D.new()
	stage.add_child(sun)
	sun.rotation_degrees=Vector3(-50,-25,0)
	var markers:Original=Markers.new() if stable else Original.new()
	var local:=Local.new()
	var audio:=Audio.new()
	audio.simulate_playback=true # No repeated audible burst, even in rendered benchmark.
	for n in [markers,local,audio]: stage.add_child(n)
	local.set_process(false)
	_check(markers.configure({"quality":"high","showNames":true}))
	_check(audio.configure({"maxVoices":13}))
	var registry:=Registry.new()
	var ids=["forest-wolf","forest-goblin","forest-archer","forest-treant","forest-spider"]
	var fallbacks:=0
	var actors:=0
	for i in range(population):
		var actor:=registry.build_preview(ids[i%ids.size()],1)
		if actor==null:
			_valid=false
			continue
		stage.add_child(actor)
		actor.position=Vector3((i%16-7.5)*2.0,0,(floori(float(i)/16)-7.5)*2.0)
		if actor.get_meta("fallback",true): fallbacks+=1
		Registry.play_preview(actor,"idle")
		actors+=1
	var rows:Array=[]
	var bases:=Items.ids()
	for i in range(count):
		var base:=Items.base(bases[i%bases.size()])
		rows.append({"id":"qa/item/"+str(i),"baseId":base.id,"slot":base.slot,"rarity":Filter.RARITIES[i%5],"quality":Filter.QUALITIES[i%3],"displayName":"QA "+base.name,"position":Vector3(float(i%12)*5-28,0,float(i/12)*4-18),"state":"focused" if i==0 else "available"})
	var headless:=DisplayServer.get_name()=="headless"
	var collect:=Metrics.new()
	var previous:=Time.get_ticks_usec()
	var frame_count:=frames+15
	var revision:=0
	for frame in range(frame_count):
		await get_tree().process_frame
		var start:=Time.get_ticks_usec()
		var frame_ms:=float(start-previous)/1000.0
		previous=start
		var now:=frame*16
		if frame%6==0:
			revision+=1
			var row:Dictionary=rows[(frame/6)%count]
			if row.id!="qa/item/0": row.state="collected" if row.state=="available" else "available"
			_check(markers.set_snapshot({"visitId":"qa/visit","revision":revision,"viewOrigin":Vector3(sin(frame*.04)*10,0,0),"entries":rows}))
		for j in range(12):
			local.damage_number(1+j,Color.WHITE,1.0)
			local.flash(Color.GOLD,1.0)
			audio.consume({"id":"qa/%d/%d"%[frame,j],"kind":"loot_common" if j%3==0 else "impact","nowMs":now,"position":Vector3.ZERO})
		local.advance_delta(.016)
		_check(audio.advance(now))
		var marker_report:Dictionary=markers.inspection()
		var local_report:=local.inspection()
		var audio_report:=audio.inspection()
		var shown:Dictionary=marker_report.render
		_check(int(shown.get("active",0))<=64 and int(shown.get("active",0))+int(shown.get("omitted",0))+int(shown.get("collected",0))==count)
		_check("qa/item/0" in shown.get("ids",[]))
		_check(local_report.active.size()<=8 and local_report.nodes==16)
		_check(audio_report.voices<=13 and audio.get_child_count()==32)
		if stable: _check(marker_report.sharedMaterials<=7 and marker_report.fingerprints==shown.active)
		var work_ms:=float(Time.get_ticks_usec()-start)/1000.0
		if frame>=15:
			_check(collect.record(Metrics.capture(frame_ms,work_ms,audio_report,{"active":local_report.active.size(),"pooledNodes":local_report.nodes},headless)))
	var final_report:Dictionary=markers.inspection()
	markers.clear()
	local.clear()
	audio.clear()
	_check(markers.inspection().render.is_empty() and local.inspection().active.is_empty() and audio.inspection().voices==0)
	stage.free()
	await get_tree().process_frame
	_check(not is_instance_valid(stage))
	return {"actorCount":population,"pickupCount":count,"stable":stable,"synthetic":true,"previewCount":actors,"fallbacks":fallbacks,"valid":_valid and actors==population and fallbacks==0,"markerReport":final_report,"summary":collect.summary(),"samples":collect.rows()}
