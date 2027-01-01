extends CanvasLayer
signal menu_requested
signal return_requested
var touch_layout := false
var return_available := false
var return_button:Button
var menu_button:Button
const Classes = preload("res://scripts/character/class_catalog.gd")
const Skills = preload("res://scripts/abilities/catalog.gd")
const GroundLootLabel = preload("res://scripts/presentation_v2/loot_pickup_readability/ground_label.gd")
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Style = preload("res://scripts/ui/hud_theme.gd")
const FieldHUD = preload("res://scripts/expeditions_c/field_hud.gd")
var shared_combat_bar: FieldHUD
var _legacy_action: Control
var _shared_left := 0.0
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var xp_bar: ProgressBar
var progression_label: Label
var stats_label: Label
var quest_label: Label
var skill_bar: Label
var status: Label
var notice: Label
var _interaction_panel:PanelContainer
var _interaction_key:Label
var _interaction_text:Label
var _ground_loot:GroundLootLabel
var label: Label
var expedition_label: Label
var _life: Label
var _resource_bar: ProgressBar
var _resource: Label
var _skills: Array[Label] = []
const Symbols=preload("res://scripts/ui/skill_symbols.gd")
var _symbols=Symbols.new()
var _item_symbols=preload("res://scripts/ui/item_symbols.gd").new()
var _icons:Array[TextureRect]=[]
var _skill_status: Array[Label] = []
var _skill_cooldown: Array[ProgressBar] = []
var _slot_tiles:Array[PanelContainer]=[]
var _slot_row:HBoxContainer
var _expanded:=false
var _details: PanelContainer
var _pause: Label
var _root: Control
const RESOURCE_NAMES := FieldHUD.Readout.RESOURCE_NAMES
const RESOURCE_COLORS := FieldHUD.Readout.RESOURCE_COLORS
var _resource_cls := ""
var _target_panel: PanelContainer
var _target_name: Label
var _target_health: ProgressBar
var _target_detail: Label
const CastBar = preload("res://scripts/integration_c/campaign_cast_bar.gd")
var _cast_bar: CastBar
var _observer_position := Vector3.INF
const AffixBadges=preload("res://scripts/ui/target_affix_badges.gd")
var _target_affixes:AffixBadges
const GuardianStatus=preload("res://scripts/ui/guardian_status.gd")
var _guardian_status:GuardianStatus
const SKILL_HUD_INTERVAL:=0.10
var _skill_hud_left:=0.0
var _skill_hud_key:Array=[]
var _skill_hud_updates:=0
var _last_prompt:Dictionary={}
var _last_prompt_valid:=false
var _last_prompt_key:=""
const StreakView=preload("res://scripts/presentation_v2/kill_streak_view/streak_view.gd")
var _streak_panel:StreakView
var _streak_sequence:=0
var _streak_visit:=0
var _last_streak:Dictionary={}
var _last_streak_paused:=false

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
	var identity := _frame(_root,Control.PRESET_TOP_LEFT,Vector4(16,16,226,96))
	label = Style.label("EDRAN",20,Style.BRONZE)
	identity.add_child(label)
	progression_label = Style.label("",14)
	identity.add_child(progression_label)
	status = Style.label("",14,Style.MUTED)
	identity.add_child(status)
	menu_button=Button.new()
	menu_button.text="Menú · Esc"
	menu_button.custom_minimum_size.y=28
	menu_button.pressed.connect(func(): menu_requested.emit())
	identity.add_child(menu_button)
	return_button=Button.new()
	return_button.text="Refugio · H"
	return_button.custom_minimum_size.y=28
	return_button.tooltip_text="Regreso seguro: tres segundos sin moverte ni combatir"
	return_button.pressed.connect(func():return_requested.emit())
	identity.add_child(return_button)
	return_button.hide()
	var objective := _frame(_root,Control.PRESET_TOP_RIGHT,Vector4(-310,16,-16,98))
	var parchment := Jade.box(Color("#04110dd6"),Color("#bc995c"),10,0)
	parchment.border_width_right = 2
	(objective.get_parent() as PanelContainer).add_theme_stylebox_override("panel",parchment)
	var quest_title := Style.label("OBJETIVO",15,Jade.GOLD)
	quest_title.add_theme_font_override("font",Jade.DISPLAY)
	quest_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	objective.add_child(quest_title)
	quest_label = Style.label("",15,Jade.WHITE)
	quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	quest_label.add_theme_color_override("font_shadow_color",Color.BLACK)
	quest_label.add_theme_constant_override("shadow_offset_y",1)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_label.max_lines_visible=3
	quest_label.mouse_filter=Control.MOUSE_FILTER_PASS
	quest_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	objective.add_child(quest_label)
	var target_stack := _frame(_root,Control.PRESET_CENTER_TOP,Vector4(-165,14,165,99))
	_target_panel = target_stack.get_parent()
	_target_name = Style.label("",17,Style.BRONZE)
	_target_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	target_stack.add_child(_target_name)
	_target_health = Style.bar(Color("#ad464e"),Vector2(210,9))
	target_stack.add_child(_target_health)
	_target_detail = Style.label("",12,Style.MUTED)
	_target_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	target_stack.add_child(_target_detail)
	_cast_bar = CastBar.new()
	target_stack.add_child(_cast_bar)
	_target_affixes=AffixBadges.new()
	target_stack.add_child(_target_affixes)
	_guardian_status=GuardianStatus.new()
	target_stack.add_child(_guardian_status)
	_target_panel.hide()
	_streak_panel=StreakView.new()
	_root.add_child(_streak_panel)
	_streak_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_streak_panel.offset_left=-160
	_streak_panel.offset_right=160
	_streak_panel.offset_top=108
	_streak_panel.offset_bottom=190
	_streak_panel.set_sound_opt_in(false)
	_ignore_streak_mouse(_streak_panel)
	_target_panel.resized.connect(_fit_streak_below_target)
	get_viewport().size_changed.connect(_fit_target)
	_fit_target()
	var action := _frame(_root,Control.PRESET_CENTER_BOTTOM,Vector4(-325,-190,325,-12))
	_legacy_action=action.get_parent()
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
	_slot_row=slots
	slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slots.add_theme_constant_override("separation",4)
	action.add_child(slots)
	for name in ["F  Ataque","1","2","3","4","5","6","Q  Poción"]:
		var tile := PanelContainer.new()
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.custom_minimum_size = Vector2(74,34)
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_slot_tiles.append(tile)
		if _slot_tiles.size() in [4,5,6,7]: tile.hide()
		tile.add_theme_stylebox_override("panel",Style.frame(Style.INK,Color("#4b5660"),5))
		slots.add_child(tile)
		var chip := Style.label(name,13)
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var group := VBoxContainer.new()
		group.mouse_filter = Control.MOUSE_FILTER_IGNORE
		group.add_theme_constant_override("separation",2)
		tile.add_child(group)
		var glyph:=TextureRect.new()
		glyph.custom_minimum_size=Vector2(32,32)
		glyph.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		glyph.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glyph.mouse_filter=Control.MOUSE_FILTER_IGNORE
		group.add_child(glyph)
		_icons.append(glyph)
		group.add_child(chip)
		_skills.append(chip)
		var caption := Style.label("",11,Style.MUTED)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		group.add_child(caption)
		_skill_status.append(caption)
		var strip := Style.bar(Color("#c9aa75"),Vector2(0,4))
		strip.max_value=1
		strip.step=.001
		group.add_child(strip)
		_skill_cooldown.append(strip)
	xp_bar = Style.bar(Color("#7fbc92"),Vector2(580,5))
	xp_bar.step = 0.01
	action.add_child(xp_bar)
	notice = Style.label("",15,Style.BRONZE)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(notice)
	notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	notice.offset_left = -300
	notice.offset_right = 300
	notice.offset_top = -247
	notice.offset_bottom = -196
	var prompt_row := _frame(_root,Control.PRESET_CENTER_BOTTOM,Vector4(-290,-236,290,-196))
	_interaction_panel=prompt_row.get_parent()
	_interaction_panel.add_theme_stylebox_override("panel",Style.frame(Style.INK,Style.BRONZE,5))
	var prompt_line:=HBoxContainer.new()
	prompt_line.alignment=BoxContainer.ALIGNMENT_CENTER
	prompt_line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	prompt_row.add_child(prompt_line)
	var key_box:=PanelContainer.new()
	key_box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	key_box.add_theme_stylebox_override("panel",Style.frame(Style.PANEL,Style.BRONZE,6))
	prompt_line.add_child(key_box)
	_interaction_key=Style.label("E",17,Style.BRONZE)
	_interaction_key.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_interaction_key.custom_minimum_size.x=42
	key_box.add_child(_interaction_key)
	_interaction_text=Style.label("",16)
	_interaction_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_interaction_text.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	prompt_line.add_child(_interaction_text)
	_interaction_panel.hide()
	_ground_loot=GroundLootLabel.new()
	_ground_loot.add_theme_font_size_override("font_size",13)
	_ground_loot.add_theme_color_override("font_color",Style.BRONZE)
	_ground_loot.add_theme_color_override("font_outline_color",Color("#111619"))
	_ground_loot.add_theme_constant_override("outline_size",5)
	_ground_loot.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_ground_loot.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_root.add_child(_ground_loot)
	_ground_loot.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_ground_loot.offset_left=-300
	_ground_loot.offset_right=300
	_ground_loot.offset_top=-276
	_ground_loot.offset_bottom=-250
	_ground_loot.autowrap_mode=TextServer.AUTOWRAP_OFF
	_ground_loot.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_ground_loot.clear()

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

