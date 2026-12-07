extends SceneTree
const Lobby=preload("res://scenes/character_lobby/character_lobby.tscn")
const F=preload("res://tests/character_lobby/fixtures.gd")
const Model=preload("res://scripts/character_lobby/lobby_model.gd")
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
func press(vp:Viewport,key:Key)->void:
	var e:=InputEventKey.new()
	e.keycode=key
	e.pressed=true
	vp.push_input(e)
	var up:=e.duplicate() as InputEventKey
	up.pressed=false
	vp.push_input(up)
func run()->void:
	var baseline:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		root.add_child(vp)
		var view:=Lobby.instantiate()
		var model:=F.model(12,7,10,true)
		model.capabilities.merge({"maxCharacters":12,"canDelete":true,"multiplePerClass":true,"creatableClassIds":F.Catalog.Classes.IDS.duplicate(),"difficultyIndices":[0,1,2,3]})
		model.characters[7].name=model.characters[0].name
		var exact_id:String=model.selectedId
		var exact_name:String=model.characters[7].name
		var signals:Array=[]
		view.action_requested.connect(func(req): signals.append(req.duplicate(true)))
		check(view.configure(model),"12 accepted before ready")
		vp.add_child(view)
		await settle()
		var frame:=Rect2(Vector2.ZERO,Vector2(dims))
		var state:Dictionary=view.inspection()
		check(state.rosterCount==12 and state.maxCharacters==12 and state.rosterLabel.ends_with("12/12"),"capacity shown")
		check(state.pageCount==2 and state.page==1 and state.rows.size()==5 and state.stage.models==5,"second page real models")
		check(state.createDisabled and not state.deleteDisabled and not state.enterDisabled,"full blocks create only")
		check(not view.request_action("open_create"),"blocked creation API")
		check(frame.encloses(state.deleteRect) and state.deleteRect.size.y>=36,"delete CTA visible")
		check(not view.confirm_deletion() and signals.is_empty(),"no implicit confirm")
		var before:Dictionary=state.model
		var invalid:Array=[]
		invalid.append(F.model(13,7,11,true))
		var copy:=model.duplicate(true); copy.capabilities.maxCharacters=13; invalid.append(copy)
		copy=model.duplicate(true); copy.capabilities.maxCharacters=11; invalid.append(copy)
		copy=model.duplicate(true); copy.capabilities.maxCharacters="12"; invalid.append(copy)
		copy=model.duplicate(true); copy.capabilities.canDelete="true"; invalid.append(copy)
		copy=model.duplicate(true); copy.characters[7].id=copy.characters[0].id; invalid.append(copy)
		for bad in invalid:
			check(not view.refresh(bad),"reject invalid/cap")
			check(view.inspection().model==before,"unchanged on rejection")
		view._delete.pressed.emit()
		await settle()
		state=view.inspection()
		check(state.deleteVisible and state.deleteReview=={"characterId":exact_id,"name":exact_name,"revision":10},"identity exact no confusion same name/class")
		check(view._delete_name.text.ends_with(exact_name) and view._delete_id.text.ends_with(exact_id),"name & opaque ID visible")
		check(vp.gui_get_focus_owner()==view._delete_cancel,"safe initial modal focus")
		check(frame.encloses(state.deleteCancelRect) and frame.encloses(state.deleteConfirmRect),"modal inside "+str(dims))
		check(signals.is_empty(),"opening emits nothing")
		check(not view.request_action("enter_character") and not view.request_select_character(model.characters[8].id) and not view.change_page(-1),"modal guards other actions")
		check(view.refresh(model) and view.inspection().deleteVisible,"identical refresh preserves review")
		press(vp,KEY_ESCAPE)
		await settle()
		check(not view.inspection().deleteVisible and signals.is_empty(),"physical Escape cancels locally")
		check(view.review_deletion(),"reopen")
		view._delete_cancel.pressed.emit()
		check(not view.inspection().deleteVisible and signals.is_empty(),"cancel button emits nothing")
		check(view.review_deletion(),"reopen for rev")
		model.revision+=1
		check(view.refresh(model) and not view.inspection().deleteVisible and not view.confirm_deletion(),"changed revision invalidates confirmation")
		check(signals.is_empty(),"stale confirmation emits nothing")
		check(view.review_deletion(),"fresh review")
		view._delete_confirm.pressed.emit()
		state=view.inspection()
		var req:Dictionary={"kind":"delete_character","revision":model.revision,"characterId":exact_id,"name":exact_name}
		check(signals.size()==1 and signals[-1]==req and state.pending==req,"single exact confirmed request")
		check(state.model.characters.size()==12 and state.model.selectedId==exact_id,"no optimistic deletion")
		check(state.status.contains("esperando respuesta") and state.deleteDisabled and state.enterDisabled and not state.deleteVisible,"pending shown")
		check(not view.confirm_deletion() and not view.review_deletion() and not view.request_action("delete_character"),"no duplicate")
		check(view.refresh(model) and view.inspection().pending==req,"identical pending no receipt")
		model.revision+=1
		model.status="error"
		model.message="Proveedor QA: archivo rechazado."
		check(view.refresh(model),"rejection received")
		state=view.inspection()
		check(state.status==model.message and state.rosterCount==12 and state.pending.is_empty() and state.deleteDisabled,"failure preserved/blocked")
		model.status="ready"
		model.message=""
		model.revision+=1
		check(view.refresh(model) and view.review_deletion() and view.confirm_deletion(),"retry fresh")
		check(signals.size()==2 and signals[-1].characterId==exact_id,"same exact id retried")
		# Fixture provider only: success is a new external roster, not an actual archive.
		model.characters.remove_at(7)
		model.selectedId=model.characters[0].id
		model.revision+=1
		model.message="Proveedor QA: retiro confirmado."
		check(view.refresh(model),"provider receipt")
		await settle()
		state=view.inspection()
		check(state.status==model.message and state.rosterCount==11 and not state.createDisabled and state.pending.is_empty(),"new roster and free capacity")
		check(state.model.characters.any(func(r):return r.id=="fixture-000") and not state.model.characters.any(func(r):return r.id==exact_id),"duplicate class/name unaffected")
		check(state.page==0 and state.rows.size()==7,"page follows authority")
		model.message=""
		model.selectedId=model.characters[2].id
		model.revision+=1
		check(view.refresh(model) and view.inspection().deleteDisabled and not view.review_deletion(),"blocked cannot delete")
		model.selectedId=model.characters[4].id
		model.revision+=1
		check(view.refresh(model) and not view.review_deletion(),"unavailable cannot delete")
		model.selectedId=model.characters[0].id
		model.revision+=1
		model.capabilities.erase("canDelete")
		check(view.refresh(model) and view.inspection().deleteDisabled,"legacy no delete")
		model.capabilities.canDelete=true
		model.revision+=1
		check(view.refresh(model) and view.review_deletion(),"explicit re-enable")
		model.capabilities.canDelete=false
		model.revision+=1
		check(view.refresh(model) and not view.confirm_deletion(),"revoked permission")
		# Long opaque ID/name: button and confirm remain visible, never truncated identity.
		model.capabilities.canDelete=true
		model.characters[0].id="I".repeat(128)
		model.characters[0].name="Nombre".repeat(16)
		model.selectedId=model.characters[0].id
		model.revision+=1
		check(view.refresh(model) and view.review_deletion(),"long valid identity review")
		await settle()
		state=view.inspection()
		check(frame.encloses(state.deleteCancelRect) and frame.encloses(state.deleteConfirmRect),"long confirm layout")
		check(view._delete_id.text=="ID: "+model.selectedId and view._delete_name.text=="Personaje: "+model.characters[0].name,"full identity")
		view.hide()
		await settle()
		check(not view.inspection().deleteVisible and not view.confirm_deletion(),"hide cancels modal")
		view.show()
		await settle()
		check(view.inspection().stage.models==7,"stage returns")
		model.mode="create"
		model.revision+=1
		check(view.refresh(model),"11 create")
		check(view._creation.set_draft_name("Nueva prueba"),"draft")
		check(view._creation.can_review(),"multi-class with free cap")
		model.characters.append(F.character(100,"guerrero"))
		model.revision+=1
		check(view.refresh(model) and not view._creation.can_review() and not view.review_creation(),"12 blocks creation even stale mode")
		check(view._creation._availability.text.contains("Cupo completo"),"creation capacity notice")
		check(not view.confirm_creation() and signals.size()==2,"no unauthorized signal")
		# A cap smaller than 12 also applies in both modes.
		model.mode="select"
		model.characters.resize(7)
		model.capabilities.maxCharacters=7
		model.revision+=1
		check(view.refresh(model) and view.inspection().createDisabled,"provider smaller cap")
		view.queue_free()
		await settle()
		check(not is_instance_valid(view),"cleanup view")
		vp.queue_free()
		await settle()
		check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=baseline+3,"node cleanup")
	print("ROSTER12 ",checks-failures,"/",checks)
	quit(1 if failures else 0)
