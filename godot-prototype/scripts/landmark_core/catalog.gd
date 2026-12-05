extends RefCounted
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
const KINDS:=["skyline","ruin","district","market","tower","bridge","monument","natural"]
# Each region has two authored proposals; fields have two additional civic candidates.
const NAMES:={
	"f0":["La corona de alisos","Los patios de resina","Mercado de los cestos","Puente de las raíces"],
	"c0":["Bóveda de helechos","Estratos del musgo"],
	"h0":["Galería de los toneleros","Patio de las teas"],
	"l0":["Piedra de los surcos","Agujas de corteza"],
	"r0":["Acueducto de las hiedras","Columna hendida"],
	"m0":["Terrazas del mineral verde","Veta de la lluvia"],
	"s0":["Arcos del alambique","Piedra de los barriles"],
	"f1":["Dorsal de cobre","Barrio de las lonas","Plaza de los cántaros","Puente de las salinas"],
	"c1":["Venero de arcilla","Cascada petrificada"],
	"h1":["Patio del telar seco","Tendal de los alfareros"],
	"l1":["Estela de la ceniza","Dientes de arenisca"],
	"r1":["Canal de las losas","Pilar de la cal"],
	"m1":["Terrazas del carbón","Veta del ocre"],
	"s1":["Nave del grano","Mojón de los depósitos"],
	"f2":["Cresta de vidrio blanco","Barrio de los trineos","Plaza de los paños","Puente del deshielo"],
	"c2":["Salón de las escarchas","Velo de hielo"],
	"h2":["Patio de las pieles","Galería de los remos"],
	"l2":["Estela del ventisquero","Espolones de la nieve"],
	"r2":["Arcadas del pedernal","Pilar de los líquenes"],
	"m2":["Terrazas del cuarzo","Veta de la nevada"],
	"s2":["Nave de las reservas","Mojón de las tinajas"],
	"f3":["Cresta de los contrafuertes","Barrio de los escribas","Plaza de las balanzas","Puente de dovelas"],
	"c3":["Bóveda de la cantera","Cortina de pizarra"],
	"h3":["Patio de las bisagras","Galería de los bancos"],
	"l3":["Escudo de piedra","Dentellones del muro"],
	"r3":["Arcadas del registro","Columna de los peldaños"],
	"m3":["Terrazas del hierro oscuro","Veta de las argollas"],
	"s3":["Nave de las alacenas","Mojón de las aldabas"],
	"f4":["Cresta de obsidiana","Barrio de las bóvedas","Plaza de las escorias","Puente de basalto"],
	"c4":["Bóveda de las escorias","Cortina de vidrio negro"],
	"h4":["Patio de los braseros","Galería de los crisoles"],
	"l4":["Estela de la piedra roja","Agujas del basalto"],
	"r4":["Arcadas del polvo rojo","Columna de la grieta"],
	"m4":["Terrazas de la escoria","Veta del fulgor"],
	"s4":["Nave de los crisoles","Mojón de la piedra negra"]
}
# id suffix, kind, motif, side in cells, description; bridge is fragment off the access route.
const FORMS:={
	"field":[["ridge","skyline","ridge",3,"Perfil lejano de roca o arboleda, sin acceso propio."],["quarter","district","terraces",2,"Restos de patios y oficios, sin población activa."],["market","market","stalls",2,"Huellas de puestos y mesas, sin comerciante instalado."],["bridge","bridge","abutments",2,"Estribos de un paso antiguo; no altera los caminos."]],
	"cave":[["vault","natural","vault",2,"Estratos tallados por el agua, visibles desde la galería."],["vein","natural","vein",1,"Una veta de color contrasta con la roca."]],
	"house":[["gallery","ruin","gallery",2,"Restos de una galería de trabajo."],["court","district","court",1,"Patio de oficio desocupado."]],
	"lair":[["stele","monument","stele",1,"Piedra labrada de origen no identificado."],["spires","natural","spires",2,"Silueta quebrada de espolones minerales."]],
	"ruins":[["arch","ruin","arch",2,"Arcada incompleta, apartada de los pasos."],["pillar","tower","pillar",1,"Fragmento vertical de arquitectura sin función militar."]],
	"mine":[["terrace","ruin","terraces",2,"Escalones de extracción abandonados."],["vein","natural","vein",1,"Roca con marcas de antiguos cortes."]],
	"basement":[["vault","ruin","vault",2,"Restos de una nave de almacenamiento."],["marker","monument","marker",1,"Mojón de piedra sin inscripción legible."]]
}
static func list_for_zone(zone_id:String)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var region:=Regions.get_region(zone_id)
	if region.is_empty(): return out
	var forms:Array=FORMS[region.kind]
	for i in range(forms.size()):
		var row:Array=forms[i]
		out.append({"id":"landmark/%s/%s"%[zone_id,row[0]],"zoneId":zone_id,"name":NAMES[zone_id][i],"kind":row[1],"biome":region.biome,"description":row[4],"source":"proposal","motif":row[2],"footprintCells":row[3]})
	return out
static func get_landmark(id:String)->Dictionary:
	if id.length()>64 or id.get_slice_count("/")!=3 or id.get_slice("/",0)!="landmark": return {}
	for row in list_for_zone(id.get_slice("/",1)):
		if row.id==id: return row
	return {}
static func validate(row:Dictionary)->bool:
	if row.size()!=9 or typeof(row.get("id"))!=TYPE_STRING: return false
	var canonical:=get_landmark(row.id)
	if canonical.is_empty(): return false
	for key in canonical:
		if typeof(row.get(key))!=typeof(canonical[key]) or row[key]!=canonical[key]: return false
	return true
