extends RefCounted

signal changed
var condition_book = preload("res://scripts/integration_c/encargo_durability.gd").new()
const Item = preload("res://scripts/items/item.gd")
const Catalog = preload("res://scripts/items/catalog.gd")
const LootBridge = preload("res://scripts/integration/loot_bridge.gd")
const Inspection = preload("res://scripts/integration/item_inspection.gd")
const StashRules=preload("res://scripts/stash_core/stash_rules.gd")
const MODE_DEMO := "demo"
const MODE_LOOT2 := "loot2"
const MODE_UNAVAILABLE := "unavailable"
var _mode: String = MODE_DEMO
var _loot

func mode() -> String:
	return _mode

# Set once on the empty session before any item can be added.
func configure_loot2(bridge) -> bool:
	if _mode != MODE_DEMO or not _bag.is_empty() or not _equipment.is_empty():
		return false
	if bridge == null or not bridge.ready():
		_mode = MODE_UNAVAILABLE
		return false
	_loot = bridge
	_mode = MODE_LOOT2
	return true

func label_for(item: Dictionary) -> String:
	if _mode == MODE_LOOT2:
		return LootBridge.label_from_view(_loot.view(item))
	return Item.label(item) if Item.valid(item) else "Pieza no disponible"

func condition_changed() -> void:
	_revision += 1
	changed.emit()

func details_for(item: Dictionary) -> String:
	if not _valid(item):
		return "Pieza no disponible"
	if _mode == MODE_LOOT2:
		var base := Inspection.describe(item, _eligible(item))
		if _details_provider.is_valid(): base += "\n" + str(_details_provider.call(item))
		return base+"\n"+condition_book.describe(item)
	return "%s\nNivel requerido %d · objeto de prueba\n%s" % [Item.label(item), item.required_level,condition_book.describe(item)]

func _valid(item: Dictionary) -> bool:
	if _mode == MODE_LOOT2:
		return _loot.valid(item)
	return _mode == MODE_DEMO and Item.valid(item)

func _eligible(item: Dictionary) -> bool:
	if _mode == MODE_LOOT2:
		return _loot.can_equip(item, character_class, level)
	return _mode == MODE_DEMO and level >= item.required_level and Catalog.compatible(item.base_id, character_class)

func _slot(item: Dictionary) -> String:
	return item.slot if _mode == MODE_LOOT2 else Catalog.base(item.base_id).slot

var capacity: int = 60
var character_class: String = "guerrero"
var level: int = 1
var _bag: Array[Dictionary] = []
var _equipment: Dictionary = {}
var _stash:Array[Dictionary]=[]
var _revision:=0

var _equipment_validator: Callable
var _ownership_validator: Callable
var _details_provider: Callable

# Optional cross-item validation belongs to the workshop, not the inventory.
func bind_ownership_validator(validator: Callable) -> void:
	_ownership_validator = validator

func bind_details_provider(provider: Callable) -> void:
	_details_provider = provider

func bind_equipment_validator(validator: Callable) -> void:
	_equipment_validator = validator


func bag_count()->int:
	return _bag.size()

func bag() -> Array[Dictionary]:
	return _bag.duplicate(true)

func equipment() -> Dictionary:
	return _equipment.duplicate(true)

func stash() -> Array[Dictionary]:
	return _stash.duplicate(true)

func stash_count() -> int:
	return _stash.size()

func is_stashed(id:String)->bool:
	return _stash.any(func(item):return item.id==id)

func revision()->int:
	return _revision

func owns(id: String) -> bool:
	if is_stashed(id):return true
	for item in _bag:
		if item.id == id:
			return true
	for item in _equipment.values():
		if item.id == id:
			return true
	return false

func add(item: Dictionary) -> bool:
	if not _valid(item) or owns(item.id) or _bag.size() >= capacity or (_ownership_validator.is_valid() and not _ownership_validator.call(item)):
		return false
	_bag.append(item.duplicate(true))
	_revision+=1
	changed.emit()
	return true

func equip(id: String) -> bool:
	for i in range(_bag.size()):
		var item := _bag[i]
		if item.id != id:
			continue
		if not _eligible(item):
			return false
		var slot: String = _slot(item)
		var next_equipment: Dictionary = _equipment.duplicate(true)
		next_equipment[slot] = item.duplicate(true)
		if _equipment_validator.is_valid() and not _equipment_validator.call(next_equipment):
			return false
		# Atomic swap: an occupied slot replaces the selected bag position.
		if _equipment.has(slot):
			_bag[i] = _equipment[slot]
		else:
			_bag.remove_at(i)
		_equipment[slot] = item
		_revision+=1
		changed.emit()
		return true
	return false

