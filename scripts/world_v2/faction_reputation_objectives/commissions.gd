extends RefCounted
const NPC = preload("res://scripts/world_npc_core/catalog.gd")
const Tasks = preload("res://scripts/world_v2/regional_objective_variants/objectives.gd")
# Optional local circles and narrative references, never new NPC placements.
const CIRCLES := [
	["Vigías del Vado","FAC-004","NPC-001","Abrir el paso","Reservarlo para la evacuación"],
	["Agrimensores del Salitre","FAC-003","NPC-003","Publicar las marcas","Confiarlas a los guías"],
	["Relevos del Hielo","FAC-010","NPC-005","Compartir el almacén","Conservar una reserva de invierno"],
	["Taller de las Esclusas","FAC-006","NPC-022","Restituir el riego","Reforzar primero el dique"],
	["Testigos del Último Arco","FAC-002","NPC-008","Exhibir las piezas","Sellar el archivo"]
]
static func catalog(act: int) -> Dictionary:
	if act<0 or act>=CIRCLES.size(): return {}
	var row: Array=CIRCLES[act]
	if NPC.get_faction(row[1]).is_empty() or NPC.get_character(row[2]).is_empty(): return {}
	var tasks := Tasks.catalog(act)
	if tasks.size()!=5: return {}
	var orders := []
	for i in 2:
		var id := "circle/%d/order/%d"%[act,i]
		var task: Dictionary=tasks[(act+i)%5]
		orders.append({"id":id,"objective":task.id,"hub":task.hub,"brief":task.brief,
			"requiresStanding":i,"choices":[{"id":id+"/open","label":row[3]},{"id":id+"/hold","label":row[4]}]})
	return {"id":"circle/"+str(act),"name":row[0],"reference":row[1],"npcRef":row[2],"orders":orders}

# Standing is an already confirmed narrative rank. No conversion or gain.
static func project(act: int, standing: Dictionary, available: Array, confirmed_npcs: Array) -> Dictionary:
	var spec := catalog(act)
	if spec.is_empty() or spec.npcRef not in confirmed_npcs or not Tasks.Routes.Rules.integer(standing.get(spec.reference),0,Tasks.Routes.Rules.MAX_SAFE): return {}
	var eligible := []
	for order in spec.orders:
		if order.requiresStanding<=standing[spec.reference] and order.objective in available: eligible.append(order)
	return {"circle":spec.id,"reference":spec.reference,"standing":standing[spec.reference],"orders":eligible,"runtimeEnabled":false}
