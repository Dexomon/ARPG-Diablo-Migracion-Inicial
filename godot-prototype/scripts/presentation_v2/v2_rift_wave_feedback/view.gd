extends VBoxContainer
const Feedback=preload("res://scripts/presentation_v2/v2_rift_wave_feedback/feedback.gd")
const QA=preload("res://scripts/presentation_v2/v2_live_rift_progress_qa/qa.gd")
var _feedback:=Feedback.new()
var _label:=Label.new()
var _current_run:=""
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(_label)
	hide()
func refresh(s:Dictionary,confirmed:bool,visible_ids:Array)->void:
	if not confirmed or not s.get("context") is Dictionary or QA.inspect(s,true).is_empty():
		clear()
		return
	var id:=str(s.context.get("runId",""))
	if id!=_current_run:
		clear()
		_current_run=id
	var rows:=_feedback.consume(s,confirmed,visible_ids)
	if rows.is_empty():return
	var lines:Array[String]=[]
	for r in rows:lines.append(r.caption)
	_label.text=" · ".join(lines)
	show()
func clear()->void:
	_feedback.clear()
	_current_run=""
	_label.text=""
	hide()
