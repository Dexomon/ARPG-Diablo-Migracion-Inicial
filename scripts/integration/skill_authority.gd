extends RefCounted
const SlotChange = preload("res://scripts/integration_c/c119_slot_change.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Loadout = preload("res://scripts/skill_core/skill_loadout.gd")
const Rules = preload("res://scripts/skill_core/skill_rules.gd")
var _state: Dictionary = {}
var _character_id := ""
var _progression
var _cls: String
func configure(cls: String, progression, saved: Variant = null, character_id: String = "") -> bool:
	if not _state.is_empty() or progression == null: return false
	var a := _identity(cls, character_id, progression)
	var candidate := Loadout.empty(a.characterId,cls)
	if saved != null:
		if not saved is Dictionary or not saved.get("revision") is int and not saved.get("revision") is float: return false
		candidate = saved.duplicate(true)
		if not is_finite(candidate.revision) or floor(candidate.revision)!=candidate.revision or candidate.revision<0 or candidate.revision>Loadout.MAX_REV: return false
		candidate.revision=int(candidate.revision)
		if not candidate.get("runes") is Dictionary: return false
		for id in candidate.runes:
			var value: Variant = candidate.runes[id]
			if not (value is int or value is float) or not is_finite(value) or floor(value)!=value or value<0 or value>4: return false
			candidate.runes[id]=int(value)
	if not Loadout.validate(candidate,a): return false
	_cls = cls
	_character_id = character_id
	_progression = progression
	_state=candidate
	return true

func _identity(cls: String, character_id: String, progression) -> Dictionary:
	return {"characterId":character_id if not character_id.is_empty() else "edran:class:"+Catalog.canonical(cls),
		"cls":cls, "level":progression.snapshot().level}

func authority() -> Dictionary:
	return _identity(_cls, _character_id, _progression) if _progression != null else {}

func preview_assign(slot: int, id: String, revision: int) -> Dictionary:
	if _state.is_empty() or _state.revision != revision: return {}
	if Loadout.assign(_state, slot, id, authority()).is_empty(): return {}
	return SlotChange.describe(_state.slots, slot, id)

func snapshot() -> Dictionary: return _state.duplicate(true)
func assign(slot: int,id: String,revision: int) -> bool:
	if _state.is_empty() or _state.revision!=revision: return false
	var candidate := Loadout.assign(_state,slot,id,authority())
	if candidate.is_empty(): return false
	_state=candidate
	return true
func select_rune(id: String,index: int,revision: int) -> bool:
	if _state.is_empty() or _state.revision!=revision: return false
	var candidate := Loadout.select_rune(_state,id,index,authority())
	if candidate.is_empty(): return false
	_state=candidate
	return true
func quote(slot: int,context: Dictionary) -> Dictionary:
	return Rules.quote_cast(_state,slot,authority(),context)

func trim_test_runes(level: int) -> void:
	var next := _state.duplicate(true)
	for id in next.runes.keys():
		if Catalog.get_rune(id,next.runes[id]).get("unlockLevel",71)>level: next.runes.erase(id)
	if next.runes!=_state.runes:
		next.revision+=1
		_state=next
