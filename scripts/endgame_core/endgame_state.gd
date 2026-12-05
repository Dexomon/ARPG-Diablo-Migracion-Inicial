extends RefCounted
const Catalog = preload("res://scripts/endgame_core/endgame_catalog.gd")
const Activities = preload("res://scripts/activities/activity_catalog.gd")
const Quests = preload("res://scripts/quest_core/quest_catalog.gd")
const VERSION := "edran-endgame-1"
const QUOTE_VERSION := "edran-endgame-claim-1"
const MAX_TIME := 9007199254740991
const MAX_RECEIPTS := 4096
const MAX_CLAIMS := 33
const PROFILES := ["frágil", "normal", "resistente", "élite", "minijefe", "jefe", "jefe de acto"]
const BOSSES := ["jefe", "jefe de acto"]

static func _ascii(value: Variant, limit: int) -> bool:
	if typeof(value) != TYPE_STRING or value.length() < 1 or value.length() > limit: return false
	for c in value:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-": return false
	return true

static func _integer(v: Variant, lo: int, hi: int) -> bool:
	return typeof(v) == TYPE_INT and v >= lo and v <= hi

static func _period(v: Variant) -> bool:
	if typeof(v) != TYPE_STRING or v.length() != 7 or v[4] != "-": return false
	for i in [0,1,2,3,5,6]:
		if v[i] not in "0123456789": return false
	return int(v.substr(0,4)) >= 1 and int(v.substr(5,2)) in range(1,13)

static func empty(character_id: String, period_id: String) -> Dictionary:
	if not _ascii(character_id, 80) or not _period(period_id): return {}
	return {"version": VERSION, "characterId": character_id, "periodId": period_id, "revision": 0,
		"progress": {}, "receipts": [], "claimed": {}, "lastAt": 0}

static func _auth(a: Dictionary, character: String, period: String) -> bool:
	return a.size() == 9 and typeof(a.get("characterId")) == TYPE_STRING and a.characterId == character and typeof(a.get("activeCharacterId")) == TYPE_STRING and a.activeCharacterId == character and typeof(a.get("periodId")) == TYPE_STRING and a.periodId == period and _integer(a.get("level"),1,70) and _integer(a.get("opensAt"),0,MAX_TIME) and _integer(a.get("closesAt"),a.opensAt+1,MAX_TIME) and _integer(a.get("now"),0,MAX_TIME) and a.get("events") is Dictionary and a.events.size() <= MAX_RECEIPTS + 1 and a.get("claims") is Dictionary and a.claims.size() <= MAX_CLAIMS

static func _open(a: Dictionary) -> bool:
	return a.now >= a.opensAt and a.now < a.closesAt

static func _event(e: Variant) -> bool:
	if not e is Dictionary or e.size() != 5 or not _ascii(e.get("id"),128) or typeof(e.get("kind")) != TYPE_STRING or typeof(e.get("target")) != TYPE_STRING or e.target.length() > 64 or not _integer(e.get("count"),1,1000) or not _integer(e.get("tier"),0,100): return false
	match e.kind:
		"defeat": return e.target in PROFILES and e.tier == 0
		"level": return e.target == "level" and e.count <= 70 and e.tier == 0
		"campaign": return e.target in ["f0","f1","f2","f3","f4"] and e.count == 1 and e.tier == 0
		"quest": return not Quests.get_quest(e.target).is_empty() and e.count == 1 and e.tier == 0
		"activity":
			return not Activities.get_type(e.target).is_empty() and e.count == 1 and ((e.tier >= 1) if e.target == "extreme_rift" else (e.tier == 0))
	return false

static func _timed_proof(proof: Dictionary, state: Dictionary, a: Dictionary) -> bool:
	return _integer(proof.get("at"),a.opensAt,a.closesAt-1) and proof.at >= state.lastAt and proof.at <= a.now and _integer(proof.get("level"),1,70)

static func _event_proof(proof: Variant, state: Dictionary, a: Dictionary) -> bool:
	if not proof is Dictionary or proof.size() != 3 or not _event(proof.get("event")) or not _timed_proof(proof,state,a): return false
	var e: Dictionary = proof.event
	if e.kind == "level": return e.count == proof.level
	if e.kind == "activity": return proof.level >= Activities.get_type(e.target).minLevel
	if e.kind == "quest": return proof.level >= Quests.get_quest(e.target).minLevel
	return true

## Enteros centésimas: sin float acumulativo. No premios ni cambios a Balance.
static func _score(e: Dictionary) -> int:
	if e.kind == "defeat":
		var units := 4
		if e.target in BOSSES: units = 1000
		elif e.target == "minijefe": units = 800
		elif e.target == "élite": units = 200
		return units * e.count
	if e.kind == "activity":
		if e.target == "rift": return 2000
		if e.target == "extreme_rift": return (30 + e.tier) * 100
	return 0

static func _advance(state: Dictionary, proof: Dictionary, objectives: Array[Dictionary], unique_targets: Dictionary) -> bool:
	var e: Dictionary = proof.event
	# Actos/misiones son finitos en este período; IDs de eventos distintos no los repiten.
	if e.kind in ["campaign","quest"]:
		var key: String = e.kind + "/" + e.target
		if unique_targets.has(key): return false
		unique_targets[key] = true
	var score := _score(e)
	for obj in objectives:
		var old: int = state.progress.get(obj.id,0)
		var next := old
		match obj.kind:
			"season_score": next += score
			"defeat":
				if e.kind == "defeat" and (obj.target == "all" or e.target == obj.target or (obj.target == "boss" and e.target in BOSSES)): next += e.count
			"campaign", "quest":
				if e.kind == obj.kind: next += 1
			"activity":
				if e.kind == "activity" and obj.target == e.target: next += 1
			"rift_tier":
				if e.kind == "activity" and e.target == "extreme_rift": next = maxi(old,e.tier)
			"level":
				if e.kind == "level": next = maxi(old,e.count)
		next = mini(obj.threshold,next)
		if next > 0: state.progress[obj.id] = next
	state.receipts.append({"type":"event","id":e.id})
	state.lastAt = proof.at
	state.revision += 1
	return true

