extends CanvasLayer
## One modal host per expedition. All children use the active V2 character.
const GemPanel = preload("res://scripts/loot_progression_v2/gem_panel.gd")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
const Player = preload("res://scripts/player.gd")

const InventoryPanel = preload("res://scripts/items/inventory_panel.gd")
const Artisan = preload("res://scripts/ui/artisan_panel.gd")
const Jeweler = preload("res://scripts/ui/socket_panel.gd")
const Advanced = preload("res://scripts/workshop/workshop_panel.gd")

const Merchant = preload("res://scripts/ui/merchant_panel.gd")
const Stash = preload("res://scripts/ui/stash_panel.gd")
const Cube = preload("res://scripts/workshop/cube_panel.gd")

const ParagonPanel = preload("res://scripts/loot_progression_v2/paragon_panel.gd")
const Inspector = preload("res://scripts/loot_progression_v2/inspector.gd")
var _inspector: Inspector
var _paragon_button: Button
var _shortcuts := {}
var _posts := {}
var _trade_owner := ""
signal unavailable
var backpack: InventoryPanel
var at_hub: Callable
var _jeweler: Jeweler
var _smith: Artisan
var _advanced: Advanced
var rewards: Rewards
var player: Player
var can_open: Callable
var buttons: GridContainer
var _shade: ColorRect
var _active: CanvasLayer
var _origin: Button

func _ready() -> void:
	layer = 4
	_shade = ColorRect.new()
	_shade.color = Color(0.02, 0.04, 0.06, 0.76)
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.hide()
	var gems := GemPanel.new()
	gems.rewards = rewards
	_register(gems)
	_advanced = Advanced.new()
	_jeweler = Jeweler.new()
	_jeweler.open_inventory = _return_to_inventory
	_jeweler.open_legacy = _open_advanced
	var smith := Artisan.new()
	_smith = smith
	smith.open_gems = _show.bind(_jeweler)
	smith.open_workshop = _open_affixes
	for service in [_advanced, _jeweler, smith]:
		service.inventory = rewards.inventory
		service.authority = rewards.workshop
		_register(service)
	_posts["herrero-equipment"] = _action("Herrero", smith)
	_posts["joyero-gems"] = _action("Joyero · T", _jeweler, "workshop")
	_action("XP de gemas", gems)
	if rewards.workshop.cube_ready():
		var cube := Cube.new()
		cube.inventory = rewards.inventory
		cube.authority = rewards.workshop
		cube.progression = rewards.progression_authority()
		cube.stat_provider = rewards.preview
		_register(cube)
		var button := _action("Cubo · C", cube, "cube")
		_posts["cube"] = button
		button.tooltip_text = "Poderes y conjuntos. Las recetas requieren nivel 70 y Maestro."

	var allocation := ParagonPanel.new()
	allocation.paragon = rewards.paragon
	allocation.progression = rewards.progression_authority()
	_register(allocation)
	_paragon_button = _action("Paragon · P", allocation, "paragon")
	rewards.paragon.changed.connect(_point_count)
	allocation.progression.changed.connect(func(_result): _point_count())
	_point_count()
	_inspector = Inspector.new()
	_inspector.rewards = rewards
	_register(_inspector)
	_action("Comparar", _inspector)

# Explicit opt-in by Expediciones. Keep the original QA setup unchanged.
func enable_trade() -> bool:
	if not is_node_ready() or not _trade_owner.is_empty() or opened():
		return false
	var owner := rewards.workshop_owner()
	if owner.is_empty():
		return false
	var stash := Stash.new()
	stash.authority = rewards.workshop
	stash.inventory = rewards.inventory
	if not rewards.workshop.bind_stash_access(owner,_trade_allowed.bind(stash)):
		stash.free()
		return false
	_trade_owner = owner
	var merchant := Merchant.new()
	merchant.authority = rewards.workshop
	merchant.character_id = owner
	merchant.allowed = _trade_allowed.bind(merchant)
	merchant.compare_provider = rewards.compare_offer
	_register(merchant)
	_smith.open_trade = func(role: String):
		if role == "herrero" and _active == _smith and at_hub.call():
			merchant.vendor = role
			_show(merchant)
	_register(stash)
	_posts["mercader-shop"] = _action("Mercader",merchant)
	_posts["stash"] = _action("Alijo",stash)
	return true

func _trade_allowed(screen: CanvasLayer) -> bool:
	# can_open includes !inventory_open. Once the panel owns input, validate
	# the active host and live character instead, including on confirmation.
	return is_inside_tree() and _active == screen and not _trade_owner.is_empty() \
		and is_instance_valid(player) and player.inventory_open and at_hub.is_valid() \
		and at_hub.call() and _trade_owner == rewards.workshop_owner()

