extends Node
## Owns only the projections of inventory.equipment(). Never writes to an item.
const Arsenal = preload("res://scripts/expeditions_c/arsenal.gd")
const Inventory = preload("res://scripts/items/inventory.gd")

var weapon_id := ""
var label := ""
var _inventory: Inventory
var _anchors := {}
var _embedded: Array[Node3D] = []
var _held: Array[Node3D] = []
var _rest: Array[float] = []
var _path := "-"
var _warrior := false
var _doll: Node3D
var _base := ""
var _first_pickup := true
var _bag_ids := {}
var _outside_menu: Callable
var _swing: Tween

func bind(hero, inventory: Inventory, outside_menu: Callable = Callable()) -> void:
	_inventory = inventory
	_outside_menu = outside_menu
	_first_pickup = not inventory.equipment().has("arma")
	_remember_bag()
	var model: Node3D = hero.visual.model
	if model != null:
		_prepare(model, hero.character_class)
	_inventory.changed.connect(_refresh)
	_refresh()

func _remember_bag() -> void:
	_bag_ids.clear()
	for item in _inventory.bag():
		_bag_ids[item.id] = true

# Campaign calls this only after a ground pickup. Expedition receipts are
# asynchronous so use a deferred call outside the workshop's transaction.
func first_pickup(item: Dictionary) -> bool:
	# Deferred auto-equip may run after loading another expedition. Never
	# mutate a retired inventory or access a detached anchor transform.
	if not is_inside_tree() or _inventory == null or is_queued_for_deletion():
		return false
	if not _first_pickup or _inventory.equipment().has("arma") or Arsenal.describe(item).is_empty():
		return false
	return _inventory.equip(item.id)

func _refresh() -> void:
	if not is_inside_tree() or _inventory == null or is_queued_for_deletion():
		return
	var equipment := _inventory.equipment()
	if _doll != null: _doll.call("wear",equipment.keys())
	var weapon: Dictionary = equipment.get("arma", {})
	if not weapon.is_empty():
		_first_pickup = false
	if _first_pickup and _outside_menu.is_valid():
		if _outside_menu.call():
			for item in _inventory.bag():
				if not _bag_ids.has(item.id) and not Arsenal.describe(item).is_empty():
					first_pickup.call_deferred(item)
		_remember_bag()
	var spec := Arsenal.describe(weapon)
	weapon_id = str(weapon.get("id", ""))
	label = str(spec.get("label", ""))
	var path := str(spec.get("path", ""))
	if path == _path or _anchors.is_empty():
		return
	_clear_models()
	_path = path
	if spec.is_empty():
		return
	var scene := Arsenal.scene(path)
	if scene == null:
		push_warning("Aspecto no disponible: " + path)
		return
	_base = spec.base
	for hand in spec.hands:
		if not _anchors.has(hand) or not is_instance_valid(_anchors[hand]) or not _anchors[hand].is_inside_tree():
			continue
		var model := scene.instantiate() as Node3D
		if model == null:
			continue
		var anchor: Node3D = _anchors[hand]
		anchor.add_child(model)
		_held.append(model)
		if _warrior:
			if _base == "mandoble":
				model.rotation.x = .93
			else:
				model.rotation = Vector3(.81, 0, 0)
				model.rotate_object_local(Vector3.UP, 1.07)
		else:
			model.scale = Vector3.ONE / anchor.global_basis.get_scale().abs()
			var tilt := -.64
			if _base == "arco":
				tilt = -.65
				model.scale *= .79
			elif _base in ["garras", "nudillos"]:
				tilt = -1.53
				model.scale *= .84
			elif _base in ["daga", "varita"]:
				tilt = -1.12
			# Convert the original +X rig to the town kit's +Z forward.
			if _doll != null: model.rotation.y = -PI*.5
			model.rotation.z = tilt
		_rest.append(model.rotation.z if _warrior else model.rotation.x)
		model.visible = true

func appearance() -> String:
	return _base

func _clear_models() -> void:
	if _swing != null:
		_swing.kill()
		_swing = null
	for old in _held:
		old.hide()
		old.queue_free()
	_held.clear()
	_rest.clear()
	_base = ""
	for original in _embedded:
		original.hide()

