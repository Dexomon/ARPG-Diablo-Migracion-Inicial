extends RefCounted
const Regions := preload("res://scripts/region_core/region_catalog.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
# Original candidates, not canon. Each biome has its own vocabulary.
const THEMES := ["Raíz de Niebla","Brasa Dormida","Viento de Escarcha","Vigilia de Bronce","Cenit de Obsidiana"]
const PLACES := {
	"field":"camino", "cave":"galería", "mine":"veta", "house":"estancia",
	"basement":"depósito", "ruins":"vestigio", "lair":"recinto"}
const ROWS := {
	"field":[["camp","camp","Campamento","Un círculo de tiendas señala un posible puesto de vigilancia."],
		["altar","shrine","Santuario","Piedras grabadas rodean un altar sin culto activo."],
		["tower","watchtower","Atalaya","Un mirador señala los caminos entre los claros."],
		["ruin","ruin","Arco","Registrá los vestigios del paso; no abre una nueva puerta."],
		["shelter","shelter","Refugio","Buscá a los exploradores y confirmá su rescate."],
		["threshold","entrance","Umbral","Revisá el paso y colocá una señal de orientación; no es una puerta de viaje."],
		["secret","secret","Hito oculto","Leé los indicios y resolvé la inscripción."],
		["enclave","enclave","Enclave","Lugar candidato para una futura conversación, sin NPC."],
		["trail","watchtower","Puesto de ruta","Una señal alta de los antiguos caminos."],
		["relic","shrine","Relicario","Pedestal vacío, referencia de investigación."],
		["outpost","camp","Puesto de vigía","Restos de una segunda posición de guardia."],
		["rest","shelter","Descanso","Buscá a los exploradores rezagados junto al descanso."]],
	"cave":[["altar","shrine","Altar de la galería"],["camp","camp","Puesto de sondaje"],["ruin","ruin","Bóveda hendida"],["secret","secret","Marca bajo roca"],["shelter","shelter","Nicho de descanso"],["threshold","entrance","Umbral de veta"],["enclave","enclave","Enclave de cartógrafos"],["tower","watchtower","Pilar de sondaje"]],
	"mine":[["altar","shrine","Piedra votiva"],["camp","camp","Puesto de mineros"],["ruin","ruin","Galería caída"],["secret","secret","Marca de veta"],["shelter","shelter","Descanso del turno"],["threshold","entrance","Arco de extracción"],["enclave","enclave","Enclave de inspectores"],["tower","watchtower","Poste de señales"]],
	"house":[["altar","shrine","Altar doméstico"],["camp","camp","Puesto de registro"],["ruin","ruin","Patio derruido"],["secret","secret","Mosaico oculto"],["shelter","shelter","Estancia vacía"],["threshold","entrance","Marco del zaguán"],["enclave","enclave","Rincón de viajeros"],["tower","watchtower","Señal del tejado"]],
	"basement":[["altar","shrine","Pedestal soterrado"],["camp","camp","Puesto de inventario"],["ruin","ruin","Bodega hundida"],["secret","secret","Inscripción del depósito"],["shelter","shelter","Banco bajo tierra"],["threshold","entrance","Umbral de bodega"],["enclave","enclave","Rincón de archivistas"],["tower","watchtower","Columna de marcas"]],
	"ruins":[["altar","shrine","Santuario quebrado"],["camp","camp","Puesto de restauración"],["ruin","ruin","Vestíbulo de pilares"],["secret","secret","Losa cifrada"],["shelter","shelter","Atrio cubierto"],["threshold","entrance","Arco sin puerta"],["enclave","enclave","Enclave de cronistas"],["tower","watchtower","Obelisco de señales"]],
	"lair":[["altar","shrine","Altar del silencio"],["camp","camp","Puesto de reconocimiento"],["ruin","ruin","Anillo de piedra"],["secret","secret","Sello inerte"],["shelter","shelter","Nicho de observación"],["threshold","entrance","Pórtico del recinto"],["enclave","enclave","Enclave de exploradores"],["tower","watchtower","Pilar de aviso"]]}
const DESCRIPTION := {"shrine":"Un pedestal marcado por viajeros, sin bendición activa.",
	"camp":"Restos de un puesto temporal; referencia para futuros encargos.",
	"ruin":"Examiná los vestigios y registrá su plano.",
	"secret":"Leé indicios y resolvé la inscripción; sin cofre automático.",
	"shelter":"Localizá a los exploradores y liberá a los rezagados.",
	"entrance":"Revisá la ruta y señalizá el umbral; no autoriza transición.",
	"enclave":"Punto candidato de encuentro, sin NPC instanciado.",
	"watchtower":"Señal de orientación sin acceso vertical activo."}

static func list_for_zone(zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	var region:=Regions.get_region(zone_id)
	if region.is_empty():
		return out
	for row in ROWS[region.kind]:
		out.append({"id":"site/"+zone_id+"/"+row[0],"zoneId":zone_id,
			"name":row[2]+" de "+THEMES[region.actIndex],"description":(row[3] if row.size()==4 else DESCRIPTION[row[1]])+" Entorno: "+PLACES[region.kind]+".",
			"minLevel":region.minLevel,"kind":row[1],"tags":[region.biome,region.kind,row[1]],"source":"proposal","gateId":""})
	return out

static func get_site(id: String) -> Dictionary:
	if id.length()>64 or id.get_slice_count("/")!=3 or id.get_slice("/",0)!="site":
		return {}
	for row in list_for_zone(id.get_slice("/",1)):
		if row.id==id:
			return row
	return {}
