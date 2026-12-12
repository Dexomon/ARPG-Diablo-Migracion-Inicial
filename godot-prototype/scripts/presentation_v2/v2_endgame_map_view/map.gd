extends VBoxContainer
const Expeditions=preload("res://scripts/world_v2/expedition_content/expedition_catalog.gd")
const Mutators=preload("res://scripts/world_v2/activity_mutators/mutator_data.gd")
static func project(e:Dictionary)->Dictionary:
	if e.get("confirmed")!=true or not e.get("planId") is String or not e.get("visibleZones") is Array or not e.get("accessConfirmed") is bool or not e.get("returnConfirmed") is bool:return {}
	var p:=Expeditions.get_plan(e.planId)
	if p.is_empty():return {}
	var difficulty=e.get("difficultyIndex")
	if not difficulty is int or difficulty<0 or difficulty>23:return {}
	var route:Array[String]=[]
	for zone in p.route:
		route.append(zone if zone in e.visibleZones else "No descubierto")
	var back:Array[String]=[]
	if e.returnConfirmed:
		for zone in p.returnRoute:back.append(zone if zone in e.visibleZones else "No descubierto")
	var names:Array[String]=[]
	var ids=e.get("confirmedMutatorIds",[])
	if not ids is Array or ids.size()>15:return {}
	for mid in ids:
		for m in Mutators.DATA:
			if m.id==mid and m.activityType==p.activityType and difficulty>=m.minDifficulty and not m.title in names:names.append(m.title)
	return {"title":p.title,"route":route,"returnRoute":back,"access":e.accessConfirmed,"returnConfirmed":e.returnConfirmed,"difficultyIndex":difficulty,"mutators":names,"status":str(e.get("status","Pendiente")),"runtimeEnabled":false}
func refresh(e:Dictionary)->void:
	for n in get_children():remove_child(n);n.queue_free()
	var p:=project(e)
	if p.is_empty():return
	for t in [p.title,"Acceso confirmado" if p.access else "Acceso no confirmado","Ruta: "+" → ".join(p.route),"Retorno: "+" → ".join(p.returnRoute) if p.returnConfirmed else "Retorno no confirmado","Dificultad: "+str(p.difficultyIndex),"Mutadores confirmados: "+", ".join(p.mutators),p.status]:
		var l:=Label.new();l.text=t;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
