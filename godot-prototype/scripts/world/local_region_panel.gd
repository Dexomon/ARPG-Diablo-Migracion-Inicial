extends CanvasLayer
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Map = preload("res://scripts/world/region_minimap.gd")
var panel: PanelContainer
var _map: Control
var _info: Label
var close_button: Button

func _ready() -> void:
	panel = Style.panel(self)
	var frame := VBoxContainer.new()
	panel.add_child(frame)
	Style.label(frame,"Cartografía de la región",Style.ACCENT,24)
	_info = Style.label(frame,"",Style.MUTED)
	_map = Map.new()
	_map.overview = true
	_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(_map)
	Style.label(frame,"Oro: vos · Verde: entrada disponible · Rojo: entrada bloqueada · Beige: sitio visitado · Oscuro: sin explorar",Style.MUTED)
	close_button = Style.button(frame,"Cerrar mapa · Tab / Esc",func(): panel.hide())
	panel.hide()
	Style.focus_when_open(panel,close_button)

func configure(layout: Dictionary, explored: Dictionary, cell: Vector2i, level: int, dimensions: Vector2, sites: Array = [], found: Dictionary = {}) -> void:
	_map.configure(layout,explored)
	_map.update_marker(cell,level)
	_map.set_sites(sites,found)
	_info.text = "%d × %d m · %d%% del terreno transitable descubierto · No permite teletransporte" % [dimensions.x,dimensions.y,_map.percent()]

func toggle() -> void:
	panel.visible = not panel.visible