static func _quote(state: Dictionary, id: String, level: int) -> Dictionary:
	var obj := Catalog.get_objective(id)
	if obj.is_empty() or level < obj.minLevel or state.claimed.has(id) or state.progress.get(id,0) < obj.threshold: return {}
	return {"version":QUOTE_VERSION, "characterId":state.characterId, "periodId":state.periodId,
		"objectiveId":id, "revision":state.revision, "receiptId":"claim/" + state.periodId + "/" + id}

static func _quote_shape(q: Variant) -> bool:
	return q is Dictionary and q.size() == 6 and typeof(q.get("version")) == TYPE_STRING and q.version == QUOTE_VERSION and _ascii(q.get("characterId"),80) and _period(q.get("periodId")) and typeof(q.get("objectiveId")) == TYPE_STRING and q.objectiveId.length() <= 32 and _integer(q.get("revision"),0,MAX_RECEIPTS) and _ascii(q.get("receiptId"),128)

static func _claim_proof(proof: Variant, state: Dictionary, a: Dictionary) -> bool:
	if not proof is Dictionary or proof.size() != 3 or not _quote_shape(proof.get("quote")) or not _timed_proof(proof,state,a): return false
	return proof.quote == _quote(state,proof.quote.objectiveId,proof.level)

static func _claim(state: Dictionary, proof: Dictionary) -> void:
	var q: Dictionary = proof.quote
	state.claimed[q.objectiveId] = q.receiptId
	state.receipts.append({"type":"claim","id":q.receiptId})
	state.lastAt = proof.at
	state.revision += 1

## Replay del ledger de A. Los snapshots no son evidencia por sí mismos.
static func _replay(state: Dictionary, a: Dictionary) -> Dictionary:
	if state.size() != 8 or typeof(state.get("version")) != TYPE_STRING or state.version != VERSION or not _ascii(state.get("characterId"),80) or not _period(state.get("periodId")) or not _integer(state.get("revision"),0,MAX_RECEIPTS) or not _integer(state.get("lastAt"),0,MAX_TIME): return {}
	if not state.get("progress") is Dictionary or state.progress.size() > MAX_CLAIMS or not state.get("claimed") is Dictionary or state.claimed.size() > MAX_CLAIMS or not state.get("receipts") is Array or state.receipts.size() != state.revision: return {}
	if not _auth(a,state.characterId,state.periodId): return {}
	for id in state.progress:
		if typeof(id) != TYPE_STRING or id.length() > 32 or not _integer(state.progress[id],1,225000): return {}
	for id in state.claimed:
		if typeof(id) != TYPE_STRING or id.length() > 32 or not _ascii(state.claimed[id],128): return {}
	var replay := empty(state.characterId,state.periodId)
	var seen := {}
	var targets := {}
	var objs := Catalog.list_objectives()
	for rec in state.receipts:
		if not rec is Dictionary or rec.size() != 2 or typeof(rec.get("type")) != TYPE_STRING or not _ascii(rec.get("id"),128): return {}
		var key: String = rec.type + "/" + rec.id
		if seen.has(key): return {}
		seen[key] = true
		match rec.type:
			"event":
				var proof: Variant = a.events.get(rec.id)
				if not _event_proof(proof,replay,a) or proof.event.id != rec.id or not _advance(replay,proof,objs,targets): return {}
			"claim":
				var proof: Variant = a.claims.get(rec.id)
				if not _claim_proof(proof,replay,a) or proof.quote.receiptId != rec.id: return {}
				_claim(replay,proof)
			_: return {}
	if replay != state: return {}
	return {"state":replay,"targets":targets}

static func validate(state: Dictionary, authority: Dictionary) -> bool:
	return not _replay(state,authority).is_empty()

static func apply(state: Dictionary, event: Dictionary, authority: Dictionary) -> Dictionary:
	var replay := _replay(state,authority)
	if replay.is_empty() or not _open(authority) or not _event(event): return {}
	var proof: Variant = authority.events.get(event.id)
	for rec in state.receipts:
		if rec.type == "event" and rec.id == event.id:
			return replay.state if proof.event == event else {}
	if state.revision >= MAX_RECEIPTS or not _event_proof(proof,replay.state,authority) or proof.event != event or proof.level != authority.level: return {}
	if not _advance(replay.state,proof,Catalog.list_objectives(),replay.targets): return {}
	return replay.state

static func quote_claim(state: Dictionary, id: String, authority: Dictionary) -> Dictionary:
	var replay := _replay(state,authority)
	if replay.is_empty() or not _open(authority) or state.revision >= MAX_RECEIPTS: return {}
	return _quote(replay.state,id,authority.level)

static func commit_claim(state: Dictionary, quote: Dictionary, authority: Dictionary) -> Dictionary:
	var replay := _replay(state,authority)
	if replay.is_empty() or not _open(authority) or state.revision >= MAX_RECEIPTS or not _quote_shape(quote): return {}
	var proof: Variant = authority.claims.get(quote.receiptId)
	if not _claim_proof(proof,replay.state,authority) or proof.quote != quote or proof.level != authority.level: return {}
	_claim(replay.state,proof)
	return replay.state
