extends SceneTree
const Lobby=preload("res://scenes/character_lobby/character_lobby.tscn")
const F=preload("res://tests/character_lobby/fixtures.gd")
const Catalog=preload("res://scripts/class_presentation/catalog.gd")
const Skills=preload("res://scripts/skill_core/skill_catalog.gd")
const Feedback=preload("res://scripts/ui_feedback_view/ui_feedback.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func settle() -> void:
	await process_frame
	await process_frame
	await process_frame
func run() -> void:
	var baseline:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var direct:=Lobby.instantiate()
	var direct_model:=F.creation(1,2,0)
	direct_model.capabilities.multiplePerClass=true
	check(direct.configure(direct_model),"configure create before ready")
	root.add_child(direct)
	await settle()
	check(direct.inspection().creation.classes.size()==7,"pre-ready create mode")
	check(direct._creation.choose_class("guerrero") and not direct.inspection().creation.classAvailable,"multi flag alone cannot allow overwrite")
	direct.hide()
	await settle()
	check(direct.inspection().stage.is_empty(),"hide create releases stage")
	direct.show()
	await settle()
	check(direct.inspection().stage.models==1,"show create restores preview")
	direct.queue_free()
	await settle()
	check(not is_instance_valid(direct),"direct ready cleanup")
	var measurements:Array=[]
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		root.add_child(vp)
		var feedback:=Feedback.new()
		feedback.simulate_playback=true
		vp.add_child(feedback)
		var lobby:=Lobby.instantiate()
		var signals:Array=[]
		lobby.action_requested.connect(func(req):signals.append(req.duplicate(true)))
		vp.add_child(lobby)
		lobby.bind_feedback(feedback)
		var model:=F.model(2,0,1)
		check(lobby.configure(model),"select configure")
		await settle()
		var selected:String=model.selectedId
		check(lobby.request_action("open_create") and signals[-1]=={"kind":"open_create","revision":1},"open intent")
		check(lobby.inspection().creation.is_empty(),"not optimistic open")
		model=F.creation(2,2,0)
		var t:=Time.get_ticks_usec()
		check(lobby.refresh(model),"creation authority snapshot")
		await settle()
		var state:Dictionary=lobby.inspection()
		measurements.append({"resolution":str(dims),"buildAndSettleUsec":Time.get_ticks_usec()-t,"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"staticBytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),"bodyHeightPx":state.stage.slots[0].bodyRect.size.y})
		check(signals.size()==1,"refresh no actions")
		check(state.creation.classes.size()==7 and state.stage.models==1 and state.stage.slots.size()==1,"7 options 1 model")
		check(state.creation.classId=="arcanista","first free class without multi support")
		check(state.model.selectedId==selected and state.model.characters.size()==2,"no selection mutate")
		check(state.enterDisabled and not lobby.review_creation() and not lobby.confirm_creation(),"empty name cannot review or submit")
		var screen:=Rect2(Vector2.ZERO,Vector2(dims))
		for rect in [state.backRect,state.enterRect,state.creation.nameRect,state.creation.difficultyRect]: check(screen.encloses(rect),"form/control inside viewport "+str(dims)+" "+str(rect))
		var panel=lobby._creation
		for id in Catalog.Classes.IDS:
			var count:=signals.size()
			panel._choices[id].grab_focus()
			panel._choices[id].pressed.emit()
			await settle()
			state=lobby.inspection()
			check(state.creation.classId==id,"class selected "+id)
			check(state.stage.models==1 and state.stage.slots[0].classId==id and state.stage.slots[0].idle.ends_with("idle"),"model and idle "+id)
			check(state.stage.slots[0].playing,"idle playing")
			check(Rect2(Vector2.ZERO,state.stage.viewportSize).encloses(state.stage.slots[0].bodyRect),"entire preview body "+id)
			var actual:=Skills.list_for_class(id).slice(0,2)
			check(state.creation.skills.size()==2,"two real initial skills")
			for i in 2:
				var row:Dictionary=state.creation.skills[i]
				check(row.id==actual[i].id and row.name==actual[i].name and row.unlockLevel==actual[i].unlockLevel,"actual skill "+id)
			check(state.creation.classAvailable==(id not in ["guerrero","cazador"]),"existing class unavailable")
			check(signals.size()==count and state.model.selectedId==selected,"preview local only")
		check(panel.choose_class("paladín"),"canonical paladin chosen")
		check(not panel.choose_class("paladin"),"reject ASCII alias")
		check(lobby.rotate_preview(45) and is_equal_approx(lobby.inspection().stage.rotation,45),"button rotation")
		var drag:=InputEventMouseMotion.new()
		drag.button_mask=MOUSE_BUTTON_MASK_LEFT
		drag.relative=Vector2(75,0)
		lobby._stage_host.gui_input.emit(drag)
		check(is_equal_approx(lobby.inspection().stage.rotation,90),"drag rotate")
		check(Rect2(Vector2.ZERO,lobby.inspection().stage.viewportSize).encloses(lobby.inspection().stage.slots[0].bodyRect),"rotated actual bounds inside")
		check(not lobby.rotate_preview(INF),"nonfinite rotation rejects")
		check(not panel.set_draft_name("New\nName") and not panel.set_draft_name("x".repeat(33)),"invalid name lengths/control")
		check(panel.set_draft_name("   ") and not panel.can_review(),"whitespace invalid")
		panel._name_edit.text="  Lucía de la Brasa  "
		panel._name_edit.text_changed.emit(panel._name_edit.text)
		panel._difficulty_pick.select(3)
		panel._difficulty_pick.item_selected.emit(3)
		state=lobby.inspection()
		check(state.creation.name=="  Lucía de la Brasa  " and state.creation.difficultyIndex==3 and state.creation.canReview and not state.enterDisabled,"real name/difficulty controls")
		check(not panel.choose_difficulty(9),"invalid difficulty")
		lobby.set_list_only(true)
		await settle()
		check(lobby.inspection().listOnly and lobby.inspection().stage.is_empty(),"portrait fallback creation")
		check(lobby.inspection().creation.classId=="paladín" and lobby.inspection().creation.name==state.creation.name,"draft preserved on fallback")
		check(not lobby.rotate_preview(45),"no rotation fallback")
		lobby.set_list_only(false)
		await settle()
		check(lobby.inspection().stage.models==1,"restore model")
		# Reduced motion does not suppress explicit rotation.
		model.capabilities.reducedMotion=true
		model.revision+=1
		check(lobby.refresh(model),"reduced creation")
		await settle()
		check(not lobby.inspection().stage.slots[0].playing and lobby.rotate_preview(-45),"reduced pauses idle, permits intentional rotation")
		var before:=signals.size()
		check(lobby.review_creation(),"open local confirmation")
		state=lobby.inspection()
		check(state.creation.reviewVisible and not state.creation.formVisible and state.creation.review.name=="Lucía de la Brasa","review trim and summary")
		check(screen.encloses(state.createRect) and screen.encloses(state.enterRect),"confirm/edit CTA visible")
		check(signals.size()==before and state.model.selectedId==selected,"local confirmation no request")
		check(lobby.refresh(model) and lobby.inspection().creation.reviewVisible,"identical snapshot does not cancel review")
		check(not panel.choose_class("monje") and not panel.set_draft_name("Changed"),"review immutable")
		var esc:=InputEventKey.new()
		esc.keycode=KEY_ESCAPE
		esc.pressed=true
		lobby._unhandled_key_input(esc)
		check(lobby.inspection().creation.formVisible and signals.size()==before,"escape edits, no action")
		check(lobby.review_creation(),"review again")
		model.revision+=1
		check(lobby.refresh(model),"fresh revision invalidates confirm")
		check(lobby.inspection().creation.formVisible and not lobby.confirm_creation(),"stale confirmation impossible")
		check(lobby.review_creation(),"new review")
		lobby._enter.pressed.emit()
		var payload:Dictionary={"kind":"create_character","revision":model.revision,"name":"Lucía de la Brasa","classId":"paladín","difficultyIndex":3,"appearance":{}}
		check(signals.size()==before+1 and signals[-1]==payload,"exact create payload (no generated ID)")
		state=lobby.inspection()
		check(state.creation.pending and state.enterDisabled and state.model.characters.size()==2,"pending no fake creation")
		check(not lobby.confirm_creation(),"duplicate submit blocked")
		check(lobby.refresh(model) and lobby.inspection().creation.pending and not lobby.confirm_creation(),"identical snapshot not a receipt")
		var stale:=model.duplicate(true)
		stale.revision-=1
		check(not lobby.refresh(stale) and lobby.inspection().creation.pending,"reject stale response")
		model.revision+=1
		model.status="error"
		model.message="Autoridad: nombre en uso"
		check(lobby.refresh(model),"authority error")
		state=lobby.inspection()
		check(state.status==model.message and state.creation.formVisible and state.creation.name=="  Lucía de la Brasa  " and state.creation.canReview,"real error editable")
		check(panel.set_draft_name("Luz de la Brasa"),"edit after rejection")
		model.capabilities.canCreate=false
		model.revision+=1
		check(lobby.refresh(model) and not panel.can_review(),"explicit deny prevents retry")
		# Legacy occupied classes stay blocked even with a careless allowlist.
		model.status="ready"
		model.message=""
		model.capabilities.canCreate=true
		model.capabilities.creatableClassIds=["guerrero","paladín"]
		model.revision+=1
		check(lobby.refresh(model),"legacy allowlist")
		check(panel.choose_class("guerrero") and not panel.can_review(),"legacy no overwrite")
		# Only explicit provider multi + list can permit a second of same class.
		model.capabilities.multiplePerClass=true
		model.revision+=1
		check(lobby.refresh(model) and panel.can_review(),"explicit multi capability")
		check(panel.choose_class("monje") and not panel.can_review(),"non-authorized class preview only")
		check(panel.choose_class("guerrero") and panel.can_review(),"authorized duplicate preview")
		model.capabilities.difficultyIndices=[0,2]
		model.revision+=1
		check(lobby.refresh(model),"supported difficulty limited")
		check(lobby.inspection().creation.difficultyIndex==0 and not panel.choose_difficulty(3),"unsupported difficulty removed")
		check(panel.choose_difficulty(2),"supported difficulty")
		var good:Dictionary=lobby.inspection().model
		for bad_caps in [{"difficultyIndices":[0,4]},{"difficultyIndices":[1,1]},{"creatableClassIds":["paladin"]},{"creatableClassIds":["monje","monje"]},{"multiplePerClass":"yes"}]:
			var bad:=good.duplicate(true)
			bad.capabilities.merge(bad_caps,true)
			check(not lobby.refresh(bad),"invalid capability")
			check(lobby.inspection().model==good,"invalid snapshot atomic")
		check(lobby.review_creation(),"review valid")
		before=signals.size()
		check(lobby.confirm_creation() and signals.size()==before+1 and signals[-1].classId=="guerrero","multi fixture intent")
		# Only A's subsequent snapshot supplies a new opaque ID and mode.
		var returned:=F.model(3,2,model.revision+1)
		returned.characters[2]=F.character(777,"guerrero")
		returned.selectedId=returned.characters[2].id
		check(lobby.refresh(returned),"provider returns roster")
		await settle()
		state=lobby.inspection()
		check(state.creation.is_empty() and state.model.selectedId==returned.selectedId and state.stage.models==3 and state.focus,"new provider ID displayed no local creation")
		check(signals.size()==before+1,"return silent")
		# Older capability provider defaults to Normal only and disallows existing classes.
		model=F.creation(returned.revision+1,3,1)
		model.capabilities.erase("difficultyIndices")
		model.capabilities.preview3d=false
		check(lobby.refresh(model),"legacy create fallback")
		await settle()
		state=lobby.inspection()
		check(state.listOnly and state.stage.is_empty() and state.creation.difficultyIndex==0,"portrait + default difficulty")
		check(panel.set_draft_name("Aventurero") and not panel.choose_difficulty(1),"only Normal advertised")
		check(lobby.request_action("back") and signals[-1]=={"kind":"back","revision":model.revision},"cancel external")
		check(not lobby.request_action("back"),"no duplicate cancel")
		model=F.creation(model.revision+1,0,-1)
		model.classes=[]
		model.status="loading"
		check(lobby.refresh(model),"loading empty catalog")
		await settle()
		check(lobby.inspection().creation.classes.is_empty() and lobby.inspection().enterDisabled,"empty creation disabled")
		vp.queue_free()
		await settle()
		check(not is_instance_valid(lobby),"teardown")
		check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=baseline+3,"nodes back to baseline")
	print("CREATION_CPU_HEADLESS ",JSON.stringify(measurements))
	print("CHARACTER_CREATION ",checks-failures,"/",checks)
	quit(1 if failures else 0)
