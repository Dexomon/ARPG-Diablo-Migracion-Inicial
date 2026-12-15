extends RefCounted
## Read-only portrait lookup; no character presence, dialogue or service authority.
const NpcCatalog=preload("res://scripts/world_npc_core/catalog.gd")
const ServiceCatalog=preload("res://scripts/interior_core/service_catalog.gd")
const ROOT="res://assets/edran_npc_portraits_v2/"
const FALLBACK="res://assets/edran_presentation/classes/fallback_portrait.svg"
const SIZES=[64,128,256]
const VARIANTS=["standard","contrast"]
const CAP=43
var _data:Dictionary={}
var _cache:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-npc-portraits-2": _data=raw
func describe(npc_id:String,visible_confirmed:bool,variant:String="standard",size:int=128)->Dictionary:
	if not visible_confirmed or variant not in VARIANTS or size not in SIZES: return {}
	var character:=NpcCatalog.get_character(npc_id)
	var row:Dictionary=_data.get("rows",{}).get(npc_id,{})
	if character.is_empty() or row.is_empty(): return {}
	var file:String=row.file if variant=="standard" else row.contrastFile
	return {"npcId":npc_id,"name":character.name,"path":ROOT+file,"size":size,"variant":variant,"symbol":row.symbol}
func describe_service(service_id:String,visible_confirmed:bool,variant:String="standard",size:int=128)->Dictionary:
	var service:=ServiceCatalog.get_service(service_id)
	if service.is_empty(): return {}
	return describe(service.npcId,visible_confirmed,variant,size)
func _texture(path:String)->Texture2D:
	if not _cache.has(path):
		if _cache.size()>=CAP: return null
		_cache[path]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _cache[path]
func resolve(npc_id:String,visible_confirmed:bool,variant:String="standard",size:int=128)->Dictionary:
	var row:=describe(npc_id,visible_confirmed,variant,size)
	if row.is_empty(): return {}
	var texture:=_texture(row.path)
	var fallback:=texture==null
	if fallback: texture=_texture(FALLBACK)
	return row.merged({"texture":texture,"fallback":fallback,"textOnly":texture==null},true)
func warmup(ids:Array,variant:String="standard")->bool:
	# Caller supplies visible IDs only, never enumerate unrevealed candidates.
	if ids.size()>21 or variant not in VARIANTS: return false
	for id in ids:
		if not id is String or describe(id,true,variant).is_empty(): return false
	for id in ids: resolve(id,true,variant)
	return true
func inspection()->Dictionary:
	return {"cache":_cache.size(),"cap":CAP,"sizeOptions":SIZES.duplicate(),"variants":VARIANTS.duplicate()}
func clear()->void: _cache.clear()
