extends RefCounted
## Read-only reporting from confirmed gameplay; never awards loot.
var _data: Dictionary={}
var _income_ids: Dictionary={}
var _xp_ids: Dictionary={}
var _pickup_ids: Dictionary={}
var _finished: Dictionary={}

func configure(run_id: String, activity_id: String, total: int, difficulty: int, level: int) -> bool:
	if not _data.is_empty() or run_id.is_empty() or activity_id.is_empty() or total<1 or difficulty not in range(4) or level<1 or level>70: return false
	_data={"runId":run_id,"activityId":activity_id,"total":total,"difficultyIndex":difficulty,"startLevel":level,"elapsedSeconds":0.0,"gold":0,"xp":0.0,"materials":{}}
	return true

func _open() -> bool:
	return not _data.is_empty() and _finished.is_empty()

func advance(delta: float) -> void:
	if _open() and is_finite(delta) and delta>=0.0: _data.elapsedSeconds+=delta

func record_income(receipt: String,gain: Dictionary) -> bool:
	if not _open() or not receipt.begins_with(_data.runId+"/") or _income_ids.has(receipt) or gain.is_empty(): return false
	for key in gain:
		if key not in ["gold","metal","essence","shards","dust"] or not gain[key] is int or gain[key]<0: return false
	_income_ids[receipt]=true
	_data.gold+=gain.get("gold",0)
	for key in gain:
		if key!="gold": _data.materials[key]=_data.materials.get(key,0)+gain[key]
	return true

func record_xp(receipt: String,amount: float) -> bool:
	if not _open() or not receipt.begins_with(_data.runId+"/") or _xp_ids.has(receipt) or not is_finite(amount) or amount<0.0: return false
	_xp_ids[receipt]=true
	_data.xp+=amount
	return true

func record_pickup(id: String) -> bool:
	if not _open() or id.is_empty() or _pickup_ids.has(id): return false
	_pickup_ids[id]=true
	return true

func _snapshot(run: Dictionary,level: int,status: String) -> Dictionary:
	if _data.is_empty() or run.get("runId")!=_data.runId or run.get("layout",{}).get("activityId")!=_data.activityId or not run.get("defeatedSpawnIds") is Array or not run.get("pendingSpawnIds") is Array: return {}
	var defeated: int=run.defeatedSpawnIds.size()
	if defeated+run.pendingSpawnIds.size()!=_data.total or level<_data.startLevel or level>70: return {}
	var out:=_data.duplicate(true)
	out.merge({"status":status,"defeated":defeated,"collected":_pickup_ids.size(),"endLevel":level,"exitUnlocked":run.get("exitUnlocked",false),"completionBonus":false},true)
	return out

func live(run: Dictionary,level: int) -> Dictionary:
	return _finished.duplicate(true) if not _finished.is_empty() else _snapshot(run,level,"active")

func finish(run: Dictionary,status: String,level: int) -> Dictionary:
	if not _open() or status not in ["completed","abandoned","defeated"]: return {}
	if status=="completed" and (not run.get("completed",false) or not run.get("pendingSpawnIds",[]).is_empty()): return {}
	if status!="completed" and run.get("completed",false): return {}
	var result:=_snapshot(run,level,status)
	if result.is_empty(): return {}
	_finished=result
	return _finished.duplicate(true)
