extends PanelContainer
## Read-only view of confirmed A #212 snapshot; never advances a gameplay clock.
signal milestone_cue_requested(milestone:int)
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const ROOT="res://assets/edran_kill_streak_view_v2/"
const LEVELS=[10,25,50,100,150]
var _access:=Access.new()
var _data:Dictionary={}
var _visit:=""
var _sequence:=-1
var _count:=0
var _tier:=0
var _remaining:=0.0
var _multiplier:=1.0
var _audio_opt_in:=false
var _paused:=false
var _pulse:Tween
var _heading:Label
var _time:Label
var _bar:ProgressBar
var _badge:TextureRect
var _cache:Dictionary={}
var _cue_count:=0
func _ready()->void:
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-streak-view-1": _data=d
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var frame:=VBoxContainer.new()
	add_child(frame)
	var line:=HBoxContainer.new()
	frame.add_child(line)
	_badge=TextureRect.new()
	_badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_badge.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_badge.custom_minimum_size=Vector2(32,32)
	_badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	line.add_child(_badge)
	_heading=Label.new()
	_heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	line.add_child(_heading)
	_time=Label.new()
	_time.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	frame.add_child(_time)
	_bar=ProgressBar.new()
	_bar.min_value=0
	_bar.max_value=5.0
	_bar.show_percentage=false
	_bar.custom_minimum_size=Vector2(0,8)
	_bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.add_child(_bar)
	preset("standard")
	hide()
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	if _access.settings().reducedMotion: _stop_pulse()
	if _heading!=null: _paint()
	return true
func set_sound_opt_in(on:bool)->void:
	_audio_opt_in=on
func set_paused(on:bool)->void:
	_paused=on
	if _pulse!=null and _pulse.is_valid():
		if on: _pulse.pause()
		else: _pulse.play()
func _stop_pulse()->void:
	if _pulse!=null and _pulse.is_valid(): _pulse.kill()
	_pulse=null
	modulate=Color.WHITE
static func _level(count:int)->int:
	var tier:=0
	for n in LEVELS:
		if count>=n: tier=n
	return tier
static func _number(v:Variant)->bool:
	return (v is int or v is float) and is_finite(float(v))
func consume(dto:Dictionary)->bool:
	# A supplies actual snapshot and visit/sequence wrapper, not an inferred hit/kill.
	var visit:Variant=dto.get("visitId")
	var seq:Variant=dto.get("sequence")
	var count:Variant=dto.get("count")
	var remaining:Variant=dto.get("remaining")
	var multiplier:Variant=dto.get("multiplier")
	if _heading==null or dto.get("confirmed")!=true or not visit is String or visit.is_empty() or visit.length()>128 or not seq is int or seq<0 or not count is int or count<0 or not _number(remaining) or remaining<0 or remaining>5 or not _number(multiplier) or multiplier<1 or multiplier>4: return false
	if (count==0 and remaining!=0) or (count>0 and remaining<=0): return false
	var same:bool=visit==_visit
	if same and seq<=_sequence: return false
	var next:=_level(count)
	var crossed:bool=same and count>_count and _count>0 and next>_tier and next>0
	if not same: _stop_pulse()
	_visit=visit
	_sequence=seq
	_count=count
	_remaining=float(remaining)
	_multiplier=float(multiplier)
	_tier=next
	_paint()
	if crossed and not _paused:
		if not _access.settings().reducedMotion:
			_stop_pulse()
			modulate=Color(1,1,.82,1)
			_pulse=create_tween()
			_pulse.tween_property(self,"modulate",Color.WHITE,.24)
		if _audio_opt_in:
			# Presentation-only request, A routes to its one audio sink or ignores.
			_cue_count+=1
			milestone_cue_requested.emit(_tier)
	return true
func _paint()->void:
	visible=_count>0 and _remaining>0
	_heading.text="RACHA %d · EXP ×%.2f"%[_count,_multiplier]
	_time.text="%.1f s restantes"%_remaining
	_bar.value=_remaining
	_badge.texture=null
	_badge.visible=_tier>0
	for row in _data.get("milestones",[]):
		if int(row.count)!=_tier: continue
		_time.text=row.label+" · "+_time.text
		var path:String=ROOT+row.icon
		if not _cache.has(path): _cache[path]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
		_badge.texture=_cache[path]
		_badge.visible=_badge.texture!=null
		break
	if not visible: _stop_pulse()
func clear()->void:
	_stop_pulse()
	_visit=""
	_sequence=-1
	_count=0
	_remaining=0
	_multiplier=1
	_tier=0
	_paused=false
	_cue_count=0
	_cache.clear()
	if _heading!=null: _paint()
func inspection()->Dictionary:
	return {"visitId":_visit,"sequence":_sequence,"count":_count,"remaining":_remaining,"multiplier":_multiplier,"tier":_tier,"cueRequests":_cue_count,"visible":visible,"paused":_paused,"reducedMotion":_access.settings().reducedMotion}
