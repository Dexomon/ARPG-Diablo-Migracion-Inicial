extends SceneTree
const P=preload("res://scripts/passive_design_core/passive_design.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok: failures+=1; push_error(msg)
func _initialize()->void:
	var rows:=P.list_proposals()
	ck(rows.size()==120,"120 genuine node IDs")
	var seen:Dictionary={}
	for row in rows:
		ck(not seen.has(row.id) and P.validate_proposal(row),"valid unique proposal")
		seen[row.id]=true
		ck(row.status=="experimental_not_active" and row.value>=0 and not row.source.is_empty(),"proposal not claimed as legacy")
		var corrupt:=row.duplicate(true)
		corrupt.value+=100
		ck(not P.validate_proposal(corrupt),"tampered proposal")
	var character=load("res://balance/character.gd") if ResourceLoader.exists("res://balance/character.gd") else null
	for cls in Classes.IDS:
		for level in [1,30,70]:
			var group:Array=[]
			var cost:=0
			for row in rows:
				if row.kind in ["clave","engarce","maestría"] or cost+row.cost>level: continue
				group.append(row.id)
				cost+=row.cost
			var preview:=P.preview(group,{},level)
			ck(not preview.is_empty() and preview.spent<=level,"budget "+cls)
			if character!=null:
				var mods:Array=[]
				for stat in preview.rawDeltas: mods.append({"id":"preview/"+stat,"source":"proposal","category":"proposal","stat":stat,"value":preview.rawDeltas[stat]})
				var base:Dictionary=character.evaluate(cls,level)
				var adjusted:Dictionary=character.evaluate(cls,level,mods)
				ck(not base.is_empty() and not adjusted.is_empty() and adjusted.effective.health>=base.effective.health,"Balance accepts positive hypothetical modifiers")
				ck(adjusted.effective.critChance<=.6 and adjusted.effective.cooldown<=.4 and adjusted.effective.reduction<=.25,"caps")
	ck(P.preview(["hierro-1","hierro-1"],{},70).is_empty(),"duplicate")
	ck(P.preview(["hierro-12"],{},1).is_empty(),"over budget")
	ck(P.preview(["hierro-10"],{},1).rawDeltas.is_empty(),"socket doesn't grant free modifier")
	ck(P.preview(["hierro-11"],{"hierro-11":"precisión"},1).rawDeltas.has("critChance"),"mastery choice")
	ck(P.proposed_node("foreign").is_empty(),"invalid")
	print("PASSIVE_DESIGN ",checks-failures,"/",checks)
	quit(1 if failures else 0)
