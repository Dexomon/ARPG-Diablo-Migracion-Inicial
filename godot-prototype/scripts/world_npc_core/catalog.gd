extends RefCounted
const Campaign:=preload("res://scripts/campaign_core/campaign_catalog.gd")
const Interiors:=preload("res://scripts/interior_core/interior_catalog.gd")
const Services:=preload("res://scripts/interior_core/service_catalog.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
const TECHNICAL:=["herrero","armero","mercader","joyero","tablon","cocinero","posadero","mapa","sacerdote"]
# Biblical inventory, not a cast that can be spawned. Provisional names retained.
const NARRATIVE:=[
	["NPC-001","captain","survives","Evacuación y testimonio parcial","town"],
	["NPC-002","structural-specialist","deceased_after_evacuation","Notas recuperables; no conversación posterior",""],
	["NPC-003","cartographer","survives","Diario y orientación de rutas","town"],
	["NPC-004","interpreter","joins_concordia","Rival avanzado; desenlace abierto",""],
	["NPC-005","supply-officer","survives","Abasto y apoyo al Refugio","town"],
	["NPC-006","messenger","missing_until_rescue","No confirmar muerte ni presencia antes del rescate",""],
	["NPC-007","escort","joins_concordia","Rival avanzado, no muerte fijada",""],
	["NPC-008","sailor","survives","Cooperación y suministros, sin representar todo su pueblo","town"],
	["NPC-020","magistrate","candidate","Auxilio y discusión de pasos; sin escala técnica aprobada",""],
	["NPC-021","military-captain","candidate_antagonist","No sustituye jefes técnicos",""],
	["NPC-022","builder","candidate","Obras y protección de trabajadores; sin escala técnica aprobada",""],
	["NPC-023","mountain-guide","candidate","Mediación futura; sin escala técnica aprobada",""]
]
const FACTIONS:=[
	["FAC-001","Corona de Velmara","Abasto y custodia"],
	["FAC-002","Custodia del Testimonio","Archivo y evidencias"],
	["FAC-003","Liga de los Derroteros","Rutas y expediciones"],
	["FAC-004","Órdenes de la Linde","Auxilio y pasos"],
	["FAC-005","Pacto de las Dos Riberas","Cruce y comercio"],
	["FAC-006","Asamblea de talleres","Artesanos y abasto"],
	["FAC-007","La Concordia del Arquitecto","Subordinación después de la fuga"],
	["FAC-008","Red de Refugios","Auxilio y continuidad de rutas"],
	["FAC-009","Custodios de las Puertas","Mantenimiento y vigilancia"],
	["FAC-010","Asamblea de los Fiordos","Rutas y recursos de invierno"],
	["FAC-011","Consejo de Cuencas","Intercambio y agua"],
	["FAC-012","Ligas de Canal","Irrigación y comercio"],
	["FAC-013","Casas del Faro","Auxilio insular"],
	["FAC-014","Compañía de las Tres Sendas","Exploración y contención"],
	["FAC-015","Custodia del Umbral Interior","Tránsito negociado; no representa toda la Hondura"],
	["FAC-016","Oficio de la Llama Jurada","Protección de hornos y estaciones"],
	["FAC-017","Consejo de las Gradas","Puentes y agua compartidos"],
	["FAC-018","Compañía de la Corona de Hierro","Clanes independientes; ala de mando aliada después de EVE-004"],
	["FAC-019","Cámara de los Senderos","Accesos y uso de tierra"],
	["FAC-020","Mesa de las Casas Menores","Mercado y representación"]
]
const ROLE:={
	"field":["Vigía de camino","enclave","Miramos los surcos antes de reparar una senda. No todas las huellas son recientes."],
	"cave":["Cartógrafo de galerías","enclave","Marco cada bifurcación en el cuaderno. Una flecha sin origen no sirve."],
	"house":["Inspector de patios","shelter","Las reparaciones antiguas dicen más que una pared intacta."],
	"lair":["Observador de perímetro","camp","No sabemos qué hay en el recinto. El informe debe distinguir señales de certezas."],
	"ruins":["Registrador de piedras","enclave","Una piedra fuera de sitio no prueba quién la movió."],
	"mine":["Inspector de turnos","enclave","Los surcos de las herramientas no indican por sí solos cuándo se cerró la veta."],
	"basement":["Inventarista de depósitos","shelter","Anoto los recipientes vacíos; no doy por hecho qué guardaban."]
}
const THEMES:=[
	"Las raíces ocultan los bordes de los caminos.",
	"El polvo cubre los mojones; las piedras altas aún orientan.",
	"El hielo vuelve engañosas las marcas de la superficie.",
	"Las dovelas caídas ayudan a reconocer el trazado anterior.",
	"La piedra oscura conserva grietas difíciles de distinguir."
]
const SERVICE_LINES:={
	"herrero":"Una unión firme importa tanto como el metal.",
	"armero":"Conviene revisar cada remache antes de otro viaje.",
	"mercader":"Un inventario claro evita confundir las reservas.",
	"joyero":"Una veta bonita no garantiza una gema resistente.",
	"tablon":"Un informe distingue lo visto de lo oído.",
	"cocinero":"Mantenemos las provisiones identificadas por jornada.",
	"posadero":"Los viajeros dejan barro y noticias; conviene separar ambas cosas.",
	"mapa":"Compará el camino con el último punto que reconociste.",
	"sacerdote":"El descanso y la conversación tienen su propio lugar."
}
static func list_factions()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for row in FACTIONS:
		out.append({"id":row[0],"name":row[1],"purpose":row[2],"source":"docs/world/catalogos/06-civilizaciones-facciones-guerras.md","status":"biblical_reference"})
	return out
static func get_faction(id:String)->Dictionary:
	for row in list_factions():
		if row.id==id: return row
	return {}
static func get_character(id:String)->Dictionary:
	var npc:=Campaign.npc(id)
	if npc.is_empty(): return {}
	if id in TECHNICAL:
		var service_ids:Array[String]=[]
		for service in Services.list_for_npc(id): service_ids.append(service.id)
		return {"id":id,"name":npc.name,"status":"legacy","zoneId":npc.zoneId,"serviceIds":service_ids,"role":id,"narrativeState":"technical","placementHint":npc.zoneId,"description":"Servicio técnico existente; diálogo ambiental separado.","source":npc.source}
	for row in NARRATIVE:
		if row[0]==id:
			return {"id":id,"name":npc.name,"status":"candidate","zoneId":"","serviceIds":[],"role":row[1],"narrativeState":row[2],"placementHint":row[4],"description":row[3],"source":npc.source}
	return {}
static func list_characters()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for id in TECHNICAL: out.append(get_character(id))
	for row in NARRATIVE: out.append(get_character(row[0]))
	return out
static func list_for_zone(zone_id:String)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var interior:=Interiors.get_interior(zone_id)
	if not interior.is_empty():
		for row in interior.services:
			out.append({"id":"placement/"+zone_id+"/"+row.id,"npcId":row.id,"zoneId":zone_id,"name":Campaign.npc(row.id).name,"preferredKind":"service","serviceId":row.serviceId,"minLevel":1,"actIndex":-1,"schedule":"service","hours":"Horario del puesto (no simulado)","rounds":["puesto"],"source":"INTERIOR_API","status":"existing_marker"})
		return out
	var r:=Regions.get_region(zone_id)
	if r.is_empty(): return out
	var group:Array=ROLE[r.kind]
	out.append({"id":"placement/"+zone_id+"/observer","npcId":"","zoneId":zone_id,"name":group[0],"preferredKind":group[1],"serviceId":"","minLevel":r.minLevel,"actIndex":r.actIndex,"schedule":"daylight-description","hours":"06:00–18:00 orientativo, sin reloj","rounds":["observación","registro","retorno"],"source":"proposal","status":"candidate_only"})
	return out
static func get_placement(id:String)->Dictionary:
	if id.length()>80 or id.get_slice_count("/")!=3 or id.get_slice("/",0)!="placement": return {}
	for row in list_for_zone(id.get_slice("/",1)):
		if row.id==id: return row
	return {}
static func get_dialogue(id:String)->Dictionary:
	# Exactly two short linked descriptive lines; no quest events or mechanics.
	if id.length()>100 or id.get_slice_count("/")!=5 or id.get_slice("/",0)!="ambient": return {}
	if id.get_slice("/",1)!="placement" or id.get_slice("/",4) not in ["1","2"]: return {}
	var ref:="placement/"+id.get_slice("/",2)+"/"+id.get_slice("/",3)
	var p:=get_placement(ref)
	if p.is_empty(): return {}
	var first:=id.ends_with("/1")
	var line:=""
	if p.status=="existing_marker":
		line=SERVICE_LINES[p.npcId] if first else "Las novedades del servicio se consultan en su puesto."
	else:
		var r:=Regions.get_region(p.zoneId)
		line=ROLE[r.kind][2] if first else THEMES[r.actIndex]
	return {"id":id,"placementId":p.id,"speaker":p.name,"text":line,"nextId":"ambient/"+p.id+"/2" if first else "","source":"proposal","kind":"ambient_only"}
