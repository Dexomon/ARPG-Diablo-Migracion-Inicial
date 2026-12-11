extends Node3D
## Presentation-only, receives confirmed event DTO. One instance per view, not per actor.
const Table=preload("res://scripts/presentation_v2/skills/skill_presentation.gd")
const Feedback=preload("res://scripts/combat_feedback_view/feedback_view.gd")
const Geo=preload("res://scripts/combat_feedback_view/geometry.gd")
const Clip=preload("res://scripts/combat_feedback_view/clip_adapter.gd")
const WARNING_CAP:=8
const SEEN_CAP:=4096
var _table:=Table.new()
var _feedback: Feedback
var _warning_slots: Array[Dictionary]=[]
var _icons: Dictionary={}
var _seen: Dictionary={}
var _clock:=-1
var _settings:={"paused":false,"reducedMotion":false,"flash":true,"maxEffects":24,"maxWarnings":8}
var _audio_sink: Callable
var _counts:={"accepted":0,"rejected":0,"dropped":0,"cancelled":0}
func _ready()->void:
	_feedback=Feedback.new()
	add_child(_feedback)
	var ring:=Geo.create("area")
	for i in range(WARNING_CAP):
		var node:=Node3D.new()
		var mesh:=MeshInstance3D.new()
		mesh.mesh=ring
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.albedo_color=Color("#efc879")
		mesh.material_override=mat
		node.add_child(mesh)
		var icon:=Sprite3D.new()
		icon.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		icon.pixel_size=0.012
		icon.position.y=0.95
		node.add_child(icon)
		var label:=Label3D.new()
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.text="AVISO"
		label.font_size=36
		label.outline_size=8
		label.pixel_size=0.006
		label.position.y=1.45
		node.add_child(label)
		add_child(node)
		node.hide()
		_warning_slots.append({"node":node,"mesh":mesh,"icon":icon,"id":"","end":0})
func bind_audio_sink(sink:Callable)->void:
	# Shared A-owned audio; never clear or change another owner's settings.
	_audio_sink=sink
func configure(patch:Dictionary)->bool:
	var next:=_settings.duplicate()
	for key in patch:
		if not next.has(key): return false
		var v:Variant=patch[key]
		if key in ["maxEffects","maxWarnings"]:
			if not v is int or v<1 or v>(24 if key=="maxEffects" else WARNING_CAP): return false
		elif not v is bool: return false
		next[key]=v
	if not is_instance_valid(_feedback): return false
	if not _feedback.configure({"paused":next.paused,"reducedMotion":next.reducedMotion,"flash":next.flash,"shake":false,"maxEffects":next.maxEffects}): return false
	_settings=next
	var count:=0
	for slot in _warning_slots:
		if not slot.id.is_empty():
			count+=1
			if count>_settings.maxWarnings: _release(slot)
	return true
func _release(slot:Dictionary)->void:
	slot.node.hide()
	slot.icon.texture=null
	slot.id=""
	slot.end=0
func advance(now_ms:int)->bool:
	if not is_instance_valid(_feedback) or now_ms<0 or now_ms<_clock: return false
	if _settings.paused and _clock>=0 and now_ms!=_clock: return false
	if not _feedback.advance(now_ms): return false
	_clock=now_ms
	for slot in _warning_slots:
		if not slot.id.is_empty() and now_ms>=slot.end: _release(slot)
	for id in _seen.keys():
		if now_ms-int(_seen[id])>30000: _seen.erase(id)
	return true
func _reject(reason:String)->Dictionary:
	_counts.rejected+=1
	return {"accepted":false,"reason":reason,"visual":false,"audio":false}
func _warn(event:Dictionary,row:Dictionary)->bool:
	var active:=_warning_slots.filter(func(s):return not s.id.is_empty()).size()
	if active>=_settings.maxWarnings: return false
	for slot in _warning_slots:
		if not slot.id.is_empty(): continue
		slot.id=event.id
		slot.end=int(event.nowMs)+int(event.durationMs)
		slot.node.global_position=event.position+Vector3.UP*0.08
		# A must explicitly confirm circle footprint; otherwise use badge only.
		slot.mesh.visible=event.get("warningShape","badge")=="circle"
		slot.mesh.scale=Vector3.ONE*float(event.radius)
		var cls:String=row.classId
		if not _icons.has(cls):
			_icons[cls]=load(row.sigilPath) as Texture2D if ResourceLoader.exists(row.sigilPath,"Texture2D") else null
		slot.icon.texture=_icons[cls]
		slot.icon.visible=slot.icon.texture!=null
		slot.node.show()
		return true
	return false
