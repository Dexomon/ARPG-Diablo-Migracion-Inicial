extends RefCounted
## Single session owner of the workshop; never modifies canonical item dictionaries.
signal changed
const Resonance = preload("res://scripts/integration/resonance_bridge.gd")
const CUBE_COMMANDS := ["extract","ascend","transmute","distill","assign","clear"]
const GemBridge = preload("res://scripts/integration/gem_bridge.gd")
const ECON := "res://loot/economy_api.gd"
const GEMS := "res://loot/gems_api.gd"
const GEM_COMMANDS := ["add", "insert", "remove", "combine"]
const ECON_COMMANDS := ["star", "enchant", "reforge", "fabricate", "salvage"]
var _gems: Script
var _econ: Script
var _preview = GemBridge.new()
var _inventory
var _shop := {}
var _economy := {}
var _resonance = Resonance.new()
var _cube := {}
var _run_id: String
var _sequence := 0
var _busy := false
var difficulty: int = 0

func enable(inventory, equipment_stats, run_id: String) -> bool:
	if ready() or inventory.mode() != "loot2" or run_id.is_empty():
		return false
	if not ResourceLoader.exists(ECON) or not ResourceLoader.exists(GEMS) or not _preview.enable(equipment_stats):
		return false
	var econ = load(ECON)
	var gems = load(GEMS)
	if not econ is Script or not gems is Script:
		return false
	for method in ["create_economy", "verify_economy", "economy_quote", "economy_transact", "history_for", "contribution_patch", "materialize"]:
		if not GemBridge._has_method(econ, method):
			return false
	_gems = gems
	_econ = econ
	_inventory = inventory
	_run_id = run_id
	var loose: Array = []
	for i in 3:
		loose.append({"id":"training-ruby-%d" % i,"type":"rubi","kind":"ordinary","rank":1,"xp":0})
	loose.append({"id":"training-sapphire","type":"zafiro","kind":"ordinary","rank":1,"xp":0})
	_shop = _gems.workshop({"items":[],"loose":loose,"wallet":{"gold":30000,"dust":20}})
	_economy = _econ.create_economy({"metal":30,"essence":15,"shards":8})
	if _resonance.enable(): _cube = _resonance.create()
	if _shop.is_empty() or _economy.is_empty() or not _sync_owned():
		_shop = {}
		_economy = {}
		return false
	_inventory.bind_equipment_validator(_valid_equipment)
	_inventory.bind_ownership_validator(_validate_pickup)
	_inventory.bind_details_provider(_describe_identity)
	_inventory.changed.connect(_on_inventory_changed)
	return true

func ready() -> bool:
	return not _shop.is_empty() and not _economy.is_empty()

func wallet_gold() -> int:
	return int(_shop.wallet.gold) if ready() else 0

func snapshot() -> Dictionary:
	if not ready(): return {}
	var result := {"shop":_shop.duplicate(true),"economy":_economy.duplicate(true)}
	if cube_ready(): result.cube = _cube.duplicate(true)
	return result

func cube_ready() -> bool:
	return _resonance.ready() and not _cube.is_empty()

func cube_catalog() -> Array:
	return _resonance.catalog(_cube) if cube_ready() else []

func cube_unlocked() -> bool:
	return cube_ready() and _inventory.level == 70 and difficulty >= 3

func identity(original: Dictionary) -> Dictionary:
	return _resonance.identity(original) if cube_ready() else {}

func _describe_identity(original: Dictionary) -> String:
	var meta := identity(original)
	if meta.is_empty(): return ""
	if meta.unique != null:
		return "Poder: %s · %s %.3f · %d puntos" % [meta.unique.name,meta.unique.stat,meta.unique.value,meta.unique.cost]
	if meta.set != null: return "Conjunto: " + meta.set.name
	return "Sin identidad de resonancia"

func _validate_pickup(original: Dictionary) -> bool:
	return not cube_ready() or original.id not in _cube.consumed

func _cube_request() -> Dictionary:
	var equipped := _equipped_ids()
	return {"shop":_shop,"economy":_economy,"cube":_cube,"context":_context(),
		"equipped":equipped,"capacity":_inventory.capacity+equipped.size()}

func _context() -> Dictionary:
	return {"encounterId":_run_id,"rewardId":"craft-context","source":"alijo","encounterLevel":_inventory.level,
		"difficultyIndex":difficulty,"cls":_inventory.character_class,"playerLevel":_inventory.level,"unlockedTorment":0,"highestRift":0}

func _equipped_ids() -> Array:
	return _inventory.equipment().values().map(func(item): return item.id)

