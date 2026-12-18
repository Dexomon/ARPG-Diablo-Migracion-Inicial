extends SceneTree
const Endgame=preload("res://scripts/integration/world_v2_endgame.gd")
const State=preload("res://scripts/endgame_core/endgame_state.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->bool:
	checks+=1
	if not ok:failures+=1;push_error(label)
	return ok

func _event(i:int,kind:String)->Dictionary:
	return {"id":"long-session/"+str(i),"archetype":kind}
func _auth(ledger:Endgame,proofs:Dictionary,proof:Dictionary)->Dictionary:
	return {"characterId":ledger._id,"activeCharacterId":ledger._id,"periodId":ledger._period,
		"level":proof.level,"opensAt":ledger._opens,"closesAt":ledger._closes,"now":proof.at,"events":proofs,"claims":{}}
func _sequential(ledger:Endgame)->Dictionary:
	var state:=ledger.snapshot()
	var proofs:=ledger._proofs.duplicate()
	for proof in ledger._queue:
		proofs[proof.event.id]=proof
		state=State.apply(state,proof.event,_auth(ledger,proofs,proof))
		if state.is_empty():return {}
	return state

func _initialize()->void:
	_run()
	print("LONG_SESSION_JOURNAL ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _run()->void:
	var ledger:=Endgame.new()
	if not check(ledger.configure(),"actual endgame ledger"):return
	for i in range(180):
		var kind: String=["normal","normal","élite","frágil","resistente","jefe"][i%6]
		check(ledger.defeat(_event(i,kind),1+floori(float(i)/60.0)),"accepted source")
	check(ledger._queue.size()<180,"adjacent defeats coalesced")
	var baseline_started:=Time.get_ticks_usec()
	var expected:=_sequential(ledger)
	print("LONG_SESSION_JOURNAL sequential us=",Time.get_ticks_usec()-baseline_started)
	check(not expected.is_empty(),"canonical sequential baseline")
	var started:=Time.get_ticks_usec()
	check(ledger.flush() and ledger.snapshot()==expected,"batch equals old reducer")
	print("LONG_SESSION_JOURNAL first batch us=",Time.get_ticks_usec()-started)
	check(not ledger.defeat(_event(1,"normal"),1),"replay rejected")
	var prior:=ledger.snapshot()
	var prior_proofs:=ledger._proofs.duplicate(true)
	for i in range(180,220):check(ledger.defeat(_event(i,"normal" if i%2==0 else "élite"),4),"next source")
	var queue:=ledger._queue.duplicate(true)
	ledger._queue.back().at=ledger._opens-1
	check(not ledger.flush(),"invalid terminal timestamp rejected")
	check(ledger.snapshot()==prior and ledger._proofs==prior_proofs and ledger._queue.size()==queue.size(),"atomic rejection preserves prior committed state and queue")
	ledger._queue.assign(queue)
	expected=_sequential(ledger)
	check(ledger.flush() and ledger.snapshot()==expected,"valid continuation equals canonical")
	check(ledger.flush() and ledger.snapshot()==expected,"empty flush inert")
	var cap:=Endgame.new()
	if not check(cap.configure(),"capacity fixture"):return
	var admitted:=true
	for i in range(State.MAX_RECEIPTS):
		admitted=cap.defeat(_event(i,"normal" if i%2==0 else "élite"),10) and admitted
	check(admitted and cap._queue.size()==State.MAX_RECEIPTS,"all canonical slots reserved")
	var final_kind:="normal" if (State.MAX_RECEIPTS-1)%2==0 else "élite"
	check(cap.defeat(_event(State.MAX_RECEIPTS,final_kind),10),"coalesce at proof capacity")
	check(not cap.defeat(_event(State.MAX_RECEIPTS+1,"frágil"),10),"extra proof rejected before poisoning queue")
	check(cap.inspection().rejected==1 and cap.inspection().sources==State.MAX_RECEIPTS+1,"rejection and source count exact")
	started=Time.get_ticks_usec()
	if not check(cap.flush(),"maximum valid proof batch flushes"):return
	print("LONG_SESSION_JOURNAL max batch us=",Time.get_ticks_usec()-started," proofs=",State.MAX_RECEIPTS)
	var last:Dictionary=cap._proofs["pilot-event/"+str(State.MAX_RECEIPTS)]
	check(State.validate(cap.snapshot(),_auth(cap,cap._proofs,last)),"maximum batch independently verified")
	check(cap.snapshot().revision==State.MAX_RECEIPTS and cap.inspection().buffered==0 and cap.snapshot().progress.k10k==State.MAX_RECEIPTS+1,"all admitted defeats credited to objectives")
	var frozen:=cap.snapshot()
	check(not cap.defeat(_event(State.MAX_RECEIPTS+2,"normal"),11),"post-flush capacity rejection")
	check(cap.flush() and cap.snapshot()==frozen and cap.inspection().rejected==2,"full journal remains saveable and immutable")
