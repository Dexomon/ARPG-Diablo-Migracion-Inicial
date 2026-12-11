extends Node3D
## Receives only accepted BOSS_MECHANICS_API intents from A. No hazard geometry or audio.
const Boss=preload("res://scripts/boss_core/boss_catalog.gd")
const ROOT:="res://assets/edran_creature_motion_v2/"
const MAX_TIME:=9007199254734991
var _boss_id:=""
var _actor_id:=""
var _phase:=0
var _serial:=0
var _clock:=-1
var _pending:Dictionary={}
var _seen:Dictionary={}
var _until:=-1
var _label:Label3D
var _icon:Sprite3D
func _ready()->void:
	_label=Label3D.new()
	_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size=44
	_label.outline_size=12
	_label.pixel_size=0.007
	_label.position.y=0.42
	add_child(_label)
	_icon=Sprite3D.new()
	_icon.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_icon.pixel_size=0.012
	_icon.position.y=0.95
	add_child(_icon)
	hide()
func configure(boss_id:String,actor_id:String)->bool:
	if not is_node_ready() or Boss.get_boss(boss_id).is_empty() or actor_id.is_empty() or actor_id.length()>80: return false
	for ch in actor_id:
		if ch not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-": return false
	if not _actor_id.is_empty(): return _actor_id==actor_id and _boss_id==boss_id
	_boss_id=boss_id
	_actor_id=actor_id
	var path:=ROOT+boss_id+".svg"
	_icon.texture=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	_icon.visible=_icon.texture!=null
	return true
func advance(now_ms:int)->bool:
	if _actor_id.is_empty() or now_ms<0 or now_ms>MAX_TIME or now_ms<_clock: return false
	_clock=now_ms
	if now_ms>=_until: hide()
	return true
func _parse_serial(id:String,kind:String)->int:
	var prefix:=_actor_id+"/boss/"
	var suffix:="/"+kind
	if not id.begins_with(prefix) or not id.ends_with(suffix): return -1
	var n:=id.substr(prefix.length(),id.length()-prefix.length()-suffix.length())
	if not n.is_valid_int() or n.length()>4 or str(int(n))!=n: return -1
	return int(n) if int(n)>=1 and int(n)<=4096 else -1
func consume(intent:Dictionary,position:Vector3)->bool:
	if _actor_id.is_empty() or not position.is_finite() or position.length()>100000 or intent.size()!=8: return false
	for key in ["id","kind","mechanicId","shape"]:
		if not intent.get(key) is String or intent[key].length()>128: return false
	for key in ["atMs","dueMs","phase","count"]:
		if not intent.get(key) is int: return false
	if intent.kind not in ["warning","action","cancel","phase"] or intent.phase<0 or intent.phase>3 or intent.count<0 or intent.count>16: return false
	if intent.atMs<0 or intent.atMs>MAX_TIME or intent.atMs<_clock or intent.dueMs<0 or intent.dueMs>MAX_TIME or _seen.has(intent.id) or _seen.size()>=16384: return false
	var serial:=_parse_serial(intent.id,intent.kind)
	if serial<1: return false
	var canonical:=Boss.get_boss(_boss_id)
	match intent.kind:
		"phase":
			if serial<=_serial or not _pending.is_empty() or intent.phase<=_phase or intent.mechanicId!="phase-"+str(intent.phase) or intent.shape!="none" or intent.count!=0 or intent.dueMs!=intent.atMs: return false
		"warning":
			if serial<=_serial or not _pending.is_empty() or intent.phase!=_phase or intent.dueMs<=intent.atMs or intent.count<1: return false
			if intent.mechanicId==canonical.legacyParams.skill:
				if intent.shape!=canonical.shape: return false
				var legacy:Dictionary=canonical.legacyParams
				var expected:=int(legacy.get("projectiles",legacy.get("markers",legacy.get("requestedMinions",1))))
				if intent.dueMs-intent.atMs!=int(canonical.warningMs): return false
				if intent.mechanicId=="summon":
					if intent.count>expected: return false
				elif intent.count!=expected: return false
			elif intent.mechanicId=="phase-minions":
				if intent.phase!=1 or intent.shape!="support" or intent.count>4 or intent.dueMs-intent.atMs!=850: return false
			elif intent.mechanicId=="phase-ring":
				if intent.phase!=3 or intent.shape!="circle" or intent.count!=16 or intent.dueMs-intent.atMs!=1200: return false
			else: return false
		"action","cancel":
			if _pending.is_empty() or serial!=_serial or intent.mechanicId!=_pending.mechanicId or intent.phase!=_pending.phase or intent.shape!=_pending.shape or intent.dueMs!=_pending.dueMs: return false
			if intent.kind=="action" and (intent.atMs<intent.dueMs or intent.count<1 or intent.count>_pending.count): return false
			if intent.kind=="action" and intent.mechanicId not in ["summon","phase-minions"] and intent.count!=_pending.count: return false
			if intent.kind=="cancel" and intent.count!=0: return false
	advance(intent.atMs)
	_seen[intent.id]=true
	global_position=position
	if intent.kind=="phase":
		_serial=serial
		_phase=intent.phase
		_label.text="FASE "+str(_phase+1)
		_until=_clock+1000 # badge display only; no gameplay duration
		show()
	elif intent.kind=="warning":
		_serial=serial
		_pending=intent.duplicate(true)
		_label.text="AVISO · "+str(_phase+1)
		_until=intent.dueMs
		show()
	else:
		_pending.clear()
		_until=-1
		hide()
	return true
func inspection()->Dictionary:
	return {"bossId":_boss_id,"actorId":_actor_id,"phase":_phase,"pending":_pending.duplicate(true),"seen":_seen.size(),
		"visible":visible,"iconAvailable":_icon.texture!=null if is_instance_valid(_icon) else false,"particles":0,"hazardMeshes":0}
func clear()->void:
	_boss_id=""
	_actor_id=""
	_phase=0
	_serial=0
	_clock=-1
	_until=-1
	_pending.clear()
	_seen.clear()
	if is_instance_valid(_icon): _icon.texture=null
	if is_instance_valid(_label): _label.text=""
	hide()
