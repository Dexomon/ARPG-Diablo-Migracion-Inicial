extends SceneTree
const Q=preload("res://scripts/presentation_v2/v2_live_contract_panel_qa/qa.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var panel_script=load("res://scripts/ui/world_v2_contract_panel.gd")
	var board_script=load("res://scripts/activities/contract_board.gd")
	if panel_script==null or board_script==null:quit(2);return
	var board=board_script.new()
	if not board.configure(42,"qa",14):quit(1);return
	var canonical:Dictionary=board.snapshot()
	var errors:Array[String]=[]
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new();vp.size=dims;vp.gui_disable_input=false;root.add_child(vp)
		var panel=panel_script.new();vp.add_child(panel)
		panel.position=Vector2(dims)*0.5-Vector2(240,180);panel.size=Vector2(480,360)
		panel.refresh(canonical,true);panel.show()
		await process_frame
		var report:=Q.observe(panel,Q.project(canonical,true),Rect2(Vector2.ZERO,Vector2(dims)))
		if report.is_empty() or not report.errors.is_empty() or not report.outside.is_empty():errors.append(str(dims)+" initial "+str(report))
		var first:Button=panel.get("_rows")[0].button
		first.grab_focus()
		await process_frame
		if vp.gui_get_focus_owner()!=first:errors.append("initial focus "+str(dims))
		# Synthetic display fixture only; never accept or claim on board.
		var display:=canonical.duplicate(true)
		display.active=[{"id":display.offers[0].id,"progress":display.offers[0].goal}]
		panel.refresh(display,true)
		report=Q.observe(panel,Q.project(display,true),Rect2(Vector2.ZERO,Vector2(dims)))
		if report.is_empty() or not report.errors.is_empty():errors.append("completed state")
		panel.refresh(canonical,false)
		report=Q.observe(panel,Q.project(canonical,false),Rect2(Vector2.ZERO,Vector2(dims)))
		if report.is_empty() or not report.errors.is_empty():errors.append("disabled state")
		panel.hide()
		await process_frame
		if panel.visible:errors.append("close")
		vp.free()
	if board.snapshot()!=canonical:errors.append("unexpected board mutation")
	for e in errors:push_error(e)
	quit(0 if errors.is_empty() else 1)
