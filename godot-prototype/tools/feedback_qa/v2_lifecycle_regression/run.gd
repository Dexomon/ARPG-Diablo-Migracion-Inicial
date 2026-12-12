extends SceneTree
const Driver=preload("res://scripts/presentation_v2/v2_nested_frame_budget/driver.gd")
const QA=preload("res://scripts/presentation_v2/v2_lifecycle_regression/qa.gd")
const Events=preload("res://scripts/presentation_v2/v2_confirmed_event_hud/view.gd")
const Dungeon=preload("res://scripts/presentation_v2/v2_nested_dungeon_ux/view.gd")
const Wave=preload("res://scripts/presentation_v2/v2_rift_wave_feedback/view.gd")
const Controls=preload("res://scripts/presentation_v2/v2_contextual_controls/view.gd")
const Hud=preload("res://scripts/presentation_v2/v2_nested_combat_hud_adapter/view.gd")
const Observe=preload("res://scripts/presentation_v2/v2_nested_combat_hud_adapter/adapter.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	if "--edran-lifecycle-regression" not in OS.get_cmdline_user_args():quit(2);return
	var source=load("res://tools/world_v2/combat_preview.tscn")
	if not source is PackedScene:quit(2);return
	var scene=source.instantiate()
	root.add_child(scene)
	await process_frame
	var layer:=CanvasLayer.new();root.add_child(layer)
	var panel:=VBoxContainer.new();layer.add_child(panel)
	var event_view:=Events.new();panel.add_child(event_view)
	var dungeon_view:=Dungeon.new();panel.add_child(dungeon_view)
	var wave_view:=Wave.new();panel.add_child(wave_view)
	var controls:=Controls.new();panel.add_child(controls)
	var hud:=Hud.new();panel.add_child(hud)
	var base_children:=panel.get_child_count()
	var errors:Array[String]=[]
	var transitions:=0
	for cycle in range(5):
		var rift:=cycle%2==1
		if not Driver.select_region(scene,"hub/act-0" if rift else "r0"):errors.append("selector "+str(cycle));break
		await process_frame
		var old_view:WeakRef=weakref(scene._view)
		var old_pop:WeakRef=weakref(scene._population)
		var entered:bool=scene._start_rift(false) if rift else Driver.enter_dungeon(scene)
		if not entered:errors.append("entry "+str(cycle));break
		transitions+=1
		await process_frame
		await process_frame
		if not QA.released([old_view,old_pop]):errors.append("old region retained "+str(cycle))
		var q:=QA.inspect(scene,"nested")
		if not q.issues.is_empty():errors.append(str(q.issues))
		var nested=scene._dungeon
		var old_nested:WeakRef=weakref(nested)
		var old_map:WeakRef=weakref(scene._dungeon_map)
		var snapshot:Dictionary=nested.snapshot()
		var scope:="rift" if rift else "dungeon"
		var frame:=Observe.observe(scope,scene._actor,null,snapshot,nested.interaction(),true)
		if frame.is_empty():errors.append("HUD observer "+scope)
		hud.refresh(frame)
		controls.refresh(scope,["move","attack","skill1","skill2"])
		if rift:
			wave_view.refresh(snapshot,true,[]) # No confirmed visible actors: no wave invented.
		else:dungeon_view.refresh(snapshot,str(snapshot.runId),nested.interaction(),true)
		# Event display may be absent in this scope. No stale region view or fake discovery.
		event_view.clear()
		if not Driver.return_nested(scene):errors.append("return "+str(cycle));break
		transitions+=1
		for v in [event_view,dungeon_view,wave_view,controls,hud]:v.clear()
		await process_frame
		await process_frame
		if not QA.released([old_nested,old_map]):errors.append("old nested retained "+str(cycle))
		q=QA.inspect(scene,"region")
		if not q.issues.is_empty():errors.append(str(q.issues))
		if panel.get_child_count()!=base_children:errors.append("duplicate candidate views")
		for v in [event_view,dungeon_view,wave_view,controls,hud]:
			if v.visible:errors.append("stale candidate view")
		print(JSON.stringify({"cycle":cycle,"transitions":transitions,"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),"errors":errors.size()}))
	scene.free()
	layer.free()
	await process_frame
	if transitions!=10:errors.append("incomplete transitions")
	for e in errors:push_error(e)
	print("D LIFECYCLE transitions=",transitions," failures=",errors.size())
	quit(0 if errors.is_empty() else 1)
