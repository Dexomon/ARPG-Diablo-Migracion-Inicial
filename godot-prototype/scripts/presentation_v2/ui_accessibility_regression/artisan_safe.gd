extends "res://scripts/presentation_v2/artisan_responsive/artisan_gallery.gd"
func configure(model:Dictionary)->bool:
	if not model.get("recipes") is Array: return false
	for row in model.recipes:
		if not row is Dictionary or (row.has("materialsKnown") and not row.materialsKnown is bool): return false
	return super.configure(model)
func _paint()->void:
	super._paint()
	for row in _data.get("recipes",[]):
		if row.id!=_selected: continue
		if row.materials.is_empty() and row.get("materialsKnown",false)!=true:
			var last:=_detail.get_child(_detail.get_child_count()-1) as Label if _detail.get_child_count()>0 else null
			if last!=null: last.text="Materiales no confirmados · no se puede evaluar"
		return
