extends CanvasLayer
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
var paragon
var progression
var panel: PanelContainer
var title: Label
var values := {}
var buttons := {}
var message: Label
var _reset: Button
var _rank_progress:ProgressBar
var _allocated:Label

func _ready() -> void:
	layer = 7
	panel = Style.panel(self)
	var stack := Style.stack(panel, "Paragon", "P · cerrar", "")
	title = Style.pin(stack, "", Style.ACCENT, 24)
	_rank_progress=ProgressBar.new()
	_rank_progress.show_percentage=false
	_rank_progress.custom_minimum_size.y=9
	stack.add_child(_rank_progress)
	_allocated=Style.label(stack,"",Style.MUTED,14)
	var grid := GridContainer.new()
	grid.columns = 2
	stack.add_child(grid)
	var descriptors := {"ofensiva":"Daño aditivo","defensiva":"Vida máxima","utilidad":"Generación de recurso","dominio":"Daño de habilidades"}
	for branch in paragon.BRANCHES:
		var card := Style.section(grid, branch.capitalize())
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		Style.label(card, descriptors[branch], Style.MUTED)
		var value := Style.label(card, "", Style.INK, 22)
		values[branch] = value
		value.tooltip_text = descriptors[branch]
		var row := HBoxContainer.new()
		card.add_child(row)
		var one := Style.button(row, "+1", _assign.bind(branch))
		var ten := Style.button(row, "+10", _assign.bind(branch,10))
		buttons[branch] = [one,ten]
	_reset = Style.button(stack, "Redistribuir puntos", func(): paragon.reset())
	_reset.tooltip_text="Devuelve todos los puntos asignados; no pierde rangos ni XP."
	message = Style.label(stack, "", Style.MUTED)
	paragon.changed.connect(refresh)
	progression.changed.connect(func(_result): refresh())
	Style.focus_when_open(panel, buttons[paragon.BRANCHES[0]][0])
	panel.hide()
	refresh()

func _assign(branch: String, amount: int = 1) -> void:
	paragon.assign(branch,amount)

func refresh() -> void:
	var state: Dictionary = progression.snapshot()
	var points: Dictionary = paragon.snapshot()
	var available: int = paragon.available()
	title.text = "Rango %d   ·   %d puntos libres" % [state.paragonRank,available]
	_rank_progress.max_value=maxf(1.0,state.required)
	_rank_progress.value=state.xp
	_allocated.text="Asignados: %d · XP %.0f / %.0f"%[state.paragonRank-available,state.xp,state.required]
	message.text = "Se desbloquea al nivel 70." if state.level < 70 else "Los puntos modifican Balance y se guardan con el personaje."
	for branch in paragon.BRANCHES:
		values[branch].text = "%d puntos asignados" % points[branch]
		buttons[branch][0].disabled = available < 1
		buttons[branch][1].disabled = available < 10
	_reset.disabled = points.values().all(func(n): return n == 0)

func toggle() -> bool:
	panel.visible = not panel.visible
	if panel.visible: refresh()
	return panel.visible
