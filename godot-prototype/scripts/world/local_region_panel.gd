extends CanvasLayer
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Map = preload("res://scripts/world/region_minimap.gd")
var panel: PanelContainer
var _map: Control
var _info: Label
var close_button: Button
var route_button:Button
var return_button:Button
var toggle_route:Callable
var request_return:Callable
var _guide:=false

func _ready() -> void:
	panel = Style.panel(self)
	var frame := VBoxContainer.new()
	panel.add_child(frame)
	var title := Style.label(frame,"Cartografía de la región",Style.ACCENT,24)
	Style.Jade.illustrate(title,"local")
	_info = Style.label(frame,"",Style.MUTED)
	_map = Map.new()
	_map.overview = true
	_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(_map)
	Style.label(frame,"Punto dorado · vos     Rombo · piedra     Línea · ruta     Burbuja · viajero     Cruz · pedido",Style.MUTED)
	var actions:=HBoxContainer.new()
	frame.add_child(actions)
	route_button=Style.button(actions,"Mostrar ruta a la piedra",func():
		_guide=not _guide
		_map.set_waypoint(_map._waypoint,_map._waypoint_unlocked,_map._tile_size,_guide)
		route_button.text="Ocultar ruta" if _guide else "Mostrar ruta a la piedra"
		if toggle_route.is_valid():toggle_route.call(_guide))
	return_button=Style.button(actions,"Regresar al Refugio · H",func():if request_return.is_valid():request_return.call())
	Style.Jade.action(return_button)
	Style.Jade.Signs.mark(route_button,"travel")
	close_button = Style.button(actions,"Cerrar · Tab / Esc",func(): panel.hide())
	panel.hide()
	Style.focus_when_open(panel,close_button)

func configure(layout: Dictionary, explored: Dictionary, cell: Vector2i, level: int, dimensions: Vector2, sites: Array = [], found: Dictionary = {}, waypoint:=Vector2i(-1,-1), unlocked:=false, tile_size:=9.0, guide:=false, can_return:=false) -> void:
	_map.configure(layout,explored)
	_map.update_marker(cell,level)
	_map.set_sites(sites,found)
	_guide=guide
	_map.set_waypoint(waypoint,unlocked,tile_size,guide)
	route_button.disabled=waypoint.x<0
	route_button.text="Ocultar ruta" if _guide else "Mostrar ruta a la piedra"
	return_button.disabled=not can_return
	_info.text = "%d × %d m · %d%% explorado"%[dimensions.x,dimensions.y,_map.percent()]
	if waypoint.x>=0:_info.text+=" · "+_map.waypoint_caption()

func chart() -> Control:
	return _map

func toggle() -> void:
	panel.visible = not panel.visible
