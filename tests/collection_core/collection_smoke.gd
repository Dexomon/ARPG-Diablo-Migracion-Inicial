extends SceneTree
const Cat = preload("res://scripts/collection_core/catalog.gd")
const State = preload("res://scripts/collection_core/state.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
var checks := 0
var failed := 0
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ",label)
func apply_event(s: Dictionary,a: Dictionary,kind: String,target: String,count: int,archetype := "") -> Dictionary:
	var event := {"id":"event-"+str(s.revision),"kind":kind,"targetId":target,"count":count}
	check(State.apply(s,event,a).is_empty(),"missing evidence")
	a.events[event.id] = {"event":event.duplicate(true),"occurrenceId":"occ-"+str(s.revision),"archetype":archetype}
	var before := s.duplicate(true)
	var out := State.apply(s,event,a)
	check(not out.is_empty() and s == before and State.validate(out,a),"accepted "+target)
	if out.is_empty(): return s
	check(State.apply(out,event,a) == out,"idempotent")
	return out
func _initialize() -> void:
	var entries := Cat.list_entries("all")
	var ids := {}
	check(entries.size() == 153,"catalog extent")
	for item in entries:
		check(item.size() == 8 and not ids.has(item.id) and Cat.get_entry(item.id) == item,"entry")
		ids[item.id] = true
	check(Cat.list_entries("unknown").is_empty() and Cat.get_entry("bestiary/unknown").is_empty(),"unknown")
	var s := State.empty("hero")
	var a := {"characterId":"hero","activeCharacterId":"hero","events":{}}
	check(State.validate(s,a) and s.unlocked == ["title/nov"] and State.empty("?").is_empty(),"initial")
	for c in Creatures.list_creatures():
		s = apply_event(s,a,"defeat",c.id,1,c.archetypes[0])
	for z in World.list_zones():
		s = apply_event(s,a,"discover",z.id,1)
	for i in range(5): s = apply_event(s,a,"campaign","f"+str(i),1)
	for p in Cat.list_entries("page"): s = apply_event(s,a,"page",p.targetId,1)
	for i in range(10): s = apply_event(s,a,"activity","rift",1)
	s = apply_event(s,a,"defeat","ash-goblin",50,"élite")
	s = apply_event(s,a,"defeat","forest-rey-esqueleto",10,"jefe")
	for i in range(10): s = apply_event(s,a,"defeat","forest-goblin",1000,"normal")
	check(s.unlocked.size() == entries.size(),"full legitimate collection")
	check(s.counts["bestiary/distinct"] == 79 and s.counts["defeat/elite"] >= 50,"aggregates")
	var bad := {"id":"invalid","kind":"defeat","targetId":"forest-goblin","count":1}
	a.events[bad.id] = {"event":bad.duplicate(true),"occurrenceId":"occ-0","archetype":"normal"}
	check(State.apply(s,bad,a).is_empty(),"same occurrence different event")
	a.events[bad.id].occurrenceId = "new"
	a.events[bad.id].archetype = "jefe"
	check(State.apply(s,bad,a).is_empty(),"wrong profile")
	bad.kind = "discover"; bad.targetId = "town"
	a.events[bad.id] = {"event":bad.duplicate(true),"occurrenceId":"new","archetype":""}
	check(State.apply(s,bad,a).is_empty(),"unique discover")
	bad.count = 1.0
	check(State.apply(s,bad,a).is_empty(),"strict type")
	var wrong := a.duplicate(true); wrong.activeCharacterId = "other"
	check(not State.validate(s,wrong),"inactive actor")
	wrong = a.duplicate(true); wrong.events.erase("event-0")
	check(not State.validate(s,wrong),"missing receipt")
	var copy := s.duplicate(true); copy.counts["defeat/all"] += 1
	check(not State.validate(copy,a),"forged counts")
	copy = s.duplicate(true); copy.unlocked.pop_back()
	check(not State.validate(copy,a),"forged unlock")
	copy = s.duplicate(true); copy.receipts.append(copy.receipts[0]); copy.revision += 1
	check(not State.validate(copy,a),"duplicate receipt")
	copy = s.duplicate(true); copy.revision = 4097
	check(not State.validate(copy,a),"cap")
	check(State.validate(s.duplicate(true),a),"restore")
	var e := Cat.get_entry("bestiary/forest-goblin"); e.name = "bad"
	check(Cat.get_entry(e.id).name != "bad","copy")
	print("COLLECTION_CORE: ",checks," checks; ",failed," failures; ",entries.size()," entries")
	quit(1 if failed else 0)
