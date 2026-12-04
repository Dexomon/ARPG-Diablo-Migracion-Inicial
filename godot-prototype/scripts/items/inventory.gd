extends RefCounted

signal changed
const Item = preload("res://scripts/items/item.gd")
const Catalog = preload("res://scripts/items/catalog.gd")

var capacity: int = 24
var character_class: String = "guerrero"
var level: int = 1
var _bag: Array[Dictionary] = []
var _equipment: Dictionary = {}

func bag() -> Array[Dictionary]:
	return _bag.duplicate(true)

func equipment() -> Dictionary:
	return _equipment.duplicate(true)

func owns(id: String) -> bool:
	for item in _bag:
		if item.id == id:
			return true
	for item in _equipment.values():
		if item.id == id:
			return true
	return false

func add(item: Dictionary) -> bool:
	if not Item.valid(item) or owns(item.id) or _bag.size() >= capacity:
		return false
	_bag.append(item.duplicate(true))
	changed.emit()
	return true

func equip(id: String) -> bool:
	for i in range(_bag.size()):
		var item := _bag[i]
		if item.id != id:
			continue
		if level < item.required_level or not Catalog.compatible(item.base_id, character_class):
			return false
		var slot: String = Catalog.base(item.base_id).slot
		# Atomic swap: an occupied slot replaces the selected bag position.
		if _equipment.has(slot):
			_bag[i] = _equipment[slot]
		else:
			_bag.remove_at(i)
		_equipment[slot] = item
		changed.emit()
		return true
	return false

func unequip(slot: String) -> bool:
	if not _equipment.has(slot) or _bag.size() >= capacity:
		return false
	_bag.append(_equipment[slot])
	_equipment.erase(slot)
	changed.emit()
	return true