func _prepare(model: Node3D, cls: String) -> void:
	if model.has_node("HeroRig"):
		_doll = model
		for grip_name in ["handR","handL"]:
			_anchors[grip_name] = model.find_child(grip_name,true,false)
		return
	_warrior = cls == "guerrero"
	if _warrior:
		var socket := model.find_child("socket_hand_R", true, false) as Node3D
		if socket == null:
			var rigs := model.find_children("*", "Skeleton3D", true, false)
			if rigs.is_empty():
				return
			var rig := rigs[0] as Skeleton3D
			if rig.find_bone("hand_R") < 0:
				return
			var mount := BoneAttachment3D.new()
			rig.add_child(mount)
			mount.bone_name = "hand_R"
			socket = Node3D.new()
			mount.add_child(socket)
			# Rest matrix of socket_hand_R relative to the authored hand_R.
			socket.position = Vector3(.016514, .153733, -.017843)
			socket.quaternion = Quaternion(-.947799, .222359, .222359, .052817).normalized()
		_anchors.handR = socket
		var original := model.find_child("eq_weapon_mandoble", true, false) as Node3D
		if original != null:
			_embedded.append(original)
	else:
		for name_in_rig in ["handR", "handL"]:
			var hand := model.find_child(name_in_rig, true, false) as Node3D
			if hand == null:
				continue
			var grip := Node3D.new()
			hand.add_child(grip)
			grip.position = Vector3(.72, -.65, 0)
			_anchors[name_in_rig] = grip
			for child in hand.get_children():
				if child is Node3D and str(child.name).begins_with("weapon-"):
					_embedded.append(child)
		var key := cls.replace("í", "i")
		_ornament(model, "head", "diadema_" + key, Vector3(-.44, 4.66, 0))
		_ornament(model, "armR", "hombro_" + key, Vector3(0, 1.36, .45))
		_ornament(model, "armL", "hombro_" + key, Vector3(0, 1.36, -.45))
	_add_crest(model, cls)

func _ornament(model: Node3D, joint: String, key: String, point: Vector3) -> void:
	var anchor := model.find_child(joint, true, false) as Node3D
	if anchor == null:
		return
	var scene := Arsenal.scene(Arsenal.DIRECTORY + "insignias/" + key + ".glb")
	if scene == null:
		return
	var part := scene.instantiate() as Node3D
	anchor.add_child(part)
	part.position = point
	part.rotation.y = PI*.5
	part.scale = Vector3.ONE / anchor.global_basis.get_scale().abs()

func _add_crest(model: Node3D, cls: String) -> void:
	var parent := model.find_child("socket_chest" if _warrior else "torso", true, false) as Node3D
	if parent == null:
		return
	var asset := Arsenal.scene(Arsenal.DIRECTORY + "insignias/" + cls.replace("í","i") + ".glb")
	if asset == null:
		return
	var crest := asset.instantiate() as Node3D
	parent.add_child(crest)
	if _warrior:
		crest.position = Vector3(0, -.08, -.374)
	else:
		crest.position = Vector3(-4.25 if parent.find_child("capa", false, false) else -3.7, 5.7, 0)
		crest.rotation.y = -PI*.5
		crest.scale = Vector3.ONE / parent.global_basis.get_scale().abs()

# Additive local flourish. The main clip and its hit time remain authoritative.
func attack(duration: float) -> void:
	if _held.is_empty():
		return
	if _swing != null:
		_swing.kill()
	_swing = create_tween().set_parallel()
	var arc := .21 if _base in ["martillo", "hacha", "mandoble", "guadana"] else .11
	if _base == "arco":
		arc = .052
	for i in _held.size():
		var part := _held[i]
		var axis := NodePath("rotation:z" if _warrior else "rotation:x")
		var offset := arc if i == 0 else -arc
		var rest := _rest[i]
		part.set_indexed(axis, rest)
		_swing.tween_property(part, axis, rest-offset, duration*.23)
		_swing.tween_property(part, axis, rest+offset, duration*.23).from(rest-offset).set_delay(duration*.23)
		_swing.tween_property(part, axis, rest, duration*.54).from(rest+offset).set_delay(duration*.46)
