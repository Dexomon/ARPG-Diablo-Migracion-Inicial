extends SceneTree
const Cat = preload("res://scripts/endgame_core/endgame_catalog.gd")
const State = preload("res://scripts/endgame_core/endgame_state.gd")
var checks := 0
var failed := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ",label)
func event(id: String, kind: String, target: String, count: int, tier := 0) -> Dictionary:
	return {"id":id,"kind":kind,"target":target,"count":count,"tier":tier}
func proof(a: Dictionary, e: Dictionary) -> void:
	a.events[e.id] = {"event":e.duplicate(true),"at":a.now,"level":a.level}
func apply_ok(s: Dictionary, a: Dictionary, e: Dictionary) -> Dictionary:
	proof(a,e)
	var old := s.duplicate(true)
	var next := State.apply(s,e,a)
	check(not next.is_empty() and s == old and State.validate(next,a),"valid " + e.id)
	if next.is_empty(): return s
	check(State.apply(next,e,a) == next,"duplicate " + e.id)
	return next

func _initialize() -> void:
	var rows := Cat.list_objectives()
	check(rows.size() == 33 and Cat.get_objective("unknown").is_empty(),"catalog")
	var known := {}
	for row in rows:
		check(row.size() == 7 and not known.has(row.id) and Cat.get_objective(row.id) == row,"unique")
		known[row.id] = true
	check(Cat.get_objective("season-tier-10").threshold == 225000,"legacy SPT")
	rows[0].threshold = 99
	check(Cat.get_objective("k100").threshold == 100,"copy")
	for period in ["","2026-00","2026-13","26-12","0000-12","2026/12","202a-12"]:
		check(State.empty("hero",period).is_empty(),"invalid period")
	check(State.empty("?", "2026-12").is_empty(),"invalid character")
	var s := State.empty("hero","2026-12")
	var a := {"characterId":"hero","activeCharacterId":"hero","periodId":"2026-12","level":1,
		"opensAt":100,"closesAt":200,"now":100,"events":{},"claims":{}}
	check(State.validate(s,a),"initial")
	check(State.quote_claim(s,"k100",a).is_empty(),"not reached")
	var e := event("kill1","defeat","normal",100)
	check(State.apply(s,e,a).is_empty(),"no proof")
	proof(a,e)
	var wrong := a.duplicate(true)
	wrong.activeCharacterId = "other"
	check(State.apply(s,e,wrong).is_empty(),"inactive")
	wrong = a.duplicate(true); wrong.periodId = "2027-01"
	check(State.apply(s,e,wrong).is_empty(),"period")
	wrong = a.duplicate(true); wrong.level = 0
	check(State.apply(s,e,wrong).is_empty(),"level")
	wrong = a.duplicate(true); wrong.now = 99
	check(State.apply(s,e,wrong).is_empty(),"before open")
	var bad := e.duplicate(true); bad.count = 100.0
	check(State.apply(s,bad,a).is_empty(),"float")
	bad = e.duplicate(true); bad.target = "unregistered"
	check(State.apply(s,bad,a).is_empty(),"unknown target")
	s = apply_ok(s,a,e)
	check(s.progress.k100 == 100 and s.progress["season-tier-1"] == 400,"centipoints")
	var q := State.quote_claim(s,"k100",a)
	check(not q.is_empty() and State.commit_claim(s,q,a).is_empty(),"quote not authorization")
	a.now = 101
	e = event("elite1","defeat","élite",50)
	s = apply_ok(s,a,e)
	check(s.progress.e50 == 50 and s.progress["season-tier-1"] == 5000 and s.progress["season-tier-2"] == 10400,"elite score")
	a.claims[q.receiptId] = {"quote":q.duplicate(true),"at":a.now,"level":a.level}
	check(State.commit_claim(s,q,a).is_empty(),"stale quote")
	q = State.quote_claim(s,"k100",a)
	a.claims[q.receiptId] = {"quote":q.duplicate(true),"at":a.now,"level":a.level}
	var forged := q.duplicate(true); forged.objectiveId = "k1k"
	check(State.commit_claim(s,forged,a).is_empty(),"tampered quote")
	var pre := s.duplicate(true)
	s = State.commit_claim(s,q,a)
	check(not s.is_empty() and State.validate(s,a) and pre.claimed.is_empty(),"claim intent")
	check(State.commit_claim(s,q,a).is_empty() and State.quote_claim(s,"k100",a).is_empty(),"duplicate claim")
	var stale := event("old","defeat","normal",1)
	proof(a,stale); a.events.old.at = 100
	check(State.apply(s,stale,a).is_empty(),"clock rewind")
	# Activity limits and exact level observation.
	var extreme := event("gr","activity","extreme_rift",1,25)
	proof(a,extreme)
	check(State.apply(s,extreme,a).is_empty(),"underlevel extreme")
	a.level = 70
	var fake_level := event("fake-level","level","level",69)
	proof(a,fake_level)
	check(State.apply(s,fake_level,a).is_empty(),"fake level")
	s = apply_ok(s,a,event("level","level","level",70))
	check(s.progress.l70 == 70,"level absolute")
	s = apply_ok(s,a,extreme)
	check(s.progress.gr5 == 5 and s.progress.gr25 == 25,"tier not additive")
	s = apply_ok(s,a,event("rift1","activity","rift",1))
	check(s.progress.r10 == 1,"normal rift")
	s = apply_ok(s,a,event("contract1","activity","contract",1))
	check(not State.quote_claim(s,"contract-1",a).is_empty(),"contract")
	s = apply_ok(s,a,event("quest1","quest","pilot-refugio",1))
	bad = event("quest2","quest","unknown",1); proof(a,bad)
	check(State.apply(s,bad,a).is_empty(),"unknown quest")
	for i in range(5):
		s = apply_ok(s,a,event("act"+str(i),"campaign","f"+str(i),1))
	check(s.progress.camp5 == 5,"acts")
	bad = event("act-extra","campaign","f4",1); proof(a,bad)
	check(State.apply(s,bad,a).is_empty(),"same act new ID")
	# Exercise saturation and all claimable catalog objectives, using authoritative batches.
	for i in range(50):
		s = apply_ok(s,a,event("batch"+str(i),"defeat","normal",1000))
	s = apply_ok(s,a,event("elite-rest","defeat","élite",450))
	s = apply_ok(s,a,event("bosses","defeat","jefe",50))
	for i in range(49):
		s = apply_ok(s,a,event("rift-more"+str(i),"activity","rift",1))
	check(s.progress.k50k == 50000 and s.progress["season-tier-10"] == 225000,"saturation")
	for obj in Cat.list_objectives():
		if obj.id in ["k100","season-tier-10"]: continue
		var quote := State.quote_claim(s,obj.id,a)
		check(not quote.is_empty(),"qualified " + obj.id)
		if quote.is_empty(): continue
		a.claims[quote.receiptId] = {"quote":quote.duplicate(true),"at":a.now,"level":a.level}
		s = State.commit_claim(s,quote,a)
		check(not s.is_empty() and State.validate(s,a),"claim " + obj.id)
	check(s.claimed.size() == 32 and not State.quote_claim(s,"season-tier-10",a).is_empty(),"all objectives reached")
	var invalid := event("oversize","defeat","normal",1001); proof(a,invalid)
	check(State.apply(s,invalid,a).is_empty(),"event count cap")
	invalid = event("wrong-tier","activity","rift",1,1); proof(a,invalid)
	check(State.apply(s,invalid,a).is_empty(),"rift tier invalid")
	# Restored snapshot and authority proofs retained.
	var restored := s.duplicate(true)
	check(State.validate(restored,a),"restore")
	restored.progress.l70 = 69
	check(not State.validate(restored,a),"fabricated progress")
	restored = s.duplicate(true); restored.receipts[0].id = "unknown"
	check(not State.validate(restored,a),"missing proof")
	restored = s.duplicate(true); restored.revision = 4097
	check(not State.validate(restored,a),"receipt cap")
	wrong = a.duplicate(true); wrong.events.erase("kill1")
	check(not State.validate(s,wrong),"lost ledger")
	a.now = 200
	check(State.validate(s,a),"closed archive")
	check(State.quote_claim(s,"season-tier-10",a).is_empty() and State.apply(s,event("late","defeat","normal",1),a).is_empty(),"closed")
	var next_period := State.empty("hero","2027-01")
	check(next_period.progress.is_empty() and next_period.claimed.is_empty() and not State.validate(next_period,a),"independent period")
	a.periodId = "2027-01"; a.opensAt = 200; a.closesAt = 300; a.events = {}; a.claims = {}
	check(State.validate(next_period,a),"new period")
	check(State.commit_claim(next_period,q,a).is_empty(),"cross-period quote")
	print("ENDGAME_CORE: ",checks," checks; ",failed," failures")
	quit(1 if failed else 0)
