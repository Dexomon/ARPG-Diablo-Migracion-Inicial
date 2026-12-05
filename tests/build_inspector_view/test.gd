extends SceneTree
const V=preload("../../scripts/build_inspector_view/inspector.gd")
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
	for cls in V.Classes.IDS:
		var sources:=[]
		for cat in ["afijo","set","gema","estrella"]:
			sources.append({"id":cat+"/1","source":"i","category":cat,"stat":"str","value":3})
		m={"characterId":"hero","revision":2,"cls":cls,"candidateId":"i","slot":"arma","targetSlot":"arma","twoHand":true,"twoHandVerified":true,"comparison":{"available":true,"metrics":[{"name":"DPS básico","old":12.5,"new":14},{"name":"Resistencia","old":4,"new":1}]},"before":[],"after":sources}
		v.configure(func():return m,func(_cmd):calls+=1;return true)
		if not v.panel.visible:v.toggle()
		var copy:=v.snapshot();copy.after.clear();ck(m.after.size()==4 and v.data.after.size()==4)
		var text:=""
		var quote:Button
		for row in v.rows.get_children():
			if row is Label:text+=row.text
			if row is Button:quote=row
		ck(text.contains("Aumenta (+1.5000)") and text.contains("Disminuye (-3.0000)") and text.contains("Vida máxima · desconocido") and text.contains("set/1"))
		for size in [Vector2i(960,540),Vector2i(1280,720)]:
			root.size=size;await process_frame;await process_frame
			ck(v.panel.size.x<=size.x and v.cancel.has_focus())
		quote.pressed.emit();m.revision+=1;v.submit();ck(calls==0)
		m.twoHandVerified=false;v.refresh();ck(not v.reason().is_empty())
		m.twoHandVerified=true;m.targetSlot="casco";v.refresh();ck(not v.reason().is_empty())
		m.targetSlot="arma";m.comparison={"available":false,"reason":"Clase incompatible"};v.refresh();ck(v.reason()=="Clase incompatible")
		m.after[0].value=INF;v.refresh();ck(v.data.is_empty())
	print("inspector errors=",errors);quit(int(errors!=0))
