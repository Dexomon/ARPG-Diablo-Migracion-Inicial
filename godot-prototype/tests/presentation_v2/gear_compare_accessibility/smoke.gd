extends SceneTree
const Readout = preload("res://scripts/presentation_v2/gear_compare_accessibility/comparison_readout.gd")
const Rows = preload("res://scripts/presentation_v2/gear_compare_accessibility/comparison_rows.gd")
const Classes = ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _metric(name:String,a:float,b:float)->Dictionary:return {"name":name,"old":a,"new":b}
func _run()->void:
	var panel:=Rows.new()
	root.add_child(panel)
	for i in range(Classes.size()):
		var base:=float(i+1)
		var dto:={"available":true,"metrics":[_metric("Resistencia",0,5),_metric("Vida máxima",99*base,99*base),_metric("Armadura",8*base,7*base),_metric("DPS básico",10*base,12*base)]}
		var original:=dto.duplicate(true)
		var v:=Readout.project(dto)
		check(v.available and v.rows.size()==4 and v.rows[0].name=="DPS básico","canonical order "+Classes[i])
		check(v.rows[0].symbol=="+" and v.rows[0].word=="Aumenta" and v.rows[1].symbol=="=" and v.rows[3].symbol=="−","sign not color")
		check(v.rows[2].old==0 and v.rows[2].new==5 and not v.rows[2].caption.contains("%"),"zero baseline no percentage")
		check(v.rows[0].summary.contains("+20.0%") and v.rows[2].summary.contains("+5.00"),"percentage and zero-baseline absolute change retained")
		check(dto==original,"read-only DTO")
		panel.refresh(dto)
		var focus:=panel.metric_control("DPS básico")
		focus.grab_focus()
		panel.refresh(dto)
		check(panel.metric_control("DPS básico")==focus and root.gui_get_focus_owner()==focus,"stable keyboard focus")
		check(focus.focus_mode==Control.FOCUS_ALL and (focus.get_node("MetricText") as Label).text.contains("Aumenta"),"readable keyboard row")
	var malformed:={"available":true,"metrics":[_metric("DPS básico",1,2),_metric("DPS básico",2,3),_metric("Resistencia",0,1),_metric("Vida máxima",NAN,4),_metric("Armadura",1,INF)]}
	var v:=Readout.project(malformed)
	check(v.available and v.rows.size()==1 and v.rows[0].name=="Resistencia","partial and duplicate rejected")
	panel.refresh(malformed)
	check(panel.metric_control("DPS básico")==null and panel.metric_control("Resistencia")!=null,"stale removed")
	v=Readout.project({"available":true,"metrics":[_metric("DPS básico",10.00001,10.00009)]})
	check(v.rows[0].caption.contains("10.000010") and v.rows[0].caption.contains("10.000090"),"precision when two decimals hide change")
	v=Readout.project({"available":false,"reason":"Clase no compatible"})
	check(not v.available and v.reason=="Clase no compatible","authority unavailable reason")
	panel.refresh({"available":false,"reason":"Clase no compatible"})
	check(panel.metric_control("Resistencia")==null,"unavailable clears old values")
	panel.clear()
	check(panel.metric_control("DPS básico")==null and not Readout.project(null).available,"detach cleanup")
	panel.free()
	print("GODOT-132D: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
