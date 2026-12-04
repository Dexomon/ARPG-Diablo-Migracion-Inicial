extends SceneTree
const R = preload("../../scripts/rebirth_core/rebirth_rules.gd")
var failures := 0
func check(ok: bool) -> void:
	if not ok: failures += 1
func _initialize() -> void:
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/rebirth_core/oracle.json"))
	for row in cases:
		var a := {"ruleset":"legacy-v43","cls":"paladín","characterId":"demo","revision":42,"rebirthCount":int(row[0]),"level":int(row[1]),"paragonRank":int(row[2])}
		var snapshot := a.duplicate(true)
		var q := R.quote(a,snapshot)
		check(q.allowed == row[3] and R.validate_quote(q,a,snapshot) == row[3])
		if q.allowed:
			check(q.benefits.bloodShardsAdded == 100 and q.reset.paragonRank == 0)
			check(R.quote(a,snapshot) == q and a == snapshot)
			q.benefits.seasonPointsAdded += 1
			check(not R.validate_quote(q,a,snapshot))
			q = R.quote(a,snapshot)
			a.revision += 1
			check(not R.validate_quote(q,a,snapshot) and not R.validate_quote(q,a,a))
			for key in ["cls","characterId","ruleset","paragonRank"]:
				var bad := a.duplicate(true)
				bad[key] = null
				check(not R.quote(a,bad).allowed)
			for bad in [-1,1.5,NAN,INF,9007199254740992]:
				a.paragonRank = bad
				check(not R.eligibility(a).allowed)
	print("rebirth cases=",cases.size()," failures=",failures)
	quit(int(failures != 0))
