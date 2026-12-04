extends CanvasLayer
var paragon
var progression
var panel: PanelContainer
var title: Label
var values := {}
var buttons := {}
var message: Label

func _ready() -> void:
	layer = 7
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -420
	panel.offset_right = -16
	panel.offset_top = -235
	panel.offset_bottom = 235
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	title = Label.new()
	title.add_theme_font_size_override("font_size",20)
	stack.add_child(title)
	var descriptors := {"ofensiva":"Daño aditivo","defensiva":"Vida máxima","utilidad":"Generación de recurso","dominio":"Daño de habilidades"}
	for branch in paragon.BRANCHES:
		var row := HBoxContainer.new()
		stack.add_child(row)
		var value := Label.new()
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(value)
		values[branch] = value
		value.tooltip_text = descriptors[branch]
		var button := Button.new()
		button.text = "+1"
		button.pressed.connect(_assign.bind(branch))
		row.add_child(button)
		var ten := Button.new()
		ten.text = "+10"
		ten.pressed.connect(_assign.bind(branch,10))
		row.add_child(ten)
		buttons[branch] = [button,ten]
	var reset := Button.new()
	reset.text = "Redistribuir todos los puntos (gratis, provisional)"
	reset.pressed.connect(func(): paragon.reset())
	stack.add_child(reset)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(message)
	paragon.changed.connect(refresh)
	progression.changed.connect(func(_result): refresh())
	panel.hide()
	refresh()

func _assign(branch: String, amount: int = 1) -> void:
	paragon.assign(branch,amount)

func refresh() -> void:
	var state: Dictionary = progression.snapshot()
	var points: Dictionary = paragon.snapshot()
	var available: int = paragon.available()
	title.text = "Paragon %d · %d puntos libres · P cerrar" % [state.paragonRank,available]
	message.text = "Se desbloquea al nivel 70." if state.level < 70 else "Los puntos modifican Balance y se guardan con el personaje."
	for branch in paragon.BRANCHES:
		values[branch].text = "%s: %d" % [branch.capitalize(),points[branch]]
		buttons[branch][0].disabled = available < 1
		buttons[branch][1].disabled = available < 10

func toggle() -> bool:
	panel.visible = not panel.visible
	return panel.visible
