extends "res://scripts/presentation_v2/merchant_responsive/responsive_gallery.gd"
## QA candidate: do not infer occupancy from filtered sale offers.
func configure(model:Dictionary,extras:Dictionary,comparisons:Dictionary)->bool:
	if model.has("bagUsed") or model.has("bagCapacity"):
		if not model.get("bagUsed") is int or not model.get("bagCapacity") is int or not model.get("freeSlots") is int or model.bagUsed<0 or model.bagCapacity<model.bagUsed or model.bagCapacity-model.bagUsed!=model.freeSlots: return false
	return super.configure(model,extras,comparisons)
func _refresh()->void:
	super._refresh()
	if not is_instance_valid(_capacity) or _model.is_empty(): return
	if _model.has("bagUsed") and _model.has("bagCapacity"):
		_capacity.text="Mochila %d/%d · %d libres"%[_model.bagUsed,_model.bagCapacity,_model.freeSlots]
	else: _capacity.text="Mochila · %d libres (ocupación no informada)"%_model.freeSlots
