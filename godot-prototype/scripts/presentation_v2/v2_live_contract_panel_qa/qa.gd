extends RefCounted
const Audit=preload("res://scripts/presentation_v2/v2_runtime_parity_audit/audit.gd")
## Canonical board DTO, not the synthetic 104D activity offer DTO.
static func project(s:Dictionary,available:bool)->Dictionary:
	if not Audit.inspect("contracts",s).compatible or not s.active is Array or s.active.size()>5 or not s.boardId is String or s.boardId.is_empty():return {}
	var offers:Dictionary={}
	for o in s.offers:
		if not o is Dictionary or not o.get("id") is String or o.id.is_empty() or offers.has(o.id) or not o.get("goal") is int or o.goal<1 or not o.get("target") is String or o.get("kind") not in ["archetype","elite","activity"]:return {}
		offers[o.id]=o
	var progress:Dictionary={}
	for a in s.active:
		if not a is Dictionary or not offers.has(a.get("id")) or progress.has(a.id) or not a.get("progress") is int or a.progress<0 or a.progress>offers[a.id].goal:return {}
		progress[a.id]=a.progress
	var rows:Array[Dictionary]=[]
	for o in s.offers:
		var accepted:=progress.has(o.id)
		var amount:int=progress.get(o.id,0)
		rows.append({"id":o.id,"progress":amount,"goal":o.goal,"disabled":not available or accepted,"text":"Completado" if accepted and amount==o.goal else ("En curso" if accepted else "Aceptar"),"target":o.target})
	return {"boardId":s.boardId,"rows":rows,"rewardEnabled":false}
## Inspect the existing canonical panel. Never press a button or connect accept.
static func observe(panel:Control,expected:Dictionary,viewport:Rect2)->Dictionary:
	if not is_instance_valid(panel) or not panel.is_node_ready() or expected.is_empty():return {}
	var actual=panel.get("_rows")
	if not actual is Array or actual.size()!=5:return {}
	var errors:Array[String]=[]
	var outside:Array[String]=[]
	for i in range(5):
		var row:Dictionary=actual[i]
		var target:Dictionary=expected.rows[i]
		var button=row.get("button")
		var label=row.get("title")
		if not button is Button or not label is Label:errors.append("control:"+str(i));continue
		if row.get("id")!=target.id or button.disabled!=target.disabled or button.text!=target.text:errors.append("state:"+str(i))
		if not label.text.contains("%d/%d"%[target.progress,target.goal]):errors.append("progress:"+str(i))
		if not button.disabled and button.focus_mode==Control.FOCUS_NONE:errors.append("focus:"+str(i))
		if panel.is_visible_in_tree() and not viewport.encloses(button.get_global_rect()):outside.append(target.id)
	return {"errors":errors,"outside":outside,"focusOwner":str(panel.get_viewport().gui_get_focus_owner().name) if is_instance_valid(panel.get_viewport().gui_get_focus_owner()) else "","engineCertified":false}
