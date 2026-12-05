extends SceneTree
const V=preload("../../scripts/progression_view/progression_view.gd")
var v:=V.new()
var m:Dictionary
var calls:=0
var errors:=0
func ck(ok:bool)->void:
	if not ok:errors+=1;push_error(str(get_stack()))
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(v)
	for cls in V.Rebirth.CLASSES:
		var a:={"cls":cls,"characterId":"p","revision":1,"rebirthCount":0,"level":70,"paragonRank":100,"ruleset":"legacy-v43"}
		m={"characterId":"p","revision":1,"progression":{"level":70,"paragonRank":100},"preview":{},"authority":a,"snapshot":a.duplicate()}
		v.configure(func():return m,func(_q):calls+=1;return false)
		if not v.panel.visible:v.toggle()
		for size in [Vector2i(960,540),Vector2i(1280,720)]:
			root.size=size;await process_frame;await process_frame
			ck(v.panel.size.x<=size.x and v.cancel.has_focus())
		v.prepare();ck(v.detail.text.contains("Se reinician") and v.pending.quote.allowed)
		var before:=calls
		v.submit();ck(calls==before+1 and v.detail.text.contains("rechazada") and a.paragonRank==100)
		v.prepare();m.revision=2;v.submit();ck(calls==before+1)
		m.revision=1;a.ruleset="pendiente";v.refresh();v.prepare();ck(v.pending.is_empty())
		a.ruleset="legacy-v43";a.level=69;m.progression.level=69;v.refresh();v.prepare();ck(v.pending.is_empty())
		ck(v._value(null)=="desconocido" and v._value(0)=="0")
	print("progression view errors=",errors);quit(int(errors!=0))
