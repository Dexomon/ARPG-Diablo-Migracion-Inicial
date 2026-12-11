extends PanelContainer
## Normalized confirmed quest/event presentation. Never discovers or activates candidates.
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const ROOT="res://assets/edran_quest_event_feedback_v2/"
const STATES={"offered":"DISPONIBLE","active":"EN CURSO","completed":"COMPLETADO","failed":"FALLIDO","cancelled":"CANCELADO"}
const KINDS=["inspect","npc","event","objective"]
var _access:=Access.new()
var _ids:Dictionary={}
var _cache:Dictionary={}
var _model:Dictionary={}
var _list:VBoxContainer
var _scroll:ScrollContainer
var _heading:Label
func _init()->void:
	var m:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if m is Dictionary and m.get("schema")=="edran-quest-feedback-1":
		for r in m.rows: _ids[r.id]=r.stepIds
static func _text(v:Variant,n:int)->bool:
	return v is String and not v.strip_edges().is_empty() and v.length()<=n
func project(s:Dictionary)->Dictionary:
	if s.get("confirmed")!=true or not _text(s.get("visitId"),128) or not s.get("revision") is int or s.revision<0 or not s.get("fixture") is bool or not s.get("entries") is Array or s.entries.size()>32: return {}
	var out:Array=[]
	var seen:Dictionary={}
	for r in s.entries:
		if not r is Dictionary or not _text(r.get("id"),128) or seen.has(r.id) or not r.get("visible") is bool: return {}
		seen[r.id]=true
		if not r.visible: continue
		if not _text(r.get("title"),240) or not STATES.has(r.get("state")) or not r.get("kind") in KINDS or not r.get("steps") is Array or r.steps.size()>12: return {}
		var steps:Array=[]
		var step_ids:Dictionary={}
		for step in r.steps:
			if not step is Dictionary or not _text(step.get("id"),128) or step_ids.has(step.id) or not step.get("visible") is bool: return {}
			step_ids[step.id]=true
			if _ids.has(r.id) and step.id not in _ids[r.id]: return {}
			if not step.visible: continue
			if not _text(step.get("label"),240) or not step.get("current") is int or not step.get("target") is int or step.current<0 or step.target<1 or step.current>step.target: return {}
			steps.append({"id":step.id,"label":step.label,"current":step.current,"target":step.target})
		var reason:Variant=r.get("reason","")
		if not reason is String or reason.length()>400: return {}
		out.append({"id":r.id,"title":r.title,"state":r.state,"kind":r.kind,"steps":steps,"reason":reason})
	return {"visitId":s.visitId,"revision":s.revision,"fixture":s.fixture,"entries":out}
func _ready()->void:
	theme=_access.service_theme()
	var frame:=VBoxContainer.new()
	add_child(frame)
	_heading=Label.new()
	_heading.text="OBJETIVOS"
	frame.add_child(_heading)
	_scroll=ScrollContainer.new()
	_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_scroll.follow_focus=true
	_scroll.focus_mode=Control.FOCUS_ALL
	frame.add_child(_scroll)
	_list=VBoxContainer.new()
	_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
func configure(s:Dictionary)->bool:
	if not is_node_ready(): return false
	var p:=project(s)
	if p.is_empty() or (p.visitId==_model.get("visitId") and p.revision<=_model.get("revision",-1)): return false
	_model=p
	_paint()
	return true
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	if is_node_ready(): _paint()
	return true
func _icon(id:String)->Texture2D:
	if not _cache.has(id):
		var path:=ROOT+id+".svg"
		_cache[id]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _cache[id]
func _label(parent:Node,t:String)->void:
	var l:=Label.new()
	l.text=t
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
func _paint()->void:
	for n in _list.get_children(): n.free()
	_heading.text="OBJETIVOS · EJEMPLO" if _model.get("fixture",false) else "OBJETIVOS"
	for r in _model.get("entries",[]):
		var panel:=PanelContainer.new()
		_list.add_child(panel)
		var col:=VBoxContainer.new()
		panel.add_child(col)
		var line:=HBoxContainer.new()
		col.add_child(line)
		var tex:=TextureRect.new()
		tex.texture=_icon(r.state)
		tex.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.custom_minimum_size=Vector2(28,28)
		line.add_child(tex)
		_label(line,STATES[r.state])
		_label(col,r.title)
		for step in r.steps:
			_label(col,"%s · %d/%d"%[step.label,step.current,step.target])
			var bar:=ProgressBar.new()
			bar.max_value=step.target
			bar.value=step.current
			bar.show_percentage=false
			col.add_child(bar)
		if not r.reason.is_empty(): _label(col,r.reason)
func marker_descriptor(event_id:String)->Dictionary:
	for r in _model.get("entries",[]):
		if r.id==event_id:
			return {"id":r.id,"state":r.state,"text":STATES[r.state],"texture":_icon(r.state)}
	return {}
func inspection()->Dictionary:
	return _model.duplicate(true)
func clear()->void:
	_model.clear()
	_cache.clear()
	if is_node_ready(): _paint()
