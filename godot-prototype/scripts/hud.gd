extends CanvasLayer
const Classes = preload("res://scripts/character/class_catalog.gd")
const Skills = preload("res://scripts/abilities/catalog.gd")
const Style = preload("res://scripts/ui/hud_theme.gd")
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var xp_bar: ProgressBar
var progression_label: Label
var stats_label: Label
var quest_label: Label
var skill_bar: Label
var status: Label
var notice: Label
var label: Label
var expedition_label: Label
var _life: Label
var _resource_bar: ProgressBar
var _resource: Label
var _skills: Array[Label] = []
var _details: PanelContainer
var _pause: Label
var _root: Control

func _frame(parent: Control, preset: int, offsets: Vector4) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)
	panel.set_anchors_and_offsets_preset(preset)
	panel.offset_left = offsets.x
	panel.offset_top = offsets.y
	panel.offset_right = offsets.z
	panel.offset_bottom = offsets.w
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation",5)
	panel.add_child(stack)
	return stack

func _ready() -> void:
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = Style.theme()
	var identity := _frame(_root,Control.PRESET_TOP_LEFT,Vector4(16,16,258,96))
	label = Style.label("EDRAN",20,Style.BRONZE)
	identity.add_child(label)
	progression_label = Style.label("",14)
	identity.add_child(progression_label)
	status = Style.label("",14,Style.MUTED)
	identity.add_child(status)
	var objective := _frame(_root,Control.PRESET_TOP_RIGHT,Vector4(-350,16,-16,110))
	objective.add_child(Style.label("OBJETIVO",14,Style.BRONZE))
	quest_label = Style.label("",15)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective.add_child(quest_label)
	var action := _frame(_root,Control.PRESET_CENTER_BOTTOM,Vector4(-324,-150,324,-12))
	var bars := HBoxContainer.new()
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bars.add_theme_constant_override("separation",18)
	action.add_child(bars)
	var left := VBoxContainer.new()
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars.add_child(left)
	_life = Style.label("",15)
	left.add_child(_life)
	health_bar = Style.bar(Color("#ad464e"),Vector2(260,17))
	left.add_child(health_bar)
	stamina_bar = Style.bar(Color("#a49a59"),Vector2(260,7))
	left.add_child(stamina_bar)
	var right := VBoxContainer.new()
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars.add_child(right)
	_resource = Style.label("",15)
	right.add_child(_resource)
	_resource_bar = Style.bar(Color("#448cb0"),Vector2(260,17))
	right.add_child(_resource_bar)
	var slots := HBoxContainer.new()
	slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slots.add_theme_constant_override("separation",8)
	action.add_child(slots)
	for name in ["F  Ataque","1","2","Q  Poción"]:
		var tile := PanelContainer.new()
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.custom_minimum_size = Vector2(138,34)
		tile.add_theme_stylebox_override("panel",Style.frame(Style.INK,Color("#4b5660"),5))
		slots.add_child(tile)
		var chip := Style.label(name,13)
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tile.add_child(chip)
		_skills.append(chip)
	xp_bar = Style.bar(Color("#7fbc92"),Vector2(580,5))
	xp_bar.step = 0.01
	action.add_child(xp_bar)
	var shortcuts := Style.label("I Inventario · T Taller · C Cubo · N Personajes · M Expedición · H Refugio · Esc Pausa · F1 Detalles",12,Style.MUTED)
	shortcuts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action.add_child(shortcuts)
	notice = Style.label("",15,Style.BRONZE)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(notice)
	notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	notice.offset_left = -300
	notice.offset_right = 300
	notice.offset_top = -210
	notice.offset_bottom = -160
	_pause = Style.label("PAUSA · Escape para cerrar",20,Style.BRONZE)
	_pause.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_pause)
	_pause.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_pause.offset_left = -250
	_pause.offset_right = 250
	_pause.offset_top = 16
	_pause.hide()
	var detail_stack := _frame(_root,Control.PRESET_TOP_LEFT,Vector4(16,116,350,420))
	_details = detail_stack.get_parent()
	detail_stack.add_child(Style.label("DETALLES · F1 cerrar",18,Style.BRONZE))
	stats_label = Style.label("",13)
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_stack.add_child(stats_label)
	skill_bar = Style.label("",13,Style.MUTED)
	skill_bar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_stack.add_child(skill_bar)
	expedition_label = Style.label("",13,Style.MUTED)
	expedition_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_stack.add_child(expedition_label)
	_details.hide()

