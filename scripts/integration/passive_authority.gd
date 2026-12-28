extends RefCounted
## A's only bridge to C's immutable PAS-01 API.
signal changed
const Atlas = preload("res://scripts/passives/passive_atlas.gd")
const Effects=preload("res://scripts/integration/atlas_effects.gd")
var _effect_sources: Array[Dictionary]=[]
const Classes = preload("res://scripts/character/class_catalog.gd")
const MAX_RAW := 65536
var _atlas
var _profile: Dictionary = {}
var _cls := ""
var _character_id := ""
var _progression

func configure(cls: String, progression, raw: String = "", character_id: String = "") -> bool:
	if _atlas != null or not Classes.valid(cls) or progression == null or raw.length() > MAX_RAW: return false
	var atlas = Atlas.pilot()
	if atlas == null: return false
	_cls = cls
	_character_id = character_id
	_progression = progression
	var authority := _authority()
	var state: Dictionary = atlas.empty(cls,authority) if raw.is_empty() else atlas.deserialize(raw,authority)
	if state.is_empty():
		_cls = ""
		_progression = null
		return false
	if state.earned.size() != authority.earned.size():
		state = atlas.sync_points(state,authority)
		if state.is_empty():
			_cls = ""
			_progression = null
			return false
	_atlas = atlas
	_profile = state
	_effect_sources=Effects.contributions(_profile)
	return true

# Technical pilot only: one point per validated level attained, including 1.
# No Paragon, quest, currency, item or caller-supplied receipts.
func _authority() -> Dictionary:
	var level: int = _progression.snapshot().level
	var earned: Array[String] = []
	for n in range(1,level+1): earned.append("nivel/%d" % n)
	return {"characterId":_character_id if not _character_id.is_empty() else "edran:class:"+("paladin" if _cls == "paladín" else _cls),"cls":_cls,"earned":earned,"jewels":[]}

func ready() -> bool:
	return _atlas != null and not _profile.is_empty()

func sync() -> bool:
	if not ready(): return false
	var authority := _authority()
	if _profile.earned.size() == authority.earned.size(): return true
	return _accept(_atlas.sync_points(_profile,authority))

func snapshot() -> Dictionary:
	return _profile.duplicate(true)

func graph() -> Dictionary:
	return _atlas.snapshot() if ready() else {}

func balance() -> Dictionary:
	return _atlas.balance(_profile,_authority()) if ready() else {}

func quote(target: String) -> Dictionary:
	return _atlas.quote(_profile,target,_authority()) if ready() else {}

func encode() -> String:
	if not ready() or not sync(): return ""
	return _atlas.serialize(_profile,_authority())

func _accept(next: Dictionary) -> bool:
	if next.is_empty(): return false
	_profile = next
	_effect_sources=Effects.contributions(_profile)
	changed.emit()
	return true

func _route_candidate(target: String, authority: Dictionary) -> Dictionary:
	var route: Dictionary = _atlas.quote(_profile,target,authority)
	if route.is_empty() or not route.affordable or route.path.is_empty(): return {}
	var candidate := _profile
	for id in route.path:
		candidate = _atlas.allocate(candidate,id,authority)
		if candidate.is_empty(): return {}
	return candidate

# Simulate the exact operation. Never accept a candidate supplied by the view.
func preview_change(target: String, revision: int, operation: String) -> Dictionary:
	if not ready() or revision != _profile.revision: return {}
	var authority := _authority()
	var candidate: Dictionary
	match operation:
		"route": candidate = _route_candidate(target, authority)
		"refund": candidate = _atlas.refund(_profile, target, authority)
		"reset": candidate = _atlas.reset(_profile, authority)
		_: return {}
	if candidate.is_empty(): return {}
	return {"balance":_atlas.balance(candidate, authority), "sources":Effects.contributions(candidate)}

func allocate_route(target: String, revision: int) -> bool:
	if not ready() or revision != _profile.revision: return false
	return _accept(_route_candidate(target, _authority()))

func refund(target: String, revision: int) -> bool:
	return ready() and revision == _profile.revision and _accept(_atlas.refund(_profile,target,_authority()))

func reset(revision: int) -> bool:
	return ready() and revision == _profile.revision and _accept(_atlas.reset(_profile,_authority()))

func toggle_plan(id: String, revision: int) -> bool:
	if not ready() or revision != _profile.revision: return false
	var plan: Array = _profile.plan.duplicate()
	if id in plan: plan.erase(id)
	else: plan.append(id)
	return _accept(_atlas.plan(_profile,plan,_authority()))

func choose_mastery(id: String, choice: Variant, revision: int) -> bool:
	return ready() and revision == _profile.revision and _accept(_atlas.mastery(_profile,id,choice,_authority()))

func contributions() -> Array[Dictionary]:
	return _effect_sources.duplicate(true)
func effect_for_node(id: String) -> Dictionary:
	return Effects.describe(id,_profile) if ready() else {}
func effect_snapshot() -> Dictionary:
	if not ready(): return {}
	var nodes: Array[Dictionary]=[]
	for node in graph().nodes: nodes.append(effect_for_node(node.id))
	return {"characterId":_profile.characterId,"cls":_profile.cls,"revision":_profile.revision,"ruleset":"atlas-live-pilot-1","contributions":contributions(),"nodes":nodes}

## Preview a valid blank allocation for a deliberate temporary level reduction.
func test_lower_candidate(level: int) -> Dictionary:
	if not ready() or level<1 or level>70: return {}
	var a := _authority()
	var earned: Array[String] = []
	for n in range(1,level+1): earned.append("nivel/%d"%n)
	a.earned=earned
	var next: Dictionary = _atlas.empty(_cls,a)
	if not next.is_empty(): next.revision=_profile.revision+1
	return next

func install_test_lower(candidate: Dictionary) -> void:
	# Arena preflights this before lowering. Do not emit a half-updated snapshot.
	_profile=candidate.duplicate(true)
	_effect_sources=Effects.contributions(_profile)
