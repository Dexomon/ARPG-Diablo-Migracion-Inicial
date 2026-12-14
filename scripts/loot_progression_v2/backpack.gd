extends "res://scripts/items/inventory_panel.gd"
## Keep the quick comparison while providing a path to the complete loadout.
func _show_comparison(item: Dictionary) -> void:
	super._show_comparison(item)
	if _selected_kind != "bag" or item.is_empty() or not inspect_selected.is_valid():
		return
	var button := Button.new()
	button.text = "Ver fuentes y conjuntos"
	button.custom_minimum_size.y = 40
	button.pressed.connect(inspect_selected.bind(item.id))
	_comparison.add_child(button)
