extends RefCounted
## A revision-local presentation index, separate from quotes and receipts.
## No inference from translated labels. No item data survives a re-quote.
const Catalog = preload("res://scripts/items/catalog.gd")

static func project(model: Dictionary, authority) -> Dictionary:
	var result := {}
	if model.get("fixture",true) or authority==null:
		return result
	var owned := {}
	var indexed := false
	for row in model.offers:
		if row.slot != "arma":
			continue
		var piece: Dictionary
		if row.action == "sell":
			if not indexed:
				# Stock and buyback have a revision-aware getter. For sales take
				# a single snapshot for the whole list, never one per row.
				var snapshot: Dictionary = authority.snapshot()
				for wrapper in snapshot.get("shop",{}).get("items",[]):
					owned[wrapper.original.id] = wrapper.original
				indexed = true
			piece = owned.get(row.itemId,{})
		else:
			piece = authority.merchant_piece(row.id,model.revision)
		if piece.get("id") != row.itemId or piece.get("slot") != row.slot:
			continue
		var base := str(piece.get("baseId",""))
		if Catalog.base(base).get("slot") != "arma":
			continue
		var identity := {}
		if row.action=="sell" and row.protected:
			identity = authority.identity(piece)
		result[row.id] = {"piece":{"id":row.itemId,"baseId":base,"slot":row.slot},"identity":identity}
	return result
