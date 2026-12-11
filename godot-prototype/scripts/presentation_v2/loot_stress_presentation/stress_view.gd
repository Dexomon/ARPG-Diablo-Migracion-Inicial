extends "res://scripts/presentation_v2/loot_identity_parity/loot_parity.gd"
## 060D alternative: validate/cull before loading art. No lost near pickups.
func plan(snapshot:Dictionary)->Dictionary:
	var visit=snapshot.get("visitId")
	var revision=snapshot.get("revision")
	var entries=snapshot.get("entries")
	var origin=snapshot.get("viewOrigin")
	if snapshot.get("confirmed")!=true or not Presentation.valid_id(visit) or not revision is int or revision<0 or not entries is Array or entries.size()>CAP or not origin is Vector3 or not origin.is_finite():return {}
	if visit==_visit and revision<=_revision:return {}
	var same:bool=visit==_visit
	var seen:Dictionary={}
	var candidates:Array[Dictionary]=[]
	var far:=0
	var collected:=0
	for row in entries:
		if not row is Dictionary or row.get("confirmed")!=true or not row.get("identity") is Dictionary:return {}
		var d:=_catalog.ground(row)
		if d.is_empty() or seen.has(d.id):return {}
		seen[d.id]=true
		if d.state=="collected":
			collected+=1
			continue
		var radius:=HIDE if same and _visible.has(d.id) else SHOW
		var distance:float=d.position.distance_squared_to(origin)
		if distance>radius*radius:
			far+=1
			continue
		candidates.append({"row":row,"distanceSq":distance})
	var rows:Array[Dictionary]=[]
	var next_visible:Dictionary={}
	var fallback:=0
	for entry in candidates:
		var d:=describe(entry.row)
		if d.is_empty():return {}
		d["distanceSq"]=entry.distanceSq
		next_visible[d.id]=true
		if d.fallback or d.texture==null:fallback+=1
		rows.append(d)
	var ordered:=rows.duplicate()
	ordered.sort_custom(func(a,b):
		if (a.state=="focused")!=(b.state=="focused"):return a.state=="focused"
		if a.rank!=b.rank:return a.rank>b.rank
		if a.distanceSq!=b.distanceSq:return a.distanceSq<b.distanceSq
		return String(a.id)<String(b.id))
	var priority:=ordered.map(func(r):return r.id)
	_visit=visit
	_revision=revision
	_visible=next_visible
	return {"rows":rows,"priorityIds":priority,"visible":rows.size(),"far":far,"collected":collected,"budgetOmitted":0,"visitId":visit,"revision":revision,"describeCalls":candidates.size(),"fallbackCount":fallback}