func toggle_details() -> void:
	_details.visible = not _details.visible

func set_paused(value: bool) -> void:
	_pause.visible = value
	if value: _details.hide()

func refresh(player, session, remaining: int, loot_mode: String = "demo", workshop_gold: int = -1, safe_zone: bool = false) -> void:
	label.text = Classes.definition(player.character_class).name if player.calibrated else "EDRAN · Entrenamiento"
	health_bar.max_value = player.health.maximum
	health_bar.value = player.health.current
	_life.text = "Vida %d / %d" % [player.health.current,player.health.maximum]
	stamina_bar.value = player.stamina
	var progress: Dictionary = player.progression.snapshot()
	xp_bar.max_value = maxf(1.0, progress.required)
	xp_bar.value = progress.xp
	var rank_text := "Nv. %d" % progress.level if progress.phase == "level" else "Nv. 70 · Paragon %d" % progress.paragonRank
	progression_label.text = "%s · %s" % [rank_text,"Balance" if player.calibrated else "entrenamiento"]
	status.text = "Oro %d · Enemigos %d" % [workshop_gold if workshop_gold >= 0 else session.gold,remaining]
	_resource.text = "Recurso %.0f" % player.abilities.resource
	_resource_bar.max_value = player.abilities.maximum
	_resource_bar.value = player.abilities.resource
	var first := Skills.get_skill(player.skill_ids[0])
	var second := Skills.get_skill(player.skill_ids[1])
	for i in range(2):
		var skill: Dictionary = [first,second][i]
		var left: float = player.abilities.remaining(skill.id)
		_skills[i+1].text = "%d  %s%s" % [i+1,skill.name," · %.1fs" % left if left > 0 else ""]
		_skills[i+1].modulate = Style.MUTED if left > 0 else Style.TEXT
	_skills[3].text = "Q  Poción · %d" % player.potions
	var stats: Dictionary = player.stat_preview.get("effective",{})
	if not stats.is_empty():
		var heading := "Balance equipado (combate activo)" if player.calibrated else ("Balance equipado (vista previa; no aplicada)" if loot_mode == "loot2" else "Balance · referencia no aplicada")
		stats_label.text = "%s\nFUE %d · DES %d · INT %d · VIT %d\nArmadura %.0f · Resistencia %.1f\nArma %.1f · APS %.2f\nDPS estimado %.1f · Crítico %.1f%%" % [heading,stats.str,stats.dex,stats.int,stats.vit,stats.armor,stats.resistance,stats.get("weapon",0.0),stats.attacksPerSecond,player.estimated_dps,stats.critChance*100.0]
		if player.stat_preview.has("resonance"):
			stats_label.text += "\nCubo · Poder %d/%d" % [player.stat_preview.resonance.spent,player.stat_preview.resonance.budget]
		if not player.last_combat_event.is_empty(): stats_label.text += "\nÚltimo evento: " + player.last_combat_event
	else:
		stats_label.text = "Estadísticas no disponibles"
	skill_bar.text = "XP %.0f / %.0f · Bajas %d\n1 %s · 2 %s" % [progress.xp,progress.required,session.kills,first.name,second.name]
	if not player.health.alive():
		notice.text = "Derrotado · R para volver a intentar"
	elif remaining == 0 and not safe_zone:
		notice.text = "Zona superada · R para repetir"

func set_quest(value: String) -> void:
	quest_label.text = value

func set_expedition(value: String) -> void:
	expedition_label.text = value
