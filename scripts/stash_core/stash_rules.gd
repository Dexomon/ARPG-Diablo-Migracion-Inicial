extends RefCounted
## 022C: an ID-only quote/commit candidate. Never applies or creates items.
const MAX_REV:=9007199254740991
const STASH_CAPACITY:=100
static func _id(s:Variant)->bool:
	return s is String and not s.strip_edges().is_empty() and s.length()<=1024
static func _uint(v:Variant,maximum:int)->bool:
	return (v is int or v is float) and is_finite(v) and v>=0 and v<=maximum and floor(v)==v
static func _ids(v:Variant,cap:int)->bool:
	if not v is Array or v.size()>cap: return false
	var seen:Dictionary={}
	for id in v:
		if not _id(id) or seen.has(id): return false
		seen[id]=true
	return true
static func empty(character_id:String)->Dictionary:
	return {"schema":"edran-stash-1","characterId":character_id,"revision":0,"ids":[]} if _id(character_id) else {}
static func validate(s:Dictionary,a:Dictionary)->bool:
	if s.size()!=4 or s.get("schema")!="edran-stash-1" or not _id(s.get("characterId")) or s.characterId!=a.get("characterId"): return false
	if not _uint(s.get("revision"),MAX_REV) or not _uint(a.get("inventoryCapacity"),120) or int(a.inventoryCapacity)<1: return false
	if not _uint(a.get("inventoryRevision"),MAX_REV) or not _ids(a.get("bagIds"),int(a.inventoryCapacity)) or not _ids(a.get("equippedIds"),7): return false
	if not _ids(s.get("ids"),STASH_CAPACITY) or not _ids(a.get("stashIds"),STASH_CAPACITY) or s.ids!=a.stashIds: return false
	return _ids(a.bagIds+a.equippedIds+s.ids,247)
static func quote_move(state:Dictionary,request:Dictionary,authority:Dictionary)->Dictionary:
	var q={"allowed":false,"reason":"invalid","characterId":"","itemId":"","from":"","to":"","revision":-1,"inventoryRevision":-1}
	if not validate(state,authority): return q
	if not _id(request.get("itemId")) or not request.get("from") is String or not request.get("to") is String or not _uint(request.get("revision"),MAX_REV): return q
	q.characterId=state.characterId
	q.itemId=request.itemId
	q.from=request.from
	q.to=request.to
	q.revision=int(state.revision)
	q.inventoryRevision=int(authority.inventoryRevision)
	if not is_same(authority.get("inRefuge"),true): q.reason="refuge_required"; return q
	if request.revision!=state.revision or state.revision>=MAX_REV: q.reason="stale"; return q
	if q.from=="bag" and q.to=="stash":
		if q.itemId not in authority.bagIds: q.reason="not_owned"; return q
		if state.ids.size()>=STASH_CAPACITY: q.reason="stash_full"; return q
	elif q.from=="stash" and q.to=="bag":
		if q.itemId not in state.ids: q.reason="not_owned"; return q
		if authority.bagIds.size()>=authority.inventoryCapacity: q.reason="bag_full"; return q
	else: return q
	q.allowed=true
	q.reason="ok"
	return q
static func commit(state:Dictionary,quote:Dictionary,authority:Dictionary)->Dictionary:
	if not is_same(quote.get("allowed"),true): return {}
	if quote!=quote_move(state,quote,authority): return {}
	var next:=state.duplicate(true)
	next.revision=int(next.revision)+1
	if quote.to=="stash": next.ids.append(quote.itemId)
	else: next.ids.erase(quote.itemId)
	return next
