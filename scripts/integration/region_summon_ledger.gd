extends RefCounted
# One ledger per journey. Revisiting a region resumes its exact slots and IDs.
const Rules = preload("res://scripts/integration_c/c113_summon_rules.gd")
const SLOT_COUNT := 3
const REPLACE_SECONDS := 15.0
const MAX_PER_SLOT := 3
const REGION_BUDGET := 48
var _owners: Dictionary = {}
var _region_counts: Dictionary = {}

static func eligible(id: String, creature: String) -> bool:
	return Rules.eligible(id,creature)

func due(zone: String, owner: String, delta: float, defeated: Callable) -> Array[int]:
	var out: Array[int] = []
	if not is_finite(delta) or delta<0 or int(_region_counts.get(zone,0))>=REGION_BUDGET: return out
	if not _owners.has(zone) and Rules.Regions.get_region(zone).is_empty(): return out
	if not Rules.valid_owner(zone,owner) or not defeated.is_valid(): return out
	var parent_dead: Variant = defeated.call(owner)
	if not parent_dead is bool: return out
	if parent_dead:
		# Invalidate any previously offered slot without freeing live members.
		if _owners.has(zone) and _owners[zone].has(owner):
			_owners[zone][owner].available = false
		return out
	if not _owners.has(zone): _owners[zone] = {}
	var owners: Dictionary = _owners[zone]
	if not owners.has(owner):
		var initial: Array[Dictionary] = []
		for delay: float in Rules.INITIAL_SECONDS:
			initial.append({"id":"","left":delay,"used":0})
		owners[owner] = {"slots":initial,"available":true}
	var record: Dictionary = owners[owner]
	if not record.available: return out
	for i in SLOT_COUNT:
		var s: Dictionary = record.slots[i]
		if not str(s.id).is_empty():
			var dead: Variant = defeated.call(s.id)
			if not dead is bool or not dead: continue
			s.id = ""
			s.left = REPLACE_SECONDS
			continue
		if int(s.used)>=MAX_PER_SLOT: continue
		s.left = Rules.countdown(float(s.left),delta)
		if s.left<=0.0: out.append(i)
	return out

func next_id(zone: String, owner: String, slot: int) -> String:
	if slot<0 or slot>=SLOT_COUNT or int(_region_counts.get(zone,0))>=REGION_BUDGET: return ""
	if not _owners.has(zone) or not _owners[zone].has(owner): return ""
	var record: Dictionary = _owners[zone][owner]
	if not record.available: return ""
	var s: Dictionary = record.slots[slot]
	if not str(s.id).is_empty() or float(s.left)>0.0 or int(s.used)>=MAX_PER_SLOT: return ""
	return "summon/%s/%03d"%[zone,int(_region_counts.get(zone,0))+1]

func commit(zone: String, owner: String, slot: int, id: String) -> bool:
	if id.is_empty() or next_id(zone,owner,slot)!=id: return false
	var s: Dictionary = _owners[zone][owner].slots[slot]
	s.id = id
	s.used = int(s.used)+1
	_region_counts[zone] = int(_region_counts.get(zone,0))+1
	return true
