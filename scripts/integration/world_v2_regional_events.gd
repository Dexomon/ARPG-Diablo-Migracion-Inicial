extends RefCounted
## Transient pilot: only existing clear event family is active. The canonical
## event_state owns transitions and deadlines; this adapter authenticates contact
## and actual population defeat signals, never spawns or grants rewards.
const Catalog=preload("res://scripts/regional_event_core/event_catalog.gd")
const Rules=preload("res://scripts/regional_event_core/event_state.gd")
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const View=preload("res://scripts/world/region_v2_view.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
const CONTACT:=2.0
var _zone:=""
var _site:Dictionary={}
var _spec:Dictionary={}
var _records:Dictionary={}
var _view:View
var _population:Population
var _actor:CharacterBody3D
var _elapsed:=0.0
var _targets:Dictionary={}

func bind(view:View,population:Population,actor:CharacterBody3D)->void:
	# A rebind cannot strand a timed event with no targets or old provider.
	if _state().get("status")=="active":leave()
	if is_instance_valid(_population) and _population.member_defeated.is_connected(_on_defeat):_population.member_defeated.disconnect(_on_defeat)
	_view=view
	_population=population
	_actor=actor
	_zone=view.context().zoneId
	_site={}
	_spec={}
	_targets={}
	for spec in Catalog.list_for_zone(_zone):
		if spec.id.ends_with("/clear"):
			_spec=spec
			break
	if _spec.is_empty():return
	for placement in view.projection_snapshot().sitePlacements:
		if placement.kind==_spec.siteKind:
			_site=placement
			break
	if _site.is_empty():return
	if not _records.has(_zone):
		var state:=Rules.empty(_spec.id,"pilot/"+_zone+"/"+str(view.context().seed),_site.siteId)
		if state.is_empty():return
		_records[_zone]={"state":state,"authority":{"eventId":state.eventId,"visitId":state.visitId,"siteId":state.siteId,"level":int(actor.progression.snapshot().level),"nowMs":0,"occurrences":{}}}
	_population.member_defeated.connect(_on_defeat)

func _record()->Dictionary:return _records.get(_zone,{})
func _state()->Dictionary:return _record().get("state",{})
func _now()->int:return floori(_elapsed*1000.0)

func _apply(kind:String,count:int,occurrence:String)->bool:
	var record:=_record()
	if record.is_empty():return false
	var state:Dictionary=record.state
	var auth:Dictionary=record.authority.duplicate(true)
	var phase:Dictionary=_spec.phases[state.phaseIndex]
	var e:Dictionary={"id":"event-receipt/"+str(state.revision),"kind":kind,"phaseId":phase.id,"targetId":state.siteId,"count":count,"nowMs":_now()}
	auth.nowMs=e.nowMs
	auth.occurrences[e.id]={"event":e.duplicate(true),"eventId":state.eventId,"visitId":state.visitId,"siteId":state.siteId,"occurrenceId":occurrence}
	var next:=Rules.apply(state,e,auth)
	if next.is_empty():return false
	_records[_zone]={"state":next,"authority":auth}
	return true

func site_cell()->Vector2i:
	return Vector2i(-1,-1) if _site.is_empty() else Vector2i(_site.x,_site.y)

func near_site()->bool:
	if _site.is_empty() or not is_instance_valid(_actor) or not _actor.health.alive() or not is_instance_valid(_view):return false
	return _actor.global_position.distance_squared_to(_view.position_for(_site))<=CONTACT*CONTACT

func start()->bool:
	if not near_site() or not is_instance_valid(_population) or _actor.inventory_open or _state().get("status")!="locked":return false
	var candidates:Array[Dictionary]=[]
	var dead:=_population.defeated_ids()
	var at:=_view.position_for(_site)
	for m in _view.projection_snapshot().members:
		if m.archetype=="jefe" or m.id in dead:continue
		candidates.append({"id":m.id,"distance":at.distance_squared_to(_view.position_for(m))})
	candidates.sort_custom(func(a,b):return a.distance<b.distance if a.distance!=b.distance else a.id<b.id)
	var count:int=_spec.phases[1].targetCount
	if candidates.size()<count:return false
	var targets:Dictionary={}
	for i in range(count):targets[candidates[i].id]=true
	# Accept and scout are one contact. Commit both or restore the old record.
	var previous:=_record().duplicate(true)
	if not _apply("accept",0,"accept/"+_site.siteId):return false
	if not _apply("inspect",1,"inspect/"+_site.siteId):
		_records[_zone]=previous
		return false
	_targets=targets
	return true

func _on_defeat(id:String)->void:
	if _state().get("status")!="active" or not _targets.has(id):return
	if not is_instance_valid(_actor) or not _actor.health.alive():
		leave()
		return
	if _now()>=_state().deadlineMs:
		_expire()
		return
	if _apply("defeat",1,"defeat/"+id):_targets.erase(id)

func advance(delta:float)->void:
	if not is_finite(delta) or delta<0:return
	_elapsed+=delta
	var s:=_state()
	if s.get("status")!="active":return
	if not is_instance_valid(_actor) or not _actor.health.alive():
		leave()
	elif _now()>=s.deadlineMs:
		_expire()

func _expire()->void:
	if _state().get("status")!="active":return
	if _apply("timeout",0,"timeout/"+str(_state().revision)):
		_targets.clear()

func leave()->void:
	if _state().get("status")=="active":_apply("abandon",0,"abandon/"+str(_state().revision))
	_targets.clear()

func snapshot()->Dictionary:
	var s:=_state()
	if s.is_empty():return {}
	var out:=s.duplicate(true)
	out["remainingMs"]=maxi(0,s.deadlineMs-_now()) if s.status=="active" else 0
	out["targetIds"]=_targets.keys().duplicate()
	out["siteName"]=Sites.get_site(s.siteId).get("name",s.siteId)
	out["targetCount"]=_spec.phases[s.phaseIndex].targetCount
	return out

func caption()->String:
	var s:=snapshot()
	if s.is_empty():return ""
	match s.status:
		"locked":return "E · Investigar campamento" if near_site() else ""
		"active":return "Campamento · %d/%d · %d s"%[s.progress,s.targetCount,ceili(s.remainingMs/1000.0)]
		"success":return "Campamento liberado · sin premio en piloto"
		"failure":return "Evento finalizado sin éxito"
	return ""

# Checkpoint preparation is read-only until a complete session is installed.
func checkpoint_records()->Dictionary:
	if not _targets.is_empty():return {}
	for record in _records.values():
		if record.state.status=="active":return {}
	return {"records":_records.duplicate(true),"elapsedMs":_now()}

func install_checkpoint(prepared:Dictionary)->bool:
	if not _records.is_empty() or is_instance_valid(_view) or not _zone.is_empty():return false
	if not prepared.get("records") is Dictionary or not prepared.get("elapsedMs") is int:return false
	_records=prepared.records.duplicate(true)
	_elapsed=float(prepared.elapsedMs)/1000.0
	return true
