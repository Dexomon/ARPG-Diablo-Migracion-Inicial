extends SceneTree
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const ClassCatalog=preload("res://scripts/class_presentation/catalog.gd")
const Preview=preload("res://scripts/equipment_presentation/equipment_preview.gd")
const Geometry=preload("res://scripts/equipment_presentation/geometry.gd")
const Demo=preload("res://scenes/qa/equipment_presentation_character.tscn")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void: call_deferred("run")
func settle()->void:
	await process_frame
	await process_frame
	await process_frame

func run()->void:
	var baseline:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var cat:=Catalog.new()
	var report:Dictionary={}
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.ROOT+"armor/manifest.json"))
	check(Catalog.all().size()==11 and Catalog.all_models().size()==15,"catalog extension preserves all")
	if ResourceLoader.exists("res://loot/catalog.gd"):
		var real:Script=load("res://loot/catalog.gd")
		check(real.BASES.size()==17,"17 real identities")
		for base in real.BASES:
			var row:=Catalog.describe(base.id,base.slot)
			check(row.name==base.name and row.classes==base.classes,"canonical "+base.id)
	for slot in Catalog.ARMOR_IDS:
		var row:=cat.resolve(slot,slot)
		var record:Dictionary=manifest.models[slot]
		check(row.available and row.kind=="rigid_reference" and row.slot==slot,"armor lookup "+slot)
		check(FileAccess.get_sha256(row.path)==record.sha256 and FileAccess.get_sha256(row.previewPath)==record.previewSha256,"artifact hash")
		var node:=cat.instantiate_model(slot,slot)
		check(node!=null,"armor imported")
		root.add_child(node)
		var geo:=Geometry.meshes(node,node)
		check(geo.triangles==int(record.triangles) and geo.materials.size()==int(record.materialCount),"geometry accurate")
		check(geo.bounds.size.is_finite() and geo.bounds.size.length()>.2,"finite bounds")
		var mins:=Vector3(record.bounds[0][0],record.bounds[0][1],record.bounds[0][2])
		var maxs:=Vector3(record.bounds[1][0],record.bounds[1][1],record.bounds[1][2])
		check(geo.bounds.position.distance_to(mins)<.0001 and geo.bounds.end.distance_to(maxs)<.0001,"bounds exact")
		check(node.position==Vector3.ZERO,"display pivot")
		node.free()
	for id in Catalog.JEWELRY_IDS:
		var row:=cat.resolve(id,id)
		check(not row.available and row.reason=="not_modeled" and row.path.is_empty(),"jewelry explicit unavailable")
	check(Catalog.describe("botas","arma").is_empty(),"no cross slot")
	cat.clear()
	var view:=Preview.new()
	root.add_child(view)
	var rev:=0
	for cls in ClassCatalog.Classes.IDS:
		var compatible:=Catalog.all().filter(func(row):return cls in row.classes)
		for weapon in compatible:
			rev+=1
			var input:Dictionary={"revision":rev,"classId":cls,"equipment":{"arma":weapon.baseId,"casco":"casco","pecho":"pecho","guantes":"guantes","botas":"botas","anillo":"anillo","amuleto":"amuleto"},"reducedMotion":false}
			var start:=Time.get_ticks_usec()
			check(view.configure(input),"configure "+cls+" "+weapon.baseId)
			await settle()
			var state:Dictionary=view.inspection()
			var setup_usec:=Time.get_ticks_usec()-start
			var character_instance:=view._character
			check(view.configure(input) and view._character==character_instance,"idempotent snapshot")
			check(state.cache.cached<=Catalog.CACHE_CAP,"adapter cache cap")
			var mounted:bool=weapon.baseId in Preview.MOUNTABLE[cls]
			var expected:=2 if cls in ["monje","asesino"] else 1
			check(state.characterAvailable and state.idle.ends_with("idle") and state.playing,"actual model and idle "+cls)
			check(state.anchors==expected,"verified anchors "+cls+" "+str(state.anchors))
			check(state.states.arma.mode==("mounted_rigid_preview" if mounted else "reference"),"mount vs fallback "+cls+" "+weapon.baseId+" "+str(state.states))
			check(state.mounted.size()==(expected if mounted else 0),"mount cap and paired")
			check(state.hiddenEmbeddedBranches>0,"embedded branches hidden only inside copy")
			for mount in state.mounted:
				check(mount.position==Vector3.ZERO and mount.globalPosition.distance_to(mount.anchorPosition)<.0001,"same anchor pivot")
				check(mount.triangles>0,"actual mounted asset")
			for slot in Catalog.ARMOR_IDS:
				check(state.states[slot].mode=="reference" and state.states[slot].reason=="rig_requires_skinned_fit","armor not fake deformation")
				check(view.show_reference(slot) and view.inspection().referenceBaseId==slot,"actual separate armor "+slot)
			for slot in Catalog.JEWELRY_IDS:
				check(state.states[slot].mode=="unavailable" and not view.show_reference(slot),"text only accessory "+slot)
			check(view.show_reference("arma"),"separate weapon also available")
			view.rotate_character(45)
			var after:Dictionary=view.inspection()
			for j in after.mounted.size():
				check(after.mounted[j].globalPosition.distance_to(after.mounted[j].anchorPosition)<.0001,"follows actual anchor after rotation")
			check(view._animation!=null,"animation available")
			if view._animation!=null:
				view._animation.seek(.35,true)
				var moved:Dictionary=view.inspection()
				for mount in moved.mounted: check(mount.globalPosition.distance_to(mount.anchorPosition)<.0001,"follows idle seek")
			report[cls+"/"+weapon.baseId]={"cpuAnd3FramesUsec":setup_usec,"mounted":state.mounted.size(),"anchors":state.anchors}
			var copy:=input.duplicate(true)
			copy.equipment.arma="invalid"
			check(not view.configure(copy),"invalid base atomic")
			check(view.inspection().equipment==input.equipment,"snapshot unchanged")
			input.equipment.clear()
			check(not view.inspection().equipment.is_empty(),"deep copy provider")
			var reduced:Dictionary={"revision":rev+1,"classId":cls,"equipment":{},"reducedMotion":true}
			rev+=1
			check(view.configure(reduced),"unequip all visual")
			await settle()
			var empty:Dictionary=view.inspection()
			check(empty.mounted.is_empty() and empty.states.is_empty() and not empty.playing,"empty and reduced")
			check(not empty.referenceAvailable and empty.hiddenEmbeddedBranches>0,"separate piece released & embedded weapon not implied")
			check(not view.configure({"revision":rev-1,"classId":cls,"equipment":{}}),"stale revision")
			check(view.inspection().revision==rev,"revision preserved")
	rev+=1
	check(view.configure({"revision":rev,"classId":"guerrero","equipment":{"arma":"mandoble"},"reducedMotion":true}),"isolation setup")
	var reference:PackedScene=load(ClassCatalog.describe("guerrero").referenceModelPath)
	var fresh:=reference.instantiate()
	root.add_child(fresh)
	var fresh_pivots:=view._find_exact(fresh,"weapon-mandoble")
	check(fresh_pivots.size()==1,"unmodified packed class pivot")
	for child in fresh_pivots[0].get_children():
		if child is Node3D: check(child.visible,"fresh original remains visible")
	fresh.free()
	check(not view.configure({"revision":rev+1,"classId":"guerrero","equipment":{"arma":"arco"}}),"incompatible class atomic")
	check(not view.configure({"revision":rev+1,"classId":"guerrero","equipment":{"offhand":"mandoble"}}),"unknown slot atomic")
	check(not view.show_reference("offhand"),"invalid reference slot")
	view._clear_mounted()
	# QA-only mutation of isolated copy: prove an unaudited/missing pivot
	# never receives a replacement, even when the model is available.
	view._anchors()[0].name="FixtureMissingAnchor"
	check(view.configure({"revision":rev+1,"classId":"guerrero","equipment":{"arma":"hacha"},"reducedMotion":true}),"missing anchor fallback")
	var fallback:Dictionary=view.inspection()
	check(fallback.anchors==0 and fallback.mounted.is_empty() and fallback.states.arma.reason=="missing_verified_anchor","no guessed socket")
	check(view.show_reference("arma") and view.inspection().referenceAvailable,"separate fallback")
	view.clear()
	check(view.get_child_count()==0 and view.inspection().cache.cached==0,"clear all")
	view.free()
	await settle()
	check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=baseline+3,"preview node cleanup")
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var viewport:=SubViewport.new()
		viewport.size=dims
		root.add_child(viewport)
		var demo:=Demo.instantiate()
		viewport.add_child(demo)
		await settle()
		var s:Dictionary=demo.inspection()
		var frame:=Rect2(Vector2.ZERO,Vector2(dims))
		for rect in [s.applyRect,s.removeRect,s.classRect,s.slotRect]:
			check(frame.encloses(rect) and rect.size.y>=35,"CTA inside "+str(dims)+" "+str(rect))
		for cls in ClassCatalog.Classes.IDS:
			check(demo.select_class(cls),"demo class")
			check(demo.select_slot("arma"),"weapon slot")
			demo._apply.pressed.emit()
			await settle()
			check(demo.inspection().preview.states.has("arma"),"demo weapon apply")
			check(demo.select_slot("pecho"),"armor slot")
			demo._apply.pressed.emit()
			await settle()
			s=demo.inspection()
			check(s.preview.states.pecho.mode=="reference" and s.preview.referenceAvailable and s.message.contains("no se viste"),"explicit separate armor")
			demo._remove.pressed.emit()
			check(not demo.inspection().preview.states.has("pecho"),"demo remove")
		viewport.queue_free()
		await settle()
		check(not is_instance_valid(demo),"demo freed")
		check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=baseline+3,"demo cleanup")
	print("PREVIEW_CPU_HEADLESS ",JSON.stringify(report)," staticBytes=",int(Performance.get_monitor(Performance.MEMORY_STATIC)))
	print("EQUIPMENT_PREVIEW ",checks-failures,"/",checks)
	quit(1 if failures else 0)
