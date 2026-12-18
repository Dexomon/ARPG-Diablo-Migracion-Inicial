extends RefCounted
const Chains = preload("res://scripts/world_v2/event_chains/event_chains.gd")
const Routes = preload("res://scripts/world_v2/campaign_objective_routes/objective_routes.gd")
# Optional survey briefs, never campaign progression or item definitions.
const BRIEFS := [
	["Cartografiá los vados entre raíces","Defendé el puente de los vigías","Guiá a los mineros entre los troncos huecos","Cotejá la marca del relicario con el arco cubierto de musgo","Seguí las luces del sendero anegado"],
	["Marcá el cruce a sotavento de la cantera","Protegé el campamento de los salineros","Buscá al guía perdido en la ceniza","Reconstruí el dibujo del sello calcinado","Localizá la última señal de la caravana"],
	["Buscá un paso entre las cornisas","Sostené el puesto de las campanas heladas","Escoltá al equipo de sondeo hasta el refugio","Compará la impronta de hielo con la piedra votiva","Relevá las grietas bajo el mirador"],
	["Trazá el desvío del acueducto","Protegé el relevo de la muralla","Sacá al escriba del depósito hundido","Identificá el fragmento de bronce en el patio","Inspeccioná las marcas de la esclusa"],
	["Medí la separación entre las agujas de roca","Resguardá el campamento del borde","Recuperá a los exploradores de la galería oscura","Buscá la contraparte del sello de obsidiana","Señalá el camino de vuelta desde la falla"]
]
const STEPS := [["explore","f","tower","trail"],["defense","c","camp","enclave"],
	["rescue","m","shelter","camp"],["relic","r","ruin","altar"],["explore","h","tower","threshold"]]

static func catalog(act: int) -> Array:
	var result := []
	if act<0 or act>=BRIEFS.size(): return result
	for i in STEPS.size():
		var row: Array=STEPS[i]
		var zone: String=row[1]+str(act)
		var id := "survey/%s/%s"%[zone,row[0]]
		var stages := []
		for stage in [2,3]:
			var site := Routes.Sites.get_site("site/"+zone+"/"+row[stage])
			if site.get("zoneId")!=zone or site.kind=="secret": return []
			stages.append({"id":id+"/"+str(stage-1),"siteId":site.id,"kind":"inspect" if stage==2 else row[0]})
		result.append({"id":id,"zone":zone,"brief":BRIEFS[act][i],"stages":stages,"hub":"hub/act-"+str(act)})
	return result

static func project(id: String, m: Dictionary, player_level: int, access: Array, available_sites: Array) -> Dictionary:
	var act: int=Routes.World.get_region(m.get("zoneId","")).get("actIndex",-1)
	for task in catalog(act):
		if task.id!=id or task.zone!=m.zoneId: continue
		var outbound := Chains.Travel.route(task.hub,task.zone,m.seed,player_level,access)
		var back := Chains.Travel.route(task.zone,task.hub,m.seed,player_level,access)
		if outbound.is_empty() or back.is_empty() or not Routes.Fixture.audit(m).get("valid",false): return {}
		var anchors := {}
		for site in m.sites: anchors[site.siteId]=Vector2i(site.x,site.y)
		var gates := {}
		for g in m.gates: gates[g.toZone]=Vector2i(g.x,g.y)
		if not gates.has(outbound.nodes[-2]) or not gates.has(back.nodes[1]): return {}
		var current: Vector2i=gates[outbound.nodes[-2]]
		for stage in task.stages:
			if stage.siteId not in available_sites or not anchors.has(stage.siteId): return {}
			stage["path"]=Routes.Secret._path(m,current,anchors[stage.siteId],{})
			if stage.path.is_empty(): return {}
			current=anchors[stage.siteId]
		var exit := Routes.Secret._path(m,current,gates[back.nodes[1]],{})
		if exit.is_empty(): return {}
		return {"task":task,"outbound":outbound.nodes,"exit":exit,"return":back.nodes,"runtimeEnabled":false}
	return {}
