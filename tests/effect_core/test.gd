extends SceneTree
const E = preload("../../scripts/effect_core/effect_state.gd")
const C = preload("../../scripts/effect_core/effect_catalog.gd")
var failures := 0
func check(b: bool) -> void:
	if not b: failures += 1
func spec(kind: String) -> Dictionary:
	return {"sourceId":"hero","targetId":"mob","kind":kind}
func _initialize() -> void:
	var oracle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/effect_core/oracle.json"))
	for kind in oracle: check(C.get_effect(kind).durationMs == oracle[kind])
	var start := E.empty("mob")
	var s := E.apply(start,spec("fire"),"a",50)
	check(start.seen.is_empty() and E.apply(s,spec("fire"),"a",50).is_empty())
	var t := E.advance(s,550)
	check(t.events.size() == 2 and E.advance(t.state,550).events.is_empty())
	s = E.apply(t.state,spec("poison"),"b",550)
	s = E.apply(s,spec("ice"),"c",550)
	var later := E.advance(s,999999999)
	check(later == E.advance(s,999999999) and later.events.size() == 14 and later.state.active.is_empty())
	check(E.advance(later.state,5).is_empty() and E.apply(s,spec("ice"),"late",551).is_empty())
	for row in C.list_effects():
		var input := spec(row.id)
		if row.id in ["ward","haste"]: input.power = 1.5
		var applied := E.apply(start,input,"x",0)
		check(not applied.is_empty() and E.advance(applied,100000).state.active.is_empty())
	var shock := E.apply(start,spec("shock"),"one",0)
	shock = E.apply(E.advance(shock,100).state,spec("shock"),"two",100)
	check(E.advance(shock,900).events.size() == 1)
	var full := start.duplicate(true)
	for i in 32: full = E.apply(full,spec("heal"),str(i),0)
	check(E.apply(full,spec("heal"),"extra",0).is_empty() and E.advance(full,0).events.size() == 32)
	var bad := spec("heal")
	bad.amount = INF
	check(E.apply(start,bad,"bad",0).is_empty())
	check(E.apply(start,spec("freeze"),"invented",0).is_empty())
	var forged := s.duplicate(true)
	forged.active.poi.next = -999999999
	check(E.advance(forged,999999999).is_empty())
	print("effect failures=",failures)
	quit(int(failures != 0))
