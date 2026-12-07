extends Control
## Explicitly isolated synthetic demo; never changes zone or runtime.
const Scene := preload("res://scenes/waypoint_view/waypoint_view.tscn")
const Fixture := preload("fixture.gd")
var _state:Dictionary
var _view:Control
var _log:Label
func _ready()->void:
	var box:=VBoxContainer.new();add_child(box);box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_log=Label.new();_log.text=" DEMO QA · datos sintéticos / sin traslado real ";_log.add_theme_color_override("font_color",Color("#ffcf83"));box.add_child(_log)
	var row:=HBoxContainer.new();box.add_child(row)
	for kind in ["Disponible","Combate","Canalización","Daño"]:
		var b:=Button.new();b.text=kind;b.pressed.connect(_scenario.bind(kind));row.add_child(b)
	_view=Scene.instantiate();_view.size_flags_vertical=Control.SIZE_EXPAND_FILL;box.add_child(_view)
	_state=Fixture.authority();_view.configure(_state)
	_view.action_requested.connect(_intent);_view.close_requested.connect(func()->void:_log.text=" DEMO QA · se solicitó cerrar; sin efecto de juego ")
func _scenario(kind:String)->void:
	_state=Fixture.authority(_state.revision+1)
	match kind:
		"Combate":_state.inCombat=true
		"Canalización":_state.channelState="channeling";_state.channelRemainingMs=2400
		"Daño":_state.channelState="cancelled";_state.channelReason="Canal interrumpido por daño (QA)."
	_view.refresh(_state)
	_log.text=" DEMO QA · "+kind+" / sin traslado real "
func _intent(value:Dictionary)->void:
	_log.text=" DEMO QA · intención recibida: "+str(value.kind)+" → "+str(value.zoneId)+" / no se movió el personaje "
