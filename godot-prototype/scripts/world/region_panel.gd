extends CanvasLayer
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Atlas = preload("res://scripts/world/region_atlas_map.gd")
var _atlas
var panel: PanelContainer
var enter: Callable
var _cards: Array[Button] = []
var _nodes: Label
var _message: Label
var _heading: Label
var _level := 1
var _can_enter := false
var _zone := "town"
var _location_override := ""
var _discovered: Array = []
var _selected := -1

func _ready() -> void:
	panel = Style.panel(self)
	var body := Style.stack(panel,"Mapa de Edran","G / Esc · cerrar","Elegí un acto para ver sus rutas y accesos.")
	_heading = Style.label(body)
	var grid := GridContainer.new()
	grid.columns = 2
	body.add_child(grid)
	for act in range(5):
		var button := Style.button(grid,"",func(): _choose(act))
		button.custom_minimum_size = Vector2(250,62)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		Style.Jade.Signs.mark(button,"world",32)
		button.toggle_mode = true
		_cards.append(button)
	_atlas = Atlas.new()
	body.add_child(_atlas)
	_nodes = Style.label(body,"",Style.MUTED)
	_message = Style.label(body,"",Style.ACCENT)
	panel.hide()
	Style.focus_when_open(panel,_cards[0])

func configure(level: int, zone: String, discovered: Array, can_enter: bool, location_override: String = "") -> void:
	_level = level
	_zone = zone
	_discovered = discovered.duplicate()
	_can_enter = can_enter
	_location_override = location_override

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	_selected = -1
	_heading.text = "Ubicación: "+(World.display_name(_zone) if _location_override.is_empty() else _location_override)
	_show_routes(maxi(0,World.get_zone(_zone).actIndex))
	_message.text = "Elegí un acto en la puerta sur del Refugio para entrar." if _can_enter else "Acercate a las puertas físicas para viajar. Este mapa no teletransporta."
	for act in range(5):
		var id := "f%d" % act
		var meta := Bridge.Catalog.get_region(id)
		_cards[act].text = "ACTO %d · %s\nNv. %d–%d%s" % [act+1,World.display_name(id),meta.minLevel,meta.maxLevel," · Descubierto" if id in _discovered else ""]
		_cards[act].disabled = false
		_cards[act].set_pressed_no_signal(act == maxi(0,World.get_zone(_zone).actIndex))
	panel.show()

func _show_routes(act: int) -> void:
	_atlas.configure(act,_zone,_discovered)
	var lines: Array[String] = []
	for prefix in World.PREFIXES:
		var key: String = prefix+str(act)
		var icon := "◆ " if key==_zone else ("● " if key in _discovered else "○ ")
		lines.append(icon+World.display_name(key))
	_nodes.text = "◆ Ubicación    ● Visitado    ○ Por explorar     ·     %d descubrimientos\n"%_discovered.size()+"    ".join(lines)

func _choose(act: int) -> void:
	for i in _cards.size():
		_cards[i].set_pressed_no_signal(i == act)
	var id := "f%d" % act
	_show_routes(act)
	if not Bridge.eligible(id,_level):
		_selected = -1
		_message.text = "Acto bloqueado por nivel. Requiere Nv. %d." % Bridge.Catalog.get_region(id).minLevel
		return
	if not _can_enter:
		_selected = -1
		_message.text = "Seleccionado para consultar. Viajá mediante entradas físicas."
		return
	if _selected != act:
		_selected = act
		_message.text = "Presioná la tarjeta nuevamente para entrar a "+World.display_name(id)+"."
		return
	if enter.is_valid() and enter.call(id): panel.hide()
	else: _message.text = "Entrada rechazada: revisá proximidad, nivel y guardado."
