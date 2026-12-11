extends RefCounted
## Read-only comparison with A #206; no pickup nodes, authority or hidden near-item cap.
const Symbols=preload("res://scripts/ui/item_symbols.gd")
const Presentation=preload("res://scripts/presentation_v2/loot_services/presentation_catalog.gd")
const ROOT="res://assets/edran_loot_identity_parity_v2/"
const ART="res://assets/edran_items/"
const CAP=512
const SHOW=26.0
const HIDE=30.0
var _symbols:=Symbols.new()
var _catalog:=Presentation.new()
var _keys:Dictionary={}
var _cache:Dictionary={}
var _visit:=""
var _revision:=-1
var _visible:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-loot-parity-1":
		for k in raw["keys"]: _keys[k]=true
func _key(item:Dictionary,identity:Dictionary)->String:
	var u:Variant=identity.get("unique")
	var s:Variant=identity.get("set")
	var slot:String=item.slot
	var base:String=item.baseId
	if u is Dictionary and u.get("slot")==slot and u.get("id") is String:
		var candidate:="unique_"+u.id+"_"+base
		if _keys.has(candidate): return candidate
	elif s is Dictionary and s.get("slot")==slot and base==slot and s.get("setId") is String:
		var candidate:="set_"+s.setId+"_"+slot
		if _keys.has(candidate): return candidate
	return "base_"+base
func describe(row:Dictionary)->Dictionary:
	if row.get("confirmed")!=true or not row.get("identity") is Dictionary or not row.get("displayName") is String: return {}
	var d:=_catalog.ground(row)
	if d.is_empty(): return {}
	var identity:Dictionary=row.identity
	# Identity must have been verified by A; unconfirmed metadata never enters this API.
	var k:=_key(d,identity)
	var art_key:=k
	if not _keys.has(art_key): art_key=""
	if not _cache.has(art_key) and not art_key.is_empty():
		var path:=ART+art_key+".svg"
		_cache[art_key]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	var texture:Texture2D=_cache.get(art_key)
	var fallback:=false
	if texture==null:
		fallback=true
		texture=_symbols.item_icon({"baseId":d.baseId,"slot":d.slot},{})
	return d.merged({"artKey":art_key,"texture":texture,"fallback":fallback,"label":row.displayName})
func plan(snapshot:Dictionary)->Dictionary:
	var visit:Variant=snapshot.get("visitId")
	var revision:Variant=snapshot.get("revision")
	var entries:Variant=snapshot.get("entries")
	var origin:Variant=snapshot.get("viewOrigin")
	if snapshot.get("confirmed")!=true or not Presentation.valid_id(visit) or not revision is int or revision<0 or not entries is Array or entries.size()>CAP or not origin is Vector3 or not origin.is_finite(): return {}
	if visit==_visit and revision<=_revision: return {}
	var same:bool=visit==_visit
	var seen:Dictionary={}
	var next_visible:Dictionary={}
	var result:Array[Dictionary]=[]
	var collected:=0
	var far:=0
	for row in entries:
		if not row is Dictionary: return {}
		var d:=describe(row)
		if d.is_empty() or seen.has(d.id): return {}
		seen[d.id]=true
		if d.state=="collected":
			collected+=1
			continue
		var radius:=HIDE if same and _visible.has(d.id) else SHOW
		if d.position.distance_squared_to(origin)>radius*radius:
			far+=1
			continue
		next_visible[d.id]=true
		result.append(d)
	# No rarity/rank/near budget. Full accepted input retains every near item.
	_visit=visit
	_revision=revision
	_visible=next_visible
	return {"rows":result,"visible":result.size(),"far":far,"collected":collected,"budgetOmitted":0,"visitId":visit,"revision":revision}
func inspection()->Dictionary:
	return {"cache":_cache.size(),"cap":_keys.size(),"visible":_visible.size(),"visitId":_visit,"revision":_revision}
func clear(keep_cache:bool=true)->void:
	_visible.clear()
	_visit=""
	_revision=-1
	if not keep_cache: _cache.clear()
