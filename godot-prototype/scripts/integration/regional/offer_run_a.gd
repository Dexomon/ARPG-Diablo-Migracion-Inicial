extends RefCounted
## One normal-world activity per instance. Arena owns reservations, physical
## evidence and settlement. This reducer has no UI, save or reward side effects.
const Offers = preload("res://scripts/regional_activity_content/offers.gd")
const Planner = preload("res://scripts/open_world_content/planner.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")

var _state := "idle"
var _offer := ""
var _visit := ""
var _revision := -1
var _row := {}
var _targets := {}
var _seen := {}
var _phase := 0
var _left_ms := 0
var _paused := false

# Arena supplies current availability and exact target IDs by phase, regenerated
# at acceptance. Only proposals belong here. Existing events retain EventState.
func start(layout: Dictionary, authority: Dictionary, selection: Dictionary,
		offer_id: String, targets: Dictionary, limit: int = Offers.MAX_OFFERS) -> bool:
	if _state != "idle" or not Offers.validate_selection(layout, authority, selection, limit):
		return false
	return _activate(layout,authority,selection,offer_id,targets)

# Para un contacto directo, la selección se genera aquí una sola vez con
# los actores presentes. No acepta una tarjeta ni una fase enviadas por la UI.
func start_contact(layout: Dictionary, authority: Dictionary, candidate_id: String, targets: Dictionary) -> bool:
	if _state != "idle": return false
	var current:=Offers.select(layout,authority)
	for entry in current.get("offers",[]):
		if entry.candidate.id==candidate_id:
			return _activate(layout,authority,current,entry.offerId,targets)
	return false

func _activate(layout: Dictionary, authority: Dictionary, selection: Dictionary,
		offer_id: String, targets: Dictionary) -> bool:
	var row := {}
	for entry in selection.offers:
		if entry.offerId == offer_id:
			row = entry.candidate
	if row.get("source") != "proposal" or targets.size() != row.steps.size():
		return false
	var placed := false
	for placement in Planner.plan(layout, Sites.list_for_zone(layout.zoneId)):
		if placement.siteId == row.siteId:
			placed = true
	if not placed:
		return false
	var kinds := {}
	for spawn in layout.spawns:
		kinds[spawn.id] = spawn.archetype
	var used := {}
	for step in row.steps:
		var ids: Variant = targets.get(step.id)
		if not ids is Array or ids.size() != step.count:
			return false
		for id in ids:
			if not id is String or id.strip_edges().is_empty() or id.length() > 128:
				return false
			if step.kind == "interact":
				if id != row.siteId: return false
				continue
			if used.has(id) or id == row.siteId: return false
			used[id] = true
			if step.kind == "defeat":
				if id not in authority.siteAvailability[row.siteId]: return false
				if step.archetype != "" and kinds[id] != step.archetype: return false
	_offer = offer_id
	_visit = selection.visitId
	_revision = selection.revision
	_targets = targets.duplicate(true)
	_row = row.duplicate(true)
	_state = "active"
	_enter_phase()
	return true

func _enter_phase() -> void:
	_seen.clear()
	_left_ms = _row.steps[_phase].timeoutSeconds * 1000

func set_paused(value: bool) -> void:
	_paused = value

func advance_ms(elapsed: int) -> void:
	if _state != "active" or _paused or elapsed <= 0: return
	_left_ms = maxi(0, _left_ms - elapsed)
	if _left_ms == 0: _state = "timeout"

# Private game events only. The caller must verify distance, death or arrival
# and tick the simulation clock before forwarding the event.
func record(visit: String, revision: int, offer: String, phase: String, kind: String, id: String) -> bool:
	if _state != "active" or _paused or visit != _visit or revision != _revision or offer != _offer:
		return false
	var step: Dictionary = _row.steps[_phase]
	if phase != step.id or kind != step.kind or id not in _targets[phase] or _seen.has(id):
		return false
	_seen[id] = true
	if _seen.size() == step.count:
		if _phase + 1 == _row.steps.size():
			_state = "completed"
		else:
			_phase += 1
			_enter_phase()
	return true

func cancel(reason: String) -> bool:
	if _state != "active" or reason not in ["death","travel","exit","abandon","invalidated"]:
		return false
	_state = reason
	return true

func snapshot() -> Dictionary:
	if _state == "idle": return {}
	var step: Dictionary = _row.steps[_phase]
	return {"state":_state,"offerId":_offer,"visitId":_visit,"revision":_revision,
		"zoneId":_row.zoneId,"siteId":_row.siteId,"templateId":_row.templateId,
		"phase":step.id,"text":step.text,"count":step.count,"progress":_seen.size(),
		"remainingMs":_left_ms,"paused":_paused}
