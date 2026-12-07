extends RefCounted
## Read-only lookup. Exact baseId and slot; never a resource path from the caller.
const ROOT := "res://assets/edran_equipment_3d/"
const WEAPON_IDS := ["mandoble","martillo","hacha","maza","daga","garras","nudillos","arco","baculo","guadana","varita"]
const NAMES := ["Mandoble Furia","Martillo Colosal","Hacha de Guerra","Maza Sagrada","Daga","Garras del Asesino","Guantes de Monje","Arco Rúnico","Báculo","Guadaña","Varita Arcana"]
const CLASSES := [["guerrero"],["guerrero"],["guerrero","paladín"],["paladín"],["cazador","asesino"],["asesino"],["monje"],["cazador"],["arcanista","nigromante"],["arcanista","nigromante"],["arcanista","nigromante"]]
const CLASS_IDS := ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]
const ARMOR_IDS:=["casco","pecho","guantes","botas"]
const ARMOR_NAMES:=["Casco","Coraza","Guantes","Botas"]
const JEWELRY_IDS:=["anillo","amuleto"]
const CACHE_CAP := 6
var _cache:Dictionary={}
var _order:Array[String]=[]

static func describe(base_id:Variant,slot:Variant) -> Dictionary:
	if not base_id is String or not slot is String: return {}
	var i:=WEAPON_IDS.find(base_id)
	if slot==base_id and base_id in ARMOR_IDS:
		return {"baseId":base_id,"slot":slot,"name":ARMOR_NAMES[ARMOR_IDS.find(base_id)],"classes":CLASS_IDS.duplicate(),"path":ROOT+"armor/"+base_id+".glb","previewPath":ROOT+"armor/previews/"+base_id+".png","pivot":"display","axes":"+Y up, +Z front","kind":"rigid_reference"}
	if slot==base_id and base_id in JEWELRY_IDS:
		return {"baseId":base_id,"slot":slot,"name":"Anillo" if slot=="anillo" else "Amuleto","classes":CLASS_IDS.duplicate(),"path":"","previewPath":"","pivot":"","axes":"","kind":"text_reference"}
	if slot!="arma" or i<0: return {}
	return {"baseId":base_id,"slot":"arma","name":NAMES[i],"classes":CLASSES[i].duplicate(),"path":ROOT+"weapons/"+base_id+".glb","previewPath":ROOT+"weapons/previews/"+base_id+".png","pivot":"grip","axes":"+Y up, +Z front","kind":"rigid"}

static func all() -> Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for id in WEAPON_IDS: rows.append(describe(id,"arma"))
	return rows

static func all_models() -> Array[Dictionary]:
	var rows:=all()
	for id in ARMOR_IDS: rows.append(describe(id,id))
	return rows

func resolve(base_id:Variant,slot:Variant) -> Dictionary:
	var row:=describe(base_id,slot)
	if row.is_empty(): return {"available":false,"reason":"unknown_base_or_slot","baseId":"","slot":""}
	if row.path.is_empty(): return row.merged({"available":false,"reason":"not_modeled"})
	var path:String=row.path
	var resource:PackedScene=_cache.get(path)
	if resource==null and ResourceLoader.exists(path):
		resource=load(path) as PackedScene
		if resource!=null:
			_cache[path]=resource
	if resource==null: return row.merged({"available":false,"reason":"missing_model"})
	_order.erase(path)
	_order.append(path)
	while _order.size()>CACHE_CAP:
		_cache.erase(_order.pop_front())
	return row.merged({"available":true,"reason":"","scene":resource})

func instantiate_model(base_id:Variant,slot:Variant) -> Node3D:
	var item:=resolve(base_id,slot)
	if not item.available: return null
	var node:Node=item.scene.instantiate()
	if node is Node3D: return node
	node.free()
	return null

func clear() -> void:
	_cache.clear()
	_order.clear()

func inspection() -> Dictionary:
	return {"cached":_cache.size(),"cap":CACHE_CAP,"paths":_order.duplicate()}