func _sync_owned() -> bool:
	var originals: Array = _inventory.bag()
	originals.append_array(_inventory.equipment().values())
	var existing := {}
	for item in _shop.items:
		existing[item.original.id] = item
	var next := _shop.duplicate(true)
	next.items = []
	for original in originals:
		var wrapper: Dictionary = existing.get(original.id, {})
		if wrapper.is_empty():
			wrapper = _gems.socketed_item(original)
		if wrapper.is_empty() or wrapper.original != original:
			return false
		next.items.append(wrapper)
	# Unexpected ownership deletion must not silently lose a gem or history.
	for old in existing:
		if not _inventory.owns(old):
			return false
	next = _gems.workshop(next)
	if next.is_empty() or _econ.verify_economy(_economy, next).is_empty() or (cube_ready() and _resonance.verify(_cube,next,_economy).is_empty()):
		return false
	_shop = next
	return true

# The canonical gems API checks cross-slot legendary count/type and class/level.
# Validate before inventory equip or shop commit; never retain stale combat stats.
func _valid_equipment(equipment: Dictionary) -> bool:
	return _validate_equipment(equipment,_shop)

func _validate_equipment(equipment: Dictionary, shop: Dictionary) -> bool:
	var wanted := {}
	for original in equipment.values(): wanted[original.id] = original
	var wrappers: Array = []
	for item in shop.items:
		if wanted.has(item.original.id):
			if wanted[item.original.id] != item.original: return false
			wrappers.append(item)
	if wrappers.size() != wanted.size(): return false
	return not _gems.contributions(wrappers,_inventory.character_class,_inventory.level,{}).is_empty()

func _on_inventory_changed() -> void:
	if _busy:
		return
	if not _sync_owned():
		push_error("Workshop ownership mismatch")
		return
	changed.emit()

func quote(type: String, fields: Dictionary = {}) -> Dictionary:
	if not ready():
		return {}
	var cmd := fields.duplicate(true)
	cmd.type = type
	if type in CUBE_COMMANDS:
		return _resonance.quote(_cube_request(),cmd) if cube_ready() else {}
	if type in ECON_COMMANDS:
		return _econ.economy_quote(_economy, _shop, cmd, _context())
	if type == "add":
		for item in _shop.items:
			if item.original.id == cmd.get("itemId"):
				var cost: Dictionary = _gems.socket_quote(item, cmd.get("method","materials"), cmd.get("catalyst","universal"))
				return {} if cost.is_empty() else {"cost":cost}
	return {}

# UI cannot grant income/rift XP or pick its own seed. Stable explicit ID is
# accepted for retry/automation; one namespace across both core receipt ledgers.
func execute(type: String, fields: Dictionary = {}, receipt: String = "") -> Dictionary:
	if not ready() or _busy or (type not in GEM_COMMANDS and type not in ECON_COMMANDS and type not in CUBE_COMMANDS):
		return {}
	if receipt.is_empty():
		_sequence += 1
		receipt = "workshop/%s/%d" % [_run_id, _sequence]
	if receipt in _shop.receipts or receipt in _economy.receipts:
		return {}
	var cmd := fields.duplicate(true)
	cmd.id = receipt
	cmd.type = type
	if type in ["fabricate","reforge","ascend","transmute"]:
		cmd.seed = randi()
	var next_shop: Dictionary
	var next_economy: Dictionary = _economy
	var next_cube: Dictionary = _cube
	var result: Dictionary
	if type in CUBE_COMMANDS:
		if not cube_ready(): return {}
		result = _resonance.transact(_cube_request(),cmd)
		if result.is_empty(): return {}
		next_shop = result.shop
		next_economy = result.economy
		next_cube = result.cube
	elif type in GEM_COMMANDS:
		result = _gems.transact(_shop, cmd)
		if result.is_empty(): return {}
		next_shop = result.state
	else:
		var equipped := _equipped_ids()
		result = _econ.economy_transact({"shop":_shop,"economy":_economy,"context":_context(),
			"equipped":equipped,"capacity":_inventory.capacity+equipped.size()}, cmd)
		if result.is_empty(): return {}
		next_shop = result.shop
		next_economy = result.economy
	next_shop = _gems.workshop(next_shop)
	if next_shop.is_empty(): return {}
	next_economy = _econ.verify_economy(next_economy, next_shop)
	if next_economy.is_empty() or not _validate_equipment(_inventory.equipment(),next_shop): return {}
	if cube_ready():
		next_cube = _resonance.verify(next_cube,next_shop,next_economy)
		if next_cube.is_empty(): return {}
	var originals: Array = next_shop.items.map(func(item): return item.original)
	_busy = true
	if not _inventory.apply_workshop_owned(originals, false):
		_busy = false
		return {}
	_shop = next_shop
	_economy = next_economy
	_cube = next_cube
	_inventory.changed.emit()
	changed.emit()
	_busy = false
	return {"receipt":receipt,"cost":result.get("cost",{}).duplicate(true),"gain":result.get("gain",{}).duplicate(true),"output":result.get("output",null)}

func inspect(item_id: String) -> Dictionary:
	if not ready(): return {}
	for item in _shop.items:
		if item.original.id == item_id:
			var result: Dictionary = _econ.materialize(item, _econ.history_for(_economy, item_id))
			if not result.is_empty() and cube_ready(): result.identity = identity(item.original)
			return result
	return {}