func unequip(slot: String) -> bool:
	if not _equipment.has(slot) or _bag.size() >= capacity:
		return false
	_bag.append(_equipment[slot])
	_equipment.erase(slot)
	_revision+=1
	changed.emit()
	return true

# Workshop-only commit boundary: all equipped originals must remain unchanged.
# Call synchronously before emitting changed; caller owns the validated workshop state.
func apply_workshop_owned(originals: Array, notify: bool = true) -> bool:
	if _mode != MODE_LOOT2:
		return false
	var equipped_by_id := {}
	for item in _equipment.values():
		equipped_by_id[item.id] = item
	var stored_by_id:Dictionary={}
	for item in _stash:stored_by_id[item.id]=item
	var seen := {}
	var next_bag: Array[Dictionary] = []
	for item in originals:
		if not item is Dictionary or not _valid(item) or seen.has(item.id):
			return false
		seen[item.id] = true
		if equipped_by_id.has(item.id):
			if equipped_by_id[item.id] != item:
				return false
		elif stored_by_id.has(item.id):
			if stored_by_id[item.id]!=item:return false
		else:
			next_bag.append(item.duplicate(true))
	for id in stored_by_id:
		if not seen.has(id):return false
	for id in equipped_by_id:
		if not seen.has(id):
			return false
	if next_bag.size() > capacity:
		return false
	_bag = next_bag
	_revision+=1
	if notify:
		changed.emit()
	return true

func export_state() -> Dictionary:
	var out:Dictionary={"bag":bag(),"equipment":equipment()}
	if not _stash.is_empty():out.stash=stash()
	return out

# Restore only to a new canonical inventory. JSON numbers are normalized by
# regenerating the verified piece; never trust affix or slot edits in a save.
func restore_state(input: Dictionary) -> bool:
	if _mode != MODE_LOOT2 or not _bag.is_empty() or not _equipment.is_empty() or not _stash.is_empty(): return false
	if not input.get("bag") is Array or not input.get("equipment") is Dictionary: return false
	if input.bag.size() > capacity or input.equipment.size() > LootBridge.SLOTS.size(): return false
	var stored:Variant=input.get("stash",[])
	if not stored is Array or stored.size()>StashRules.STASH_CAPACITY:return false
	var seen := {}
	var next_bag: Array[Dictionary] = []
	var next_equipment := {}
	for original in input.bag:
		if not original is Dictionary or not _valid(original) or seen.has(original.id): return false
		var item: Dictionary = _loot.generate(original.origin,original.origin.seed,original.origin.ordinal)
		if item.is_empty(): return false
		seen[item.id] = true
		next_bag.append(item)
	for slot in input.equipment:
		var original: Variant = input.equipment[slot]
		if slot not in LootBridge.SLOTS or not original is Dictionary or not _valid(original) or original.slot != slot or seen.has(original.id): return false
		var item: Dictionary = _loot.generate(original.origin,original.origin.seed,original.origin.ordinal)
		if item.is_empty() or not _eligible(item): return false
		seen[item.id] = true
		next_equipment[slot] = item
	var next_stash:Array[Dictionary]=[]
	for original in stored:
		if not original is Dictionary or not _valid(original) or seen.has(original.id):return false
		var item:Dictionary=_loot.generate(original.origin,original.origin.seed,original.origin.ordinal)
		if item.is_empty():return false
		seen[item.id]=true
		next_stash.append(item)
	_bag = next_bag
	_equipment = next_equipment
	_stash=next_stash
	_revision+=1
	return true

# Workshop calls after validating a fresh character/location-bound quote.
# Move the exact original; no creation, deletion or mutation of item contents.
func _move_stash(id:String,from:String,expected_revision:int)->bool:
	if _mode!=MODE_LOOT2 or expected_revision!=_revision:return false
	if from not in ["bag","stash"]:return false
	var source:Array[Dictionary]=_bag if from=="bag" else _stash
	var target:Array[Dictionary]=_stash if from=="bag" else _bag
	if target.size()>=(StashRules.STASH_CAPACITY if from=="bag" else capacity):return false
	for i in source.size():
		if source[i].id!=id:continue
		var item:Dictionary=source.pop_at(i)
		target.append(item)
		_revision+=1
		return true
	return false
