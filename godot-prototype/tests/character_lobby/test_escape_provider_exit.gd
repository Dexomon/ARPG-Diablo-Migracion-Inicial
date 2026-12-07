extends SceneTree
# Integration QA: run in disposable copy AFTER applying A's exact #136 Escape
# method. 015D deliberately does not change _unhandled_key_input in source.
const Lobby=preload("res://scenes/character_lobby/character_lobby.tscn")
const F=preload("res://tests/character_lobby/fixtures.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void: call_deferred("run")
func press(vp:Viewport,key:Key)->void:
	var e:=InputEventKey.new()
	e.keycode=key
	e.pressed=true
	vp.push_input(e)
	var up:=e.duplicate() as InputEventKey
	up.pressed=false
	vp.push_input(up)
func settle()->void:
	await process_frame
	await process_frame
	await process_frame
func run()->void:
	var probe:=Lobby.instantiate()
	var code:String=probe.get_script().source_code
	probe.free()
	var method:=code.substr(code.find("func _unhandled_key_input"))
	method=method.substr(0,method.find("\nfunc inspection"))
	if not method.contains("viewport.set_input_as_handled()") or not method.contains("var viewport := get_viewport()"):
		push_error("QA requiere el método exacto de hotfix 041A; no ejecutar sobre base aislada sin ensamble.")
		quit(1)
		return
	for mode in ["select","select_modal","create","delete_confirm"]:
		var vp:=SubViewport.new()
		vp.size=Vector2i(960,540)
		root.add_child(vp)
		var view:=Lobby.instantiate()
		var model:=F.model(7,0,99,true) if mode!="create" else F.creation(99,0,-1)
		model.capabilities.canDelete=true
		check(view.configure(model),"fixture config")
		vp.add_child(view)
		await settle()
		var intents:Array=[]
		view.action_requested.connect(func(intent):
			intents.append(intent.duplicate(true))
			# Actual synchronous navigation: detached now, queued for destruction.
			vp.remove_child(view)
			view.queue_free())
		if mode=="select_modal":
			check(view.review_deletion(),"modal opens")
			press(vp,KEY_ESCAPE)
			check(view.is_inside_tree() and intents.is_empty() and not view.inspection().deleteVisible,"modal Escape does not navigate")
		elif mode=="create":
			check(view._creation.set_draft_name("Fixture") and view.review_creation(),"review opens")
			press(vp,KEY_ESCAPE)
			check(view.is_inside_tree() and intents.is_empty() and not view._creation.is_reviewing(),"create Escape edits review")
		if mode=="delete_confirm":
			check(view.review_deletion() and view.confirm_deletion(),"confirm sync exit")
			check(intents.size()==1 and intents[-1].kind=="delete_character","exact delete intent")
		else:
			press(vp,KEY_ESCAPE)
			check(intents.size()==1 and intents[-1]=={"kind":"back","revision":99},"exact back intent")
		check(not view.is_inside_tree() and view.get_viewport()==null,"provider synchronously detached")
		await settle()
		check(not is_instance_valid(view),"provider frees safe")
		vp.queue_free()
		await settle()
	print("LOBBY_ESCAPE_041A ",checks-failures,"/",checks)
	quit(1 if failures else 0)
