extends SceneTree
## QA/planning generator ONLY. No runtime map generation for v2.
const W := preload("res://scripts/world_core/world_catalog.gd")
const R := preload("res://scripts/region_core/region_catalog.gd")
const G := preload("res://scripts/region_core/region_generator.gd")
const V := preload("res://scripts/region_core/region_validator.gd")
const S := preload("res://scripts/open_world_content/catalog.gd")
const L := preload("res://scripts/landmark_core/catalog.gd")
const C := preload("res://scripts/regional_activity_content/catalog.gd")
const PILOT := ["f0","c0"]
# Order by campaign proximity and physical risk; not an unlock rule.
const ORDER := ["r0","h0","m0","s0","l0","f1","c1","r1","h1","m1","s1","l1",
	"f2","c2","r2","h2","m2","s2","l2","f3","c3","r3","h3","m3","s3","l3",
	"f4","c4","r4","h4","m4","s4","l4"]
# area ratio permille min/max, added environmental feature budget, route pair, short visual structure.
const STRATEGY := {
	"field":[1900,2200,6,14,"camino de posta","circuito por borde de claros","cruce con mirador, divisiones de terreno y patios de oficios"],
	"cave":[1800,2200,5,10,"galería de cartógrafos","sendero de estratos","cámaras escalonadas con dos conexiones y nichos"],
	"house":[1700,2100,4,8,"vestíbulo y patio","pasaje de servicio","alas de habitaciones, patio y corredor de regreso"],
	"lair":[1300,1700,3,6,"atrio al recinto","circuito de reconocimiento","anillo previo al jefe; no atajo que eluda objetivo"],
	"ruins":[1800,2200,5,10,"avenida de pilares","claustro lateral","plazas partidas, arcos fuera de pasos y retornos"],
	"mine":[1700,2200,4,9,"galería de extracción","galería de inspección","ramales que se reúnen sin falso pozo transitable"],
	"basement":[1600,2000,3,7,"corredor de inventario","nave de servicio","almacenes y anillo corto, sin sótano adicional"]}
const BIOME_MOTIFS := {
	"forest":["raíces antiguas, corteza y alisos","rastros de resina y talla de madera"],
	"ash":["velos de polvo, arcilla y arenisca","rastros de tela basta y cántaros"],
	"frost":["estratos de hielos, pedernal y líquenes","rastros de lana, madera y reservas"],
	"citadel":["contrafuertes, dovelas y pizarra","rastros de escritura y bancadas de oficio"],
	"abyss":["vidrio negro, basalto y ceniza roja","rastros de escoria y piedras trabajadas"]}
