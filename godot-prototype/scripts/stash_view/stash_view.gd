extends "authority_panel.gd"
const Adapter = preload("stash_adapter.gd")
var search := LineEdit.new()
var rarity := OptionButton.new()
func setup() -> void:
	heading.text = "Alijo del Refugio"
	search.placeholder_text = "Buscar pieza"
	controls.add_child(search)
	controls.add_child(rarity)
	rarity.add_item("Todas las rarezas")
	for r in Adapter.Filter.RARITIES: rarity.add_item(r)
	search.text_changed.connect(func(_s): refresh())
	rarity.item_selected.connect(func(_i): refresh())

func valid_model(v: Dictionary) -> bool:
	return not Adapter.authority(v).is_empty()

func draw_rows() -> void:
	var grid := HBoxContainer.new()
	rows.add_child(grid)
	for field in ["inventory","stash"]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(column)
		var label := Label.new()
		label.text = "Mochila" if field == "inventory" else "Alijo"
		column.add_child(label)
		for item in data[field]:
			var title := str(item.get("name",item.id))
			if not Adapter.Filter.matches(item,data.filter) or (not search.text.is_empty() and not title.to_lower().contains(search.text.to_lower())) or (rarity.selected > 0 and rarity.get_item_text(rarity.selected) != item.rarity): continue
			var info := "%s · iLvl %s · %s · %s" % [title,item.ilvl,item.slot,JSON.stringify(item.affixes)]
			var intent := Adapter.plan(data,item.id,"bag" if field == "inventory" else "stash")
			var b := button(column,title+" · "+item.rarity,choose.bind(intent,info))
			b.tooltip_text = info
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
