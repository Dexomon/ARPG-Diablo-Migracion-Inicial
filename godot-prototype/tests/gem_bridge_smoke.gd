extends SceneTree
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Gems = preload("res://scripts/integration/gem_bridge.gd")
var total := 0
var failures := 0
func verify(ok: bool, name: String) -> void:
	total += 1
	if ok: print("PASS: " + name)
	else:
		failures += 1
		push_error("FAIL: " + name)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var loot = Loot.new()
	var equipment = Equipment.new()
	var gems = Gems.new()
	var available: bool = loot.enable() and equipment.enable(loot) and gems.enable(equipment)
	if "--require-gems" in OS.get_cmdline_user_args():
		verify(available, "published gems and core available")
	if not available:
		verify(not gems.ready() and gems.evaluate("guerrero", {"level":70}, {}).is_empty(), "missing dependency rejects without fake calculation")
		quit(1 if failures else 0)
		return
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/equipment-reference.json"))
	var original := {}
	for row in rows:
		if row.cls == "guerrero" and row.level == 70:
			for req in row.requests:
				var piece: Dictionary = loot.generate(req.context,req.seed,req.ordinal)
				original[piece.slot] = piece
			break
	var state := {"level":70,"paragonRank":0}
	var baseline: Dictionary = equipment.evaluate("guerrero",state,original)
	var wrapped: Dictionary = gems.wrap_equipment(original)
	var clean: Dictionary = gems.evaluate("guerrero",state,wrapped)
	verify(wrapped.size() == 7 and clean.effective == baseline.effective and clean.raw == baseline.raw, "empty sockets reproduce equipment stats exactly")
	var api = load("res://loot/gems_api.gd")
	var workshop: Dictionary = api.workshop({"items":wrapped.values(),"loose":[
		{"id":"ruby","type":"rubi","kind":"ordinary","rank":10},
		{"id":"abyss","type":"abismo","kind":"legendary","rank":50},
		{"id":"heal","type":"amatista","kind":"ordinary","rank":10}],
		"wallet":{"gold":1000000,"dust":1000}})
	var selected := {"casco":"ruby","anillo":"abyss","amuleto":"heal"}
	for slot in selected:
		var item: Dictionary = wrapped[slot]
		if item.sockets.is_empty():
			var add_result: Dictionary = api.transact(workshop,{"id":"add-"+slot,"type":"add","itemId":item.original.id,"method":"materials"})
			verify(not add_result.is_empty(),"pay for socket "+slot)
			if add_result.is_empty():
				quit(1)
				return
			workshop = add_result.state
		var insert_result: Dictionary = api.transact(workshop,{"id":"insert-"+slot,"type":"insert","itemId":item.original.id,"index":0,"gemId":selected[slot]})
		verify(not insert_result.is_empty(),"insert "+selected[slot])
		if insert_result.is_empty():
			quit(1)
			return
		workshop = insert_result.state
	var fitted := {}
	for item in workshop.items:
		fitted[item.original.slot] = item
	var before := fitted.duplicate(true)
	var inactive: Dictionary = gems.evaluate("guerrero",state,fitted)
	var active: Dictionary = gems.evaluate("guerrero",state,fitted,{"area":true})
	verify(not active.is_empty() and not inactive.is_empty(), "real equipped gem preview")
	verify(absf(inactive.effective.skillDamage-baseline.effective.skillDamage-0.025) < 1e-12, "ordinary contribution counted once")
	verify(absf(active.effective.skillDamage-inactive.effective.skillDamage-0.115) < 1e-12, "condition changes only legendary contribution")
	verify(active.gemContributions.size() == 2 and inactive.gemContributions.size() == 1 and active.legendaryCount == 1
		and absf(active.healPerProc-0.0012) < 1e-12, "potential healing separate from stats")
	verify(fitted == before, "preview is pure")
	verify(gems.evaluate("guerrero",state,{"arma":fitted.casco}).is_empty(), "slot mismatch rejected")
	verify(gems.evaluate("guerrero",state,fitted,{"area":"yes"}).is_empty(), "invalid condition rejected")
	verify(gems.evaluate("guerrero",{"level":69,"paragonRank":0},fitted).is_empty(), "legendary gated at level 70")
	print("GEM_BRIDGE_SMOKE: ",total-failures,"/",total)
	quit(1 if failures else 0)
