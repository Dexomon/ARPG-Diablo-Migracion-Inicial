extends CanvasLayer
## One modal host per expedition. All children use the active V2 character.
const GemPanel = preload("res://scripts/loot_progression_v2/gem_panel.gd")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
const Player = preload("res://scripts/player.gd")

var rewards: Rewards
var player: Player
var can_open: Callable
var buttons: HBoxContainer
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
	_action("XP de gemas", gems)

func _register(screen) -> void:
	add_child(screen)
	screen.panel.visibility_changed.connect(_visibility_changed.bind(screen))

func _action(caption: String, screen: CanvasLayer) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 40
	button.pressed.connect(_enter.bind(screen, button))
	buttons.add_child(button)

func _enter(screen: CanvasLayer, button: Button) -> void:
	if opened() or not can_open.call():
		return
	_origin = button
	_show(screen)

func _show(screen) -> void:
	_active = screen
	player.inventory_open = true
	player.block_menu_click = true
	_shade.show()
	screen.toggle()

func _visibility_changed(screen) -> void:
	if screen != _active or screen.panel.visible or not is_inside_tree():
		return
	_active = null
	_shade.hide()
	player.inventory_open = false
	player.block_menu_click = true
	if is_instance_valid(_origin) and _origin.is_visible_in_tree():
		_origin.grab_focus()
	_origin = null
	rewards.retry_pending()

func opened() -> bool:
	return is_instance_valid(_active)

func close() -> void:
	if opened():
		_active.get("panel").hide()

func detach() -> void:
	_active = null
	for button in buttons.get_children():
		buttons.remove_child(button)
		button.queue_free()
