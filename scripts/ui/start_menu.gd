extends Control
const GraphicsPanel = preload("res://scripts/ui/graphics_panel.gd")
const Router = preload("res://scripts/ui/title_router.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Summary = preload("res://scripts/ui/profile_summary.gd")
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Symbols = preload("res://scripts/ui/skill_symbols.gd")
const SkillCatalog = preload("res://scripts/skill_core/skill_catalog.gd")
const STORE = preload("res://scripts/character/profile_store.gd")
const ADMIN_SCENE := "res://scenes/admin_training.tscn"
const PLAY_SCENE := "res://scenes/refuge_start.tscn"
const ExpeditionAvailability = preload("res://scripts/integration/expedition_availability.gd")
const WORLD_V2_SCENE := "res://tools/world_v2/combat_preview.tscn"
const CLASS_SETTING := "edran/session_class"
const DIFFICULTIES := ["Normal","Difícil","Experto","Maestro"]
var profile_root: String = STORE.new().directory
var settings_path := Settings.PATH
var summaries: Dictionary
var _legacy_mode := false
var selected := Classes.DEFAULT
var settings: Dictionary
var _cards: Dictionary = {}
var _hero: Label
var _symbols = Symbols.new()
var _hero_icon: TextureRect
var _role: Label
var _samples_heading: Label
var _skill_samples: HBoxContainer
var _sample_names: Array[Label] = []
var _sample_icons: Array[TextureRect] = []
const ROLES := {"guerrero":"Cuerpo a cuerpo · fuerza","cazador":"Distancia · destreza","arcanista":"Magia · inteligencia","paladín":"Defensa · fuerza","asesino":"Cuerpo a cuerpo · destreza","nigromante":"Magia umbría · inteligencia","monje":"Cuerpo a cuerpo · destreza"}
var _description: Label
var _checkpoint: Label
var _launch: Button
var _tabs: TabContainer
var _status: Label
var _volume: HSlider
var _fullscreen: CheckButton
var _apply_settings: Button
var _launching := false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var from_game: bool = ProjectSettings.get_setting("edran/title_from_game",false)
	ProjectSettings.set_setting("edran/title_from_game",false)
	if not from_game and ("--demo" in args or "--training" in args or "--direct" in args):
		get_tree().call_deferred("change_scene_to_file",ADMIN_SCENE if "--training" in args else PLAY_SCENE)
		return
	if "--legacy-title" not in args:
		var router = Router.new()
		router.profile_root=profile_root
		router.settings_path=settings_path
		router.name="TitleRouter"
		add_child(router)
		return
	theme = Style.theme()
	settings = Settings.read(settings_path)
	Settings.apply(settings)
	Settings.restore_display(get_tree(),settings_path,false)
	_legacy_mode = "--demo" in args or "--training" in args
	summaries = Summary.inspect(profile_root,"--no-save" not in args and not _legacy_mode,not _legacy_mode and (ProjectSettings.get_setting("edran/calibrated_combat",false) or "--calibrated" in args))
	var remembered: Variant = ProjectSettings.get_setting(CLASS_SETTING,Classes.DEFAULT)
	if Classes.valid(remembered): selected = remembered
	if not from_game and summaries[selected].status != "saved":
		for cls in Classes.IDS:
			if summaries[cls].status == "saved":
				selected = cls
				break
	if _legacy_mode: selected = Classes.DEFAULT
	var background := ColorRect.new()
	background.color = Color("#11161b")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margins := MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margins.add_theme_constant_override("margin_"+side,16)
	var frame := VBoxContainer.new()
	margins.add_child(frame)
	var header := HBoxContainer.new()
	frame.add_child(header)
	var logo := VBoxContainer.new()
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(logo)
	var brand := HBoxContainer.new()
	logo.add_child(brand)
	var emblem := TextureRect.new()
	var image := Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="56" height="56" viewBox="0 0 56 56"><path d="M28 3L50 14V33L28 53L6 33V14Z" fill="#25313a" stroke="#c9aa75" stroke-width="2"/><path d="M15 35V23Q28 9 41 23V35L28 45Z" fill="#111820" stroke="#c9aa75" stroke-width="2"/><path d="M23 35V26L28 21L33 26V35M12 15L28 7L44 15" fill="none" stroke="#c9aa75" stroke-width="2"/></svg>')
	emblem.texture = ImageTexture.create_from_image(image)
	emblem.custom_minimum_size = Vector2(44,44)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand.add_child(emblem)
	var brand_name:=Style.label(brand,"E D R A N",Style.ACCENT,30)
	brand_name.autowrap_mode=TextServer.AUTOWRAP_OFF
	brand_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var edition:=Style.label(logo,"CRÓNICAS DEL REFUGIO  ·  PREALFA",Style.MUTED,13)
	edition.autowrap_mode=TextServer.AUTOWRAP_OFF
	var exit := Style.button(header,"Salir",_quit)
	exit.size_flags_horizontal = Control.SIZE_SHRINK_END
	exit.custom_minimum_size = Vector2(120,44)
	exit.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	frame.add_child(HSeparator.new())
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(_tabs)
	var play := _page("Personajes")
	Style.label(play,"Elegí a tu aventurero",Style.ACCENT,20)

	var columns := HBoxContainer.new()
	play.add_child(columns)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("v_separation",6)
	left.add_child(grid)
	for cls in Classes.IDS:
		var info := Classes.definition(cls)
		var card := Style.button(grid,"",func(): _select(cls))
		card.toggle_mode = true
		card.add_theme_font_size_override("font_size",15)
		for state in ["normal","hover","pressed","disabled","focus"]:
			var compact:StyleBox=card.get_theme_stylebox(state).duplicate()
			compact.content_margin_top=6
			compact.content_margin_bottom=6
			card.add_theme_stylebox_override(state,compact)
		card.custom_minimum_size = Vector2(190,56)
		card.icon = _symbols.class_icon(cls)
		card.add_theme_constant_override("icon_max_width",38)
		card.alignment=HORIZONTAL_ALIGNMENT_LEFT
		card.expand_icon=true
		card.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		card.clip_text=true
		card.add_theme_color_override("font_color",Color(info.color).lightened(.16))
		_cards[cls] = card
	var detail_frame:=PanelContainer.new()
	detail_frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail_frame.add_theme_stylebox_override("panel",Style.box(Style.CARD,Style.BORDER,10))
	columns.add_child(detail_frame)
	var detail:=VBoxContainer.new()
	detail.add_theme_constant_override("separation",5)
	detail_frame.add_child(detail)
	detail.custom_minimum_size.x = 315
	var identity := HBoxContainer.new()
	detail.add_child(identity)
	_hero_icon=TextureRect.new()
	_hero_icon.custom_minimum_size=Vector2(54,54)
	_hero_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_hero_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	identity.add_child(_hero_icon)
	var names:=VBoxContainer.new()
	names.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	names.add_theme_constant_override("separation",2)
	identity.add_child(names)
	_hero = Style.label(names,"",Style.ACCENT,24)
	_hero.autowrap_mode=TextServer.AUTOWRAP_OFF
	_role = Style.label(names,"",Style.MUTED,14)
	_description = Style.label(detail,"",Style.INK,15)
	_checkpoint = Style.label(detail,"",Style.MUTED)
	_samples_heading=Style.label(detail,"HABILIDADES · PRIMEROS NIVELES",Style.ACCENT,14)
	_skill_samples=HBoxContainer.new()
	detail.add_child(_skill_samples)
	for i in 2:
		var sample:=VBoxContainer.new()
		sample.add_theme_constant_override("separation",2)
		sample.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_skill_samples.add_child(sample)
		var glyph:=TextureRect.new()
		glyph.custom_minimum_size=Vector2(34,34)
		glyph.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		glyph.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sample.add_child(glyph)
		_sample_icons.append(glyph)
		var ability:=Style.label(sample,"",Style.INK,14)
		ability.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		_sample_names.append(ability)
	_launch = Style.button(detail,"Entrar al Refugio",func(): launch())
	_launch.custom_minimum_size.y = 44
	_status = Style.label(detail,"",Style.MUTED,14)
	_status.hide()

	var setup := _page("Opciones")
	var box := Style.section(setup,"Sonido y pantalla")
	var volume_text := Style.label(box,"Volumen general: %d %%" % settings.volume,Style.MUTED)
	_volume = HSlider.new()
	_volume.min_value = 0
	_volume.max_value = 100
	_volume.step = 1
	_volume.value = settings.volume
	_volume.custom_minimum_size.y = 40
	box.add_child(_volume)
	_volume.value_changed.connect(func(v): volume_text.text = "Volumen general: %d %%" % int(v))
	_fullscreen = CheckButton.new()
	_fullscreen.text = "Pantalla completa"
	_fullscreen.button_pressed = settings.fullscreen
	_fullscreen.custom_minimum_size.y = 44
	box.add_child(_fullscreen)
	var graphics := GraphicsPanel.new()
	box.add_child(graphics)
	graphics.build(Settings.read_visual(settings_path))
	var feedback := Style.label(box,"Los ajustes no modifican los personajes.",Style.MUTED)
	_apply_settings = Style.button(box,"Aplicar y guardar opciones",func():
		var basic := {"volume":int(_volume.value),"fullscreen":_fullscreen.button_pressed}
		if not Settings.write_visual(basic,graphics.values(),settings_path):
			feedback.text = "No se pudieron guardar las opciones."
			return
		settings = basic
		Settings.apply(settings)
		Settings.apply_visual(get_tree(),graphics.values())
		feedback.text = "Opciones guardadas.")
	Style.button(box,"Restaurar valores iniciales",func():
		_volume.value = Settings.DEFAULTS.volume
		_fullscreen.button_pressed = Settings.DEFAULTS.fullscreen
		graphics.load_values(Settings.visual_defaults())
		feedback.text = "Valores iniciales; presioná Aplicar para confirmar.")
	var admin := Style.section(setup,"Administración · desarrollo")
	Style.label(admin,"Admin está dentro de la partida normal (Esc). Los cambios de prueba no se guardan.",Style.MUTED,14)
	Style.button(admin,"Entrar al Refugio y abrir Admin",func():
		ProjectSettings.set_setting("edran/open_admin_on_entry",true)
		if not launch(): ProjectSettings.set_setting("edran/open_admin_on_entry",false))
	if ExpeditionAvailability.ENABLED and ResourceLoader.exists(WORLD_V2_SCENE) and ResourceLoader.exists("res://balance/encounter.gd"):
		Style.button(admin,"Probar World V2 (temporal)",func():launch_world_v2())
	var help := _page("Cómo jugar")
	Style.label(help,"PRIMEROS PASOS",Style.ACCENT,20)
	Style.label(help,"Empezá en el Refugio. Acercate a una puerta o a un personaje y seguí el indicador de interacción.",Style.INK,15)
	var help_columns:=HBoxContainer.new()
	help.add_child(help_columns)
	var basics:=VBoxContainer.new()
	basics.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	help_columns.add_child(basics)
	var systems:=VBoxContainer.new()
	systems.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	help_columns.add_child(systems)
	_help_section(basics,"Movimiento y combate",[["WASD","Moverte"],["Shift","Correr"],["Espacio","Esquivar"],["F / clic izq.","Ataque básico"],["1–6","Habilidades desbloqueadas"],["Q","Poción"],["E","Interactuar / recoger botín"]])
	_help_section(basics,"Exploración",[["G","Mapa del mundo"],["Tab","Mapa de la región"],["J","Diario"],["B","Códice (sesión)"],["M","Mazmorras"]])
	_help_section(systems,"Personaje",[["Esc","Menú y pausa"],["I","Inventario"],["K","Habilidades"],["N","Personajes"],["F1 / F2","Ficha / progresión"],["L / P","Disciplinas / Paragon"],["T / C","Taller / Cubo"]])
	_help_section(systems,"Partida",[["F6 / F9","Guardar / cargar"],["F7 / F8","Próxima dificultad"],["R","Reintentar actividad"],["H","Regresar al Refugio"]])
	Style.label(frame,"7 clases · Partidas separadas · Versión de desarrollo",Style.MUTED,13)
	_select(selected)
	_cards[selected].grab_focus()

func _help_section(parent:Control, title:String, entries:Array)->void:
	var section:=Style.section(parent,title)
	for entry in entries:
		var row:=HBoxContainer.new()
		section.add_child(row)
		var key:=Style.label(row,entry[0],Style.ACCENT,14)
		key.custom_minimum_size.x=112
		key.autowrap_mode=TextServer.AUTOWRAP_OFF
		var action:=Style.label(row,entry[1],Style.INK,14)
		action.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _page(caption: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = caption
	scroll.follow_focus = true
	_tabs.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	return content

func _select(cls: String) -> void:
	if not Classes.valid(cls) or not summaries.has(cls): return
	selected = cls
	for key in _cards:
		var state: Dictionary = summaries[key]
		var subtitle: String = "Nv. %d · continuar" % state.level if state.status == "saved" else {"new":"Nuevo personaje","disposable":"Sin guardado","blocked":"Guardado bloqueado","unavailable":"Núcleo ausente"}.get(state.status,"")
		_cards[key].text = Classes.definition(key).name+"\n"+subtitle
		_cards[key].tooltip_text=Classes.definition(key).name+" · "+subtitle
		_cards[key].set_pressed_no_signal(key == cls)
	var info := Classes.definition(cls)
	var summary: Dictionary = summaries[cls]
	_hero.text = info.name
	_hero_icon.texture=_symbols.class_icon(cls)
	_role.text=ROLES[cls]
	_description.text=info.description
	_hero.add_theme_color_override("font_color",Color(info.color).lightened(.15))
	var initial:=SkillCatalog.list_for_class(cls)
	for i in 2:
		_sample_names[i].text="%s · Nv. %d"%[initial[i].name,initial[i].unlockLevel]
		_sample_icons[i].texture=_symbols.skill_icon(initial[i].id)
	_checkpoint.text = "Nivel %d · %s" % [summary.level,DIFFICULTIES[summary.difficulty]] if summary.status == "saved" else {"new":"Sin partida: comenzás en nivel 1.","disposable":"Modo descartable: no se guardará.","blocked":"Partida incompatible/dañada. No se sobrescribirá.","unavailable":"El modo calibrado requiere ensamblar el núcleo 002E."}.get(summary.status,"")
	if summary.status=="saved" and summary.paragon>0: _checkpoint.text+=" · Paragon %d"%summary.paragon
	_launch.text = "Continuar aventura" if summary.status == "saved" else "Comenzar aventura"
	_launch.disabled = summary.status in ["blocked","unavailable"]
	if _legacy_mode:
		_checkpoint.text = "Modo de pruebas; sólo Guerrero, sin perfiles."
		_launch.text = "Iniciar entrenamiento"
		_launch.disabled = cls != Classes.DEFAULT
	_skill_samples.visible=not _legacy_mode
	_samples_heading.visible=not _legacy_mode
	_status.text = ""
	_status.hide()

func launch() -> bool:
	if _launching or not Classes.valid(selected) or _launch.disabled: return false
	_launching = true
	ProjectSettings.set_setting(CLASS_SETTING,selected)
	if get_tree().change_scene_to_file(ADMIN_SCENE if _legacy_mode else PLAY_SCENE) != OK:
		_status.text = "No se pudo abrir el Refugio."
		_status.show()
		_launching = false
		return false
	return true

func launch_training() -> bool:
	if _launching or not Classes.valid(selected): return false
	_launching=true
	ProjectSettings.set_setting(CLASS_SETTING,selected)
	if get_tree().change_scene_to_file(ADMIN_SCENE)!=OK:
		_launching=false
		_status.text="No se pudo abrir el laboratorio."
		return false
	return true

func launch_world_v2()->bool:
	if not ExpeditionAvailability.ENABLED: return false
	if _launching or not ResourceLoader.exists(WORLD_V2_SCENE):return false
	_launching=true
	if get_tree().change_scene_to_file(WORLD_V2_SCENE)!=OK:
		_launching=false
		return false
	return true

func _quit() -> void:
	get_tree().quit()