func station_ids() -> Array:
	return _posts.keys()

func open_station(id: String) -> bool:
	var button := _posts.get(id) as Button
	if not is_instance_valid(button) or button.disabled or opened() or not at_hub.call():
		return false
	button.pressed.emit()
	return opened()

func inspect_piece(id: String) -> void:
	if opened() or not backpack.panel.visible:
		return
	if not at_hub.call():
		backpack.message.text = "El detalle de fuentes y conjuntos está disponible en el refugio."
		return
	for item in rewards.inventory.bag():
		if item.id == id:
			_inspector.preferred = id
			backpack.panel.hide()
			_show(_inspector)
			return
	backpack.refresh()
	backpack.message.text = "La pieza ya no está en la mochila."

func _point_count() -> void:
	var available := rewards.paragon.available()
	_paragon_button.text = "Paragon · P" if available == 0 else "Paragon · P (%d)" % available
	_paragon_button.tooltip_text = "Puntos libres: %d. Se desbloquean a nivel 70." % available

# Reuse the configured input actions. Typing in a search or the seed field
# must never open a service or dismiss a transaction.
func shortcut() -> bool:
	if get_viewport().gui_get_focus_owner() is LineEdit:
		return false
	for action in _shortcuts:
		if not Input.is_action_just_pressed(action):
			continue
		var entry: Dictionary = _shortcuts[action]
		if opened():
			if _active == entry.screen:
				close()
			return true
		if not at_hub.call():
			return false
		_enter(entry.screen, entry.button)
		return opened()
	return false

func _open_advanced() -> void:
	_show(_advanced)

func _open_affixes() -> void:
	_show(_advanced)
	_advanced.show_affixes()

func _return_to_inventory() -> void:
	if _active != _jeweler:
		return
	close()
	backpack.toggle()
	player.inventory_open = true
	backpack.panel.focus_mode = Control.FOCUS_ALL
	backpack.panel.grab_focus()

func open_loose_gem(id: String) -> void:
	if opened() or not backpack.panel.visible:
		return
	if not at_hub.call():
		backpack.message.text = "Volvé al refugio para visitar al joyero."
		return
	for gem in rewards.workshop.snapshot().shop.loose:
		if gem.id == id:
			backpack.panel.hide()
			_show(_jeweler)
			_jeweler.focus_gem(id)
			return
	backpack.refresh()
	backpack.message.text = "La gema ya no está suelta."

func _register(screen) -> void:
	add_child(screen)
	screen.panel.visibility_changed.connect(_visibility_changed.bind(screen))

func _action(caption: String, screen: CanvasLayer, action: String = "") -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 40
	button.pressed.connect(_enter.bind(screen, button))
	buttons.add_child(button)
	if not action.is_empty():
		_shortcuts[action] = {"screen":screen, "button":button}
	return button

func _enter(screen: CanvasLayer, button: Button) -> void:
	if opened() or not can_open.call():
		return
	_origin = button
	if screen is Merchant: screen.vendor = "mercader"
	_show(screen)

func _show(screen) -> void:
	if screen == _active:
		return
	# Set the new owner before hiding the previous panel. A handoff must
	# not unlock movement or settle pending loot midway through a quote.
	var previous := _active
	_active = screen
	if is_instance_valid(previous):
		previous.get("panel").hide()
	buttons.get_parent().hide()
	player.inventory_open = true
	player.block_menu_click = true
	_shade.show()
	screen.toggle()
	if not screen.panel.visible:
		# An unavailable quote must not leave an invisible input lock.
		if _active == screen:
			_release(false)
		unavailable.emit()
		return
	screen.panel.grab_focus()

func _visibility_changed(screen) -> void:
	if screen != _active or screen.panel.visible or not is_inside_tree():
		return
	_release(true)

func _release(retry: bool) -> void:
	_active = null
	buttons.get_parent().show()
	_shade.hide()
	player.inventory_open = false
	player.block_menu_click = true
	if is_instance_valid(_origin) and _origin.is_visible_in_tree():
		_origin.grab_focus()
	_origin = null
	if retry:
		rewards.retry_pending()

func opened() -> bool:
	return is_instance_valid(_active)

func close() -> void:
	if opened():
		_active.get("panel").hide()

func detach() -> void:
	_trade_owner = ""
	_posts.clear()
	_shortcuts.clear()
	_active = null
	buttons.get_parent().show()
	backpack.open_gem = Callable()
	backpack.inspect_selected = Callable()
	for button in buttons.get_children():
		buttons.remove_child(button)
		button.queue_free()
