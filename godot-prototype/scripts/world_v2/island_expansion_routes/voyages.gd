extends RefCounted
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
# Each row names a departure act, then two abstract stops. No live zone IDs.
const LINES := [
	[0,"Ría del Mimbre","Bosque de mareas","Baliza del vado","Cabo Hueco","Acantilado húmedo","Nido del vigía"],
	[2,"Lomo de Nácar","Plataforma de hielo","Boyas de cobre","Diente Norte","Glaciar","Refugio del sondeador"],
	[3,"Caleta del Reloj","Dique de piedra","Compuerta del este","Aguja Partida","Arrecife","Faro hundido"]
]
static func route(line: int, level: int, accessible: Array, permits: Array) -> Dictionary:
	if line<0 or line>=LINES.size(): return {}
	var spec: Array=LINES[line]
	var port := "hub/act-"+str(spec[0])
	var coast := "f"+str(spec[0])
	if Travel.route(port,coast,0,level,accessible).is_empty() or Travel.route(coast,port,0,level,accessible).is_empty(): return {}
	var nodes := [coast]
	var stops := []
	for i in 2:
		var id := "islet/%d/%d"%[line,i]
		if id not in permits or not Travel.World.get_region(id).is_empty(): return {}
		stops.append({"id":id,"name":spec[1+i*3],"biome":spec[2+i*3],"landmark":spec[3+i*3],
			"previous":nodes.back(),"milestone":"survey" if i==0 else "confirmed_beast"})
		nodes.append(id)
	var back := nodes.duplicate()
	back.reverse()
	return {"port":port,"embark":coast,"outbound":nodes,"return":back,"regions":stops,"runtimeEnabled":false,"travelAllowed":false}
