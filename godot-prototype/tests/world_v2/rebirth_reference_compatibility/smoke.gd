extends SceneTree
const B = preload("res://scripts/world_v2/rebirth_reference_compatibility/reference.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed rebirth_reference_compatibility")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var cases: Array=JSON.parse_string(FileAccess.get_file_as_string("res://tests/rebirth_core/oracle.json"))
	var total := 0
	for row in cases:
		var auth := {"characterId":"demo","cls":"guerrero","level":int(row[1]),"paragonRank":int(row[2]),
			"rebirthCount":int(row[0]),"revision":0,"ruleset":"legacy-v43"}
		var p := {"schema":"edran-character-4","characterId":"demo","cls":"guerrero",
			"progression":{"level":auth.level,"paragonRank":auth.paragonRank}}
		var before := p.duplicate(true)
		var report := B.inspect(p,auth)
		if report.is_empty() or report.reference.allowed!=row[3] or report.external.size()!=3 or p!=before: return false
		auth.ruleset="unknown"
		if B.inspect(p,auth).reference.reason!="unknown_ruleset": return false
		p.characterId="other"
		if not B.inspect(p,auth).is_empty(): return false
		total+=1
	print("123B reference cases=",total)
	return total==189
