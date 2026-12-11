# Read-only in-memory diagnostics; callers explicitly provide confirmed observations.
extends RefCounted
const RELEASE := "d204a1d0848d52ea08b05a66562616bf5c7d29c7"
const CASES := ["ranged","streak","packs","enemy","merchant","inventory","socket","stash","loot","travel","configuration","release"]
const STATES := ["not_run", "passed", "failed", "blocked"]
var _results: Dictionary = {}
func record(case_id: String, state: String) -> bool:
	if not CASES.has(case_id) or not STATES.has(state):
		return false
	_results[case_id] = state
	return true
func snapshot() -> Dictionary:
	var cases := {}
	for id in CASES:
		cases[id] = _results.get(id, "not_run")
	return {"schema":"edran-live-observation-1", "release":RELEASE, "cases":cases}
func clear() -> void:
	_results.clear()
