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
	_atlas.configure(maxi(0,World.get_zone(_zone).actIndex),_zone,_discovered)
	_nodes.text = "Puertas verdes disponibles · Rojas bloqueadas por nivel · %d descubrimientos" % _discovered.size()
	_message.text = "Elegí un acto junto a la puerta del Refugio para entrar." if _can_enter else "Acercate a las puertas físicas para viajar. Este mapa no teletransporta."
	for act in range(5):
		var id := "f%d" % act
		var meta := Bridge.Catalog.get_region(id)
		_cards[act].text = "ACTO %d · %s\nNv. %d–%d%s" % [act+1,World.ACTS[act],meta.minLevel,meta.maxLevel," · Descubierto" if id in _discovered else ""]
		_cards[act].disabled = false
		_cards[act].set_pressed_no_signal(act == maxi(0,World.get_zone(_zone).actIndex))
	panel.show()

func _choose(act: int) -> void:
	for i in _cards.size():
		_cards[i].set_pressed_no_signal(i == act)
	var id := "f%d" % act
	_atlas.configure(act,_zone,_discovered)
	var lines: Array[String] = []
	for zone in World.list_zones():
		if zone.actIndex == act:
			lines.append(("● " if zone.id in _discovered else "○ ")+World.display_name(zone.id))
	_nodes.text = "Oro: ubicación · verde: descubierto · gris: sin descubrir.\n"+"  •  ".join(lines)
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
		_message.text = "Presioná la tarjeta nuevamente para entrar a "+World.ACTS[act]+"."
		return
	if enter.is_valid() and enter.call(id): panel.hide()
	else: _message.text = "Entrada rechazada: revisá proximidad, nivel y guardado."