func enable_shared_combat_bar() -> void:
	if is_instance_valid(shared_combat_bar): return
	shared_combat_bar=FieldHUD.new()
	shared_combat_bar.combat_only=true
	_root.add_child(shared_combat_bar)
	_legacy_action.hide()

func set_return_available(available:bool,time:float)->void:
	return_available=available
	return_button.visible=available and not touch_layout
	if available:return_button.text="Cancelar regreso · %.1fs"%time if time>0 else "Refugio · H"

func toggle_details() -> void:
	_details.visible = not _details.visible

func set_paused(value: bool) -> void:
	_root.visible = not value
	_pause.hide()
	if value:
		_details.hide()
		set_interaction({})
		clear_ground_loot()

func set_ground_loot(readout:Dictionary)->void:
	if is_instance_valid(_ground_loot):_ground_loot.refresh_compact(readout)

func clear_ground_loot()->void:
	if is_instance_valid(_ground_loot):_ground_loot.clear()

func refresh(player, session, remaining: int, loot_mode: String = "demo", workshop_gold: int = -1, safe_zone: bool = false,delta:float=-1.0) -> void:
	_observer_position = player.global_position if player is Node3D and player.health.current>0 else Vector3.INF
	if is_instance_valid(shared_combat_bar):
		_shared_left-=maxf(0.0,delta)
		if _shared_left<=0.0 or delta<0.0:
			_shared_left=SKILL_HUD_INTERVAL
			shared_combat_bar.update_state(player,"","","","",maxf(0.0,delta))
	label.text = Classes.definition(player.character_class).name if player.calibrated else "EDRAN · Entrenamiento"
	health_bar.max_value = player.health.maximum
	health_bar.value = player.health.current
	_life.text = "Vida %d / %d" % [player.health.current,player.health.maximum]
	if player.skill_runtime!=null and player.skill_runtime.shield>0: _life.text+=" · Escudo %d"%player.skill_runtime.shield
	if player.skill_runtime!=null and player.skill_runtime.buff_time>0: _life.text+=" · Fervor %.1fs"%player.skill_runtime.buff_time
	if player.skill_runtime!=null and not player.skill_runtime._ultimate.is_empty(): _life.text+=" · Definitiva %.1fs"%player.skill_runtime._ultimate.left
	stamina_bar.value = player.stamina
	stamina_bar.tooltip_text = "Agotado · recuperá más del 35%" if player.sprint_exhausted else "Energía de movimiento"
	var progress: Dictionary = player.progression.snapshot()
	xp_bar.max_value = maxf(1.0, progress.required)
	xp_bar.value = progress.xp
	var rank_text := "Nv. %d" % progress.level if progress.phase == "level" else "Nv. 70 · Paragon %d" % progress.paragonRank
	progression_label.text = rank_text
	status.text = "Oro %d" % (workshop_gold if workshop_gold >= 0 else session.gold)
	_resource.text = "%s %.0f / %.0f" % [RESOURCE_NAMES.get(player.character_class,"Recurso"),player.abilities.resource,player.abilities.maximum]
	if _resource_cls != player.character_class:
		_resource_cls = player.character_class
		var color := Color(RESOURCE_COLORS.get(_resource_cls,"#448cb0"))
		_resource_bar.add_theme_stylebox_override("fill",Style.frame(color,color,0))
	_resource_bar.max_value = player.abilities.maximum
	_resource_bar.value = player.abilities.resource
	# Cosmetic skill availability is sampled at 10 Hz; life/resource/basic
	# cooldown remain per-frame and runtime.cast still checks the live quote.
	var skill_key:Array=[player.character_class,progress.level,player.skill_runtime!=null,player.active,player.inventory_open,player.attack_timer>0 or player.dodge_timer>0 or player.skill_timer>0]
	_skill_hud_left-=maxf(0.0,delta)
	var first:=Skills.get_skill(player.skill_ids[0])
	var second:=Skills.get_skill(player.skill_ids[1])
	if delta<0.0 or _skill_hud_left<=0.0 or skill_key!=_skill_hud_key:
		_skill_hud_key=skill_key
		_skill_hud_left=SKILL_HUD_INTERVAL
		_skill_hud_updates+=1
		if player.skill_runtime!=null:
			for i in range(3,7): _slot_tiles[i].show()
			for i in 6:
				var q:Dictionary=player.skill_runtime.inspection(i)
				var skill:Dictionary=q.effectSpec.get("skill",{})
				_skills[i+1].text=str(i+1)
				_icons[i+1].texture=_symbols.skill_icon(str(skill.get("id","")),str(skill.get("legacyParams",{}).get("mx",skill.get("type",""))))
				_slot_tiles[i+1].tooltip_text="%s\nCoste %d · Recarga %.1fs"%[skill.get("name","—"),q.cost,q.cooldownSeconds]
				_slot_tiles[i+1].mouse_filter=Control.MOUSE_FILTER_PASS
				var reason:String=q.reason
				var busy: bool=player.attack_timer>0 or player.dodge_timer>0 or player.skill_timer>0 or not player.active
				var ready: bool=q.allowed and not busy
				var caption:String=""
				match reason:
					"locked": caption="Nv %d"%skill.get("unlockLevel",1)
					"pending": caption="Pendiente"
					"resource": caption="Sin recurso"
					"cooldown": caption="%.1fs"%q.remaining
					"return": caption="Volver %.1fs"%q.beaconRemaining
					"channel": caption="Canal"
					_: caption="" if ready else "Espera"
				if q.get("charges",-1)>=0 and reason not in ["locked","pending","return","channel"]: caption=("%d/2"%q.charges)+( " · "+caption if not caption.is_empty() else "")
				_skill_status[i+1].text=caption
				_skills[i+1].modulate=Style.TEXT if ready else Style.MUTED
				_icons[i+1].modulate=Style.TEXT if ready else Style.MUTED
				_skill_status[i+1].add_theme_color_override("font_color",Color("#91c89c") if ready else Style.MUTED)
				_skill_cooldown[i+1].value=1.0-clampf(q.remaining/maxf(.001,q.cooldownSeconds),0,1) if reason not in ["locked","pending"] else 0
		else:
			for i in range(3,7): _slot_tiles[i].hide()
		for i in range(2 if player.skill_runtime==null else 0):
			var skill: Dictionary = [first,second][i]
			var quote: Dictionary = player.abilities.inspection(skill.id)
			var left: float = quote.get("remaining",0.0)
			var cost: float = quote.get("cost",skill.cost)
			var busy: bool = player.attack_timer > 0 or player.dodge_timer > 0 or player.skill_timer > 0
			var available: bool = quote.get("ready",false) and not busy and player.active and not player.inventory_open
			_skills[i+1].text = str(i+1)
			_icons[i+1].texture=_symbols.icon(str(skill.get("kind","")))
			_slot_tiles[i+1].tooltip_text=skill.name
			_skills[i+1].modulate = Style.TEXT if available else Style.MUTED
			_skill_status[i+1].text = "Recarga %.1fs" % left if left > 0 else ("Falta recurso · %.0f" % cost if player.abilities.resource < cost else ("Listo · %.0f" % cost if available else "En espera"))
			_skill_status[i+1].add_theme_color_override("font_color",Color("#91c89c") if available else Style.MUTED)
			_skill_cooldown[i+1].value = 1.0-clampf(left/maxf(.001,quote.get("cooldown",skill.cooldown)),0,1)
	_icons[0].texture=_symbols.icon("attack")
	_skills[0].text="F"
	var basic_range:float=float(Classes.definition(player.character_class).get("reach",0.0))
	_slot_tiles[0].tooltip_text=("Ataque básico · largo alcance (hasta %.0f m) · guía cercana de 10 m"%basic_range) if basic_range>=64.0 else "Ataque básico · alcance %.1f m"%basic_range
	_slot_tiles[0].mouse_filter=Control.MOUSE_FILTER_PASS
	_skill_status[0].text = "%.1fs" % player.cooldown if player.cooldown > 0 else ("Distancia" if basic_range>=64.0 else "%.1f m"%basic_range)
	_skill_cooldown[0].value = 1.0-clampf(player.cooldown/maxf(.001,player._attack_duration()),0,1)
	_icons[7].texture=_item_symbols.resource_icon("potion")
	if _icons[7].texture==null: _icons[7].texture=_symbols.icon("potion")
	_skills[7].text = "Q · Poción"
	_skill_status[7].text = "%ds" % ceili(player.potion_cooldown) if player.potion_cooldown>0 else ("Vida llena" if player.health.current==player.health.maximum else "Lista")
	_skill_cooldown[7].value = 1.0-clampf(player.potion_cooldown/player.POTION_RECHARGE_SECONDS,0.0,1.0)
	_slot_tiles[7].tooltip_text = "Poción reutilizable · cura 35% de vida máxima · recarga 30 s"
	var stats: Dictionary = player.stat_preview.get("effective",{})
	if not stats.is_empty():
		var heading := "Balance equipado (combate activo)" if player.calibrated else ("Balance equipado (vista previa; no aplicada)" if loot_mode == "loot2" else "Balance · referencia no aplicada")
		stats_label.text = "%s\nFUE %d · DES %d · INT %d · VIT %d\nArmadura %.0f · Resistencia %.1f\nArma %.1f · APS %.2f\nDPS estimado %.1f · Crítico %.1f%%" % [heading,stats.str,stats.dex,stats.int,stats.vit,stats.armor,stats.resistance,stats.get("weapon",0.0),stats.attacksPerSecond,player.estimated_dps,stats.critChance*100.0]
		if player.stat_preview.has("resonance"):
			stats_label.text += "\nCubo · Poder %d/%d" % [player.stat_preview.resonance.spent,player.stat_preview.resonance.budget]
		if not player.last_combat_event.is_empty(): stats_label.text += "\nÚltimo evento: " + player.last_combat_event
	else:
		stats_label.text = "Estadísticas no disponibles"
	skill_bar.text = "XP %.0f / %.0f · Bajas %d" % [progress.xp,progress.required,session.kills]
	if player.skill_runtime==null: skill_bar.text += "\n1 %s · 2 %s" % [first.name,second.name]
	else: skill_bar.text += "\n1–6 · Grimorio (K)"
	if not player.health.alive():
		notice.text = "Has caído · Elegí dónde revivir"
	elif remaining == 0 and not safe_zone:
		notice.text = "Zona superada · R para repetir"

