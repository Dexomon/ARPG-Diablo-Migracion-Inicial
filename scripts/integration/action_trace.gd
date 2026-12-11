extends RefCounted
## Opt-in, bounded CPU timings. Inclusive scopes may overlap; do not sum.
const BUCKETS:Array[int]=[250,500,1000,2000,4000,8000,12000,16667,25000,33333,50000,100000,250000]
const SCOPES:Array[String]=["frame_interval","outgoing_hit","incoming_hit","skill_cast","legacy_skill","defeat_rewards","interact","combat_snapshot","hud","region_population","checkpoint"]
var enabled:=false
var _rows:Dictionary={}
var _previous_frame:=-1
func begin()->int:
	return Time.get_ticks_usec() if enabled else -1
func end(scope:String,started:int)->void:
	if enabled and started>=0:record(scope,Time.get_ticks_usec()-started)
func frame(now:int,active:bool)->void:
	if not enabled:return
	if not active:
		_previous_frame=-1
		return
	if _previous_frame>=0 and now>=_previous_frame:record("frame_interval",now-_previous_frame)
	_previous_frame=now
func record(scope:String,usec:int)->bool:
	if not enabled or scope not in SCOPES or usec<0:return false
	if not _rows.has(scope):
		var bins:Array[int]=[]
		bins.resize(BUCKETS.size()+1)
		bins.fill(0)
		_rows[scope]={"count":0,"totalUsec":0,"maxUsec":0,"over25ms":0,"over50ms":0,"bins":bins}
	var row:Dictionary=_rows[scope]
	row.count+=1
	row.totalUsec+=usec
	row.maxUsec=maxi(row.maxUsec,usec)
	if usec>25000:row.over25ms+=1
	if usec>50000:row.over50ms+=1
	var index:=BUCKETS.size()
	for i in BUCKETS.size():
		if usec<=BUCKETS[i]:index=i;break
	row.bins[index]+=1
	return true
func _percentile(row:Dictionary,fraction:float)->int:
	var wanted:=maxi(1,ceili(row.count*fraction))
	var cumulative:=0
	for i in row.bins.size():
		cumulative+=row.bins[i]
		if cumulative>=wanted:
			return mini(BUCKETS[i],row.maxUsec) if i<BUCKETS.size() else row.maxUsec
	return row.maxUsec
func snapshot()->Dictionary:
	var result:Dictionary={}
	for scope in _rows:
		var row:Dictionary=_rows[scope]
		result[scope]={"count":row.count,"meanUsec":float(row.totalUsec)/row.count,"maxUsec":row.maxUsec,"p50UpperUsec":_percentile(row,.5),"p95UpperUsec":_percentile(row,.95),"p99UpperUsec":_percentile(row,.99),"over25ms":row.over25ms,"over50ms":row.over50ms,"histogram":row.bins.duplicate()}
	return {"schema":"edran-action-profile-1","enabled":enabled,"bucketUpperUsec":BUCKETS.duplicate(),"scopes":result}
func export_report(path:String,extra:Dictionary={}) -> bool:
	if not enabled:return false
	var report:=snapshot()
	report.metadata=extra.duplicate(true)
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null:return false
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	return true