func preview(cls: String, state: Dictionary, conditions: Dictionary = {}, paragon: Dictionary = {}) -> Dictionary:
	return _preview_loadout(cls,state,_inventory.equipment(),conditions,paragon) if ready() else {}

# Read-only equipment comparison. Resolve the same verified wrappers, stars, gems,
# sets and cube as the live calculation. Never equip or transact for a preview.
func preview_replacement(item_id: String, cls: String, state: Dictionary, conditions: Dictionary = {}, paragon: Dictionary = {}) -> Dictionary:
	if not ready() or cls != _inventory.character_class or state.get("level") != _inventory.level: return {}
	var chosen := {}
	for item in _inventory.bag():
		if item.id == item_id:
			chosen = item
			break
	if chosen.is_empty(): return {}
	var equipment: Dictionary = _inventory.equipment()
	equipment[chosen.slot] = chosen
	if not _validate_equipment(equipment,_shop): return {}
	return _preview_loadout(cls,state,equipment,conditions,paragon)

func _preview_loadout(cls: String, state: Dictionary, equipment: Dictionary, conditions: Dictionary, paragon: Dictionary) -> Dictionary:
	if not ready(): return {}
	var wanted := {}
	for original in equipment.values(): wanted[original.id] = original
	var wrapped := {}
	var patches := {}
	for item in _shop.items:
		if not wanted.has(item.original.id): continue
		if wanted[item.original.id] != item.original: return {}
		wrapped[item.original.slot] = item
		var patch: Dictionary = _econ.contribution_patch(item, _econ.history_for(_economy, item.original.id))
		if patch.is_empty(): return {}
		patches[item.original.id] = patch
	if wrapped.size() != equipment.size(): return {}
	var resonance := {}
	var resonance_sources: Array = []
	var gem_conditions: Dictionary = conditions
	if cube_ready():
		resonance = _resonance.resolve(cls,state.level,wrapped.values(),_cube,conditions)
		if resonance.is_empty(): return {}
		resonance_sources = resonance.modifiers
		gem_conditions = Resonance.gem_flags(conditions)
	var result: Dictionary = _preview.evaluate(cls, state, wrapped, gem_conditions, patches, paragon,resonance_sources)
	if not result.is_empty() and cube_ready(): result.resonance = resonance
	if not result.is_empty():
		result.mode = "balance_workshop_preview"
	return result

func enchant_options(item_id: String) -> Array:
	var current := inspect(item_id)
	if current.is_empty(): return []
	var catalog: Script = load("res://loot/catalog.gd")
	var options: Array = catalog.get_script_constant_map().get("AFFIXES", {}).get(current.piece.slot, []).duplicate()
	for affix in current.piece.affixes:
		options.erase(affix.stat)
	return options

# Arena owns the encounter event and supplies its frozen context. No UI access
# through execute(); transaction IDs share the existing receipt namespace.
func credit_encounter(context: Dictionary, claim_id: String) -> Dictionary:
	if not ready() or _busy or claim_id.is_empty(): return {}
	if context.get("cls") != _inventory.character_class or context.get("playerLevel") != _inventory.level: return {}
	var receipt := "income/" + claim_id
	if receipt in _shop.receipts or receipt in _economy.receipts: return {}
	var result: Dictionary = _econ.economy_transact({"shop":_shop,"economy":_economy,"context":context,
		"equipped":_equipped_ids(),"capacity":_inventory.capacity+_equipped_ids().size()},
		{"id":receipt,"type":"income","claimId":claim_id})
	if result.is_empty() or (cube_ready() and _resonance.verify(_cube,result.shop,result.economy).is_empty()): return {}
	_shop = result.shop
	_economy = result.economy
	_busy = true
	changed.emit()
	_busy = false
	return result.gain.duplicate(true)

# On a fresh authority, the restored wrapper IDs must be exactly the inventory's
# owned IDs. Both ledgers and every gem/affix history are validated together.
func restore_state(input: Dictionary) -> bool:
	if not ready() or _busy or not _shop.receipts.is_empty() or not _economy.receipts.is_empty(): return false
	if not input.get("shop") is Dictionary or not input.get("economy") is Dictionary: return false
	var next_shop: Dictionary = _gems.workshop(input.shop)
	if next_shop.is_empty(): return false
	var next_economy: Dictionary = _econ.verify_economy(input.economy,next_shop)
	if next_economy.is_empty() or not _validate_equipment(_inventory.equipment(),next_shop): return false
	for id in next_shop.receipts:
		if id in next_economy.receipts: return false
	var expected := {}
	for item in _shop.items: expected[item.original.id] = item.original
	if next_shop.items.size() != expected.size(): return false
	for item in next_shop.items:
		if not expected.has(item.original.id) or expected[item.original.id] != item.original: return false
	var next_cube := _cube
	if input.has("cube"):
		if not cube_ready() or not input.cube is Dictionary: return false
		next_cube = _resonance.verify(input.cube,next_shop,next_economy)
		if next_cube.is_empty(): return false
	_shop = next_shop
	_economy = next_economy
	_cube = next_cube
	return true
