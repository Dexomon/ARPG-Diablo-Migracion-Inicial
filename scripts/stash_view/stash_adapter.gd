extends RefCounted
const Stash = preload("../stash_core/stash_rules.gd")
const Filter = preload("../stash_core/filter_rules.gd")

static func authority(v: Dictionary) -> Dictionary:
	if not v.get("characterId") is String or not v.get("revision") is int or not v.get("capacity") is int or not v.get("atRefuge") is bool or not v.get("filter") is Dictionary or not Filter.validate(v.filter):
		return {}
	var a := {"characterId":v.characterId,"inventoryCapacity":v.capacity,"inventoryRevision":v.revision,"bagIds":[],"stashIds":[],"equippedIds":[],"inRefuge":v.atRefuge}
	for field in ["inventory","stash"]:
		if not v.get(field) is Array or v[field].size() > 127:
			return {}
		for item in v[field]:
			if not item is Dictionary or item.get("ownerId") != v.characterId or not item.get("equipped") is bool or not Filter.matches(item,Filter.default_filter()):
				return {}
			if item.equipped and field == "stash":
				return {}
			var ids: Array = a.equippedIds if item.equipped else (a.bagIds if field == "inventory" else a.stashIds)
			ids.append(item.get("id"))
	var state := {"schema":"edran-stash-1","revision":v.revision,"characterId":v.characterId,"ids":a.stashIds}
	return {"state":state,"a":a} if Stash.validate(state,a) else {}

static func plan(v: Dictionary, item_id: String, origin: String) -> Dictionary:
	var model := authority(v)
	if model.is_empty(): return {}
	var request := {"itemId":item_id,"from":origin,"to":"stash" if origin == "bag" else "bag","revision":v.revision}
	if not Stash.quote_move(model.state,request,model.a).allowed: return {}
	request.kind = "move"
	return request
