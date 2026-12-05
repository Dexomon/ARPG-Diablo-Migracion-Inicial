extends RefCounted
## Read-only codex projection from verified campaign and current-session occurrences.
const State = preload("res://scripts/collection_core/state.gd")
var _defeats := {}
var _zones := {}
func visit(zone: String) -> void:
	if not State.World.get_zone(zone).is_empty(): _zones[zone] = true
func defeat(creature: String, archetype: String) -> void:
	var row := State.Creatures.get_creature(creature)
	if row.is_empty() or archetype not in row.archetypes: return
	var key := creature+"/"+archetype
	var b: Dictionary = _defeats.get(key,{"creature":creature,"archetype":archetype,"count":0})
	b.count=mini(1000,b.count+1)
	_defeats[key]=b
func snapshot(campaign) -> Dictionary:
	var char_id: String = campaign._state.characterId
	var rows: Array = []
	var zones := _zones.duplicate()
	for proof in campaign._ledger.values():
		if proof.event.kind=="discover": zones[proof.zoneId]=true
	for id in zones: rows.append({"kind":"discover","target":id,"count":1,"archetype":""})
	for i in 5:
		if campaign._state.completed.has("camp-%d-report"%i): rows.append({"kind":"campaign","target":"f%d"%i,"count":1,"archetype":""})
	for b in _defeats.values(): rows.append({"kind":"defeat","target":b.creature,"count":b.count,"archetype":b.archetype})
	var authority := {"characterId":char_id,"activeCharacterId":char_id,"events":{}}
	var state := State.empty(char_id)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var id := "codex/%d"%i
		var event := {"id":id,"kind":row.kind,"targetId":row.target,"count":row.count}
		authority.events[id]={"event":event,"occurrenceId":id,"archetype":row.archetype}
		var next := State.apply(state,event,authority)
		if next.is_empty(): return {}
		state=next
	return state if State.validate(state,authority) else {}
