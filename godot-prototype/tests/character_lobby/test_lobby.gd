extends SceneTree
const Lobby = preload("res://scenes/character_lobby/character_lobby.tscn")
const Fixtures = preload("res://tests/character_lobby/fixtures.gd")
const Catalog = preload("res://scripts/class_presentation/catalog.gd")
const Feedback = preload("res://scripts/ui_feedback_view/ui_feedback.gd")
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
	var initial_nodes:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var samples:Array=[]
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		root.add_child(vp)
		var feedback:=Feedback.new()
		feedback.simulate_playback=true
		vp.add_child(feedback)
		var lobby:=Lobby.instantiate()
		var model:=Fixtures.model(7,0,1)
		check(lobby.configure(model),"configure before ready")
		var signals:Array=[]
		lobby.action_requested.connect(func(req): signals.append(req.duplicate(true)))
		var start:=Time.get_ticks_usec()
		vp.add_child(lobby)
		check(lobby.bind_feedback(feedback),"bind D feedback")
		await settle()
		var elapsed:=Time.get_ticks_usec()-start
		var state:Dictionary=lobby.inspection()
		var frame:=Rect2(Vector2.ZERO,Vector2(dims))
		print("LAYOUT ",dims," ",state.viewportRect," rows ",state.rows.size()," model height px ",state.stage.slots[0].bodyRect.size.y)
		samples.append({"resolution":str(dims),"buildAndSettleUsec":elapsed,"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"staticBytes":int(Performance.get_monitor(Performance.MEMORY_STATIC))})
		check(signals.is_empty(),"configure emits nothing")
		check(state.stage.models==7 and state.stage.slots.size()==7,"seven actual models")
		check(state.stage.selected==model.selectedId,"selected by provider")
		check(state.focus,"keyboard initial focus")
		for button in [state.backRect,state.enterRect,state.createRect]: check(frame.encloses(button) and button.size.y>=36,"CTA visible "+str(dims))
		for slot in state.stage.slots:
			check(not slot.fallback and not slot.id.is_empty(),"native class")
			check(slot.idle.ends_with("idle") and slot.playing,"real idle clip "+slot.classId)
			check(slot.height>1.1 and slot.height<=2.37,"normalized body")
			check(Rect2(Vector2.ZERO,state.stage.viewportSize).has_point(slot.center),"projected center inside")
			check(Rect2(Vector2.ZERO,state.stage.viewportSize).encloses(slot.bodyRect),"full body within viewport")
			check(lobby._stage.pick_at(slot.center)==slot.id,"click resolves correct opaque id")
			check(lobby._stage.pick_at(slot.plinthPoint)==slot.id,"pedestal click resolves opaque id")
		var selected_id:String=model.selectedId
		check(not lobby.request_select_character(selected_id),"same id no duplicate")
		check(not lobby.request_select_character("unknown"),"unknown id rejects")
		var requested_id:String=model.characters[1].id
		var hit:Vector2=state.stage.slots[1].center
		var click:=InputEventMouseButton.new()
		click.position=hit
		click.pressed=true
		click.button_index=MOUSE_BUTTON_LEFT
		lobby._stage_host.gui_input.emit(click)
		check(signals.size()==1 and signals[-1]=={"kind":"select_character","characterId":requested_id,"revision":1},"click emits exact intent")
		check(lobby.inspection().model.selectedId==selected_id,"not optimistic")
		check(not lobby.request_select_character(requested_id),"pending duplicate")
		check(feedback.inspection().accepted==1,"one section audio")
		model.selectedId=requested_id
		model.revision+=1
		check(lobby.refresh(model),"authority refresh")
		await settle()
		check(signals.size()==1 and lobby.inspection().stage.selected==requested_id,"refresh silent")
		# Test real Button.pressed + status, including blocked.
		var blocked:String=model.characters[2].id
		lobby._rows[blocked].grab_focus()
		var accept_key:=InputEventKey.new()
		accept_key.keycode=KEY_ENTER
		accept_key.pressed=true
		vp.push_input(accept_key)
		accept_key=accept_key.duplicate()
		accept_key.pressed=false
		vp.push_input(accept_key)
		await settle()
		check(signals.size()==2 and signals[-1].characterId==blocked,"keyboard/list activation")
		model.selectedId=blocked
		model.revision+=1
		check(lobby.refresh(model),"blocked inspect refresh")
		check(lobby.inspection().enterDisabled and not lobby.request_action("enter_character"),"blocked cannot enter")
		model.selectedId=model.characters[4].id
		model.revision+=1
		check(lobby.refresh(model),"unavailable")
		check(lobby.inspection().enterDisabled,"unavailable cannot enter")
		model.selectedId=requested_id
		model.revision+=1
		check(lobby.refresh(model),"valid saved")
		check(lobby.request_action("enter_character") and signals[-1]=={"kind":"enter_character","characterId":requested_id,"revision":model.revision},"enter exact")
		check(not lobby.request_action("enter_character"),"one pending enter")
		model.revision+=1
		model.status="error"
		model.message="Proveedor: slot dañado"
		check(lobby.refresh(model) and lobby.inspection().status==model.message,"actual error displayed")
		check(not lobby.request_action("enter_character") and not lobby.request_action("open_create"),"error fail closed")
		check(lobby.request_action("back") and signals[-1]=={"kind":"back","revision":model.revision},"back from error")
		check(not lobby.request_action("back"),"duplicate back")
		model.status="ready"
		model.message=""
		model.revision+=1
		model.capabilities.reducedMotion=true
		check(lobby.refresh(model),"reduced motion refresh")
		await settle()
		check(lobby.inspection().stage.reducedMotion,"reduced motion")
		for slot in lobby.inspection().stage.slots: check(not slot.playing,"idle paused reduced motion")
		model.capabilities.reducedMotion=false
		model.revision+=1
		check(lobby.refresh(model),"resume idle")
		await settle()
		for slot in lobby.inspection().stage.slots: check(slot.playing,"idle resumed")
		# All invalid snapshots fail atomically.
		var good:Dictionary=lobby.inspection().model
		var bad_models:Array=[]
		var bad:=good.duplicate(true); bad.revision-=1; bad_models.append(bad)
		bad=good.duplicate(true); bad.revision=1.5; bad_models.append(bad)
		bad=good.duplicate(true); bad.selectedId="does-not-exist"; bad_models.append(bad)
		bad=good.duplicate(true); bad.characters[0].classId="paladin"; bad_models.append(bad)
		bad=good.duplicate(true); bad.characters[1].id=bad.characters[0].id; bad_models.append(bad)
		bad=good.duplicate(true); bad.classes[0].referenceModelPath="res://evil.tscn"; bad_models.append(bad)
		bad=good.duplicate(true); bad.characters[0].appearance={"resource":Node.new()}; bad_models.append(bad)
		bad=good.duplicate(true); bad.characters[0].level="18"; bad_models.append(bad)
		bad=good.duplicate(true); bad.capabilities.reducedMotion="false"; bad_models.append(bad)
		bad=good.duplicate(true); bad.characters[0].status="unknown"; bad_models.append(bad)
		for item in bad_models:
			check(not lobby.refresh(item),"bad model")
			check(lobby.inspection().model==good,"atomic rejection")
			if item.characters[0].appearance.has("resource"): item.characters[0].appearance.resource.free()
		model=Fixtures.model(12,9,good.revision+1)
		check(lobby.refresh(model),"multi page same class")
		await settle()
		state=lobby.inspection()
		check(state.page==1 and state.pageCount==2 and state.stage.models==5,"page selected second")
		check(state.rows.has(model.selectedId),"selected row in page")
		check(lobby.change_page(-1),"previous page")
		await settle()
		check(lobby.inspection().stage.models==7,"max seven")
		check(not lobby.change_page(-1),"page bound")
		lobby.set_list_only(true)
		await settle()
		check(lobby.inspection().listOnly and lobby.inspection().stage.is_empty(),"list fallback releases 3D")
		check(not lobby.inspection().rows.is_empty(),"list remains")
		lobby.set_list_only(false)
		await settle()
		check(lobby.inspection().stage.models==7,"return 3D no duplicates")
		lobby.hide()
		await settle()
		check(lobby.inspection().stage.is_empty(),"hide releases stage")
		lobby.show()
		await settle()
		check(lobby.inspection().stage.models==7,"show rebuilds stage")
		model=Fixtures.model(0,-1,model.revision+1)
		check(lobby.refresh(model),"empty roster")
		await settle()
		state=lobby.inspection()
		check(state.stage.models==0 and state.rows.is_empty(),"empty actual no fake")
		for slot in state.stage.slots:
			check(slot.id.is_empty(),"empty pedestal")
			check(lobby._stage.pick_at(slot.plinthPoint).is_empty(),"empty pedestal not selectable")
		check(state.enterDisabled and not state.createDisabled,"empty CTA create")
		check(lobby.request_action("open_create") and signals[-1]=={"kind":"open_create","revision":model.revision},"create intent")
		model.capabilities.canCreate=false
		model.capabilities.preview3d=false
		model.revision+=1
		check(lobby.refresh(model),"capabilities false")
		await settle()
		check(lobby.inspection().createDisabled and lobby.inspection().listOnly and lobby.inspection().stage.is_empty(),"no preview/creation")
		check(not lobby.request_action("open_create"),"unavailable create")
		model.status="loading"
		model.revision+=1
		check(lobby.refresh(model) and lobby.inspection().status.contains("Cargando"),"loading")
		var input:=InputEventKey.new()
		input.keycode=KEY_ESCAPE
		input.pressed=true
		lobby._unhandled_key_input(input)
		check(signals[-1]=={"kind":"back","revision":model.revision},"escape back")
		vp.queue_free()
		await settle()
		check(not is_instance_valid(lobby),"dispose view")
		check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=initial_nodes+3,"node cleanup")
	# Report observations, not FPS thresholds.
	print("LOBBY_CPU_HEADLESS ",JSON.stringify(samples))
	print("CHARACTER_LOBBY ",checks-failures,"/",checks)
	quit(1 if failures else 0)
