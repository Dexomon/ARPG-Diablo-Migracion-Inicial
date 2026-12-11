extends RefCounted
## A supplies known destinations, allowed destinations and gate_near() identity.
## This class never calls journey.quote/commit, never determines availability.
static func markers(projection:Dictionary, known:Dictionary, allowed:Array, near_gate:Dictionary = {}, waypoint_near:bool = false)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var layout=projection.get("layout")
	if not layout is Dictionary or not layout.get("gates") is Array:return out
	for gate in layout.gates:
		if not gate is Dictionary:continue
		var id=str(gate.get("gateId",""))
		var dest=str(gate.get("toZone",""))
		if id.is_empty() or dest.is_empty() or not gate.get("x") is int or not gate.get("y") is int:continue
		var is_known=known.has(dest)
		var name_text=str(known[dest]) if is_known else "Frontera no disponible"
		var accessible=is_known and dest in allowed
		var state="access_confirmed" if accessible else ("unavailable" if is_known else "frontier")
		var near=str(near_gate.get("gateId",""))==id and str(near_gate.get("toZone",""))==dest
		out.append({"id":id,"kind":"gate","cell":Vector2i(gate.x,gate.y),"title":name_text,"status":state,"near":near,"symbol":"↗" if accessible else "×","caption":("Acceso confirmado por el piloto" if accessible else "Acceso no disponible"),"color":Color("#75c7a5") if accessible else Color("#c07a72")})
	var stone=projection.get("waypoint")
	if stone is Dictionary and not str(stone.get("id","")).is_empty() and stone.get("x") is int and stone.get("y") is int:
		out.append({"id":str(stone.id),"kind":"waypoint","cell":Vector2i(stone.x,stone.y),"title":"Piedra de tránsito","status":"landmark_only","near":waypoint_near,"symbol":"◆","caption":"Referencia visual; viaje no confirmado","color":Color("#77b9ec")})
	return out