# One distinct exploration beat per non-pilot region. Descriptive candidates,
# no actual NPC, safe zone, new gate, settlement or changed lore.
const BEATS := {
	"r0":"La arcada rota guía al claustro; la columna hendida marca el regreso.",
	"h0":"Patio de las teas como cruce entre trabajo de tonelería y estancias vacías.",
	"m0":"Las terrazas de mineral verde preceden a dos ramales de inspección reunidos.",
	"s0":"Arcos del alambique, barriles y corredor de servicio que regresa al inventario.",
	"l0":"Surcos en piedra antes del recinto; agujas de corteza señalan el retorno sin eludir al jefe.",
	"f1":"Dorsal de cobre como silueta; lonas y cántaros entre posta y borde de salinas.",
	"c1":"Venero de arcilla y cascada petrificada organizan un circuito bajo roca.",
	"r1":"Losas del canal y pilar de cal enlazan atrio, explanada y ruinas laterales.",
	"h1":"Telar seco y tendal de alfareros delimitan dos patios de registro.",
	"m1":"Terrazas oscuras de carbón contrastan con el ramal ocre, que vuelve al cruce.",
	"s1":"Nave del grano y mojón de depósitos orientan dos accesos a la misma estancia.",
	"l1":"Estela de ceniza visible desde la llegada; dientes de arenisca enmarcan el anillo previo.",
	"f2":"Cresta blanca como faro; trineos y paños en patios protegidos, restos del deshielo.",
	"c2":"Salón ancho de escarchas y velo de hielo separan la galería y su alternativa.",
	"r2":"Pedernal y líquenes en dos líneas de arcadas; pilares indican el cruce común.",
	"h2":"Patio de pieles y galería de remos diferencian alas de trabajo y descanso.",
	"m2":"Terrazas de cuarzo y veta de nevada conducen a una cámara de inspección.",
	"s2":"Reservas y tinajas permiten un circuito corto de despensas y señales de inventario.",
	"l2":"Estela del ventisquero y espolones señalan el límite previo al único jefe.",
	"f3":"Contrafuertes visibles sobre patios de escribas; plaza de balanzas y dovelas.",
	"c3":"Bóveda de cantera y cortina de pizarra revelan dos aproximaciones a la galería.",
	"r3":"Registro en arcadas; columna de peldaños como señal de regreso, no escalera funcional.",
	"h3":"Bisagras y bancos de taller señalan el patio hacia las habitaciones laterales.",
	"m3":"Hierro oscuro y argollas con dos circuitos de inspección a distinta vista.",
	"s3":"Alacenas y aldabas diferencian depósitos y corredores de servicio.",
	"l3":"Escudo de piedra como umbral visual; dentellones delimitan el circuito previo.",
	"f4":"Cresta de obsidiana; bóvedas y escorias entre mirador y restos de puente de basalto.",
	"c4":"Bóveda de escorias y vidrio negro orientan caminos alrededor de nichos sólidos.",
	"r4":"Arcadas de polvo rojo; columna de grieta fuera del paso transitable.",
	"h4":"Braseros inertes y crisoles delimitan patios, sin comercio ni fuego interactivo.",
	"m4":"Terrazas de escoria y veta del fulgor, ramales que convergen en punto de inspección.",
	"s4":"Nave de crisoles y mojón negro marcan el circuito de almacén.",
	"l4":"Estela roja y agujas de basalto señalan el recorrido anular previo al jefe."}
const ARRIVAL := {"field":"town","cave":"field","house":"field","lair":"field","ruins":"field","mine":"cave","basement":"house"}
var checks:=0
var failed:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<=30: printerr("FAIL ",label)
func floor_count(layout:Dictionary)->int:
	var value:=0
	for row in layout.tiles:
		for x in row:
			if x==0: value+=1
	return value
