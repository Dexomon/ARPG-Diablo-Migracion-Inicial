extends VBoxContainer
const Readout = preload("comparison_readout.gd")
var _rows := {}
var _status: Label

func _ready()->void:
	_status=Label.new()
	_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)
	_status.hide()

func _frame(focused:bool)->StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#242b31") if focused else Color("#181c20")
	style.border_color=Color("#e1c68b") if focused else Color("#4f5963")
	style.set_border_width_all(2 if focused else 1)
	style.set_content_margin_all(8)
	style.set_corner_radius_all(4)
	return style

func _make_row()->PanelContainer:
	var panel:=PanelContainer.new()
	panel.focus_mode=Control.FOCUS_ALL
	panel.mouse_filter=Control.MOUSE_FILTER_PASS
	panel.add_theme_stylebox_override("panel",_frame(false))
	panel.focus_entered.connect(func():panel.add_theme_stylebox_override("panel",_frame(true)))
	panel.focus_exited.connect(func():panel.add_theme_stylebox_override("panel",_frame(false)))
	var label:=Label.new()
	label.name="MetricText"
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	add_child(panel)
	return panel

## Host mounts once in place of metric labels, not alongside them.
## No inputs, actions, equip commands or comparison provider calls.
func refresh(dto:Variant)->void:
	if not is_node_ready():return
	var projected:=Readout.project(dto)
	var used:={}
	for entry in projected.rows:
		var name:String=entry.name
		var row:PanelContainer=_rows.get(name)
		if not is_instance_valid(row):
			row=_make_row()
			_rows[name]=row
		var label:=row.get_node("MetricText") as Label
		label.text=entry.caption
		label.add_theme_color_override("font_color",Color("#a2e1bb") if entry.direction>0 else (Color("#f1aba6") if entry.direction<0 else Color("#d5dae0")))
		row.tooltip_text="%s: %s" % [entry.name,entry.word]
		used[name]=true
	for name in _rows.keys():
		if not used.has(name):
			var stale:PanelContainer=_rows[name]
			remove_child(stale)
			stale.queue_free()
			_rows.erase(name)
	_status.visible=not projected.available
	_status.text=projected.reason
	# Canonical order even when a partial DTO temporarily omitted a metric.
	var pos:=1
	for name in Readout.NAMES:
		if _rows.has(name):
			move_child(_rows[name],pos)
			pos+=1

func clear()->void:
	refresh(null)

func metric_control(name:String)->Control:
	return _rows.get(name)
