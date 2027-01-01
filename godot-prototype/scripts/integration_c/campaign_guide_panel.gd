extends VBoxContainer
## Only an open card reads the population. It never calls the journal action sink.
const Guide = preload("res://scripts/integration_c/campaign_field_guide.gd")
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
var _objective: Dictionary
var _source: Callable
var _origin := "town"
var _destinations: Array[String] = []
var _entries: Array[Dictionary] = []
var _toggle := Button.new()
var _details := VBoxContainer.new()
var _areas := OptionButton.new()
var _route := Label.new()
var _encounter := Label.new()
var _species := OptionButton.new()
var _advice := Label.new()

func setup(obj: Dictionary, source: Callable) -> void:
	name = "FieldGuide"
	_objective = obj.duplicate(true)
	_source = source
	_toggle.text = "Consultar ruta y amenazas" if obj.kind=="defeat" else "Consultar ruta"
	_toggle.toggle_mode = true
	_toggle.custom_minimum_size.y = 38
	Obsidian.tab(_toggle)
	add_child(_toggle)
	_toggle.toggled.connect(_show_details)
	add_child(_details)
	_details.hide()
	_details.add_theme_constant_override("separation",8)
	for child in [_areas,_route,_encounter,_species,_advice]:
		_details.add_child(child)
	for label: Label in [_route,_encounter,_advice]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size",16)
		label.add_theme_constant_override("line_spacing",3)
	_route.add_theme_color_override("font_color",Obsidian.JADE)
	_encounter.add_theme_color_override("font_color",Obsidian.GOLD)
	for picker: OptionButton in [_areas,_species]:
		picker.fit_to_longest_item = false
		picker.clip_text = true
		picker.custom_minimum_size.y = 38
	_areas.tooltip_text = "Elegí una zona posible para este objetivo"
	_species.tooltip_text = "Elegí un enemigo para ver cómo responde al combate"
	_areas.item_selected.connect(_select_area)
	_species.item_selected.connect(_select_enemy)

func reading_state() -> Dictionary:
	if not is_visible_in_tree() or not _toggle.button_pressed: return {}
	return {"id":_objective.id, "area":_areas.selected, "enemy":_species.selected,
		"focus":[_toggle,_areas,_species].find(get_viewport().gui_get_focus_owner())}

func resume_reading(state: Dictionary) -> bool:
	if not is_visible_in_tree() or state.get("id","")!=_objective.id: return false
	_toggle.button_pressed = true
	var area: int = state.area
	if area>=0 and area<_destinations.size() and area!=_areas.selected:
		_areas.select(area)
		_select_area(area)
	var enemy: int = state.enemy
	if enemy>=0 and enemy<_entries.size():
		_species.select(enemy)
		_select_enemy(enemy)
	if state.focus>=0:
		var control: Control = [_toggle,_areas,_species][state.focus]
		if control.is_visible_in_tree(): control.grab_focus()
	return true

func _show_details(open: bool) -> void:
	_details.visible = open
	if not open: return
	_origin = "town"
	var host: Object = _source.get_object() if _source.is_valid() else null
	if is_instance_valid(host) and host.has_method("campaign_guide_origin"):
		var origin: String = host.call("campaign_guide_origin")
		if not Guide.World.get_zone(origin).is_empty(): _origin = origin
	elif is_instance_valid(host) and host.has_method("region_population_snapshot"):
		var data: Variant = host.call("region_population_snapshot")
		if data is Dictionary and data.get("zoneId") is String and not Guide.Regions.get_region(data.zoneId).is_empty():
			_origin = data.zoneId
	_destinations = Guide.destinations(_objective)
	_areas.clear()
	for id in _destinations: _areas.add_item(Guide.World.display_name(id))
	_areas.visible = _destinations.size()>1
	if _destinations.is_empty():
		_details.hide()
		return
	var initial := maxi(0,_destinations.find(_origin))
	_areas.select(initial)
	_select_area(initial)

func _select_area(index: int) -> void:
	if index<0 or index>=_destinations.size(): return
	var zone := _destinations[index]
	_route.text = "Ruta desde el Refugio\n" if _origin=="town" else "Ruta desde tu región\n"
	if Guide.World.get_zone(_origin).get("kind","")=="interior": _route.text = "Ruta desde este edificio\n"
	_route.text += Guide.directions(_origin,zone)
	_entries = Guide.candidates(zone,_objective)
	_species.clear()
	for entry in _entries: _species.add_item(entry.name)
	_encounter.visible = not _entries.is_empty()
	_advice.visible = _encounter.visible
	_species.visible = _entries.size()>1
	if _entries.is_empty(): return
	_encounter.text = _entries[0].name if _entries.size()==1 else "Posibles enemigos · dependen de la zona y la partida"
	_species.select(0)
	_select_enemy(0)

func _select_enemy(index: int) -> void:
	if index<0 or index>=_entries.size(): return
	_advice.text = Guide.counter(_entries[index],_objective.targetId in Guide.Campaign.BOSSES)
