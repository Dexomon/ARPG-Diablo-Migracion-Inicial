extends RefCounted
const QA=preload("res://scripts/presentation_v2/v2_live_rift_progress_qa/qa.gd")
var _run_id:=""
var _seen:Dictionary={}
var _last_progress:=-1
## Emits passive notice rows once per observed wave/guardian/terminal state.
## No position in the output, no spawn or defeat event emitted.
func consume(s:Dictionary,confirmed:bool,visible_ids:Array)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	if not confirmed or not s.get("context") is Dictionary or not s.context.get("runId") is String:return out
	var report:=QA.inspect(s,true)
	if report.is_empty():return out
	var id:String=s.context.runId
	if id.is_empty():return out
	if id!=_run_id:clear();_run_id=id
	if s.progressUnits<_last_progress:return out
	_last_progress=s.progressUnits
	if s.state!="active":
		_emit(out,"terminal", "Fisura completada" if s.state=="won" else "Fisura finalizada",Color("#d8bf8d"))
		return out
	for row in s.registered:
		if not row is Dictionary or not row.get("id") is String or row.get("defeated")!=false or row.id not in visible_ids:continue
		if row.get("guardian")==true:
			if row.id==s.guardianId:_emit(out,"guardian","Guardián presente",Color("#e8a9f0"))
			continue
		var parts:PackedStringArray=row.id.split("/")
		if parts.size()==3 and parts[0]=="wave" and parts[1].is_valid_int() and parts[2].is_valid_int() and int(parts[1])>0 and int(parts[2])>=0:
			_emit(out,"wave/"+parts[1],"Oleada "+parts[1]+" · enemigos visibles",Color("#81d9f0"))
	if s.guardianReady:_emit(out,"ready","Objetivo de progreso alcanzado",Color("#d8bf8d"))
	return out
func _emit(out:Array[Dictionary],key:String,caption:String,color:Color)->void:
	if _seen.has(key) or _seen.size()>=520:return
	_seen[key]=true
	out.append({"key":key,"caption":caption,"color":color})
## Optional reuse of an existing activity-owned 028D pool. No new pool.
static func show_in_pool(rows:Array[Dictionary],pool:Node3D)->void:
	if not is_instance_valid(pool) or not pool.has_method("combat_text"):return
	for r in rows:pool.combat_text(r.caption,r.color,1.5)
func clear()->void:
	_run_id=""
	_seen.clear()
	_last_progress=-1