func consume(event:Dictionary)->Dictionary:
	var id:Variant=event.get("id")
	var skill:Variant=event.get("skillId")
	var rune:Variant=event.get("runeIndex",-1)
	var op_index:Variant=event.get("operationIndex")
	var now:Variant=event.get("nowMs")
	var pos:Variant=event.get("position")
	var direction:Variant=event.get("direction",Vector3.BACK)
	var duration:Variant=event.get("durationMs")
	var radius:Variant=event.get("radius")
	var phase:Variant=event.get("phase")
	var sound:Variant=event.get("playAudio",false)
	if not id is String or id.is_empty() or id.length()>112 or not skill is String or not rune is int or not op_index is int or not now is int or now<0: return _reject("identity")
	if not pos is Vector3 or not pos.is_finite() or not direction is Vector3 or not direction.is_finite() or direction.length_squared()<0.00001 or not is_finite(direction.length_squared()): return _reject("geometry")
	if not duration is int or duration<60 or duration>10000 or not (radius is int or radius is float) or not is_finite(float(radius)) or radius<0.05 or radius>24: return _reject("timing_or_radius")
	if phase not in ["effect","warning"] or not sound is bool or event.get("warningShape","badge") not in ["badge","circle"]: return _reject("phase")
	var row:=_table.lookup(skill,rune)
	if row.is_empty() or op_index<0 or op_index>=row.operations.size(): return _reject("unknown_operation")
	if not advance(now): return _reject("clock")
	if _seen.has(id) or _seen.size()>=SEEN_CAP: return _reject("duplicate_or_cap")
	_seen[id]=now
	if _settings.paused:
		_counts.dropped+=1
		return {"accepted":false,"reason":"paused","visual":false,"audio":false}
	var op:Dictionary=row.operations[op_index]
	var visual:=false
	var played:=false
	if phase=="warning":
		visual=_warn(event,row)
		# Warning cues must come from the actual A/B warning authority.
	else:
		visual=_feedback.consume({"id":id,"kind":op.family,"nowMs":now,"position":pos,"direction":direction,"durationMs":duration,"radius":radius,"element":row.element,"skillId":skill})
		if sound and _audio_sink.is_valid():
			played=bool(_audio_sink.call({"id":"skill/"+id,"kind":op.cue,"nowMs":now,"position":pos}))
	if visual or played: _counts.accepted+=1
	else: _counts.dropped+=1
	return {"accepted":visual or played,"reason":"" if visual or played else "budget_or_sink","visual":visual,"audio":played,"family":op.family}
func cancel(id:String,now_ms:int)->bool:
	if not advance(now_ms): return false
	var changed:bool=_feedback.cancel(id,now_ms)
	for slot in _warning_slots:
		if slot.id==id and not id.is_empty():
			_release(slot)
			changed=true
	if changed: _counts.cancelled+=1
	return changed
func clip_for(player:AnimationPlayer,skill_id:String,rune_index:int,operation_index:int)->String:
	# Resolve only. Does not call play or touch authoritative actor animation.
	if _settings.reducedMotion: return ""
	var row:=_table.lookup(skill_id,rune_index)
	if row.is_empty() or operation_index<0 or operation_index>=row.operations.size(): return ""
	return Clip.resolve(player,row.operations[operation_index].family)
func inspection()->Dictionary:
	var report:=_counts.duplicate()
	report.merge({"effects":_feedback.inspection() if is_instance_valid(_feedback) else {},
		"warnings":_warning_slots.filter(func(s):return not s.id.is_empty()).size(),
		"warningPool":_warning_slots.size(),"particles":0,"dynamicLights":0,"seen":_seen.size(),"settings":_settings.duplicate()},true)
	return report
func clear()->void:
	for slot in _warning_slots: _release(slot)
	if is_instance_valid(_feedback): _feedback.clear()
	_seen.clear()
	_icons.clear()
	_clock=-1