func plan(zone:String,index:int)->Dictionary:
	var r:=R.get_region(zone)
	var tile_size:=9 if r.kind=="field" else 6
	var strategy:Array=STRATEGY[r.kind]
	var arrival:String="town" if r.kind=="field" and r.actIndex==0 else "f"+str(r.actIndex-1) if r.kind=="field" else ARRIVAL[r.kind].substr(0,1)+str(r.actIndex)
	# house uses h; cave uses c; field uses f. Preserve every v1 edge.
	var gates:Array[Dictionary]=[]
	for to in W.list_neighbors(zone):
		var g:=W.get_gate(zone,to)
		gates.append({"id":g.id,"toZone":to,"returnGateId":g.returnGateId,"role":"arrival-return" if to==arrival else "canonical-link"})
	var sites:Array[Dictionary]=[]
	var visible_count:=0
	for s in S.list_for_zone(zone):
		sites.append({"id":s.id,"kind":s.kind,"visibility":"authority-discovery-only" if s.kind=="secret" else "after-discovery"})
		if s.kind!="secret": visible_count+=1
	var landmarks:Array[Dictionary]=[]
	for lm in L.list_for_zone(zone):
		landmarks.append({"id":lm.id,"name":lm.name,"kind":lm.kind,"motif":lm.motif})
	var proposals:Array[String]=[]
	for row in C.list_for_zone(zone,42,r.minLevel,3):
		if not row.templateId in proposals: proposals.append(row.templateId)
	proposals.sort()
	var samples:Array[Dictionary]=[]
	for seed_value in [0,42,713,4294967295]:
		var diff:=0 if seed_value%2==0 else 3
		var level:int=r.minLevel if diff==0 else r.maxLevel
		var m:=G.generate(zone,seed_value,level,diff)
		check(V.validate(m),"baseline valid")
		var floors:=floor_count(m)
		var lo:=ceili(float(floors)*strategy[0]/1000.0)
		var hi:=floori(float(floors)*strategy[1]/1000.0)
		var archetypes:Dictionary={}
		for spawn in m.spawns: archetypes[spawn.archetype]=archetypes.get(spawn.archetype,0)+1
		samples.append({"seed":seed_value,"level":level,"difficultyIndex":diff,"width":m.width,"height":m.height,
			"baseFloorCells":floors,"baseWalkableM2":floors*tile_size*tile_size,"targetMinFloorCells":lo,"targetMaxFloorCells":hi,
			"targetMinM2":lo*tile_size*tile_size,"targetMaxM2":hi*tile_size*tile_size,"baseSpawnCount":m.spawns.size(),
			"baseArchetypeCounts":archetypes,"minVisibleMarkersPer10000M2":float(visible_count+landmarks.size()+strategy[2])*10000.0/(hi*tile_size*tile_size),
			"minBaseSpawnsPer10000M2":float(m.spawns.size())*10000.0/(hi*tile_size*tile_size)})
	return {"zoneId":zone,"name":W.get_zone(zone).name,"kind":r.kind,"biome":r.biome,"actIndex":r.actIndex,"priority":index+1,
		"levelMin":r.minLevel,"levelMax":r.maxLevel,"tileSizeReference":tile_size,"arrivalFrom":arrival,
		"gates":gates,"sites":sites,"landmarks":landmarks,"activityTemplateCandidates":proposals,
		"identity":{"terrain":BIOME_MOTIFS[r.biome][0],"environmentalStory":BIOME_MOTIFS[r.biome][1],"composition":strategy[6],
			"explorationBeat":BEATS[zone],"orientationLandmarkId":landmarks[0].id,"primaryRoute":strategy[4],"alternateRoute":strategy[5],
			"routePolicy":"paired-before-boss" if r.kind=="lair" else "paired-rejoining",
			"settlementCandidate":sites.filter(func(s:Dictionary)->bool:return s.kind=="enclave")[0].id,
			"settlementPolicy":"abandoned-candidate-no-service","secretPolicy":"hidden-until-authority-discovery",
			"encounterPolicy":"keep-all-bases-and-boss-no-new-actors",
			"bossPolicy":"unique-boss-retain-access" if r.kind=="lair" else "no-new-boss"},
		"criteria":{"areaRatioPermilleMin":strategy[0],"areaRatioPermilleMax":strategy[1],"addedFeatureMin":strategy[2],"addedFeatureMax":strategy[3],
			"maxBfsDistanceCells":24,"softBfsDistanceCells":18 if r.kind=="field" else 16,
			"annexNonBossBaseMinPermille":350,"annexNonBossBaseMaxPermille":550,"maxCells":8192,"maxWidth":128,"maxHeight":64,"minSpawnArrivalManhattan":4,"minPoiClearance":3,
			"independentRoutePairs":1,"gateCount":gates.size(),"canonicalSites":sites.size(),"canonicalLandmarks":landmarks.size()},
		"samples":samples}
