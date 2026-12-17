extends CanvasLayer
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const View=preload("res://scenes/waypoint_view/waypoint_view.tscn")
var panel:PanelContainer
var snapshot:Callable
var request:Callable
var view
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
	panel.add_child(view)
	view.close_requested.connect(panel.hide)
	view.action_requested.connect(func(intent:Dictionary):if request.is_valid():request.call(intent))
	panel.hide()
func refresh()->void:
	var model:Dictionary=snapshot.call()
	if view._character.is_empty():view.configure(model)
	else:view.refresh(model)
func toggle()->void:
	if panel.visible:panel.hide();return
	panel.show()
	refresh()
