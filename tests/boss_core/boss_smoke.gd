extends SceneTree
const State = preload("res://scripts/boss_core/state.gd")
const Cat = preload("res://scripts/boss_core/boss_catalog.gd")
const Affix = preload("res://scripts/boss_core/affix_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
var checks := 0
var failed := 0
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ",label)
func step(s: Dictionary,c: Dictionary,t: int) -> Dictionary:
	var before := s.duplicate(true)
	var r := State.advance(s,c,t)
	check(not r.is_empty() and before == s,"valid/pure step")
	return r
func _initialize() -> void:
	check(Cat.list_bosses().size() == 5 and Affix.list_affixes().size() == 20,"catalog")
	var ids := {}
	for row in Affix.list_affixes():
		check(row.size() == 8 and not ids.has(row.id) and row.implementation == "descriptive_only","affix shape")
		ids[row.id] = true
		row.legacyParams.clear()
		check(not Affix.get_affix(row.id).legacyParams.is_empty(),"copy")
	check(Affix.get_affix("unknown").is_empty() and State.empty("bad?","forest-rey-esqueleto").is_empty(),"invalid")
	for row in Cat.list_bosses():
		check(Creatures.get_creature(row.id).archetypes == ["jefe"] and row.size() == 8,"boss reference")
		var c := {"hpFraction":1.0,"activeMinions":0,"actorAlive":true}
		var s := State.empty("enc-"+row.id,row.id)
		var r := step(s,c,100)
		s = r.state
		check(r.intents.is_empty(),"anchor")
		check(step(s,c,5099).intents.is_empty(),"before attack")
		r = step(s,c,5100)
		check(r.intents.size() == 1 and r.intents[0].kind == "warning","warning")
		check(State.advance(s,c,5100) == r,"determinism retry")
		var warning: Dictionary = r.intents[0]
		s = r.state
		check(step(s,c,5100).intents.is_empty(),"pause duplicate")
		check(step(s,c,warning.dueMs-1).intents.is_empty(),"no early action")
		r = step(s,c,warning.dueMs)
		check(r.intents.size() == 1 and r.intents[0].kind == "action" and r.intents[0].id != warning.id,"action")
		s = r.state
		check(step(s,c,warning.dueMs).intents.is_empty(),"action duplicate")
		check(State.advance(s,c,0).is_empty(),"rewind")
		c.hpFraction = 0.7
		check(step(s,c,7000).intents.is_empty(),"strict threshold")
		c.hpFraction = 0.69; c.activeMinions = 7
		r = step(s,c,7001)
		check(r.intents.size() == 2 and r.intents[0].kind == "phase" and r.intents[1].count == 1,"phase 1 cap")
		s = r.state
		c.activeMinions = 8
		r = step(s,c,7851)
		check(r.intents.size() == 1 and r.intents[0].kind == "cancel" and r.intents[0].count == 0,"cap recheck")
		s = r.state
		c.hpFraction = 0.39
		r = step(s,c,8000)
		check(r.state.phase == 2 and r.intents.size() == 1 and r.intents[0].kind == "phase","phase 2 descriptive")
		s = r.state
		c.hpFraction = 0.6
		check(step(s,c,8001).state.phase == 2,"no regression on heal")
		c.hpFraction = 0.14
		r = step(s,c,8100)
		check(r.state.phase == 3 and r.intents.size() == 2 and r.intents[1].count == 16,"phase 3 warning")
		s = r.state
		c.actorAlive = false
		r = step(s,c,8200)
		check(r.state.dead and r.intents.size() == 1 and r.intents[0].kind == "cancel","death cancels")
		s = r.state; c.actorAlive = true
		check(step(s,c,99999).state.dead and step(s,c,99999).intents.is_empty(),"terminal")
		var invalid := c.duplicate(true); invalid.hpFraction = NAN
		check(State.advance(s,invalid,100000).is_empty(),"nan")
		invalid = c.duplicate(true); invalid.activeMinions = -1
		check(State.advance(s,invalid,100000).is_empty(),"minion invalid")
		invalid = c.duplicate(true); invalid.hpFraction = 1
		check(State.advance(s,invalid,100000).is_empty(),"float strict")
		var forged := s.duplicate(true); forged.sequence = 4097
		check(State.advance(forged,c,100000).is_empty(),"sequence cap")
		var jump := State.empty("jump-"+row.id,row.id)
		c.hpFraction = 0.1
		r = step(jump,c,0)
		check(r.state.phase == 3 and r.intents[1].mechanicId == "phase-ring","skip legacy phase")
		r = step(r.state,c,100000)
		check(r.intents.size() == 1,"no catchup burst")
		var all_ids := {}
		s = State.empty("loop-"+row.id,row.id)
		c.hpFraction = 1.0; c.activeMinions = 0
		for i in range(200):
			r = step(s,c,i*1000)
			for intent in r.intents:
				check(not all_ids.has(intent.id),"unique intent")
				all_ids[intent.id] = true
			s = r.state
		row.legacyParams.clear()
		check(not Cat.get_boss(row.id).legacyParams.is_empty(),"copy")
	var summon := State.empty("summoning","forest-rey-esqueleto")
	var context := {"hpFraction":1.0,"activeMinions":5,"actorAlive":true}
	summon = step(summon,context,0).state
	var r := step(summon,context,5000)
	check(r.intents[0].count == 3,"periodic cap warning")
	context.activeMinions = 7
	r = step(r.state,context,5600)
	check(r.intents[0].count == 1 and r.intents[0].kind == "action","periodic cap action")
	summon = r.state
	context.activeMinions = 8
	r = step(summon,context,11600)
	check(r.intents.is_empty(),"cap no warning")
	summon = r.state
	context.activeMinions = 0
	r = step(summon,context,17600)
	context.hpFraction = 0.1
	r = step(r.state,context,17601)
	check(r.intents.size() == 3 and r.intents[0].kind == "cancel" and r.intents[1].kind == "phase","phase interrupts warning")
	var malformed: Dictionary = r.state.duplicate(true)
	malformed.pending.dueMs = 0
	check(State.advance(malformed,context,17602).is_empty(),"bad pending")
	print("BOSS_CORE: ",checks," checks; ",failed," failures")
	quit(1 if failed else 0)
