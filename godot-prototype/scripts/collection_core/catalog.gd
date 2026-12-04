extends RefCounted
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const PAGE_NAMES := ["El Refugio","El primer cruzado","Susurros en el bosque","Cenizas del desierto",
	"La cumbre helada","La ciudadela","El abismo","Diario del herrero","Carta del gremio",
	"Los élites","Los pilones","La sangre cristalizada","La gema primera","El último alquimista","Fin del libro"]
# [id, name, unlockKind, targetId, threshold] (descriptive, no numerical bonus).
const TITLES := [
	["title/nov","Novato","initial","character",0],
	["title/elite","Cazador de Élites","defeat","elite",50],
	["title/jefes","Mata-Jefes","defeat","boss",10],
	["title/fis","Maestro de Fisuras","activity","rift",10],
	["title/lore","Cronista","page","all",10],
	["title/mat","Gran Matador","defeat","all",10000]]
const ACHIEVEMENTS := [
	["achievement/k100","100 bajas","defeat","all",100],
	["achievement/e50","50 élites","defeat","elite",50],
	["achievement/b10","10 jefes","defeat","boss",10],
	["achievement/lo5","Cinco páginas","page","all",5],
	["achievement/lo15","Libro completo","page","all",15],
	["achievement/camp1","Primer acto completado","campaign","all",1],
	["achievement/camp5","Cinco actos completados","campaign","all",5],
	["achievement/roster","Registro de variantes (piloto)","bestiary","distinct",79]]

static func _entry(id: String, kind: String, name: String, description: String, source: String,
		unlock_kind: String,target: String,threshold: int) -> Dictionary:
	return {"id":id,"kind":kind,"name":name,"description":description,"source":source,
		"unlockKind":unlock_kind,"targetId":target,"threshold":threshold}

static func list_entries(kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if kind == "bestiary" or kind == "all":
		for creature in Creatures.list_creatures():
			out.append(_entry("bestiary/"+creature.id,"bestiary",creature.name,
				"Registro de variante " + creature.biome + "; sin bonificación.","ENCOUNTER_CONTENT_API; js/main.js:NAMEV,bst",
				"defeat",creature.id,1))
	if kind == "discovery" or kind == "all":
		for zone in World.list_zones():
			out.append(_entry("discovery/"+zone.id,"discovery",zone.name,"Registro de visita de zona técnica.",
				"WORLD_API; js/main.js:S.vis","discover",zone.id,1))
	if kind == "campaign" or kind == "all":
		for act in Campaign.list_acts():
			out.append(_entry("campaign/"+act.entryZone,"campaign",act.name,"Registro de cierre de acto técnico.",
				"CAMPAIGN_CONTENT_API; js/main.js:CAMP","campaign",act.entryZone,1))
	if kind == "page" or kind == "all":
		for i in range(PAGE_NAMES.size()):
			var key := "legacy-page-%02d" % i
			out.append(_entry("page/"+key,"page",PAGE_NAMES[i],
				"Entrada histórica inventariada; texto no adoptado como canon.","js/main.js:LORE["+str(i)+"]",
				"page",key,1))
	if kind == "title" or kind == "all":
		for row in TITLES:
			out.append(_entry(row[0],"title",row[1],"Título descriptivo, sin efecto ni equipamiento.","js/main.js:TIT",row[2],row[3],row[4]))
	if kind == "achievement" or kind == "all":
		for row in ACHIEVEMENTS:
			out.append(_entry(row[0],"achievement",row[1],"Hito informativo, sin premios.",
				"ENCOUNTER_CONTENT_API (piloto)" if row[0] == "achievement/roster" else "js/main.js:ACH",row[2],row[3],row[4]))
	return out

static func get_entry(id: String) -> Dictionary:
	if id.length() > 80 or not id.contains("/"): return {}
	for row in list_entries(id.get_slice("/",0)):
		if row.id == id: return row
	return {}
