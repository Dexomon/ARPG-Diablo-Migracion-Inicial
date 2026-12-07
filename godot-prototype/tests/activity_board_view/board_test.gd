extends SceneTree
const Scene=preload("../../scenes/activity_board_view/board.tscn")
const Fixture=preload("fixture.gd")
var v=Scene.instantiate()
var received:Array=[]
var checks:=0
var errors:=0
func ck(ok:bool)->void:
	checks+=1
	if not ok:errors+=1;push_error(str(get_stack()))
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(v);v.action_requested.connect(func(r):received.append(r))
	var m:=Fixture.model()
	ck(v.configure(m) and received.is_empty())
	for size in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size;await process_frame;await process_frame
		ck(v.ui.cancel.has_focus() and Rect2(Vector2.ZERO,Vector2(size)).encloses(v.ui.confirm.get_global_rect()))
	var o:Dictionary=m.offers[2]
	var cmd:Dictionary=v.ui.intent(o,"start")
	v.ui.choose(cmd,"");m.nowMs=16;ck(v.refresh(m));v.ui.submit();v.ui.submit()
	ck(received==[cmd] and m.receipts.is_empty())
	m.revision+=1;v.refresh(m);v.ui.choose(v.ui.intent(o,"quote"),"")
	o.context.stones=0;v.refresh(m);v.ui.submit();ck(received.size()==1 and v.ui.card_status(o)=="Bloqueada")
	o.availability="pending";v.refresh(m);ck(v.ui.card_status(o)=="Pendiente")
	m.error="Oferta retirada";v.refresh(m);ck(v.ui.detail.text==m.error)
	m.revision=0;ck(not v.refresh(m) and not v.ui.panel.visible)
	m.revision=3;o.context.activityType="inventada";ck(not v.refresh(m))
	print("tablero ",checks-errors,"/",checks);quit(int(errors!=0))
