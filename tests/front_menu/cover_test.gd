extends SceneTree
const Scene=preload("../../scenes/front_menu/cover.tscn")
var view=Scene.instantiate()
var requests:Array=[]
var checks:=0
var errors:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:errors+=1;push_error(msg)
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(view)
	view.action_requested.connect(func(r):requests.append(r.duplicate(true)))
	var model:={"revision":2,"status":"ready","canContinue":true,"lastCharacter":{"id":"p","name":"Alba","classId":"paladín","level":70,"difficultyLabel":"Maestro"},"capabilities":{},"options":{}}
	ck(view.configure(model),"válido")
	model.lastCharacter.name="otro"
	ck(view.summary.text.contains("Alba") and requests.is_empty(),"copia")
	for size in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size;await process_frame;await process_frame
		for b in view.buttons.values():
			ck(Rect2(Vector2.ZERO,Vector2(size)).encloses(b.get_global_rect()),"clipping "+b.text)
		ck(view.buttons["continue"].has_focus(),"foco inicial")
	view.buttons["continue"].pressed.emit()
	ck(requests==[{"kind":"continue","revision":2}],"continuar")
	view.buttons.quit.pressed.emit()
	ck(view.cancel_button.has_focus() and requests.size()==1,"confirmación")
	var esc:=InputEventAction.new()
	esc.action="ui_cancel";esc.pressed=true
	view._unhandled_input(esc)
	ck(view.buttons.quit.has_focus() and not view.decision.visible,"retorno")
	view.buttons.quit.pressed.emit();model.revision=3;view.refresh(model);view._confirm_quit()
	ck(requests.size()==1,"confirmación caducada")
	view.buttons.quit.pressed.emit();view._confirm_quit()
	ck(requests.back()=={"kind":"quit","revision":3},"salir confirmado")
	for state in ["empty","corrupt","blocked","loading","disabled","error"]:
		model.revision+=1;model.status=state;model.lastCharacter={};model.canContinue=false
		ck(view.refresh(model),"estado "+state)
		view.buttons["continue"].pressed.emit()
		ck(requests.size()==2 and view.buttons["continue"].disabled,"bloqueo")
	model.revision=0
	ck(not view.refresh(model),"revisión vieja")
	print("portada ",checks-errors,"/",checks);quit(int(errors!=0))
