extends PanelContainer
## One presentation-only encounter panel; reuses the 026D exact intent validator.
const Badge=preload("res://scripts/presentation_v2/creature_motion/boss_badge.gd")
const Boss=preload("res://scripts/boss_core/boss_catalog.gd")
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const ROOT="res://assets/edran_boss_phase_view_v2/"
var _badge:Badge
var _access:=Access.new()
var _data:Dictionary={}
var _boss:=""
var _actor:=""
var _clock:=-1
var _phase:=0
var _state:=""
var _pending:Dictionary={}
var _title:Label
var _status:Label
var _bar:ProgressBar
var _icon:TextureRect
var _cache:Dictionary={}
func _ready()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-boss-phase-view-1": _data=raw
	_badge=Badge.new()
	add_child(_badge)
	_badge.hide()
	theme=_access.service_theme()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var frame:=VBoxContainer.new()
	add_child(frame)
	var header:=HBoxContainer.new()
	frame.add_child(header)
	_icon=TextureRect.new()
	_icon.custom_minimum_size=Vector2(48,48)
	_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(_icon)
	_title=Label.new()
	_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	_status=Label.new()
	_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(_status)
	_bar=ProgressBar.new()
	_bar.max_value=1.0
	_bar.show_percentage=false
	_bar.custom_minimum_size.y=8
	frame.add_child(_bar)
	hide()
func catalog()->Array:
	return _data.get("rows",[]).duplicate(true)
func _row(id:String)->Dictionary:
	for r in _data.get("rows",[]):
		if r.id==id: return r
	return {}
func configure(boss_id:String,actor_id:String,confirmed:bool)->bool:
	if not confirmed or not is_node_ready() or _row(boss_id).is_empty(): return false
	if not _actor.is_empty(): return _actor==actor_id and _boss==boss_id
	if not _badge.configure(boss_id,actor_id): return false
	_boss=boss_id
	_actor=actor_id
	_phase=0
	_state="ready"
	var row:=_row(boss_id)
	var path:String=ROOT+row.icon
	if not _cache.has(path):
		_cache[path]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	_icon.texture=_cache[path]
	_icon.visible=_icon.texture!=null
	_paint()
	return true
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	return true
func consume(intent:Dictionary,confirmed:bool)->bool:
	if not confirmed or _actor.is_empty() or _state=="closed": return false
	if not _badge.consume(intent,Vector3.ZERO): return false
	# Validator is reused off-screen; never duplicate a live 3D warning or camera.
	_badge.hide()
	_clock=int(intent.atMs)
	_phase=int(intent.phase)
	match intent.kind:
		"phase":
			_state="phase"
			_pending.clear()
		"warning":
			_state="warning"
			_pending=intent.duplicate(true)
		"action":
			_state="action"
			_pending.clear()
		"cancel":
			_state="cancel"
			_pending.clear()
	_paint()
	return true
func advance(now_ms:int)->bool:
	if _actor.is_empty() or _state=="closed" or not _badge.advance(now_ms): return false
	_clock=now_ms
	_badge.hide()
	_paint()
	return true
func close(actor_id:String,confirmed:bool)->bool:
	if not confirmed or _actor.is_empty() or actor_id!=_actor or _state=="closed": return false
	_badge.clear()
	_pending.clear()
	_state="closed"
	_paint()
	return true
func _paint()->void:
	visible=not _actor.is_empty() and _state!="closed"
	if not visible: return
	_title.text=_row(_boss).name+" · FASE "+str(_phase+1)
	_bar.hide()
	match _state:
		"warning":
			var remaining:=maxi(0,int(_pending.dueMs)-_clock)
			var duration:=int(_pending.dueMs)-int(_pending.atMs)
			var label:String=_data.labels.get(_pending.mechanicId,_pending.mechanicId)
			_status.text="AVISO · "+label+" · %.1f s"%(float(remaining)/1000.0) if remaining>0 else "Aviso finalizado · esperando resolución"
			_bar.value=clampf(float(remaining)/float(duration),0,1)
			_bar.visible=remaining>0
		"phase": _status.text="Cambio de fase confirmado"
		"action": _status.text="Acción confirmada"
		"cancel": _status.text="Aviso cancelado"
		_: _status.text="Encuentro confirmado"
func inspection()->Dictionary:
	return {"bossId":_boss,"actorId":_actor,"phase":_phase,"clock":_clock,"state":_state,"pending":_pending.duplicate(true),"visible":visible,"cameraWrites":0,"iconAvailable":_icon!=null and _icon.texture!=null}
func clear()->void:
	if is_instance_valid(_badge): _badge.clear()
	_boss=""
	_actor=""
	_clock=-1
	_phase=0
	_state=""
	_pending.clear()
	if is_instance_valid(_icon): _icon.texture=null
	hide()
func release()->void:
	clear()
	_cache.clear()
