extends RefCounted
## Build a read-only session from the same canonical snapshots as WorkshopAuthority.
const Bridge = preload("res://scripts/integration/gem_bridge.gd")
var _shop: Dictionary
var _equipped: Dictionary
var _cls: String
var _level: int
var _stored:Dictionary={}
var _api: Script

func capture(authority, inventory, revision: int) -> Dictionary:
	if not authority.ready() or not ResourceLoader.exists(Bridge.GemsPath): return {}
	_shop = authority.snapshot().shop
	_equipped = inventory.equipment()
	_stored.clear()
	for item in inventory.stash():_stored[item.id]=true
	_cls = inventory.character_class
	_level = inventory.level
	_api = load(Bridge.GemsPath)
	return {"revision":revision,"gems":_shop.loose.duplicate(true),"targets":targets}

func targets(gem_id: String) -> Array:
	var result := []
	var receipt := "preview/insert"
	while receipt in _shop.receipts: receipt += "/x"
	for wrapper in _shop.items:
		if _stored.has(wrapper.original.id):continue
		for index in wrapper.sockets.size():
			if wrapper.sockets[index] != null: continue
			var cmd := {"id":receipt,"type":"insert","gemId":gem_id,"itemId":wrapper.original.id,"index":index}
			var next: Dictionary = _api.transact(_shop,cmd)
			if next.is_empty(): continue
			var equipped := []
			for item in next.state.items:
				var slot: String = item.original.slot
				if _equipped.get(slot,{}).get("id") == item.original.id: equipped.append(item)
			if _api.contributions(equipped,_cls,_level,{}).is_empty(): continue
			var worn:bool=_equipped.get(wrapper.original.slot,{}).get("id")==wrapper.original.id
			result.append({"itemId":wrapper.original.id,"label":wrapper.original.name,"slot":wrapper.original.slot,"equipped":worn,"index":index,"cost":next.cost.duplicate(true)})
	result.sort_custom(func(a,b):return (int(a.equipped)>int(b.equipped)) if a.equipped!=b.equipped else (str(a.slot)+str(a.itemId)+str(a.index))<(str(b.slot)+str(b.itemId)+str(b.index)))
	return result
