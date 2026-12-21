extends CanvasLayer
const Events:=preload("res://scripts/regional_event_core/event_catalog.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const TITLES:={"defend":"Defender enclave","clear":"Despejar amenaza","rescue":"Rescatar exploradores","relic":"Investigar reliquia","roaming":"Encuentro itinerante","survey":"Cartografiar ruina","cipher":"Descifrar hito","route":"Señalizar el paso"}
const PHASES:={"interact":"Interactuar","inspect":"Investigar","defeat":"Derrotar amenazas","rescue":"Rescatar"}
const STATUS:={"locked":"Disponible","active":"En curso","success":"Completado","failure":"Finalizado sin éxito"}
var panel:PanelContainer
var _provider:=Callable()
var _action:=Callable()
var _title:Label
var _detail:Label
var _clock:Label
var _progress:ProgressBar
var _accept:Button
var _abandon:Button
var _snapshot:Dictionary={}
var _sent:Dictionary={}
var _busy:=false
func _ready()->void:
	_ensure()
func configure(provider:Callable,action:Callable)->void:
	if _busy:
		return
	_provider=provider
	_action=action
	_sent.clear()
	refresh()
func _ensure()->void:
	if is_instance_valid(panel):
		return
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=19
	panel=PanelContainer.new()
	panel.name="RegionalEventHud"
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left=-410
	panel.offset_right=-20
	panel.offset_top=24
	panel.offset_bottom=24
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#201b1bed")
	style.border_color=Color("#96714d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left=14
	style.content_margin_right=14
	style.content_margin_top=12
	style.content_margin_bottom=12
	panel.add_theme_stylebox_override("panel",style)
	var box:=VBoxContainer.new()
	box.add_theme_constant_override("separation",8)
	panel.add_child(box)
	_title=_label("Evento regional",20)
	_title.name="Title"
	_title.add_theme_color_override("font_color",Color("#d6ab74"))
	box.add_child(_title)
	_detail=_label("",16)
	_detail.name="Detail"
	box.add_child(_detail)
	_progress=ProgressBar.new()
	_progress.name="Progress"
	_progress.show_percentage=false
	_progress.custom_minimum_size.y=12
	box.add_child(_progress)
	_clock=_label("",16)
	_clock.name="Clock"
	box.add_child(_clock)
	var buttons:=HBoxContainer.new()
	box.add_child(buttons)
	_accept=Button.new()
	_accept.name="Accept"
	_accept.text="Aceptar"
	buttons.add_child(_accept)
	_accept.pressed.connect(_dispatch.bind("accept"))
	_abandon=Button.new()
	_abandon.name="Abandon"
	_abandon.text="Abandonar"
	buttons.add_child(_abandon)
	_abandon.pressed.connect(_dispatch.bind("abandon"))
	panel.hide()
func refresh()->void:
	_ensure()
	if _busy:
		return
	_snapshot={}
	if _provider.is_valid():
		_busy=true
		var raw:Variant=_provider.call()
		_busy=false
		if _valid(raw):
			_snapshot=raw.duplicate(true)
	_render()
func _render()->void:
	if _snapshot.is_empty():
		panel.hide()
		_accept.disabled=true
		_abandon.disabled=true
		return
	var s:=_snapshot
	var spec:=Events.get_event(s.eventId)
	var site:=Sites.get_site(s.siteId)
	var phase:Dictionary=spec.phases[s.phaseIndex]
	panel.show()
	_title.text=TITLES[s.eventId.get_slice("/",2)]+" · "+STATUS[s.status]
	_detail.text=site.name+"\nFase %d/%d · %s: %d/%d"%[s.phaseIndex+1,spec.phases.size(),PHASES[phase.kind],s.progress,phase.targetCount]
	_progress.max_value=phase.targetCount
	_progress.value=s.progress
	_clock.text="Tiempo restante: %.1f s"%(maxi(0,s.deadlineMs-s.nowMs)/1000.0) if s.status=="active" else "Sin cuenta regresiva"
	_accept.visible=s.status=="locked"
	_abandon.visible=s.status=="active"
	_accept.disabled=not s.canAccept or not _action.is_valid() or _sent.has(_key("accept")) or _sent.size()>=256
	_abandon.disabled=not s.canAbandon or not _action.is_valid() or _sent.has(_key("abandon")) or _sent.size()>=256
func _dispatch(kind:String)->void:
	if _busy or _snapshot.is_empty() or not panel.visible or not _action.is_valid() or _sent.size()>=256:
		return
	var key:=_key(kind)
	if _sent.has(key) or (kind=="accept" and _accept.disabled) or (kind=="abandon" and _abandon.disabled):
		return
	var s:=_snapshot
	var intent:Dictionary={"kind":kind,"eventId":s.eventId,"visitId":s.visitId,"siteId":s.siteId,"revision":s.revision}
	_busy=true
	var accepted:Variant=_action.call(intent)
	_busy=false
	if typeof(accepted)==TYPE_BOOL and accepted:
		_sent[key]=true
		refresh()
	else:
		_clock.text="Solicitud rechazada por el controlador."
func _key(kind:String)->String:
	var s:=_snapshot
	return "%s|%s|%s|%s|%d"%[kind,s.eventId,s.visitId,s.siteId,s.revision]
static func _valid(s:Variant)->bool:
	var keys:=["eventId","visitId","siteId","status","phaseIndex","progress","revision","deadlineMs","nowMs","canAccept","canAbandon"]
	if typeof(s)!=TYPE_DICTIONARY or s.size()!=keys.size():
		return false
	for key in s:
		if typeof(key)!=TYPE_STRING or key not in keys:
			return false
	for key in ["eventId","visitId","siteId","status"]:
		if typeof(s.get(key))!=TYPE_STRING or s[key].length()>80 or s[key].is_empty():
			return false
	for ch in s.visitId:
		if ch not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-":
			return false
	var spec:=Events.get_event(s.eventId)
	var site:=Sites.get_site(s.siteId)
	if spec.is_empty() or site.is_empty() or site.zoneId not in spec.zoneIds or site.kind!=spec.siteKind or not STATUS.has(s.status):
		return false
	if not _int(s.phaseIndex,0,spec.phases.size()-1) or not _int(s.revision,0,128) or not _int(s.nowMs,0,9007199254620991) or not _int(s.deadlineMs,-1,9007199254740991):
		return false
	var p:Dictionary=spec.phases[s.phaseIndex]
	if not _int(s.progress,0,p.targetCount) or typeof(s.canAccept)!=TYPE_BOOL or typeof(s.canAbandon)!=TYPE_BOOL:
		return false
	if s.canAccept and s.status!="locked" or s.canAbandon and s.status!="active":
		return false
	match s.status:
		"locked":
			return s.phaseIndex==0 and s.progress==0 and s.revision==0 and s.deadlineMs==-1
		"active":
			return s.revision>0 and s.progress<p.targetCount and s.deadlineMs>=0 and s.deadlineMs<=s.nowMs+p.timeoutSeconds*1000
		"success":
			return s.revision>0 and s.phaseIndex==spec.phases.size()-1 and s.progress==p.targetCount and s.deadlineMs==-1
		"failure":
			return s.revision>0 and s.deadlineMs==-1 and s.progress<p.targetCount
	return false
static func _int(v:Variant,lo:int,hi:int)->bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi
static func _label(t:String,size_:int)->Label:
	var l:=Label.new()
	l.text=t
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size_)
	return l
