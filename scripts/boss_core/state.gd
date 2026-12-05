extends RefCounted
const Bosses = preload("res://scripts/boss_core/boss_catalog.gd")
const VERSION := "edran-boss-intent-1"
const MAX_TIME := 9007199254740991
const MAX_MINIONS := 8
const MAX_SEQUENCES := 4096

static func _id(v: Variant) -> bool:
	if typeof(v) != TYPE_STRING or v.length() < 1 or v.length() > 80: return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-": return false
	return true

static func empty(encounter_id: String,boss_id: String) -> Dictionary:
	if not _id(encounter_id) or Bosses.get_boss(boss_id).is_empty(): return {}
	return {"version":VERSION,"encounterId":encounter_id,"bossId":boss_id,"lastMs":-1,
		"nextAt":-1,"phase":0,"sequence":0,"pending":{},"dead":false}

static func _int(v: Variant,lo: int,hi: int) -> bool:
	return typeof(v) == TYPE_INT and v >= lo and v <= hi

static func _mechanic(boss: Dictionary,id: String) -> Dictionary:
	if id == boss.legacyParams.skill:
		var n: int = boss.legacyParams.get("requestedMinions",boss.legacyParams.get("projectiles",boss.legacyParams.get("markers",1)))
		return {"shape":boss.shape,"warning":boss.warningMs,"count":n}
	if id == "phase-minions": return {"shape":"support","warning":850,"count":4}
	if id == "phase-ring": return {"shape":"circle","warning":1200,"count":16}
	return {}

static func _valid(s: Dictionary,boss: Dictionary) -> bool:
	if s.size() != 9 or typeof(s.get("version")) != TYPE_STRING or s.version != VERSION or not _id(s.get("encounterId")) or typeof(s.get("bossId")) != TYPE_STRING or boss.is_empty() or not _int(s.get("lastMs"),-1,MAX_TIME-6000) or not _int(s.get("nextAt"),-1,MAX_TIME) or not _int(s.get("phase"),0,3) or not _int(s.get("sequence"),0,MAX_SEQUENCES) or typeof(s.get("dead")) != TYPE_BOOL or not s.get("pending") is Dictionary: return false
	if s.lastMs == -1: return s == empty(s.encounterId,s.bossId)
	if s.dead: return s.pending.is_empty() and s.nextAt == -1
	if s.nextAt < 0 or s.nextAt > s.lastMs + 6000: return false
	if s.pending.is_empty(): return true
	var p: Dictionary = s.pending
	if p.size() != 4 or typeof(p.get("mechanicId")) != TYPE_STRING or not _int(p.get("dueMs"),s.lastMs+1,s.lastMs+1200) or not _int(p.get("count"),1,16) or not _int(p.get("serial"),1,s.sequence): return false
	var m := _mechanic(boss,p.mechanicId)
	return not m.is_empty() and p.count <= m.count and p.serial == s.sequence and (p.mechanicId != "phase-minions" or s.phase == 1) and (p.mechanicId != "phase-ring" or s.phase == 3)

static func _context(c: Dictionary) -> bool:
	return c.size() == 3 and typeof(c.get("hpFraction")) == TYPE_FLOAT and is_finite(c.hpFraction) and c.hpFraction >= 0.0 and c.hpFraction <= 1.0 and _int(c.get("activeMinions"),0,64) and typeof(c.get("actorAlive")) == TYPE_BOOL

static func _phase(hp: float) -> int:
	if hp < 0.15: return 3
	if hp < 0.4: return 2
	if hp < 0.7: return 1
	return 0

static func _summon(id: String) -> bool:
	return id in ["summon","phase-minions"]

static func _count(mechanic: String,requested: int,context: Dictionary) -> int:
	return mini(requested,maxi(0,MAX_MINIONS-context.activeMinions)) if _summon(mechanic) else requested

static func _intent(s: Dictionary,serial: int,kind: String,mechanic: String,shape: String,now: int,due: int,count: int) -> Dictionary:
	return {"id":s.encounterId + "/boss/" + str(serial) + "/" + kind,"kind":kind,"mechanicId":mechanic,
		"shape":shape,"atMs":now,"dueMs":due,"phase":s.phase,"count":count}

static func _cancel(s: Dictionary,boss: Dictionary,now: int,out: Array[Dictionary]) -> void:
	if s.pending.is_empty(): return
	var p: Dictionary = s.pending
	out.append(_intent(s,p.serial,"cancel",p.mechanicId,_mechanic(boss,p.mechanicId).shape,now,p.dueMs,0))
	s.pending = {}

static func _warning(s: Dictionary,boss: Dictionary,mechanic: String,context: Dictionary,now: int,out: Array[Dictionary]) -> void:
	var m := _mechanic(boss,mechanic)
	var n := _count(mechanic,m.count,context)
	if n <= 0 or s.sequence >= MAX_SEQUENCES: return
	s.sequence += 1
	s.pending = {"mechanicId":mechanic,"dueMs":now+m.warning,"count":n,"serial":s.sequence}
	out.append(_intent(s,s.sequence,"warning",mechanic,m.shape,now,s.pending.dueMs,n))

static func advance(state: Dictionary,context: Dictionary,now_ms: int) -> Dictionary:
	if typeof(state.get("bossId")) != TYPE_STRING: return {}
	var boss := Bosses.get_boss(state.bossId)
	if not _valid(state,boss) or not _context(context) or not _int(now_ms,0,MAX_TIME-6000) or now_ms < state.lastMs: return {}
	var s := state.duplicate(true)
	var out: Array[Dictionary] = []
	if s.dead: return {"state":s,"intents":out}
	if s.lastMs == -1: s.nextAt = now_ms + int(boss.legacyParams.firstMs)
	s.lastMs = now_ms
	if not context.actorAlive or context.hpFraction == 0.0:
		_cancel(s,boss,now_ms,out)
		s.dead = true
		s.nextAt = -1
		return {"state":s,"intents":out}
	var phase := _phase(context.hpFraction)
	if phase > s.phase:
		_cancel(s,boss,now_ms,out)
		s.phase = phase
		s.nextAt = now_ms + boss.intervalMs
		if s.sequence < MAX_SEQUENCES:
			s.sequence += 1
			out.append(_intent(s,s.sequence,"phase","phase-"+str(phase),"none",now_ms,now_ms,0))
		if phase == 1: _warning(s,boss,"phase-minions",context,now_ms,out)
		if phase == 3: _warning(s,boss,"phase-ring",context,now_ms,out)
	elif not s.pending.is_empty():
		var p: Dictionary = s.pending
		if now_ms >= p.dueMs:
			var n := _count(p.mechanicId,p.count,context)
			var kind := "action" if n > 0 else "cancel"
			out.append(_intent(s,p.serial,kind,p.mechanicId,_mechanic(boss,p.mechanicId).shape,now_ms,p.dueMs,n))
			s.pending = {}
			s.nextAt = now_ms + boss.intervalMs
	elif now_ms >= s.nextAt:
		s.nextAt = now_ms + boss.intervalMs
		_warning(s,boss,boss.legacyParams.skill,context,now_ms,out)
	return {"state":s,"intents":out}