# A prompt describes a current contact, never grants interaction permission.
func set_interaction(info: Dictionary) -> void:
	var has_prompt := not info.is_empty()
	_interaction_panel.visible=has_prompt
	notice.visible=not has_prompt
	if not has_prompt:
		_last_prompt_valid=false
		return
	var enabled: bool=info.get("available",false)
	var key_name:="E"
	if InputMap.has_action("interact"):
		for event in InputMap.action_get_events("interact"):
			if event is InputEventKey:
				key_name=OS.get_keycode_string(event.physical_keycode if event.physical_keycode!=0 else event.keycode)
				break
	if _last_prompt_valid and _last_prompt==info and _last_prompt_key==key_name:return
	_last_prompt=info.duplicate(true)
	_last_prompt_key=key_name
	_last_prompt_valid=true
	_interaction_key.text=key_name if enabled else "—"
	_interaction_text.text=str(info.get("text",""))
	_interaction_text.tooltip_text=_interaction_text.text
	_interaction_text.add_theme_color_override("font_color",Style.TEXT if enabled else Color("#e39a90"))

func set_quest(value: String, guidance: String = "") -> void:
	if touch_layout:
		value = value.replace("J diario","Tocá para ver diario")
		if guidance.begins_with("E · Hablar"):
			guidance = "Usar · Hablar o activar piedra. Viajar · Mapa. Camino · Salir."
		elif guidance.begins_with("E "):
			guidance = "Usar "+guidance.substr(2)
		guidance = guidance.replace("Tab:","Tocá el minimapa y").replace("J abre el diario.","Tocá el objetivo para abrir el diario.").replace("E recoge","Usar recoge")
	var caption := value if guidance.is_empty() else value + "\n" + guidance
	if quest_label.text != caption: quest_label.text = caption
	if quest_label.tooltip_text != caption: quest_label.tooltip_text = caption

