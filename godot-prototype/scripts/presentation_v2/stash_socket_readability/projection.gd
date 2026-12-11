extends RefCounted
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const LOCATIONS := {"bag":"Mochila","stash":"Alijo","equipped":"Equipado"}
static func project(row:Dictionary)->Dictionary:
	if not row.get("id") is String or row.id.is_empty() or not row.get("name") is String or row.name.strip_edges().is_empty():
		return {}
	if row.get("slot") not in SLOTS or not LOCATIONS.has(row.get("location")) or not row.get("favorite") is bool or not row.has("sockets"):
		return {}
	var sockets=row.sockets
	var text:="Engarces: sin datos"
	if sockets!=null:
		if not sockets is Array or sockets.size()>3:return {}
		var lines:=PackedStringArray()
		for i in range(sockets.size()):
			var gem=sockets[i]
			if gem==null:
				lines.append("%d. ◇ Libre"%(i+1))
			elif gem is Dictionary and gem.get("type") is String and not gem.type.strip_edges().is_empty() and gem.get("rank") is int and gem.rank>0:
				lines.append("%d. ◆ %s · R%d"%[i+1,gem.type,gem.rank])
			else:return {}
		text="Sin engarces" if lines.is_empty() else "\n".join(lines)
	return {"id":row.id,"title":("★ " if row.favorite else "")+row.name,"location":LOCATIONS[row.location],"locationId":row.location,"slot":row.slot,"favorite":row.favorite,"socketText":text}
static func snapshot(data:Dictionary)->Dictionary:
	if data.get("confirmed")!=true or not data.get("revision") is int or data.revision<0 or not data.get("rows") is Array or data.rows.size()>512:
		return {}
	var seen:={}
	var rows:Array[Dictionary]=[]
	for row in data.rows:
		if not row is Dictionary:return {}
		var p:=project(row)
		if p.is_empty() or seen.has(p.id):return {}
		seen[p.id]=true
		rows.append(p)
	return {"revision":data.revision,"rows":rows}
