extends "res://scripts/world/dungeon_panel.gd"
## This check box only affects the confirmed selection in this panel.
var can_visit: Callable
var forest := CheckButton.new()

func _ready() -> void:
	super._ready()
	forest.text = "Cripta de las raíces · Piloto"
	forest.custom_minimum_size.y = 48
	forest.tooltip_text = "Recorrido alternativo del bosque. Mismos enemigos y reglas de salida."
	var detail := button.get_parent()
	detail.add_child(forest)
	detail.move_child(forest,button.get_index())
	forest.toggled.connect(_toggle_forest)
	refresh_info()

func _toggle_forest(_enabled: bool) -> void:
	_pending = ""
	refresh_info()

func refresh_info() -> void:
	super.refresh_info()
	if not forest.is_inside_tree(): return
	var chosen := options.get_selected_items()
	var offer := panel.visible and active_id.is_empty() and not chosen.is_empty() and not button.disabled
	offer = offer and options.get_item_metadata(chosen[0]) == "crypt" and can_visit.is_valid() and can_visit.call()
	forest.visible = offer
	if not offer:
		forest.set_pressed_no_signal(false)
	elif forest.button_pressed:
		info.text = "Cripta de las raíces · Acto I\n\nEl vigía de corteza custodia el osario. Buscá las galerías entre las raíces. Derrotá a todos para abrir la salida.\n\nRegreso al Refugio. Recogé el botín antes de salir."