func validate_plans(rows:Array)->void:
	var seen:Dictionary={"f0":true,"c0":true,"town":true}
	var all_ids:= {}
	var beats:Dictionary={}
	for row in rows:
		var r:=R.get_region(row.zoneId)
		check(not r.is_empty() and not seen.has(row.zoneId),"unique nonpilot")
		check(seen.has(row.arrivalFrom) and row.arrivalFrom in W.list_neighbors(row.zoneId),"priority predecessor is existing route")
		seen[row.zoneId]=true
		check(row.priority==seen.size()-3,"priority")
		check(row.levelMin==r.minLevel and row.levelMax==r.maxLevel and row.biome==r.biome and row.kind==r.kind,"canonical identity")
		check(row.gates.size()==W.list_neighbors(row.zoneId).size(),"exact gate count")
		for gate in row.gates:
			var expected:=W.get_gate(row.zoneId,gate.toZone)
			check(gate.id==expected.id and gate.returnGateId==expected.returnGateId and gate.returnGateId==W.get_gate(gate.toZone,row.zoneId).id,"gate reciprocity")
			check(not all_ids.has(gate.id),"gate uniqueness")
			all_ids[gate.id]=true
		check(row.sites.size()==S.list_for_zone(row.zoneId).size(),"all sites")
		for site in row.sites:
			var original:=S.get_site(site.id)
			check(original.zoneId==row.zoneId and original.kind==site.kind and not all_ids.has(site.id),"site canonical")
			check(site.visibility==("authority-discovery-only" if site.kind=="secret" else "after-discovery"),"no spoiler")
			all_ids[site.id]=true
		check(row.landmarks.size()==L.list_for_zone(row.zoneId).size(),"all landmarks")
		for lm in row.landmarks:
			var original:=L.get_landmark(lm.id)
			check(original.zoneId==row.zoneId and original.kind==lm.kind and original.name==lm.name and not all_ids.has(lm.id),"landmark canonical")
			all_ids[lm.id]=true
		check(row.identity.primaryRoute!=row.identity.alternateRoute and row.criteria.independentRoutePairs==1,"route intent not physical")
		check(not beats.has(row.identity.explorationBeat) and row.identity.explorationBeat.length()>20,"distinct exploration beat")
		beats[row.identity.explorationBeat]=true
		check(S.get_site(row.identity.settlementCandidate).kind=="enclave" and L.get_landmark(row.identity.orientationLandmarkId).zoneId==row.zoneId,"orientation and settlement")
		check(row.criteria.addedFeatureMax<=16 and row.criteria.addedFeatureMin<=row.criteria.addedFeatureMax,"feature cap")
		for candidate in row.activityTemplateCandidates: check(not C.get_template(candidate).is_empty(),"activity template exists")
		for sample in row.samples:
			check(sample.targetMinFloorCells>sample.baseFloorCells and sample.targetMaxFloorCells>=sample.targetMinFloorCells and sample.targetMaxFloorCells<row.criteria.maxCells,"target floor bound, not packing proof")
			check(sample.targetMinM2==sample.targetMinFloorCells*row.tileSizeReference*row.tileSizeReference and sample.targetMaxM2==sample.targetMaxFloorCells*row.tileSizeReference*row.tileSizeReference,"area unit")
			var total:=0
			for n in sample.baseArchetypeCounts.values(): total+=n
			check(total==sample.baseSpawnCount and total<=48,"population budget")
			check(sample.baseArchetypeCounts.get("jefe",0)==(1 if row.kind=="lair" else 0),"boss identity retained")
			check(sample.minVisibleMarkersPer10000M2>0 and sample.minBaseSpawnsPer10000M2>0,"density target")
	check(rows.size()==33,"33 remaining")
	for r in R.list_regions(): check(seen.has(r.zoneId),"all regions covered")
func _initialize()->void:
	var rows:Array[Dictionary]=[]
	for i in range(ORDER.size()): rows.append(plan(ORDER[i],i))
	validate_plans(rows)
	var args:=OS.get_cmdline_user_args()
	for act in range(5):
		var subset:=rows.filter(func(row:Dictionary)->bool:return row.actIndex==act)
		var output:=JSON.stringify({"version":"edran-expansion-roadmap-1","status":"planning-only","pilot":["town","f0","c0"],"actIndex":act,"regions":subset},"\t")+"\n"
		var filename:="act-%d.json"%act
		if args.size()==1:
			var file:=FileAccess.open(args[0].path_join(filename),FileAccess.WRITE)
			check(file!=null,"export file")
			if file!=null: file.store_string(output);file.close()
		else:
			check(output==FileAccess.get_file_as_string("res://docs/world/expansion_next/"+filename),"exact fixture regeneration")
	print("EXPANSION_PLAN ",checks-failed,"/",checks," | ",rows.size()," regions | ",rows.size()*4," v1 samples | ",failed," failures")
	quit(0 if failed==0 else 1)
