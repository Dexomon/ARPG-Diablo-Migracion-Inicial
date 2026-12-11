extends "res://scripts/presentation_v2/accessibility_bridge/accessible_local_feedback.gd"
## Opt-in replacement local view, confirmed display DTO only.
const Profile=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const ROOT="res://assets/edran_impact_readability_v2/"
const OUTCOMES=["normal","critical","blocked","evaded"]
var _styles:Dictionary={}
var _profile:=Profile.new()
var _actor:=""
var _visit:=""
var _seen_events:Dictionary={}
var _event_clock:=-1
var _display_counts:Dictionary={"shown":0,"omitted":0,"duplicate":0,"rejected":0,"priorityReplaced":0}
func _ready()->void:
	super._ready()
	var m:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if m is Dictionary and m.get("schema")=="edran-impact-text-1": _styles=m.outcomes
func preset(id:String)->bool:
	if not _profile.preset(id): return false
	return configure_accessibility(_profile.patches().local)
static func _id(v:Variant)->bool:
	return v is String and not v.is_empty() and v.length()<=128
func bind_context(visit_id:String,actor_id:String,confirmed:bool)->bool:
	if not confirmed or not _id(visit_id) or not _id(actor_id) or not is_node_ready(): return false
	if visit_id==_visit and actor_id==_actor: return true
	clear()
	_visit=visit_id
	_actor=actor_id
	return true
func describe(e:Dictionary)->Dictionary:
	if e.get("confirmed")!=true or not _id(e.get("id")) or e.get("actorId")!=_actor or e.get("visitId")!=_visit or _actor.is_empty() or not e.get("nowMs") is int or e.nowMs<0 or not e.get("outcome") in OUTCOMES or not _styles.has(e.outcome): return {}
	var h:Variant=e.get("height")
	if not (h is int or h is float) or not is_finite(float(h)) or h<0 or h>12: return {}
	var amount:Variant=e.get("displayAmount")
	if e.outcome in ["normal","critical"]:
		if not amount is int or amount<=0: return {}
	elif amount!=null and (not amount is int or amount<0): return {}
	var style:Dictionary=_styles[e.outcome]
	var text:String=style.label
	if amount!=null and amount>0:
		text+=(" " if not text.is_empty() else "")+str(amount)
	return {"text":text,"priority":int(style.priority),"color":Color(style.color),"height":float(h)}
func consume_confirmed(e:Dictionary)->bool:
	var d:=describe(e)
	if d.is_empty() or e.nowMs<_event_clock or not is_inside_tree():
		_display_counts.rejected+=1
		return false
	if get_tree().paused: return false
	_event_clock=e.nowMs
	for id in _seen_events.keys():
		if _event_clock-int(_seen_events[id])>30000: _seen_events.erase(id)
	if _seen_events.has(e.id):
		_display_counts.duplicate+=1
		return false
	if _seen_events.size()>=4096:
		_display_counts.omitted+=1
		return false
	_seen_events[e.id]=_event_clock
	var count:=0
	var victim:=-1
	for i in range(_slots.size()):
		var slot:Dictionary=_slots[i]
		if slot.lease==0 or slot.kind!="text": continue
		count+=1
		if victim<0 or slot.priority<_slots[victim].priority or (slot.priority==_slots[victim].priority and slot.start<_slots[victim].start): victim=i
	if count>=TEXT_CAP:
		if victim<0 or _slots[victim].priority>=d.priority:
			_display_counts.omitted+=1
			return false
		_release(victim)
		_display_counts.priorityReplaced+=1
	var idx:=_take("text",d.priority)
	if idx<0:
		_display_counts.omitted+=1
		return false
	var slot:Dictionary=_slots[idx]
	var ordinal:=0
	var used:Dictionary={}
	# Choose an unused visual lane, rather than counting active nodes with gaps.
	for other in _slots:
		if other.lease!=0 and other.kind=="text" and other.lease!=slot.lease: used[int(other.get("lane",-1))]=true
	while used.has(ordinal): ordinal+=1
	slot["lane"]=ordinal
	slot.height=d.height+.22*ordinal
	slot.color=d.color
	slot.label.text=d.text
	slot.label.position=Vector3(0,slot.height,0)
	slot.label.modulate=Color.WHITE if _access.highContrast else slot.color
	slot.label.show()
	_display_counts.shown+=1
	return true
func inspection()->Dictionary:
	return super.inspection().merged({"actorId":_actor,"visitId":_visit,"displayCounts":_display_counts.duplicate(),"seenEvents":_seen_events.size(),"eventClock":_event_clock},true)
func clear()->void:
	super.clear()
	_actor=""
	_visit=""
	_seen_events.clear()
	_event_clock=-1