func set_expedition(value: String) -> void:
	if expedition_label.text!=value:expedition_label.text = value

func show_target(info: Dictionary) -> void:
	_cast_bar.set_snapshot(info,_observer_position)
	_target_panel.visible = not info.is_empty()
	if info.is_empty():
		_target_affixes.set_ids([])
		_guardian_status.set_snapshot({})
		_fit_streak_below_target()
		return
	_target_affixes.set_ids(info.get("affixIds",[]))
	_guardian_status.set_snapshot(info)
	_fit_streak_below_target()
	_target_name.text = "%s%s · %s%s" % [info.name," · Nv %d" % info.level if info.level > 0 else "",info.archetype.capitalize()," · Fase %d"%int(info.phase) if int(info.get("phase",0))>0 else ""]
	_target_name.tooltip_text=_target_name.text+(" · "+str(info.affixes) if not str(info.get("affixes","")).is_empty() else "")
	_target_health.max_value = info.maxHp
	_target_health.value = info.hp
	_target_detail.text = "%d / %d%s%s%s" % [info.hp,info.maxHp," · Escudo %d"%int(info.get("shield",0)) if int(info.get("shield",0))>0 else ""," · Aura" if info.get("aura",false) else (" · Líder" if info.get("leader",false) else "")," · ¡Aviso!" if info.windup and not _cast_bar.visible else ""]
	if float(info.get("elementalFraction",0.0))>0.0:
		_target_detail.text+=" · "+str(info.get("damageType",""))
	_target_detail.add_theme_color_override("font_color",Color("#efae79") if info.windup else Style.MUTED)

