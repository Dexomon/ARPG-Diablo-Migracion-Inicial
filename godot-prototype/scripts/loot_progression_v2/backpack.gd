extends "res://scripts/items/inventory_panel.gd"
## The side inspector survives refreshes. Keep a single link to its current piece.
var _sources_button: Button

func _show_comparison(item: Dictionary) -> void:
	super._show_comparison(item)
	if _selected_kind != "bag" or item.is_empty() or not inspect_selected.is_valid():
		if _sources_button != null: _sources_button.hide()
		return
	if _sources_button == null:
		_sources_button = Button.new()
		_sources_button.text = "Ver fuentes y conjuntos"
		_sources_button.custom_minimum_size.y = 40
		_sources_button.pressed.connect(_open_sources)
		_comparison.add_child(_sources_button)
	_sources_button.show()

func _open_sources() -> void:
	if panel.visible and _selected_kind=="bag" and inspect_selected.is_valid():
		inspect_selected.call(_selected_key)
