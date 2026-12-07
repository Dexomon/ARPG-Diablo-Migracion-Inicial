extends SceneTree
const Scene=preload("../../scenes/front_menu/options.tscn")
var v=Scene.instantiate()
var signals:Array=[]
var checks:=0
var errors:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:errors+=1;push_error(msg)
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(v);v.action_requested.connect(func(r):signals.append(r))
	var m:={"revision":4,"page":"options","status":"ready","capabilities":{"master":true,"fullscreen":true,"admin":true},"options":{"master":11,"fullscreen":true}}
	ck(v.configure(m) and signals.is_empty(),"configure")
	for size in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size;await process_frame;await process_frame
		for b in [v.back,v.apply,v.defaults,v.tabs]:ck(Rect2(Vector2.ZERO,Vector2(size)).encloses(b.get_global_rect()),"layout")
	v.defaults.pressed.emit()
	ck(v.cancel.has_focus() and signals.is_empty(),"restaurar pendiente")
	v.cancel.pressed.emit();ck(signals.is_empty(),"cancelar")
	v.apply.pressed.emit();v.confirm.pressed.emit();v._send()
	ck(signals==[{"kind":"apply_options","revision":4,"values":{"master":80,"fullscreen":false}}] and m.options.master==11,"aplicar una vez")
	m.revision=5;m.status="error";m.errorMessage="No se pudo escribir"
	v.refresh(m);ck(v.note.text==m.errorMessage and v.apply.disabled,"error")
	m.revision=6;m.status="ready";v.refresh(m);v._ask("admin");m.revision=7;v.refresh(m);v._send()
	ck(signals.size()==1,"admin stale")
	v._ask("admin");v._send();ck(signals.back()=={"kind":"admin","revision":7},"admin confirmado")
	for page in ["help","credits"]:
		m.revision+=1;m.page=page;v.refresh(m);v._ask("admin")
		ck(not v.admin.is_inside_tree() and v.operation=="" and not v.defaults.visible,"admin aislado")
		v.back.pressed.emit();ck(signals.back().kind=="back","volver")
	m.revision+=1;m.page="options";m.capabilities={};v.refresh(m)
	ck(v.defaults.disabled and not v.volume.visible and not v.admin.is_inside_tree(),"sin capacidades")
	m.capabilities.master=true;m.options.master=101
	ck(not v.refresh(m) and v.apply.disabled,"entrada inválida")
	print("opciones ",checks-errors,"/",checks);quit(int(errors!=0))
