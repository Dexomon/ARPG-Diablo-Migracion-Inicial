extends SceneTree
const Tracker = preload("res://scripts/expeditions_c/contract_tracker.gd")
const Board = preload("res://scripts/activities/contract_board.gd")
const Journey = preload("res://scripts/integration/world_v2_journey.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures < 10:
			printerr(label)

func _initialize() -> void:
	var board := Board.new()
	var tracker := Tracker.new()
	check(board.configure(42,"tracker",1),"configure")
	for offer in board.snapshot().offers:
		check(board.accept(offer.id),"accept")
	var before := board.snapshot()
	tracker.sync(before)
	check(tracker.rows.size()==5 and not tracker.pin("missing"),"only accepted")
	check(tracker.pin(before.active[2].id),"pin")
	var view := tracker.current()
	view.count = 99
	check(tracker.current().count==0 and board.snapshot()==before,"independent")
	check(tracker.pin(""),"clear")
	tracker.sync(before)
	check(tracker.selected.is_empty(),"manual opt-out")
	for level in [1,10,15,20,42,70]:
		_routes(level)
	print("CONTRACT_TRACKER ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _routes(level: int) -> void:
	var journey := Journey.new()
	check(journey.configure("hub/act-0",42,level,0),"journey")
	var access := journey.access_snapshot()
	var original := access.duplicate(true)
	var offers := [
		{"id":"crypt","kind":"activity","target":"crypt"},
		{"id":"ruins","kind":"activity","target":"ruins"},
		{"id":"caverns","kind":"activity","target":"caverns"},
		{"id":"elite","kind":"elite","target":"élite"},
		{"id":"normal","kind":"archetype","target":"normal"}]
	var hints := Tracker.regional_hints(offers,access)
	check(hints.has("crypt") == (level >= 10),"crypt hint")
	check(hints.has("ruins") == (level < 10),"ruins hint")
	check(hints.has("caverns") == (level < 20),"caverns hint")
	check(hints.has("elite") == (level < 15),"elite hint")
	check(not hints.has("normal"),"normal hint")
	check(access == original and Tracker.regional_hints(offers,{}) == {},"read-only hints")
	var tracker := Tracker.new()
	var data := {"offers":[{"id":"one","kind":"activity","goal":10,"target":"crypt"}],
		"active":[{"id":"one","progress":0}],"claimed":[]}
	tracker.sync(data)
	var leg := tracker.next_leg("hub/act-0",access)
	if level < 10:
		check(leg.get("gate")=="f0" and leg.get("destination")=="r0","crypt")
		tracker.note_empty("r0","crypt")
		check(tracker.next_leg("hub/act-0",access).is_empty(),"spent site")
	else:
		check(leg.is_empty(),"no false crypt")
	data.offers[0].kind = "elite"
	data.offers[0].target = "élite"
	tracker.sync(data)
	check(tracker.next_leg("f0",access).is_empty() == (level < 15),"access")
	data.active[0].progress = 10
	tracker.sync(data)
	for zone in access.regions:
		var ret := tracker.next_leg(zone,access)
		check(ret.get("gate","") in World.neighbors(zone) and ret.get("gate","") in access.accessible,
			"return via available gate")
	data.claimed = ["one"]
	data.active = []
	tracker.sync(data)
	check(tracker.current().is_empty(),"claim removes pin")
