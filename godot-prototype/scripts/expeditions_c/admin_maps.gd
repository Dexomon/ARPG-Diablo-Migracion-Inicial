extends VBoxContainer
## Private to the temporary expedition. Never loads or saves a character.
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const SCENE := "res://scenes/admin_exploration.tscn"
var act := OptionButton.new()
var destination := OptionButton.new()
var level := SpinBox.new()
var difficulty := OptionButton.new()
var world_seed := SpinBox.new()
var _places := {}
var _hint: Label

func _ready() -> void:
	var row := HBoxContainer.new()
	add_child(row)
	for control in [act,destination]:
		row.add_child(control)
		control.size_flags_horizontal = SIZE_EXPAND_FILL
		control.custom_minimum_size.y = 42
	for hub in World.list_hubs():
		act.add_item("Acto %d · %s" % [hub.actIndex+1,hub.name],hub.actIndex)
		_places[hub.actIndex] = [hub]
	for region in World.list_regions(): _places[region.actIndex].append(region)
	act.item_selected.connect(_choose_act)
	destination.item_selected.connect(_minimum)
	var settings := HBoxContainer.new()
	add_child(settings)
	for control in [level,difficulty,world_seed]:
		settings.add_child(control)
		control.size_flags_horizontal = SIZE_EXPAND_FILL
		control.custom_minimum_size.y = 42
	level.prefix = "Nivel"
	level.min_value = 1
	level.max_value = 70
	level.value = 1
	for label in ["Normal","Difícil","Experto","Maestro"]: difficulty.add_item(label)
	world_seed.prefix = "Semilla"
	world_seed.max_value = 4294967295
	world_seed.value = 42
	var quick := HBoxContainer.new()
	add_child(quick)
	Style.button(quick,"Nivel 70 · abrir todos los mapas",func(): level.value = 70)
	Style.button(quick,"Otra semilla",func(): world_seed.value = randi())
	_hint = Style.label(self,"",Style.MUTED,15)
	_choose_act(0)

func _choose_act(index: int) -> void:
	destination.clear()
	for location in _places[act.get_item_id(index)]:
		var hub: bool = str(location.id).begins_with("hub/")
		destination.add_item(("Refugio · " if hub else "")+location.name)
		destination.set_item_metadata(destination.item_count-1,location.id)
	destination.select(0)
	_minimum(0)

func _minimum(index: int) -> void:
	var location: Dictionary = _places[act.get_selected_id()][index]
	var meta := Regions.get_region(location.get("entryZone",location.id))
	level.min_value = meta.minLevel
	_hint.text = "Mínimo de la zona: %d · El personaje y el botín de prueba se descartan al salir." % meta.minLevel

func request() -> Dictionary:
	level.apply()
	world_seed.apply()
	return {"zone":destination.get_selected_metadata(),"level":int(level.value),
		"difficulty":difficulty.selected,"seed":int(world_seed.value)}

static func raise_level(progression, target: int) -> bool:
	var before: Dictionary = progression.snapshot()
	if target <= before.level or target > 70: return false
	var delta_xp := -float(before.xp)
	for current in range(before.level,target):
		delta_xp += progression._required(current,0)
	if not is_finite(delta_xp) or delta_xp <= 0: return false
	var receipt := "admin/level/%d/%d" % [before.level,target]
	return not progression.grant(receipt,delta_xp).is_empty() and progression.snapshot().level == target
