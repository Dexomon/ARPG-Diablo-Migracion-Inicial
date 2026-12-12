extends RefCounted
## B 092B hint and project are separate; never forward the raw object to UI.
static func project(evidence:Dictionary,hint:Dictionary={},discovery:Dictionary={})->Dictionary:
	if evidence.get("confirmed")!=true or evidence.get("accessConfirmed")!=true:return {}
	var id:String=str(evidence.get("variantId",""))
	if id.is_empty():return {}
	if evidence.get("discoveryConfirmed")==true and evidence.get("visible")==true and discovery.get("variantId")==id:
		var p=discovery.get("point")
		if p is Dictionary and p.get("x") is int and p.get("y") is int:
			return {"state":"discovered","point":Vector2i(p.x,p.y),"text":"Cámara opcional","runtimeEnabled":false}
	if evidence.get("clueConfirmed")==true and hint.get("variantId")==id and hint.get("clue") is String and not hint.clue.is_empty():
		return {"state":"clue","text":hint.clue,"runtimeEnabled":false}
	return {}
static func build_label(p:Dictionary)->Label:
	if p.get("runtimeEnabled")!=false or p.get("state") not in ["clue","discovered"] or not p.get("text") is String:return null
	var l:=Label.new()
	l.text=("◇ " if p.state=="clue" else "◆ ")+p.text
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",Color("#e9cd99"))
	return l
