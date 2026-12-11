extends SceneTree
const Trace=preload("res://scripts/integration/action_trace.gd")
var checks:=0
var failed:=0
func ck(ok:bool,what:String)->void:
	checks+=1
	if not ok:failed+=1;push_error(what)
func _initialize()->void:
	var t:=Trace.new()
	ck(t.begin()==-1 and not t.record("outgoing_hit",10) and t.snapshot().scopes.is_empty(),"disabled")
	t.enabled=true
	for i in range(100):
		ck(t.record("outgoing_hit",1000 if i<95 else 70000),"record")
	var row:Dictionary=t.snapshot().scopes.outgoing_hit
	ck(row.count==100 and row.p95UpperUsec==1000 and row.maxUsec==70000 and row.over50ms==5,"distribution")
	ck(not t.record("arbitrary",100) and not t.record("outgoing_hit",-1),"reject")
	t.frame(1000,true)
	t.frame(17667,true)
	t.frame(20000,false)
	t.frame(999999,true)
	t.frame(1033332,true)
	var frames:Dictionary=t.snapshot().scopes.frame_interval
	ck(frames.count==2 and frames.maxUsec==33333 and frames.over25ms==1,"pause resets wall clock")
	var copy:Dictionary=t.snapshot()
	copy.scopes.outgoing_hit.histogram.clear()
	ck(t.snapshot().scopes.outgoing_hit.histogram.size()==Trace.BUCKETS.size()+1,"snapshot copy")
	print("ACTION_TRACE: ",checks-failed,"/",checks)
	quit(1 if failed else 0)