func _fit_target() -> void:
	var half := clampf(get_viewport().get_visible_rect().size.x*.5-355,115,165)
	_target_panel.offset_left = -half
	_target_panel.offset_right = half
	_fit_streak_below_target()

func _fit_streak_below_target()->void:
	if not is_instance_valid(_streak_panel) or not is_instance_valid(_target_panel):return
	var top:=108.0
	if _target_panel.visible:top=maxf(top,_target_panel.position.y+_target_panel.size.y+8.0)
	_streak_panel.offset_top=top
	_streak_panel.offset_bottom=top+82.0

func _ignore_streak_mouse(node:Node)->void:
	if node is Control:node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():_ignore_streak_mouse(child)

func clear_streak()->void:
	_streak_visit+=1
	_streak_sequence=0
	_last_streak.clear()
	_last_streak_paused=false
	if is_instance_valid(_streak_panel):_streak_panel.clear()

func set_streak(state:Dictionary)->void:
	if not is_instance_valid(_streak_panel):return
	var is_paused:=get_tree().paused
	if is_paused!=_last_streak_paused:
		_streak_panel.set_paused(is_paused)
		_last_streak_paused=is_paused
	if state==_last_streak:return
	var dto:=state.duplicate()
	dto["confirmed"]=true
	dto["visitId"]="hud/%d"%_streak_visit
	dto["sequence"]=_streak_sequence
	if _streak_panel.consume(dto):
		_last_streak=state.duplicate()
		_streak_sequence+=1
