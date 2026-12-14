extends RefCounted
## Disposable achievement ledger. Actual provider events are buffered and
## replayed through EndgameState outside combat; no season prizes or saves.
const State=preload("res://scripts/endgame_core/endgame_state.gd")
const Catalog=preload("res://scripts/endgame_core/endgame_catalog.gd")
const MAX_SOURCES:=16384
const MAX_BUFFER:=4096
var _state:Dictionary={}
var _proofs:Dictionary={}
var _queue:Array[Dictionary]=[]
var _seen:Dictionary={}
var _id:=""
var _period:=""
var _opens:=0
var _closes:=0
var _last:=0
var _serial:=0
var _rejected:=0

func configure()->bool:
	if not _id.is_empty():return false
	var d:=Time.get_datetime_dict_from_system(true)
	var y:int=d.year
	var m:int=d.month
	_period="%04d-%02d"%[y,m]
	_opens=int(Time.get_unix_time_from_datetime_dict({"year":y,"month":m,"day":1,"hour":0,"minute":0,"second":0}))
	_closes=int(Time.get_unix_time_from_datetime_dict({"year":y+int(m==12),"month":1 if m==12 else m+1,"day":1,"hour":0,"minute":0,"second":0}))
	_id="pilot/"+Crypto.new().generate_random_bytes(8).hex_encode()
	_state=State.empty(_id,_period)
	return not _state.is_empty() and _closes>_opens

func _now()->int:return maxi(_last,int(Time.get_unix_time_from_system()))

func _enqueue(source:String,kind:String,target:String,count:int,tier:int,level:int)->bool:
	var now:=_now()
	if _state.is_empty() or source.is_empty() or _seen.has(source) or level not in range(1,71) or now<_opens or now>=_closes:return false
	if _seen.size()>=MAX_SOURCES or _queue.size()>=MAX_BUFFER:
		_rejected+=1
		return false
	# Coalesce adjacent identical defeats; all unique source IDs remain in
	# the receipt boundary, not in the canonical objective count twice.
	if kind=="defeat" and not _queue.is_empty():
		var tail:Dictionary=_queue.back()
		if tail.event.kind=="defeat" and tail.event.target==target and tail.level==level and tail.event.count<1000:
			tail.event.count+=count
			tail.at=now
			_seen[source]=tail.event.id
			_last=now
			return true
	var e:Dictionary={"id":"pilot-event/"+str(_serial+1),"kind":kind,"target":target,"count":count,"tier":tier}
	if not State._event(e):return false
	_serial+=1
	_queue.append({"event":e,"at":now,"level":level})
	_seen[source]=e.id
	_last=now
	return true

func defeat(event:Dictionary,level:int)->bool:
	if not State._ascii(event.get("id"),128) or event.get("archetype") not in State.PROFILES:return false
	return _enqueue("defeat/"+event.id,"defeat",event.archetype,1,0,level)

func level_up(result:Dictionary,level:int)->bool:
	if not result.get("eventId") is String or int(result.get("levelUps",0))<1 or result.get("state",{}).get("level")!=level:return false
	return _enqueue("level/"+result.eventId,"level","level",level,0,level)

func rift(result:Dictionary,level:int)->bool:
	if result.get("version")!="edran-activity-result-1" or result.get("won")!=true or result.get("reason")!="guardian" or not result.get("context") is Dictionary:return false
	var c:Dictionary=result.context
	if result.get("runId")!=c.get("runId") or result.get("activityType")!=c.get("activityType") or result.get("tier")!=c.get("tier") or result.activityType not in ["rift","extreme_rift"]:return false
	if result.activityType=="extreme_rift" and not result.get("inTime",false):return false
	return _enqueue("activity/"+str(result.runId),"activity",result.activityType,1,int(result.tier),level)

func contract(quote:Dictionary,level:int)->bool:
	if quote.get("source")!="contrato" or not State._ascii(quote.get("contractId"),64) or quote.get("receiptId")!="contract-result/"+str(quote.contractId):return false
	return _enqueue("activity/"+str(quote.contractId),"activity","contract",1,0,level)

func flush()->bool:
	# Keep the period of the actual events even if the journal is opened after
	# expiry. The reducer receives each recorded event's timestamp.
	while not _queue.is_empty():
		var proof:Dictionary=_queue.front()
		var event:Dictionary=proof.event
		var next_proofs:=_proofs.duplicate()
		next_proofs[event.id]=proof
		var auth:Dictionary={"characterId":_id,"activeCharacterId":_id,"periodId":_period,"level":proof.level,"opensAt":_opens,"closesAt":_closes,"now":proof.at,"events":next_proofs,"claims":{}}
		var next:=State.apply(_state,event,auth)
		if next.is_empty():return false
		_state=next
		_proofs=next_proofs
		_queue.pop_front()
	return true

func snapshot()->Dictionary:return _state.duplicate(true)
func inspection()->Dictionary:return {"sources":_seen.size(),"buffered":_queue.size(),"rejected":_rejected,"revision":_state.get("revision",0),"expired":_now()>=_closes}
