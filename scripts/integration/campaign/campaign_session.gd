extends RefCounted
## Session-only authority. Only Arena calls record after a successful scene contact/kill.
const Catalog = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Progress = preload("res://scripts/campaign_core/campaign_progress.gd")
var _state: Dictionary = {}
var _ledger: Dictionary = {}
var tracked := ""

func configure(character_id: String) -> bool:
	if not _state.is_empty(): return false
	_state = Progress.empty(character_id)
	return not _state.is_empty()

func current() -> Dictionary:
	if _state.is_empty(): return {}
	var rows := Catalog.all_objectives()
	if _state.completed.size() >= rows.size(): return {}
	return rows[_state.completed.size()]

func snapshot(dialogue: Dictionary = {}, services: Array = []) -> Dictionary:
	if _state.is_empty(): return {}
	var obj := current()
	var active: String = obj.get("id","")
	var rows: Array = []
	for row in Catalog.all_objectives():
		var status := "completed" if _state.completed.has(row.id) else ("active" if row.id == active else "locked")
		rows.append({"id":row.id,"status":status,"progress":_state.progress.get(row.id,0),"revision":_state.revision})
	return {"chapterId":obj.get("act",4),"quests":rows,"dialogue":dialogue.duplicate(true),"services":services.duplicate(true)}

func record(kind: String, target: String, zone: String, event_id: String) -> bool:
	var obj := current()
	if obj.is_empty() or obj.kind != kind or obj.targetId != target or _ledger.has(event_id): return false
	var event := {"id":event_id,"kind":kind,"targetId":target,"count":1}
	var candidate := _ledger.duplicate(true)
	candidate[event_id] = {"event":event,"objectiveId":obj.id,"zoneId":zone}
	var authority := {"characterId":_state.characterId,"activeCharacterId":_state.characterId,"events":candidate}
	var result := Progress.apply(_state,event,authority)
	if result.is_empty(): return false
	_state = result
	_ledger = candidate
	if current().get("id","") != obj.id: tracked = ""
	return true

func track(id: String, revision: int) -> bool:
	if _state.is_empty() or revision != _state.revision or current().get("id","") != id or tracked == id: return false
	tracked = id
	return true

func hint() -> String:
	var obj := current()
	if obj.is_empty(): return "Campaña técnica completada"
	if obj.id == "camp-0-elites" and not Regions.list_regions().any(func(r): return r.actIndex == 0 and r.enemyArchetypes.has("élite")):
		return "Élites del Acto I pendientes de contenido · J diario"
	return "%s%s (%d/%d) · J diario" % ["Siguiendo: " if tracked == obj.id else "",obj.title,_state.progress.get(obj.id,0),obj.count]
