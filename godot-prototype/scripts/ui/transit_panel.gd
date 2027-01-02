extends CanvasLayer
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const View=preload("res://scenes/waypoint_view/waypoint_view.tscn")
var panel:PanelContainer
var snapshot:Callable
var request:Callable
var view
var network_snapshot:Callable
var network_request:Callable
var network
var tabs:TabContainer
func _ready()->void:
	layer=5
	panel=Style.panel(self)
	# The embedded view already has a full frame. Keep the atlas usable at 960x540.
	Style.Jade.mount(panel,0,true)
	panel.offset_left = 10
	panel.offset_right = -10
	panel.offset_top = 8
	panel.offset_bottom = -8
	view=View.instantiate()
	if network_snapshot.is_valid() and network_request.is_valid():
		tabs=TabContainer.new()
		panel.add_child(tabs)
		network=preload("res://scripts/integration/settlement/transit_view.gd").new()
		network.name="Pueblos y refugios"
		network.snapshot=network_snapshot
		network.request=network_request
		tabs.add_child(network)
		view.name="Rutas del mundo"
		tabs.add_child(view)
		var close:=Button.new()
		close.text="Cerrar · Esc"
		network.add_child(close)
		close.pressed.connect(panel.hide)
	else:panel.add_child(view)
	view.close_requested.connect(panel.hide)
	view.action_requested.connect(func(intent:Dictionary):if request.is_valid():request.call(intent))
	panel.hide()
func refresh(keep_selection:bool=false)->void:
	var model:Dictionary=snapshot.call()
	if view._character.is_empty():view.configure(model)
	else:view.refresh(model)
	if is_instance_valid(network):network.refresh(keep_selection)
func toggle()->void:
	if panel.visible:panel.hide();return
	panel.show()
	refresh()
