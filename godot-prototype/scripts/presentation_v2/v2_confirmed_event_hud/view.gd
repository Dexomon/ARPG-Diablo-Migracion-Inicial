extends VBoxContainer
const EventProjection=preload("res://scripts/presentation_v2/v2_confirmed_event_hud/projection.gd")
var _title:=Label.new()
var _progress:=ProgressBar.new()
var _detail:=Label.new()
var _last:Dictionary={}
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for n in [_title,_progress,_detail]:
		n.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(n)
	_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hide()
func refresh(s:Dictionary,visit:String,site_visible:bool,near:bool,visible_ids:Array)->void:
	var next:=EventProjection.project(s,visit,site_visible,near,visible_ids)
	if next==_last:return
	_last=next
	visible=not next.is_empty()
	if next.is_empty():return
	_title.text=next.caption+" · "+next.site
	_progress.max_value=next.targetCount
	_progress.value=next.progress
	_progress.show_percentage=false
	_detail.text="%d/%d · %s"%[next.progress,next.targetCount,next.rewardText]
	if next.clockMs!=null:_detail.text+=" · %d s"%ceili(float(next.clockMs)/1000.0)
func clear()->void:
	_last.clear()
	hide()
