extends RefCounted
## Presentation read-only. Never changes class, save, stats or model.
const Classes := preload("res://scripts/character/class_catalog.gd")
const ROOT := "res://assets/edran_presentation/classes/"
const MODEL_ROOT := "res://assets/edran_creatures/"
const PALETTE := {
	"guerrero":["guerrero","C29961","Vanguardia"],"cazador":["cazador","81B586","Rastreador"],
	"arcanista":["arcanista","A39BE1","Artes arcanas"],"paladín":["paladin","DFCD9D","Custodia"],
	"asesino":["asesino","A7A2B4","Sigilo"],"nigromante":["nigromante","8599B9","Artes umbrías"],
	"monje":["monje","CB9578","Disciplina"]
}
const KINDS := ["portrait","emblem"]
static func describe(class_id: Variant) -> Dictionary:
	if not Classes.valid(class_id) or not PALETTE.has(class_id): return {}
	var row: Array = PALETTE[class_id]
	var original := Classes.definition(class_id)
	var slug: String = row[0]
	return {"id":class_id,"name":original.name,"attribute":original.attribute,
		"accent":"#"+row[1],"roleLabel":row[2],"portraitPath":ROOT+slug+"_portrait.svg",
		"emblemPath":ROOT+slug+"_emblem.svg","referenceModelPath":MODEL_ROOT+"class-"+slug+".gltf"}
static func all() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in Classes.IDS:
		var row := describe(id)
		if not row.is_empty(): result.append(row)
	return result
# Returns explicit adapter result. Texture is the only nonserializable field.
# Known class missing art -> generic fallback, not another class; invalid kind -> {}.
static func visual(class_id: Variant, kind: String = "emblem") -> Dictionary:
	if kind not in KINDS: return {}
	var info := describe(class_id)
	var path: String = info.get(kind+"Path","")
	var tex: Texture2D = null
	if not path.is_empty() and ResourceLoader.exists(path): tex = load(path) as Texture2D
	var fallback := tex == null
	if fallback:
		path = ROOT+"fallback_"+kind+".svg"
		if ResourceLoader.exists(path): tex = load(path) as Texture2D
		if tex == null:
			# Last fallback also works if no SVG is imported.
			var im := Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
			im.fill(Color("#1c2530"))
			for y in range(8,56):
				for x in range(8,56):
					if absi(x-32)+absi(y-32) in range(20,24): im.set_pixel(x,y,Color("#d6ccae"))
			tex=ImageTexture.create_from_image(im)
			path=""
	return {"id":info.get("id",""),"kind":kind,"texture":tex,"path":path,"fallback":fallback}
