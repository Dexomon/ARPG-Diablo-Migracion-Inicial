extends Control
signal action_requested(request:Dictionary)
const PanelView=preload("board_panel.gd")
var ui=make_panel()
var model:Dictionary={}
var latch:Dictionary={}

func make_panel()->CanvasLayer:
	return PanelView.new()

func _ready()->void:
	add_child(ui)
	ui.panel.show()
	ui.request_back=_back
	ui.configure(func():return model,_dispatch)
	ui.cancel.grab_focus()
	visibility_changed.connect(_sync_visibility)
	_sync_visibility()

func _sync_visibility()->void:
	ui.visible=is_visible_in_tree()
	if not ui.visible:ui.clear_selection()

func configure(v:Dictionary)->bool:
	return refresh(v)

func refresh(v:Dictionary)->bool:
	if not v.get("characterId") is String or v.characterId.strip_edges().is_empty() or not v.get("revision") is int or v.revision<0 or not ui.valid_model(v):
		if is_node_ready():ui.clear_selection();ui.panel.hide()
		return false
	if not model.is_empty() and (model.characterId!=v.characterId or v.revision<model.revision or v.nowMs<model.nowMs):
		if is_node_ready():ui.clear_selection();ui.panel.hide()
		return false
	var comparable:=v.duplicate()
	if not model.is_empty():comparable.nowMs=model.nowMs
	var clock_only:bool=comparable==model
	model=v.duplicate(true)
	if is_node_ready():
		ui.panel.show()
		if not clock_only or ui.data.is_empty():ui.refresh()
		elif not ui.pending.is_empty() and not ui.confirmation_valid(model):ui.refresh()
		elif ui.pending.is_empty():ui.data.nowMs=model.nowMs
	return true

func _dispatch(cmd:Dictionary)->bool:
	if not is_visible_in_tree() or not ui.panel.visible or latch=={"revision":model.revision,"characterId":model.characterId}:return false
	latch={"revision":model.revision,"characterId":model.characterId}
	action_requested.emit(cmd.duplicate(true))
	return true

func _back()->void:
	if model.is_empty() or not is_visible_in_tree():return
	ui.clear_selection()
	action_requested.emit({"kind":"back","revision":model.revision,"characterId":model.characterId})

func _unhandled_input(event:InputEvent)->void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		if ui.pending.is_empty():_back()
		else:ui.clear_selection();ui.cancel.grab_focus()
		get_viewport().set_input_as_handled()
