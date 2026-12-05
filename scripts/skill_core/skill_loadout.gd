extends RefCounted

const Catalog = preload("skill_catalog.gd")
const MAX_REV := 9007199254740991

static func empty(character_id: String, cls: String) -> Dictionary:
	var bar := Catalog.default_bar(cls)
	if character_id.strip_edges().is_empty() or bar.is_empty():
		return {}
	return {"schema":"edran-skills-1","characterId":character_id,"cls":Catalog.canonical(cls),"revision":0,"slots":bar,"runes":{}}

static func validate(state: Dictionary, authority: Dictionary) -> bool:
	if state.size() != 6 or state.get("schema") != "edran-skills-1" or not authority.get("cls") is String or not authority.get("characterId") is String or authority.characterId.strip_edges().is_empty():
		return false
	if state.get("cls") != Catalog.canonical(authority.cls) or state.get("characterId") != authority.characterId:
		return false
	if not authority.get("level") is int or authority.level < 1 or authority.level > 70 or not state.get("revision") is int or state.revision < 0 or state.revision > MAX_REV:
		return false
	if not state.get("slots") is Array or state.slots.size() != 6 or not state.get("runes") is Dictionary:
		return false
	var seen := {}
	for id in state.slots:
		if not id is String or seen.has(id) or Catalog.get_skill(id).get("cls") != state.cls:
			return false
		seen[id] = true
	for id in state.runes:
		if not id is String or Catalog.get_skill(id).get("cls") != state.cls or not state.runes[id] is int:
			return false
		var rune := Catalog.get_rune(id, state.runes[id])
		if rune.is_empty() or rune.unlockLevel > authority.level:
			return false
	return true

static func assign(state: Dictionary, slot: int, skill_id: String, authority: Dictionary) -> Dictionary:
	if not validate(state, authority) or slot < 0 or slot >= 6 or state.revision == MAX_REV:
		return {}
	var skill := Catalog.get_skill(skill_id)
	if skill.get("cls") != state.cls or skill.unlockLevel > authority.level:
		return {}
	var next := snapshot(state)
	var old: int = next.slots.find(skill_id)
	if old != -1:
		next.slots[old] = state.slots[slot]
	next.slots[slot] = skill_id
	next.revision += 1
	return next

static func select_rune(state: Dictionary, skill_id: String, index: int, authority: Dictionary) -> Dictionary:
	if not validate(state, authority) or state.revision == MAX_REV or Catalog.get_skill(skill_id).get("cls") != state.cls:
		return {}
	var next := snapshot(state)
	if index == -1:
		next.runes.erase(skill_id)
	else:
		var rune := Catalog.get_rune(skill_id, index)
		if rune.is_empty() or rune.unlockLevel > authority.level:
			return {}
		next.runes[skill_id] = index
	next.revision += 1
	return next

static func snapshot(state: Dictionary) -> Dictionary:
	return state.duplicate(true)
