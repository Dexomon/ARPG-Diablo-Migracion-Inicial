extends "res://scripts/progression/paragon_panel.gd"
## Extra information for the V2 pilot. Allocation, rank and reset remain the
## same authorities as in Arena. These are branch bonuses, not final DPS.
const Bridge = preload("res://scripts/progression/balance_bridge.gd")
var _curves: Script
var _ask_reset: ConfirmationDialog

func _ready() -> void:
	if ResourceLoader.exists(Bridge.CurvesPath):
		_curves = load(Bridge.CurvesPath)
	super._ready()
	_ask_reset = ConfirmationDialog.new()
	_ask_reset.title = "Redistribuir Paragon"
	_ask_reset.ok_button_text = "Devolver puntos"
	_ask_reset.cancel_button_text = "Conservar reparto"
	panel.add_child(_ask_reset)
	_ask_reset.confirmed.connect(_reset_confirmed)
	# Use our own confirmation action, without altering the shared panel.
	_reset.hide()
	var ask := Style.button(_reset.get_parent() as Control, "Redistribuir puntos…", _request_reset)
	ask.name = "Redistribute"
	ask.tooltip_text = _reset.tooltip_text
	ask.disabled = _reset.disabled
	ask.get_parent().move_child(ask, _reset.get_index())
	_reset.queue_free()
	_reset = ask
	panel.visibility_changed.connect(_clear_dialog)

func _clear_dialog() -> void:
	if not panel.visible:
		_ask_reset.hide()

func _request_reset() -> void:
	if not panel.visible or _reset.disabled:
		return
	var spent: int = progression.snapshot().paragonRank - paragon.available()
	_ask_reset.dialog_text = "Se devolverán %d puntos a la reserva. Conservás rango y XP." % spent
	_ask_reset.popup_centered()

func _reset_confirmed() -> void:
	if panel.visible:
		paragon.reset()

func refresh() -> void:
	super.refresh()
	if progression.snapshot().level != 70:
		return
	message.text = "Cada porcentaje corresponde a su rama. Guardá el personaje V2 para conservar la distribución."
	if _curves == null or not _curves.has_method("bonus"):
		return
	var assigned: Dictionary = paragon.snapshot()
	var available: int = paragon.available()
	for branch in paragon.BRANCHES:
		var n: int = assigned[branch]
		var current: float = _curves.bonus(branch, n)
		if not is_finite(current):
			continue
		var lines := PackedStringArray(["%d puntos · +%.4f%%" % [n, current * 100.0]])
		for amount in [1, 10]:
			if amount > available:
				continue
			var future: float = _curves.bonus(branch, n + amount)
			if is_finite(future):
				lines.append("+%d → %.4f%%" % [amount, future * 100.0])
		values[branch].text = "\n".join(lines)
