extends SceneTree
const Scene=preload("../../scenes/activity_board_view/results.tscn")
const Fixture=preload("fixture.gd")
var v=Scene.instantiate()
var requests:Array=[]
var checks:=0
var errors:=0
func ck(b:bool,msg:String)->void:
	checks+=1
	if not b:errors+=1;push_error(msg)
func content()->String:
	var labels:=""
	for child in v.ui.rows.get_children():
		if child is Label:labels+=child.text+"\n"
	return labels
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(v);v.action_requested.connect(func(r):requests.append(r))
	var m:=Fixture.model()
	var o:Dictionary=m.offers[2]
	var id:String=o.context.runId
	m.resultRunId=id;m.activeId=id;m.receipts=["activity-entry/"+id];m.capabilities={"abandon":true,"claim":true};m.largeText=true;m.highContrast=true
	o.status="active";o.deadlineMs=900000;o.progress=100
	ck(v.configure(m) and content().contains("15:00"),"reloj inicial")
	for size in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size;await process_frame;await process_frame
		ck(Rect2(Vector2.ZERO,Vector2(size)).encloses(v.ui.confirm.get_global_rect()) and v.ui.cancel.has_focus(),"layout")
	m.nowMs=60000;v.refresh(m);ck(content().contains("14:00"),"sólo reloj de autoridad")
	m.paused=true;v.refresh(m);ck(content().contains("En pausa") and v.ui.intent(o,"abandon").is_empty(),"pausa")
	m.paused=false;m.activeId="";m.revision+=1;o.status="failed";o.failureReason="abandon";v.refresh(m)
	ck(content().contains("Abandonada"),"abandono");o.failureReason="timeout";v.refresh(m);ck(content().contains("Tiempo agotado"),"timeout")
	o.status="won";o.progress=1000;o.claimReceipt="activity-result/"+id;m.revision+=1;v.refresh(m)
	ck(content().contains("Premio pendiente"),"victoria pendiente")
	var cmd:Dictionary=v.ui.intent(o,"claim")
	v.ui.choose(cmd,"");v.ui.submit();v.ui.choose(cmd,"");v.ui.submit()
	ck(requests==[cmd] and m.receipts.size()==1,"una solicitud sin premio")
	o.status="claimed";m.revision+=1
	ck(not v.refresh(m),"rechazo sin recibo")
	m.receipts.append(o.claimReceipt);o.paidText="Descripción de prueba confirmada";ck(v.refresh(m) and content().contains(o.paidText),"entrega registrada")
	ck(v.ui.intent(o,"claim").is_empty(),"no reclamar dos veces")
	var esc:=InputEventAction.new()
	esc.action="ui_cancel";esc.pressed=true;v._unhandled_input(esc)
	ck(requests.back()=={"kind":"back","revision":m.revision,"characterId":"demo"},"retorno")
	m.revision=0;ck(not v.refresh(m),"stale")
	print("resultado ",checks-errors,"/",checks);quit(int(errors!=0))
