extends VBoxContainer
const P=preload("res://scripts/presentation_v2/v2_nested_dungeon_ux/projection.gd")
var _label:=Label.new()
var _bar:=ProgressBar.new()
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_label);add_child(_bar);hide()
func refresh(s:Dictionary,run_id:String,interaction:String,return_confirmed:bool)->void:
	var p:=P.project(s,run_id,interaction,return_confirmed)
	visible=not p.is_empty()
	if p.is_empty():return
	_label.text="%s · Amenazas %d/%d\n%s\n%s"%[p.title,p.remaining,p.total,p.caption,p.rewardText]
	_bar.max_value=maxi(1,p.total);_bar.value=p.defeated
func clear()->void:
	hide()
	_label.text=""
	_bar.value=0
