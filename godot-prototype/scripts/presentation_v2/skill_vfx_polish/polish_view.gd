extends "res://scripts/presentation_v2/skills/skill_fx_view.gd"
## Pinned 022D/028D presentation pool. Does not add a second effect or audio sink.
const POLISH_ROOT="res://assets/edran_skill_vfx_polish_v2/"
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
var _priority_rows:Dictionary={}
var _polished:Dictionary={}
var _access:=Access.new()
func _ready()->void:
	super._ready()
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(POLISH_ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-skill-polish-1":
		for r in d.rows: _priority_rows[r.skillId+"|"+str(int(r.runeIndex))]=r
func preset(id:String)->bool:
	if not _access.preset(id): return false
	var patch:Dictionary=_access.patches().skillEffects
	if not configure(patch): return false
	_apply_polish()
	return true
func describe(skill:String,rune:int,index:int)->Dictionary:
	var key:=skill+"|"+str(rune)
	if not _priority_rows.has(key): return {}
	var row:Dictionary=_priority_rows[key]
	var canonical:=_table.lookup(skill,rune)
	if canonical.is_empty() or canonical.element!=row.element or index<0 or index>=row.operations.size() or canonical.operations.size()!=row.operations.size(): return {}
	var op:Dictionary=row.operations[index]
	var real:Dictionary=canonical.operations[index]
	for k in ["kind","family","trigger"]:
		if op[k]!=real[k]: return {}
	return {"label":op.label,"family":op.family,"element":row.element,"classId":row.classId}
func consume(event:Dictionary)->Dictionary:
	if event.get("confirmed")!=true: return _reject("unconfirmed")
	var spec:Dictionary={}
	if event.get("skillId") is String and event.get("runeIndex",-1) is int and event.get("operationIndex") is int:
		spec=describe(event.skillId,event.get("runeIndex",-1),event.operationIndex)
	var result:=super.consume(event)
	if result.get("visual",false) and not spec.is_empty():
		_polished[event.id]=spec.merged({"phase":event.phase})
		_apply_polish()
	return result
func advance(now_ms:int)->bool:
	if not super.advance(now_ms): return false
	_apply_polish()
	return true
func _apply_polish()->void:
	if not is_instance_valid(_feedback): return
	var active:Dictionary={}
	for slot in _feedback._slots:
		if slot.id.is_empty() or not _polished.has(slot.id): continue
		active[slot.id]=true
		var p:Dictionary=_polished[slot.id]
		# Keep existing family geometry and exact supplied radius; no animated radius expansion.
		slot.node.scale=Vector3.ONE*float(slot.radius)
		slot.label.scale=Vector3.ONE/maxf(.05,float(slot.radius))
		slot.label.text=p.label
		slot.label.visible=true
		slot.label.modulate=Color.WHITE if _access.settings().highContrast else Color("#f4e2bd")
		slot.label.font_size=roundi(42*float(_access.settings().textScale))
		if _access.settings().highContrast: slot.material.albedo_color=Color(1,1,1,.65)
	for slot in _warning_slots:
		if slot.id.is_empty() or not _polished.has(slot.id): continue
		active[slot.id]=true
		var p:Dictionary=_polished[slot.id]
		var label:Label3D=slot.node.get_child(2)
		label.text="AVISO · "+p.label
		label.font_size=roundi(36*float(_access.settings().textScale))
		label.modulate=Color.WHITE if _access.settings().highContrast else Color("#f4e2bd")
	# Purge metadata for expired/recycled slots. No new nodes.
	for id in _polished.keys():
		if not active.has(id): _polished.erase(id)
func cancel(id:String,now_ms:int)->bool:
	var ok:=super.cancel(id,now_ms)
	_polished.erase(id)
	return ok
func _release(slot:Dictionary)->void:
	_polished.erase(slot.id)
	var label:Label3D=slot.node.get_child(2)
	label.text="AVISO"
	label.modulate=Color.WHITE
	label.font_size=36
	super._release(slot)
func clear()->void:
	super.clear()
	_polished.clear()
func inspection()->Dictionary:
	return super.inspection().merged({"priorityVariants":_priority_rows.size(),"polishedActive":_polished.size(),"extraNodes":0},true)
