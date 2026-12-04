extends RefCounted
## Ledger externo de ocurrencias, sin recompensas.
const Catalog = preload("res://scripts/collection_core/catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const VERSION := "edran-collection-1"
const MAX_RECEIPTS := 4096
const MAX_COUNT := 1000000
const MAX_ENTRIES := 160

static func _ascii(v: Variant, limit: int) -> bool:
	if typeof(v) != TYPE_STRING or v.length() < 1 or v.length() > limit: return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-": return false
	return true

static func _event(e: Variant) -> bool:
	if not e is Dictionary or e.size() != 4 or not _ascii(e.get("id"),128) or not _ascii(e.get("targetId"),64) or typeof(e.get("kind")) != TYPE_STRING or typeof(e.get("count")) != TYPE_INT or e.count < 1 or e.count > 1000: return false
	match e.kind:
		"defeat": return not Creatures.get_creature(e.targetId).is_empty()
		"discover": return e.count == 1 and not World.get_zone(e.targetId).is_empty()
		"campaign": return e.count == 1 and e.targetId in ["f0","f1","f2","f3","f4"]
		"page": return e.count == 1 and not Catalog.get_entry("page/"+e.targetId).is_empty()
		"activity": return e.count == 1 and e.targetId == "rift"
	return false

static func _authority(a: Dictionary, character: String) -> bool:
	return a.size() == 3 and typeof(a.get("characterId")) == TYPE_STRING and a.characterId == character and typeof(a.get("activeCharacterId")) == TYPE_STRING and a.activeCharacterId == character and a.get("events") is Dictionary and a.events.size() <= MAX_RECEIPTS + 1

static func _proof(e: Dictionary, a: Dictionary) -> bool:
	var p: Variant = a.events.get(e.id)
	if not p is Dictionary or p.size() != 3 or not _event(p.get("event")) or p.event != e or not _ascii(p.get("occurrenceId"),128) or typeof(p.get("archetype")) != TYPE_STRING: return false
	if e.kind == "defeat":
		return p.archetype in Creatures.get_creature(e.targetId).archetypes
	return p.archetype == ""

static func _unlock(s: Dictionary, entries: Array[Dictionary]) -> void:
	s.unlocked = []
	for row in entries:
		if row.unlockKind == "initial" or s.counts.get(row.unlockKind+"/"+row.targetId,0) >= row.threshold:
			s.unlocked.append(row.id)

static func empty(character_id: String) -> Dictionary:
	if not _ascii(character_id,80): return {}
	var s := {"version":VERSION,"characterId":character_id,"revision":0,"counts":{},"unlocked":[],"receipts":[]}
	_unlock(s,Catalog.list_entries("all"))
	return s

static func _add(s: Dictionary, key: String, n: int) -> void:
	s.counts[key] = mini(MAX_COUNT, int(s.counts.get(key,0))+n)

static func _advance(s: Dictionary, e: Dictionary, p: Dictionary, seen_occurrence: Dictionary) -> bool:
	if seen_occurrence.has(p.occurrenceId): return false
	var key: String = e.kind+"/"+e.targetId
	var first: bool = not s.counts.has(key)
	if e.kind in ["discover","campaign","page"] and not first: return false
	seen_occurrence[p.occurrenceId] = true
	_add(s,key,e.count)
	match e.kind:
		"defeat":
			_add(s,"defeat/all",e.count)
			if first: _add(s,"bestiary/distinct",1)
			if p.archetype == "élite": _add(s,"defeat/elite",e.count)
			if p.archetype == "jefe": _add(s,"defeat/boss",e.count)
		"campaign","page": _add(s,e.kind+"/all",1)
	s.receipts.append(e.duplicate(true))
	s.revision += 1
	return true

static func _replay(s: Dictionary,a: Dictionary) -> Dictionary:
	if s.size() != 6 or typeof(s.get("version")) != TYPE_STRING or s.version != VERSION or not _ascii(s.get("characterId"),80) or typeof(s.get("revision")) != TYPE_INT or s.revision < 0 or s.revision > MAX_RECEIPTS or not s.get("counts") is Dictionary or s.counts.size() > MAX_ENTRIES or not s.get("unlocked") is Array or s.unlocked.size() > MAX_ENTRIES or not s.get("receipts") is Array or s.receipts.size() != s.revision: return {}
	if not _authority(a,s.characterId): return {}
	for key in s.counts:
		if not _ascii(key,100) or typeof(s.counts[key]) != TYPE_INT or s.counts[key] < 1 or s.counts[key] > MAX_COUNT: return {}
	for id in s.unlocked:
		if not _ascii(id,80): return {}
	var next := empty(s.characterId)
	var seen := {}
	var occurrences := {}
	for e in s.receipts:
		if not _event(e) or seen.has(e.id) or not _proof(e,a): return {}
		seen[e.id] = true
		if not _advance(next,e,a.events[e.id],occurrences): return {}
	_unlock(next,Catalog.list_entries("all"))
	if next != s: return {}
	return {"state":next,"seen":seen,"occurrences":occurrences}

static func validate(state: Dictionary, authority: Dictionary) -> bool:
	return not _replay(state,authority).is_empty()

static func apply(state: Dictionary,event: Dictionary,authority: Dictionary) -> Dictionary:
	var r := _replay(state,authority)
	if r.is_empty() or not _event(event) or not _proof(event,authority): return {}
	if r.seen.has(event.id):
		return r.state if event in state.receipts else {}
	if state.revision >= MAX_RECEIPTS or not _advance(r.state,event,authority.events[event.id],r.occurrences): return {}
	_unlock(r.state,Catalog.list_entries("all"))
	return r.state
